---
title: Session API Usage Guide
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/investigation"
---
# Session API Usage Guide

## TL;DR

**Session API**는 Investigation **workspace 관리** 시스템입니다.

- **용도**: 여러 API 결과를 하나의 세션에 모아 **Case로 커밋**
- **저장소**: **Redis** (24h TTL) → **PostgreSQL** (영구 저장)
- **핵심 기능**: **Auto-save**, User isolation, ACTIVE→SAVED lifecycle

## Overview

Session API는 Investigation workspace 관리 API입니다. 여러 API 결과를 하나의 세션에 모아 저장하고, Case로 커밋할 수 있습니다.

## Core Endpoints

```
POST   /api/v1/sessions                           # Create session
GET    /api/v1/sessions/{sessionId}               # Get session info
GET    /api/v1/sessions/{sessionId}/graph         # Get session graph
DELETE /api/v1/sessions/{sessionId}               # Discard session
PUT    /api/v1/sessions/{sessionId}/save          # Save to Case
```

## Authentication

All requests require JWT Bearer token:

```bash
export TOKEN="eyJhbGci..."
```

## 1. Create Session

### Request

```bash
curl -X POST "http://localhost:8000/api/v1/sessions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "caseId": null,
    "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1"
  }'
```

### Response

```json
{
  "data": {
    "id": "550e8400-e29b-41d4-a716-446655440000",
    "caseId": null,
    "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1",
    "status": "ACTIVE",
    "userId": 1,
    "createdAt": "2025-01-15T10:30:00Z",
    "lastModifiedAt": "2025-01-15T10:30:00Z"
  }
}
```

### Frontend Usage (TypeScript/React)

```typescript
import { createSession } from '@lambda256/clair-utils/sdk/clair';
import type { SessionCreateRequest } from '@lambda256/clair-utils/sdk/clair';

// Create session
const payload: SessionCreateRequest = {
  entityId: 'https://clairx.ai/...'
};

// Optional: Link to existing case
if (caseId !== 'preview') {
  payload.caseId = Number(caseId);
}

const { data: session } = await createSession(payload);
const sessionId = session?.id;
```

## 2. Get Session Info

### Request

```bash
SESSION_ID="550e8400-e29b-41d4-a716-446655440000"

curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID" \
  -H "Authorization: Bearer $TOKEN"
```

### Frontend Usage

```typescript
import { getSession } from '@lambda256/clair-utils/sdk/clair';

const { data: session } = await getSession(sessionId);
const entityId = session?.entityId;
```

## 3. Get Session Graph

전체 세션에 저장된 모든 nodes/edges를 조회합니다.

### Request

```bash
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph?size=200&type=both" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:**
- `size`: Number of entities to return (default: 50, max: 1000)
- `type`: Entity type filter
  - `node`: Nodes only
  - `edge`: Edges only
  - `both`: Both nodes and edges (default)
- `cursor`: Pagination cursor (optional)

### Response

```json
{
  "data": {
    "nodes": [
      {
        "id": "https://clairx.ai/Account/evm.1/0x123...",
        "type": "Account",
        "properties": {
          "address": "0x123...",
          "network": "ethereum",
          "tags": [
            {"name": "Binance", "type": "nametag", "category": "CEX"}
          ],
          "_clusterInfo": {...}
        }
      }
    ],
    "edges": [
      {
        "id": "https://clairx.ai/BlockchainTransferAction/...",
        "type": "BlockchainTransferAction",
        "properties": {...},
        "from": "https://clairx.ai/Account/evm.1/0x123...",
        "to": "https://clairx.ai/Account/evm.1/0x456..."
      }
    ],
    "cursor": "eyJuZXh0Q3Vyc29yIjoi..."
  }
}
```

### Frontend Usage

```typescript
import { getSessionGraph } from '@lambda256/clair-utils/sdk/clair';

const { data } = await getSessionGraph(sessionId, {
  size: 200,
  type: 'both'
});

const nodes = data?.nodes || [];
const edges = data?.edges || [];
```

## 4. Session-based API Queries

세션을 통해 다른 API를 호출하면 **자동으로 결과가 세션에 저장**됩니다.

### Transaction Graph (Auto-save)

```bash
# 조회된 데이터가 자동으로 세션에 추가됨
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/actions/transaction/0xabcd...?network=ethereum" \
  -H "Authorization: Bearer $TOKEN"
```

### Account Graph (Auto-save)

```bash
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/objects/account/0x123...?network=ethereum&direction=all" \
  -H "Authorization: Bearer $TOKEN"
```

### AutoTrace Results (Auto-save)

```bash
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/autotrace/$TASK_ID/results?size=100" \
  -H "Authorization: Bearer $TOKEN"
```

**⚠️ Important**:
- Session-based API는 응답과 함께 **자동으로 세션에 저장**됩니다.
- 별도로 `trackGraphChanges`를 호출할 필요 없음
- 내부적으로 `SessionServiceImpl.trackGraphChanges()`가 자동 호출됨

## 5. Save Session to Case

세션을 Case로 영구 저장합니다.

### Request

```bash
curl -X PUT "http://localhost:8000/api/v1/sessions/$SESSION_ID/save" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "keepChanges": false,
    "caseName": "Suspicious Transaction Investigation",
    "caseDescription": "Investigation of suspicious activity on 0x123..."
  }'
```

**Parameters:**
- `keepChanges`: Keep session active after save (default: false)
- `caseName`: Case name (required if creating new case)
- `caseDescription`: Case description (optional)

### Response

```json
{
  "data": {
    "caseId": 42,
    "sessionId": "550e8400-e29b-41d4-a716-446655440000",
    "status": "SAVED"
  }
}
```

### Frontend Usage

```typescript
import { saveSession } from '@lambda256/clair-utils/sdk/clair';

await saveSession(sessionId, {
  keepChanges: false,
  caseName: 'My Investigation',
  caseDescription: 'Investigation details...'
});
```

## 6. Discard Session

세션을 폐기합니다 (데이터 삭제).

### Request

```bash
curl -X DELETE "http://localhost:8000/api/v1/sessions/$SESSION_ID" \
  -H "Authorization: Bearer $TOKEN"
```

### Frontend Usage

```typescript
import { discardSession } from '@lambda256/clair-utils/sdk/clair';

await discardSession(sessionId);
```

## Session Lifecycle

```mermaid
stateDiagram-v2
    [*] --> ACTIVE: Create Session
    ACTIVE --> ACTIVE: Query APIs\n(auto-save to Redis)
    ACTIVE --> SAVED: Save to Case
    ACTIVE --> DISCARDED: Discard
    ACTIVE --> [*]: Auto-expire (24h)
    SAVED --> [*]
    DISCARDED --> [*]

    note right of ACTIVE
        Redis storage
        TTL: 24 hours
        Auto-saves all queries
    end note

    note right of SAVED
        PostgreSQL
        Permanent storage
        Read-only
    end note
```

**State Transitions**:
1. `CREATE` → `ACTIVE`: Session 생성 (Redis에 저장)
2. `ACTIVE` → `ACTIVE`: API 호출 시 자동으로 결과 저장
3. `ACTIVE` → `SAVED`: Case로 커밋 (PostgreSQL로 이동)
4. `ACTIVE` → `DISCARDED`: 세션 폐기 (Redis에서 삭제)
5. `ACTIVE` → (Auto-expire): 24시간 비활성 시 자동 삭제

## Common Scenarios

### Scenario 1: Simple Investigation

```bash
# 1. Create session
SESSION_ID=$(curl -X POST "http://localhost:8000/api/v1/sessions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"entityId": "..."}' | jq -r '.data.id')

# 2. Query transaction (auto-saves to session)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/actions/transaction/0xabc..." \
  -H "Authorization: Bearer $TOKEN"

# 3. View accumulated graph
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph?size=100" \
  -H "Authorization: Bearer $TOKEN"

# 4. Save to case
curl -X PUT "http://localhost:8000/api/v1/sessions/$SESSION_ID/save" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"caseName": "Investigation", "caseDescription": "..."}'
```

### Scenario 2: AutoTrace + Session

```bash
# 1. Create session
SESSION_ID=$(curl -X POST "http://localhost:8000/api/v1/sessions" ...)

# 2. Run AutoTrace
TASK_ID=$(curl -X POST "http://localhost:8000/api/v1/autotrace" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{...}' | jq -r '.data.taskId')

# 3. Wait for completion
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/status" \
  -H "Authorization: Bearer $TOKEN"

# 4. Fetch results (auto-merges to session)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/autotrace/$TASK_ID/results" \
  -H "Authorization: Bearer $TOKEN"

# 5. View merged graph
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph" \
  -H "Authorization: Bearer $TOKEN"
```

## Error Handling

### Session Expired (400)

```json
{
  "error": {
    "code": "COMMON_PARAMETERS_INVALID",
    "message": "Session not found or expired"
  }
}
```

**Frontend handling:**

```typescript
import { isSessionInvalidError } from '@/utils/session';

try {
  await getSession(sessionId);
} catch (error) {
  if (await isSessionInvalidError(error)) {
    // Session expired - create new one
    const { data: session } = await createSession({ entityId });
    router.push(`/traces?sessionId=${session.id}`);
  }
}
```

### Unauthorized (403)

Users can only access their own sessions.

```json
{
  "error": {
    "code": "UNAUTHORIZED",
    "message": "Session does not belong to current user"
  }
}
```

## Best Practices

1. **Always use session-based APIs for investigations**
   - Standalone APIs for quick lookups only
   - Session APIs for data accumulation

2. **Check session status before operations**
   - ACTIVE: Can query and modify
   - SAVED/DISCARDED: Read-only, cannot modify

3. **Handle session expiry gracefully**
   - Implement auto-reload on expiry
   - Save important sessions to Case

4. **Pagination for large graphs**
   - Use `size` and `cursor` parameters
   - Fetch incrementally to avoid memory issues

5. **Clean up temporary sessions**
   - Discard unused sessions explicitly
   - Don't rely only on auto-expiry

## 다음 단계

- Transaction/Account 그래프 조회가 필요하면 → [Graph API](../graph/api-usage.md)
- AutoTrace 연동을 테스트하려면 → [AutoTrace Testing Guide](../autotrace/testing-guide.md)
- Investigation API 전체 아키텍처를 이해하려면 → [Clair Hub](../../clair.md)
