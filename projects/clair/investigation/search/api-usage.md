---
title: Search API Usage Guide
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/investigation"
---
# Search API Usage Guide

## TL;DR

**Search API**는 블록체인 엔티티 검색 API입니다.

- **Account Search**: `GET /search/accounts?address=...&network=...`
- **Transaction Search**: `GET /search/transactions/by-address?address=...`
- **Grouped Search**: `GET /search/transactions/by-address/grouped` (**UI 표시용**)
- **최적화**: **네트워크별 인덱스** + 4개 액션 타입 병렬 조회

## Overview

Account, Transaction, Entity ID 기반 검색을 지원합니다.

## Core Endpoints

```
GET /api/v1/search/accounts                            # Account search
GET /api/v1/search/transactions/by-address             # Transaction search
GET /api/v1/search/transactions/by-address/grouped     # Grouped transactions
GET /api/v1/search/transactions/by-hash                # Transaction by hash
GET /api/v1/search/entity/{entityId}                   # Entity by ID
```

## Authentication

```bash
export TOKEN="eyJhbGci..."
```

## 1. Account Search

### Request

```bash
curl -X GET "http://localhost:8000/api/v1/search/accounts?address=0x28c6c06298d514db089934071355e5743bf21d60&network=ethereum&size=1" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:**
- `address`: Account address (required)
- `network`: ethereum, tron, bitcoin, etc. (optional, searches all if omitted)
- `size`: Number of results (default: 10)

### Response

```json
{
  "data": {
    "accounts": [
      {
        "id": "https://clairx.ai/Account/evm.1/0x28c6...",
        "type": "Account",
        "properties": {
          "address": "0x28c6c06298d514db089934071355e5743bf21d60",
          "network": "ethereum",
          "tags": [
            {"name": "Uniswap V3: Router 2", "type": "nametag", "category": "DEX"}
          ]
        }
      }
    ]
  }
}
```

## 2. Transaction Search by Address

### Request

```bash
curl -X GET "http://localhost:8000/api/v1/search/transactions/by-address?address=0x123...&network=ethereum&size=50&direction=all" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:**
- `address`: Account address (required)
- `network`: Network name (required)
- `size`: Number of results (default: 20, max: 1000)
- `direction`: in, out, all (default: all)
- `from`: Start time ISO 8601 (optional)
- `to`: End time ISO 8601 (optional)
- `sortBy`: blockTimestamp, value (default: blockTimestamp)
- `sortOrder`: asc, desc (default: desc)
- `cursor`: Pagination cursor (optional)

### Response

```json
{
  "data": {
    "transactions": [
      {
        "id": "https://clairx.ai/BlockchainTransferAction/...",
        "type": "BlockchainTransferAction",
        "properties": {
          "fromAddress": "0x123...",
          "toAddress": "0x456...",
          "asset": {
            "type": "NATIVE",
            "symbol": "ETH",
            "value": "1000000000000000000"
          },
          "blockNumber": 19123456,
          "blockTimestamp": 1704067200,
          "transactionHash": "0xabc..."
        }
      }
    ],
    "cursor": "eyJuZXh0Q3Vyc29yIjoi...",
    "hasMore": true
  }
}
```

## 3. Grouped Transaction Search

TransactionGroup 단위로 그룹화된 트랜잭션을 조회합니다.

### Request

```bash
curl -X GET "http://localhost:8000/api/v1/search/transactions/by-address/grouped?address=0x123...&network=ethereum&size=20" \
  -H "Authorization: Bearer $TOKEN"
```

**Parameters:** Same as transaction search

### Response

```json
{
  "data": {
    "transactions": [
      {
        "transactionGroup": {
          "transactionHash": "0xabc...",
          "blockNumber": 19123456,
          "blockTimestamp": 1704067200,
          "network": "ethereum"
        },
        "actions": [
          {
            "id": "https://clairx.ai/BlockchainTransferAction/...",
            "type": "BlockchainTransferAction",
            "properties": {...}
          }
        ],
        "expandable": true
      }
    ],
    "cursor": "...",
    "hasMore": true
  }
}
```

**expandable field**:
- `true`: Transaction has more actions (expandable)
- `false`: All actions included

## 4. Transaction by Hash

### Request

```bash
curl -X GET "http://localhost:8000/api/v1/search/transactions/by-hash?hash=0xabc...&network=ethereum" \
  -H "Authorization: Bearer $TOKEN"
```

### Response

```json
{
  "data": {
    "transaction": {
      "transactionHash": "0xabc...",
      "blockNumber": 19123456,
      "blockTimestamp": 1704067200,
      "actions": [...]
    }
  }
}
```

## 5. Entity by ID

Entity ID로 직접 조회합니다.

### Request

```bash
# URL encode required
ENTITY_ID="https://clairx.ai/BlockchainTransferAction/evm.1/0xabc.../0/-1"
ENCODED=$(echo -n "$ENTITY_ID" | jq -sRr @uri)

curl -X GET "http://localhost:8000/api/v1/search/entity/$ENCODED" \
  -H "Authorization: Bearer $TOKEN"
```

### Response

```json
{
  "data": {
    "entity": {
      "id": "https://clairx.ai/BlockchainTransferAction/...",
      "type": "BlockchainTransferAction",
      "properties": {...}
    }
  }
}
```

## Frontend Usage

```typescript
import {
  searchAccounts,
  searchTransactionsByAddress,
  searchTransactionsByAddressGrouped
} from '@lambda256/clair-utils/sdk/clair';

// Account search
const { data: accounts } = await searchAccounts({
  address: '0x123...',
  network: 'ethereum'
});

// Transaction search
const { data: transactions } = await searchTransactionsByAddress({
  address: '0x123...',
  network: 'ethereum',
  direction: 'out',
  size: 50
});

// Grouped transaction search
const { data: grouped } = await searchTransactionsByAddressGrouped({
  address: '0x123...',
  network: 'ethereum',
  size: 20
});
```

## Tag Enrichment

모든 검색 결과에 태그가 자동으로 추가됩니다:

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

참고: [Tag System](../tag/tag.md)

## Performance Optimization

### Network-specific Indexes

각 네트워크별로 전용 인덱스를 사용:

```
ethereum → ethereum_mainnet_blockchain_*
tron     → tron_mainnet_blockchain_*
bitcoin  → bitcoin_mainnet_*
```

### Multi-Type Parallel Queries

4개 액션 타입을 병렬로 조회:
- BlockchainTransferAction
- BlockchainTradeAction
- BlockchainBridgeDepositAction
- BlockchainBridgeWithdrawAction

참고: [Performance Optimization](./performance-optimization.md)

## Pagination

```bash
# First page
curl -X GET "http://localhost:8000/api/v1/search/transactions/by-address?address=0x123...&size=50" \
  -H "Authorization: Bearer $TOKEN"

# Next page
curl -X GET "http://localhost:8000/api/v1/search/transactions/by-address?address=0x123...&size=50&cursor={cursor}" \
  -H "Authorization: Bearer $TOKEN"
```

## Best Practices

1. **Use network parameter when known**
   - Improves performance significantly
   - Reduces index scan scope

2. **Use grouped search for UI display**
   - Better UX (grouped by transaction)
   - Reduces response size

3. **Implement pagination**
   - Use cursor-based pagination
   - Fetch incrementally

4. **Filter by time range**
   - Use `from`/`to` for targeted search
   - Reduces query scope

## 다음 단계

- 성능 최적화 상세를 확인하려면 → [Performance Optimization](./performance-optimization.md)
- 그래프 기반 조회가 필요하면 → [Graph API](../graph/api-usage.md)
- 태그 시스템을 이해하려면 → [Tag System](../tag/tag.md)
