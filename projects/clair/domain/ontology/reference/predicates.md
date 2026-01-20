---
title: Predicates Reference
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
---
# Predicates Reference

Clair 블록체인 온톨로지의 모든 Predicate에 대한 완전한 참조 문서입니다.

## TL;DR

- **Predicate = RDF Triple의 술어** (subject-**predicate**-object)
- **Elasticsearch 저장**: Nested predicates with typed value fields
- **7개 Value Types**: keyword, URI, long, double, bigint, date, string
- **Naming Rule**: Dot notation for nested properties (e.g., `sender.accountAddress`)

⏱️ Reading time: ~12 minutes

---

## Predicate Basics

### What is a Predicate?

RDF Triple 구조에서 subject와 object를 연결하는 **관계**:

```
Subject              Predicate                Object
?transfer            sender                   ?account
?transfer            sentAmount.value         100
```

### Elasticsearch Storage

Predicates는 nested 구조로 저장되며, 각 predicate는 **name + typed value** 형식:

```json
{
  "predicates": [
    {
      "name": "accountAddress",
      "value_keyword": "0xabcd1234..."
    },
    {
      "name": "blockNumber",
      "value_long": 12345678
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1000000000000000000",
        "v1": 1000000000000000000,
        "v2": 0, "v3": 0, "v4": 0, "v5": 0
      }
    }
  ]
}
```

### Value Types

| Type | ES Field | Purpose | Example |
|------|----------|---------|---------|
| **keyword** | `value_keyword` | Exact match (주소, 해시, 심볼) | `"0xabcd..."`, `"USDT"` |
| **URI** | `value_uri` | Entity reference | `"https://clairx.ai/BlockchainAccount/..."` |
| **long** | `value_long` | 정수 (64-bit) | `12345678` |
| **double** | `value_double` | 실수 | `1000.5` |
| **bigint** | `value_bigint` | 256-bit 정수 (5개 long으로 분할) | `{"v": "...", "v1": ..., ...}` |
| **date** | `value_date` | 날짜/시간 | `"2024-01-01T00:00:00Z"` |
| **string** | `value_string` | Full-text search | `"Tether USD"` |

---

## Predicate Categories

### 1. Identity Predicates

엔티티를 고유하게 식별하는 predicates.

| Predicate | Type | Entities | Description | Example |
|-----------|------|----------|-------------|---------|
| `identifier` | keyword | All | Full Entity ID | `https://clairx.ai/BlockchainAccount/evm.1/0xabc...` |
| `accountAddress` | keyword | Account | 블록체인 주소 | `0xabcd1234...` |
| `alternativeAddress` | keyword | Account (Tron) | 16진수 주소 | `41abcd1234...` |
| `transactionHash` | keyword | Actions | 트랜잭션 해시 | `0x1234abcd...` |
| `contractAddress` | keyword | Protocol, Token | 컨트랙트 주소 | `0x7a250d56...` |
| `tokenSymbol` | keyword | Token | 토큰 심볼 | `USDT`, `ETH` |
| `tokenName` | string | Token | 토큰 이름 | `Tether USD` |

**Example**:
```json
{
  "predicates": [
    {"name": "identifier", "value_keyword": "https://clairx.ai/BlockchainAccount/evm.1/0xabc..."},
    {"name": "accountAddress", "value_keyword": "0xabc..."}
  ]
}
```

---

### 2. Type Predicates

엔티티의 타입을 지정하는 predicates.

| Predicate | Type | Entities | Description | Values |
|-----------|------|----------|-------------|--------|
| `rdf:type` | URI | All | Entity type | `https://clairx.ai/BlockchainAccount` |
| `accountType` | URI | Account | EOA or CA | `https://clairx.ai/EOA`, `https://clairx.ai/CA` |

**Example**:
```json
{
  "predicates": [
    {"name": "rdf:type", "value_uri": "https://clairx.ai/BlockchainAccount"},
    {"name": "accountType", "value_uri": "https://clairx.ai/EOA"}
  ]
}
```

---

### 3. Relationship Predicates

엔티티 간 관계를 표현하는 predicates.

#### 3.1 Direct References

| Predicate | Type | Source Entity | Target Entity | Description |
|-----------|------|---------------|---------------|-------------|
| `sender.sameAs` | URI | Actions | Account | 송신자 계정 URI |
| `recipient.sameAs` | URI | Actions | Account | 수신자 계정 URI |
| `executedBy` | URI | Trade, Bridge Actions | Protocol | 실행 프로토콜 URI |
| `implements` | URI | Protocol | BridgeProtocol | 구현 브리지 프로토콜 |
| `contractAccount` | URI | Token | Account | 컨트랙트 계정 URI |
| `publisher` | URI | Token | Account | 발행자 계정 URI |

**Example**:
```json
{
  "predicates": [
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xsender..."
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xrecipient..."
    }
  ]
}
```

#### 3.2 Denormalized Relationships

성능 최적화를 위해 관련 엔티티의 정보를 중복 저장:

| Predicate | Type | Source Entity | Description |
|-----------|------|---------------|-------------|
| `sender.accountAddress` | keyword | Actions | 송신자 주소 (denormalized) |
| `sender.accountType` | URI | Actions | 송신자 타입 (denormalized) |
| `sender.entityTag.name` | keyword[] | Actions | 송신자 태그 (denormalized) |
| `recipient.accountAddress` | keyword | Actions | 수신자 주소 (denormalized) |
| `recipient.accountType` | URI | Actions | 수신자 타입 (denormalized) |
| `recipient.entityTag.name` | keyword[] | Actions | 수신자 태그 (denormalized) |

**Example**:
```json
{
  "predicates": [
    {"name": "sender.sameAs", "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xabc..."},
    {"name": "sender.accountAddress", "value_keyword": "0xabc..."},
    {"name": "sender.accountType", "value_uri": "https://clairx.ai/EOA"},
    {"name": "sender.entityTag.name", "value_keyword": "CEX"}
  ]
}
```

**Purpose**: 단일 쿼리로 필요한 모든 정보 조회 (JOIN 회피)

---

### 4. Amount Predicates

토큰 금액 정보를 표현하는 predicates.

#### 4.1 sentAmount (전송 금액)

| Predicate | Type | Description | Example |
|-----------|------|-------------|---------|
| `sentAmount.value` | bigint | 전송 금액 (raw value) | `{"v": "1000000000000000000", ...}` |
| `sentAmount.asset.sameAs` | URI | 토큰 URI | `https://clairx.ai/FungibleToken/evm.1/0xusdt...` |
| `sentAmount.asset.symbol` | keyword | 토큰 심볼 (denormalized) | `USDT` |
| `sentAmount.asset.decimals` | long | 토큰 decimals (denormalized) | `6` |
| `sentAmount.fiatEquivalent.value` | double | USD 환산 금액 | `1000.0` |
| `sentAmount.fiatEquivalent.currency` | keyword | 환산 통화 | `USD` |

**Used in**: TransferAction, TradeAction, BridgeDepositAction

#### 4.2 receivedAmount (수령 금액)

| Predicate | Type | Description |
|-----------|------|-------------|
| `receivedAmount.value` | bigint | 수령 금액 (raw value) |
| `receivedAmount.asset.sameAs` | URI | 토큰 URI |
| `receivedAmount.asset.symbol` | keyword | 토큰 심볼 (denormalized) |
| `receivedAmount.asset.decimals` | long | 토큰 decimals (denormalized) |
| `receivedAmount.fiatEquivalent.value` | double | USD 환산 금액 |
| `receivedAmount.fiatEquivalent.currency` | keyword | 환산 통화 |

**Used in**: TradeAction, BridgeWithdrawAction

**Example**:
```json
{
  "predicates": [
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1000000",
        "v1": 1000000, "v2": 0, "v3": 0, "v4": 0, "v5": 0
      }
    },
    {"name": "sentAmount.asset.sameAs", "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xusdt..."},
    {"name": "sentAmount.asset.symbol", "value_keyword": "USDT"},
    {"name": "sentAmount.asset.decimals", "value_long": 6},
    {"name": "sentAmount.fiatEquivalent.value", "value_double": 1000.0},
    {"name": "sentAmount.fiatEquivalent.currency", "value_keyword": "USD"}
  ]
}
```

#### 4.3 Action별 Amount 규칙

| Action Type | sentAmount | receivedAmount |
|-------------|------------|----------------|
| TransferAction | ✅ | ❌ |
| TradeAction | ✅ | ✅ |
| BridgeDepositAction | ✅ | ❌ |
| BridgeWithdrawAction | ❌ | ✅ |

---

### 5. Metadata Predicates

블록체인 메타데이터를 저장하는 predicates.

| Predicate | Type | Entities | Description | Example |
|-----------|------|----------|-------------|---------|
| `blockNumber` | long | All | 블록 번호 | `12345678` |
| `blockTimestamp` | date | All | 블록 타임스탬프 | `2024-01-01T12:00:00Z` |
| `graph` | keyword | All | Graph 분류 | `graph/ethereum/mainnet` |
| `sort_order` | keyword | All | 정렬 순서 | `000012345678...` |
| `updated_at` | date | All | 최종 업데이트 시간 | `2024-01-01T12:00:00Z` |

#### sort_order Format

**Account, Protocol, Token**:
```
000000000000000000000000000000000000 (36자리 0)
```

**Actions**:
```
block_number(12) + transaction_index(8) + trace_index(8) + log_index(8)
Example: 000012345678000000500000000000000100
```

**Example**:
```json
{
  "predicates": [
    {"name": "blockNumber", "value_long": 12345678},
    {"name": "blockTimestamp", "value_date": "2024-01-01T12:00:00Z"}
  ],
  "graph": "graph/ethereum/mainnet",
  "sort_order": "000012345678000000500000000000000100"
}
```

---

### 6. Tag Predicates

엔티티 태그를 저장하는 predicates.

| Predicate | Type | Entities | Description | Values |
|-----------|------|----------|-------------|--------|
| `entityTag.name` | keyword[] | Account | 태그 목록 (다중 값 가능) | `CEX`, `DEX`, `MIXER`, `HIGH_FREQUENCY` |

**Tag Providers**:
- **lambda**: Auto-detected tags (CEX, DEX, BRIDGE, MIXER, HIGH_FREQUENCY)
- **chainabuse**: Risk tags (SCAM, PHISHING, RANSOMWARE, SANCTIONS)
- **custom**: User-defined tags

**Example**:
```json
{
  "predicates": [
    {"name": "entityTag.name", "value_keyword": "CEX"},
    {"name": "entityTag.name", "value_keyword": "HIGH_FREQUENCY"}
  ]
}
```

**⚠️ Important**: entityTag.name은 **배열 형태로 중복 값 저장 가능**

---

### 7. Token-specific Predicates

토큰 정보를 저장하는 predicates.

| Predicate | Type | Entities | Description | Example |
|-----------|------|----------|-------------|---------|
| `tokenSymbol` | keyword | Token | 토큰 심볼 | `USDT`, `ETH` |
| `tokenName` | string | Token | 토큰 이름 | `Tether USD`, `Ether` |
| `decimals` | long | Token | 토큰 decimals | `6`, `18` |
| `contractAccount` | URI | FungibleToken | 컨트랙트 계정 URI | `https://clairx.ai/BlockchainAccount/...` |
| `publisher` | URI | FungibleToken | 발행자 계정 URI | `https://clairx.ai/BlockchainAccount/...` |

**Example**:
```json
{
  "predicates": [
    {"name": "tokenSymbol", "value_keyword": "USDT"},
    {"name": "tokenName", "value_string": "Tether USD"},
    {"name": "decimals", "value_long": 6},
    {"name": "contractAccount", "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xusdt..."}
  ]
}
```

---

### 8. Schema.org Predicates

KYC 엔티티(ServiceUser, Place, Organization)에서 사용.

| Predicate | Type | Entities | Description | Example |
|-----------|------|----------|-------------|---------|
| `schema:name` | keyword | ServiceUser, Place, Organization, Protocol, Tag | 이름 | `김철수`, `Upbit` |
| `schema:email` | keyword | ServiceUser | 이메일 | `user@example.com` |
| `schema:memberOf` | URI | ServiceUser | 소속 조직 URI | `https://clairx.ai/Organization/...` |
| `schema:hasAccount` | URI | ServiceUser | 보유 계정 URI | `https://clairx.ai/BlockchainAccount/...` |
| `schema:addressCountry` | keyword | ServiceUser, Place | 국가 | `South Korea` |
| `schema:url` | keyword | Organization, Service | URL | `https://upbit.com` |
| `schema:description` | keyword | Tag | 설명 | `Centralized Exchange` |

**Example**:
```json
{
  "predicates": [
    {"name": "schema:name", "value_keyword": "김철수"},
    {"name": "schema:email", "value_keyword": "user001@example.com"},
    {"name": "schema:memberOf", "value_uri": "https://clairx.ai/Organization/upbit"},
    {"name": "schema:hasAccount", "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xabc..."}
  ]
}
```

---

## Predicate Naming Rules

### Dot Notation

Nested properties use dot notation:

```
sentAmount.asset.symbol
└─────┬────┘└─┬─┘└──┬──┘
      amount  asset property
```

### Prefix Usage

| Prefix | Namespace | Usage | Example |
|--------|-----------|-------|---------|
| `rdf:` | RDF standard | Type specification | `rdf:type` |
| `schema:` | Schema.org | General properties | `schema:name` |
| (none) | Clair custom | Domain-specific | `accountAddress`, `sentAmount` |

### Case Convention

- **camelCase**: All predicates use camelCase
- Examples: `accountAddress`, `blockNumber`, `sentAmount`

---

## Common Patterns

### Pattern 1: Entity Lookup

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "accountAddress"}},
            {"term": {"predicates.value_keyword": "0xabcd..."}}
          ]
        }
      }
    }
  }
}
```

### Pattern 2: Amount Range Query

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "sentAmount.value"}},
            {"range": {"predicates.value_bigint.v1": {"gte": 1000000}}}
          ]
        }
      }
    }
  }
}
```

### Pattern 3: Tag Filtering

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "entityTag.name"}},
            {"term": {"predicates.value_keyword": "CEX"}}
          ]
        }
      }
    }
  }
}
```

### Pattern 4: URI Reference

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "sender.sameAs"}},
            {"term": {"predicates.value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xabc..."}}
          ]
        }
      }
    }
  }
}
```

---

## BigInt Structure

### Why BigInt?

Ethereum은 256-bit 정수를 사용하지만, Elasticsearch는 64-bit long만 지원. 따라서 5개 long으로 분할 저장.

### Structure

```json
{
  "name": "sentAmount.value",
  "value_bigint": {
    "v": "1000000000000000000",  // 전체 값 (문자열)
    "v1": 1000000000000000000,   // 첫 번째 조각 (most significant)
    "v2": 0,                      // 두 번째 조각
    "v3": 0,                      // 세 번째 조각
    "v4": 0,                      // 네 번째 조각
    "v5": 0                       // 다섯 번째 조각 (least significant)
  }
}
```

### Query Pattern

Range query는 v1-v5를 활용:

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "sentAmount.value"}},
            {"range": {"predicates.value_bigint.v1": {"gte": 1000000}}}
          ]
        }
      }
    }
  }
}
```

---

## Predicate Index

### By Entity Type

**BlockchainAccount**:
- identifier, accountAddress, alternativeAddress, accountType, blockNumber, blockTimestamp, entityTag.name

**BlockchainTransferAction**:
- identifier, transactionHash, sender.sameAs, sender.*, recipient.sameAs, recipient.*, sentAmount.*, blockNumber, blockTimestamp

**BlockchainTradeAction**:
- (All from TransferAction) + receivedAmount.*, executedBy

**BlockchainBridgeDepositAction**:
- (All from TransferAction) + executedBy

**BlockchainBridgeWithdrawAction**:
- identifier, transactionHash, sender.sameAs, sender.*, recipient.sameAs, recipient.*, receivedAmount.*, executedBy, blockNumber, blockTimestamp

**FungibleToken**:
- identifier, tokenSymbol, tokenName, decimals, contractAccount, publisher

**NativeToken**:
- identifier, tokenSymbol, tokenName, decimals

**BlockchainProtocolDeployment**:
- identifier, contractAddress, implements, blockNumber, blockTimestamp

**BridgeProtocol**:
- identifier, schema:name

**EntityTag**:
- identifier, schema:name, schema:description

---

## Validation Rules

### Required Predicates

Every entity **must have**:
- `rdf:type` - Entity type URI
- `identifier` - Full Entity ID

### Optional but Recommended

- `blockNumber`, `blockTimestamp` - For temporal queries
- `graph` - For network filtering

### Multi-value Predicates

Only `entityTag.name` can have **multiple values** for the same predicate name.

All other predicates should have **single value** per entity.

---

## Best Practices

### 1. Use Denormalized Fields

```json
// ✅ Good: Use denormalized sender.accountAddress
{
  "must": [
    {"term": {"predicates.name": "sender.accountAddress"}},
    {"term": {"predicates.value_keyword": "0xabc..."}}
  ]
}

// ❌ Bad: JOIN via sender.sameAs
// (Requires additional query to BlockchainAccount index)
```

### 2. Filter by High-selectivity Predicates

```json
// ✅ Good: Start with transactionHash (high selectivity)
{
  "must": [
    {"term": {"predicates.name": "transactionHash"}},
    {"term": {"predicates.value_keyword": "0x1234..."}}
  ]
}

// ❌ Bad: Start with low-selectivity predicate
{
  "must": [
    {"term": {"predicates.name": "blockTimestamp"}},
    {"range": {"predicates.value_date": {"gte": "2024-01-01"}}}
  ]
}
```

### 3. Use Appropriate Value Types

```json
// ✅ Good: Use value_keyword for exact match
{"term": {"predicates.value_keyword": "0xabc..."}}

// ❌ Bad: Use value_string for exact match (slower)
{"match": {"predicates.value_string": "0xabc..."}}
```

---

## Related Documentation

- 📖 [Ontology Overview](./reference.md) - 온톨로지 전체 개요
- 📖 [Blockchain Entities](./blockchain-entities.md) - 엔티티 상세
- 📖 [Blockchain Index Structure](./blockchain-index-structure.md) - 인덱스 구조
- 📖 [Data Ingestion Guide](./data-ingestion-guide.md) - 데이터 적재 가이드
- 📖 [Elasticsearch Data Model](../../storage/elasticsearch/data-model.md) - ES 데이터 모델

---

**Last Updated**: 2025-11-30 | **Version**: 1.0
