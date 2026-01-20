---
title: AutoTrace API Usage Guide
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/investigation"
---
# AutoTrace API Usage Guide

**AutoTrace API** 사용법을 위한 Single Source of Truth 문서입니다.

## TL;DR

- **Endpoint**: `POST /api/v1/autotrace`
- **핵심 파라미터**: `fundAnalysis`, `startPoints[]`, `depth`
- **필수 형식**: `startPoints[].entityId`는 **전체 Entity URI** 사용

## Quick Start

```bash
# 환경변수 설정
export TOKEN="your-jwt-token"

# AutoTrace 실행
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 1000,
    "startPoints": [{
      "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabc.../0/-1",
      "network": "https://clairx.ai/BlockchainNetwork/evm.1",
      "includeInFlow": true
    }]
  }'
```

## API Endpoints

### 1. AutoTrace 실행

#### POST /api/v1/autotrace

FIFO 기반 자금 추적을 시작합니다.

**Request Parameters:**

| 파라미터 | 필수 | 타입 | 설명 |
|---------|------|------|------|
| `fundAnalysis` | ✅ | String | `"FIFO"` (현재 유일하게 지원) |
| `startPoints` | ✅ | Array | 시작점 배열 |
| `startPoints[].entityId` | ✅ | String | TransferAction의 **전체 URI** |
| `startPoints[].network` | ✅ | String | 네트워크 URI (예: `https://clairx.ai/BlockchainNetwork/evm.1`) |
| `startPoints[].includeInFlow` | ✅ | Boolean | 시작점을 결과에 포함할지 여부 |
| `defaultNetwork` | - | String | 기본 네트워크 URI |
| `depth` | - | Integer | 최대 추적 깊이 (기본: 1000) |
| `minValue` | - | Number | 최소 추적 금액 (null = 제한 없음) |
| `maxNodes` | - | Integer | 최대 노드 수 (기본: 10000) |
| `utxoDistributionTargets` | - | Integer | Bitcoin UTXO 분배 대상 수 (기본: 5) |
| `validateFundConservation` | - | Boolean | 자금 보존 검증 활성화 (기본: true) |
| `stopPattern` | - | Boolean | 패턴 기반 중단점 활성화 (기본: true) |

**Request Example:**

```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 1000,
    "minValue": 0,
    "maxNodes": 10000,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xd21d3d50124cb9bce7d156fb33db01f8f9e923af25fe66ac748f18a0d2dcbffa/-1/2",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }'
```

**Response:**

```json
{
  "data": {
    "taskId": "a1eeb742-1bcd-4f0f-ac84-63fd854752a3",
    "status": "PENDING"
  }
}
```

### 2. Custom Trace

#### POST /api/v1/autotrace/custom

더 세밀한 제어가 필요한 경우 사용합니다.

```bash
curl -X POST http://localhost:8000/api/v1/autotrace/custom \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "traversalType": "FORWARD",
    "depth": 100,
    "minValue": 0,
    "maxNodes": 5000,
    "followContracts": false,
    "stopAddresses": [],
    "transitionConditions": [],
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }'
```

### 3. 작업 상태 확인

#### GET /api/v1/autotrace/{taskId}/status

```bash
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/status" \
  -H "Authorization: Bearer $TOKEN"
```

**Response:**

```json
{
  "data": {
    "taskId": "a1eeb742-1bcd-4f0f-ac84-63fd854752a3",
    "status": "COMPLETED",
    "progress": {
      "processedNodes": 150,
      "totalNodes": 150
    }
  }
}
```

**Status Values:**
- `PENDING` - 대기 중
- `PROCESSING` - 처리 중
- `COMPLETED` - 완료
- `FAILED` - 실패

### 4. 결과 요약

#### GET /api/v1/autotrace/{taskId}/summary

```bash
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/summary" \
  -H "Authorization: Bearer $TOKEN"
```

### 5. 결과 조회 (Cursor-based)

#### GET /api/v1/autotrace/{taskId}/cursor

대량 결과를 페이지네이션으로 조회합니다.

```bash
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/cursor?size=50&type=both" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:**
- `size`: 페이지당 결과 수 (기본: 50)
- `type`: `edge`, `node`, `both`
- `cursor`: 다음 페이지 커서 (이전 응답에서 제공)

### 6. SSE 스트리밍

#### GET /api/v1/autotrace/{taskId}/stream

실시간으로 결과를 스트리밍합니다.

```bash
curl -N "http://localhost:8000/api/v1/autotrace/$TASK_ID/stream" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: text/event-stream"
```

### 7. Stopping Point Paths

#### GET /api/v1/autotrace/{taskId}/stopping-point-paths

추적이 중단된 지점까지의 경로를 조회합니다.

```bash
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/stopping-point-paths" \
  -H "Authorization: Bearer $TOKEN"
```

## Session-based AutoTrace

세션과 함께 사용하면 결과가 자동으로 세션에 저장됩니다.

```bash
# 1. 세션 생성
SESSION_ID=$(curl -X POST "http://localhost:8000/api/v1/sessions" \
  -H "Authorization: Bearer $TOKEN" | jq -r '.data.sessionId')

# 2. AutoTrace 실행 (Standalone과 동일)
TASK_ID=$(curl -X POST "http://localhost:8000/api/v1/autotrace" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{...}' | jq -r '.data.taskId')

# 3. 세션에 결과 병합 (자동 저장)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/autotrace/$TASK_ID/results" \
  -H "Authorization: Bearer $TOKEN"
```

## Entity ID Format

`startPoints[].entityId`는 전체 URI 형식을 사용해야 합니다:

```
https://clairx.ai/BlockchainTransferAction/{network}/{token}/{txHash}/{subIndex}/{logIndex}
```

**네트워크별 예시:**

| Network | Entity ID Example |
|---------|-------------------|
| Ethereum | `https://clairx.ai/BlockchainTransferAction/evm.1/0xdac17f958d2ee523a2206206994597c13d831ec7/0xabc.../-1/5` |
| Tron | `https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/abc123.../-1/0` |
| Bitcoin | `https://clairx.ai/BlockchainTransferAction/bitcoin.mainnet/_/txhash/0/0` |
| Solana | `https://clairx.ai/BlockchainTransferAction/solana.mainnet-beta/token_mint/sig.../0/-1` |

**Network URI:**

| Network | URI |
|---------|-----|
| Ethereum | `https://clairx.ai/BlockchainNetwork/evm.1` |
| Tron | `https://clairx.ai/BlockchainNetwork/evm.728126428` |
| Bitcoin | `https://clairx.ai/BlockchainNetwork/bitcoin.mainnet` |
| Polygon | `https://clairx.ai/BlockchainNetwork/evm.137` |
| Solana | `https://clairx.ai/BlockchainNetwork/solana.mainnet-beta` |

## Common Mistakes

### 잘못된 형식 (사용하지 마세요)

```json
{
  "startAddress": "0x...",
  "network": "ethereum",
  "direction": "out",
  "depthLimit": 1
}
```

### 올바른 형식

```json
{
  "fundAnalysis": "FIFO",
  "depth": 1000,
  "startPoints": [{
    "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/...",
    "network": "https://clairx.ai/BlockchainNetwork/evm.1",
    "includeInFlow": true
  }]
}
```

## 다음 단계

- AutoTrace 시스템 전체 아키텍처를 이해하려면 → [AutoTrace 개요](./autotrace.md)
- FIFO 전략 상세 로직을 확인하려면 → [FIFO Strategy](./fifo-strategy.md)
- 로컬에서 테스트를 실행하려면 → [Testing Guide](./testing-guide.md)
- Entity ID 형식을 확인하려면 → [Entity ID System](../../domain/entity-id-system.md)
