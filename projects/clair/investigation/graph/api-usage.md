---
title: Graph API Usage Guide
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/investigation"
---
# Graph API Usage Guide

## TL;DR

**Graph API** 사용 가이드입니다.

- **Transaction Graph**: `GET /graphs/actions/transaction/{txHash}`
- **Account Graph**: `GET /graphs/objects/account/{address}` (**direction**: in/out/all)
- **Session 연동**: `/sessions/{sessionId}/graph/...` 로 **자동 저장**

## Overview

Graph API는 블록체인 엔티티 간의 관계 그래프를 조회하는 API입니다. Account와 Transaction을 중심으로 네트워크 분석을 지원합니다.

## Core Endpoints

```
# Standalone (quick lookup)
GET /api/v1/graphs/actions/transaction/{txHash}      # Transaction graph
GET /api/v1/graphs/objects/account/{address}         # Account graph

# Session-based (auto-saves to session)
GET /api/v1/sessions/{sessionId}/graph/actions/transaction/{txHash}
GET /api/v1/sessions/{sessionId}/graph/objects/account/{address}
```

## Authentication

```bash
export TOKEN="eyJhbGci..."
```

## 1. Transaction Graph

특정 트랜잭션의 모든 액션 그래프를 조회합니다.

### Request (Standalone)

```bash
curl -X GET "http://localhost:8000/api/v1/graphs/actions/transaction/0x71a7941a3e054e1d429e8c7ed16f10ebe19baeafe3a4e58afb894c09881dfec3?network=ethereum&representation=SIMPLE" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:**
- `network`: ethereum, tron, bitcoin, etc. (required)
- `representation`: SIMPLE or DETAILED (default: DETAILED)
  - **SIMPLE**: Direct edges only (account → account)
  - **DETAILED**: Includes action nodes (account → action → account)
- `fromAddress`: Filter by sender address (optional)
- `toAddress`: Filter by recipient address (optional)
- `expand`: Expand graph (default: false)
- `depth`: Expansion depth (default: 1)

### Request (Session-based)

```bash
# Auto-saves queried data to session
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/actions/transaction/0x71a7...?network=ethereum&representation=SIMPLE" \
  -H "Authorization: Bearer $TOKEN"
```

### Response

```json
{
  "data": {
    "nodes": [
      {
        "id": "https://clairx.ai/Account/evm.1/0xfrom...",
        "type": "Account",
        "properties": {
          "address": "0xfrom...",
          "network": "ethereum",
          "tags": [{"name": "Binance", "type": "nametag"}]
        }
      },
      {
        "id": "https://clairx.ai/Account/evm.1/0xto...",
        "type": "Account",
        "properties": {
          "address": "0xto...",
          "network": "ethereum"
        }
      }
    ],
    "edges": [
      {
        "id": "https://clairx.ai/BlockchainTransferAction/evm.1/0x71a7.../0/-1",
        "type": "BlockchainTransferAction",
        "from": "https://clairx.ai/Account/evm.1/0xfrom...",
        "to": "https://clairx.ai/Account/evm.1/0xto...",
        "properties": {
          "asset": {
            "type": "NATIVE",
            "symbol": "ETH",
            "value": "1000000000000000000"
          },
          "blockNumber": 19123456,
          "blockTimestamp": 1704067200,
          "traceIndex": 0,
          "logIndex": -1
        }
      }
    ]
  }
}
```

### Frontend Usage

```typescript
import { getGraphTransaction } from '@lambda256/clair-utils/sdk/clair';

const { data } = await getGraphTransaction(
  txHash,
  {
    network: 'ethereum',
    representation: 'SIMPLE'
  }
);

const nodes = data?.nodes || [];
const edges = data?.edges || [];
```

### Token Type Identification

**Native Token Transfer**:
- `traceIndex ≠ -1`, `logIndex = -1`
- Example: ETH, TRX, BTC

**ERC-20/TRC-20 Token Transfer**:
- `traceIndex = -1`, `logIndex ≠ -1`
- Example: USDT, USDC

## 2. Account Graph

특정 계정의 트랜잭션 그래프를 조회합니다.

### Request (Standalone)

```bash
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0x28c6c06298d514db089934071355e5743bf21d60?network=ethereum&direction=all&limit=100" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:**
- `network`: ethereum, tron, bitcoin, etc. (required)
- `direction`: in, out, all (default: all)
  - **in**: Incoming transactions (account as recipient)
  - **out**: Outgoing transactions (account as sender)
  - **all**: Both directions
- `limit`: Number of transactions (default: 25, max: 1000)
- `lastSeenId`: Cursor for pagination (optional)
- `from`: Start time ISO 8601 (optional)
- `to`: End time ISO 8601 (optional)
- `sortBy`: blockTimestamp, value, etc. (default: blockTimestamp)
- `sortOrder`: asc, desc (default: desc)
- `representation`: SIMPLE, DETAILED (default: DETAILED)

### Request (Session-based)

```bash
# Auto-saves to session
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/objects/account/0x28c6...?network=ethereum&direction=out&limit=50" \
  -H "Authorization: Bearer $TOKEN"
```

### Response

```json
{
  "data": {
    "nodes": [...],
    "edges": [
      {
        "id": "https://clairx.ai/BlockchainTransferAction/...",
        "type": "BlockchainTransferAction",
        "from": "https://clairx.ai/Account/evm.1/0x28c6...",
        "to": "https://clairx.ai/Account/evm.1/0xrecipient...",
        "properties": {
          "asset": {...},
          "blockTimestamp": 1704067200,
          "sortOrder": "1704067200_000018908895000000320000000000000043"
        }
      }
    ],
    "hasMore": true,
    "lastSeenId": "1704067200_000018908895000000320000000000000043"
  }
}
```

### Pagination

```bash
# First page
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0x28c6...?direction=out&limit=10" \
  -H "Authorization: Bearer $TOKEN"

# Next page using lastSeenId
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0x28c6...?direction=out&limit=10&lastSeenId=1704067200_..." \
  -H "Authorization: Bearer $TOKEN"
```

**Direction-based Pagination**:
- `direction=out`: Returns transactions **after** lastSeenId (chronologically forward)
- `direction=in`: Returns transactions **before** lastSeenId (chronologically backward)
- `direction=all`: Returns transactions different from lastSeenId

### Frontend Usage

```typescript
import { getGraphObject } from '@lambda256/clair-utils/sdk/clair';

const { data } = await getGraphObject(
  'account',
  address,
  {
    network: 'ethereum',
    direction: 'out',
    limit: 100,
    lastSeenId: cursor
  }
);

const edges = data?.edges || [];
const hasMore = data?.hasMore || false;
const nextCursor = data?.lastSeenId;
```

## 3. Action Types

Graph API는 4개 액션 타입을 병렬로 조회합니다:

1. **BlockchainTransferAction** - Token transfers
2. **BlockchainTradeAction** - DEX trades
3. **BlockchainBridgeDepositAction** - Bridge deposits
4. **BlockchainBridgeWithdrawAction** - Bridge withdrawals

## Performance Optimization

### Network-specific Indexes

각 네트워크별로 전용 인덱스를 사용하여 성능을 최적화합니다:

```
Ethereum query → ethereum_mainnet_blockchain_* only
Tron query     → tron_mainnet_blockchain_* only
Bitcoin query  → bitcoin_mainnet_* only
```

**Performance improvement**:
- Before: 46.5 seconds (500 entities, all networks)
- After: 6.3 seconds (1,000 entities, network-specific)
- **7x faster** (실질적으로 14x)

### Date Range Optimization

`lastSeenId`에서 timestamp를 추출하여 인덱스 범위를 제한합니다:

```
direction=out → startTime = lastSeenTimestamp
direction=in  → endTime = lastSeenTimestamp
```

## Common Use Cases

### Use Case 1: Analyze Transaction Flow

```bash
# 1. Get transaction details
curl -X GET "http://localhost:8000/api/v1/graphs/actions/transaction/0xabc...?network=ethereum" \
  -H "Authorization: Bearer $TOKEN"

# 2. Expand sender's outgoing transactions
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0xsender...?direction=out&limit=50" \
  -H "Authorization: Bearer $TOKEN"

# 3. Expand recipient's incoming transactions
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0xrecipient...?direction=in&limit=50" \
  -H "Authorization: Bearer $TOKEN"
```

### Use Case 2: Time-based Analysis

```bash
# Get transactions in specific time range
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0x123...?from=2024-01-01T00:00:00Z&to=2024-01-31T23:59:59Z&limit=100" \
  -H "Authorization: Bearer $TOKEN"
```

### Use Case 3: Session-based Investigation

```bash
# 1. Create session
SESSION_ID=$(curl -X POST "http://localhost:8000/api/v1/sessions" ...)

# 2. Query initial transaction (auto-saves)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/actions/transaction/0xabc...?network=ethereum" \
  -H "Authorization: Bearer $TOKEN"

# 3. Expand related accounts (auto-saves)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/objects/account/0x123...?direction=all" \
  -H "Authorization: Bearer $TOKEN"

# 4. View accumulated graph
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph" \
  -H "Authorization: Bearer $TOKEN"
```

## Tag Enrichment

All graph responses include auto-enriched tags:

```json
{
  "properties": {
    "address": "0x123...",
    "tags": [
      {"name": "Binance", "type": "nametag", "category": "CEX"},
      {"name": "CEX", "type": "categorytag", "category": "function"}
    ]
  }
}
```

**Tag providers**:
- **lambda**: Auto-detected (CEX, DEX, MIXER, etc.)
- **chainabuse**: Risk tags
- **custom**: User-defined tags

참고: [Tag System](../tag/tag.md)

## Bitcoin Clustering

Bitcoin 네트워크 조회 시 Co-spend 클러스터 정보가 자동으로 추가됩니다:

```json
{
  "properties": {
    "address": "bc1q...",
    "_clusterInfo": {
      "clusterAddresses": ["bc1q...", "1A1z..."],
      "clusterType": "CO_SPEND",
      "confidence": "HIGH"
    }
  }
}
```

**Cluster types**:
- **CO_SPEND** (2-4 inputs): HIGH confidence
- **PARIPASSU** (5+ inputs): LOW confidence (CoinJoin suspected)

참고: [Bitcoin Clustering](../../blockchain/bitcoin-clustering.md)

## Error Handling

### Invalid Network (400)

```json
{
  "error": {
    "code": "INVALID_NETWORK",
    "message": "Network 'unknown' is not supported"
  }
}
```

### Entity Not Found (404)

```json
{
  "error": {
    "code": "ENTITY_NOT_FOUND",
    "message": "Transaction not found"
  }
}
```

## Best Practices

1. **Use session-based API for investigations**
   - Accumulate data across multiple queries
   - Auto-saves to session workspace

2. **Choose appropriate direction**
   - `direction=out` for fund flow analysis
   - `direction=in` for source tracing
   - `direction=all` for comprehensive view

3. **Implement pagination**
   - Use `limit` and `lastSeenId`
   - Fetch incrementally to avoid timeout

4. **Filter by time range**
   - Use `from`/`to` for targeted analysis
   - Reduces query scope and improves performance

5. **Use SIMPLE representation for large graphs**
   - Reduces response size
   - Faster rendering on frontend

## 다음 단계

- Graph API 아키텍처를 이해하려면 → [Graph API 개요](./graph.md)
- 페이지네이션/성능 최적화를 확인하려면 → [Pagination & Optimization](./pagination-and-optimization.md)
- 세션 기반 워크플로우를 사용하려면 → [Session API](../session/api-usage.md)
- 태그 시스템을 이해하려면 → [Tag System](../tag/tag.md)
