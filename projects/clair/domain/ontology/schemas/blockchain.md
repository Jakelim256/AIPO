---
title: Blockchain ES Implementation Reference
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
  - "domain/ontology"
  - "domain/elasticsearch"
related:
  - "./blockchain-entity.md"
  - "./blockchain-action.md"
  - "./blockchain-entities/"
---
# Blockchain ES Implementation Reference

Clair 블록체인 온톨로지의 **Elasticsearch 구현 상세** 문서입니다. 각 Entity의 ES Document 구조, Predicate 매핑, 인덱스 패턴을 다룹니다.

> **FrAML 온톨로지 요약**을 찾으신다면:
> - Entity 요약: [blockchain-entity.md](./blockchain-entity.md)
> - Action 요약: [blockchain-action.md](./blockchain-action.md)
> - 개별 Entity 상세: [blockchain-entities/](./blockchain-entities/)

## TL;DR

- **문서 목적**: **ES 구현 상세** (Document 구조, Predicate 매핑, 인덱스 패턴)
- **10개 Entity Types**: **Account**, 5 **Action** types, 2 **Token** types, **Protocol**, **Tag**
- **Storage**: **Elasticsearch nested predicates** 구조
- **Relationships**: **URI-based references** (subject-predicate-object)
- **Optimization**: **Denormalized data** for single-query performance

---

## Entity Type Overview

| Category | Entity Type | Purpose | Index Pattern |
|----------|-------------|---------|---------------|
| **Object** | BlockchainAccount | 블록체인 계정 (EOA, CA) | `{network}_blockchain_account` |
| **Action** | BlockchainTransferAction | 토큰 전송 | `{network}_blockchain_transfer_action*` |
| **Action** | BlockchainTradeAction | DEX 스왑 | `{network}_blockchain_trade_action*` |
| **Action** | BlockchainBridgeDepositAction | 브리지 입금 | `{network}_blockchain_bridge_deposit_action*` |
| **Action** | BlockchainBridgeWithdrawAction | 브리지 출금 | `{network}_blockchain_bridge_withdraw_action*` |
| **Object** | BlockchainProtocolDeployment | 프로토콜 배포 | `{network}_blockchain_protocol_deployment` |
| **Object** | FungibleToken | ERC-20/TRC-20 토큰 | `{network}_fungible_token` |
| **Object** | NativeToken | Native 토큰 (ETH, TRX) | `native_token` |
| **Object** | BridgeProtocol | 브리지 프로토콜 정의 | `bridge_protocol` |
| **Object** | EntityTag | 엔티티 태그 정의 | `entity_tag` |

---

## 1. BlockchainAccount

### Purpose

블록체인 계정 정보를 표현합니다.

**Account Types**:
- **EOA** (Externally Owned Account): 사용자 계정
- **CA** (Contract Account): 스마트 컨트랙트

### Entity ID Format

```
https://clairx.ai/BlockchainAccount/{network}/{address}
```

**Examples**:
- Ethereum: `https://clairx.ai/BlockchainAccount/evm.1/0xabcd...`
- Tron: `https://clairx.ai/BlockchainAccount/evm.728126428/TAbcd...`

### Key Predicates

| Predicate | Type | Description | Example |
|-----------|------|-------------|---------|
| `rdf:type` | URI | Entity type | `https://clairx.ai/BlockchainAccount` |
| `identifier` | keyword | Full Entity ID | (same as entity_id) |
| `accountAddress` | keyword | 블록체인 주소 | `0xabcd1234...` |
| `alternativeAddress` | keyword | 대체 주소 (Tron only) | `41abcd1234...` |
| `accountType` | URI | EOA or CA | `https://clairx.ai/EOA` |
| `blockNumber` | long | 최초 등장 블록 | `12345678` |
| `blockTimestamp` | date | 최초 등장 시간 | `2024-01-01T00:00:00Z` |
| `entityTag.name` | keyword[] | 태그 목록 | `["CEX", "HIGH_FREQUENCY"]` |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/BlockchainAccount/evm.1/0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad",
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "graph": "graph/ethereum/mainnet",
  "sort_order": "000000000000000000000000000000000000",
  "predicates": [
    {
      "name": "rdf:type",
      "value_uri": "https://clairx.ai/BlockchainAccount"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainAccount/evm.1/0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad"
    },
    {
      "name": "accountAddress",
      "value_keyword": "0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad"
    },
    {
      "name": "accountType",
      "value_uri": "https://clairx.ai/EOA"
    },
    {
      "name": "blockNumber",
      "value_long": 12345678
    },
    {
      "name": "blockTimestamp",
      "value_date": "2024-01-01T00:00:00Z"
    },
    {
      "name": "entityTag.name",
      "value_keyword": "CEX"
    },
    {
      "name": "entityTag.name",
      "value_keyword": "HIGH_FREQUENCY"
    }
  ]
}
```

### Network-Specific Differences

**Ethereum**:
- Address format: `0x` + 40 hex chars
- Only `accountAddress` predicate

**Tron**:
- Address format: Base58 starting with `T`
- Both `accountAddress` (Base58) and `alternativeAddress` (hex) predicates

### Use Cases

1. **Account lookup**: Find account by address
2. **Tag-based search**: Find all CEX accounts
3. **Account graph**: Transaction history and relationships
4. **Account type filtering**: EOA vs CA analysis

---

## 2. BlockchainTransferAction

### Purpose

토큰 전송 액션을 표현합니다 (Native token or ERC-20/TRC-20).

### Entity ID Format

```
https://clairx.ai/BlockchainTransferAction/{network}/{txHash}/{traceIndex}/{logIndex}
```

**SubIndex Rules**:
- **Native Token**: `traceIndex != -1`, `logIndex = -1`
- **ERC-20/TRC-20**: `traceIndex = -1`, `logIndex != -1`

### Key Predicates

| Predicate | Type | Description |
|-----------|------|-------------|
| `rdf:type` | URI | Entity type |
| `transactionHash` | keyword | 트랜잭션 해시 |
| `sender.sameAs` | URI | 송신자 계정 URI |
| `sender.accountAddress` | keyword | 송신자 주소 (denormalized) |
| `sender.accountType` | URI | 송신자 타입 (denormalized) |
| `sender.entityTag.name` | keyword[] | 송신자 태그 (denormalized) |
| `recipient.sameAs` | URI | 수신자 계정 URI |
| `recipient.accountAddress` | keyword | 수신자 주소 (denormalized) |
| `recipient.accountType` | URI | 수신자 타입 (denormalized) |
| `recipient.entityTag.name` | keyword[] | 수신자 태그 (denormalized) |
| `sentAmount.value` | bigint | 전송 금액 |
| `sentAmount.asset.sameAs` | URI | 토큰 URI |
| `sentAmount.asset.symbol` | keyword | 토큰 심볼 (denormalized) |
| `sentAmount.asset.decimals` | long | 토큰 decimals (denormalized) |
| `sentAmount.fiatEquivalent.value` | double | USD 환산 금액 |
| `blockNumber` | long | 블록 번호 |
| `blockTimestamp` | date | 블록 타임스탬프 |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabc.../-1/100",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "graph/ethereum/mainnet",
  "sort_order": "000012345678000000500000000000000100",
  "predicates": [
    {
      "name": "transactionHash",
      "value_keyword": "0xabc..."
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xsender..."
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0xsender..."
    },
    {
      "name": "sender.accountType",
      "value_uri": "https://clairx.ai/EOA"
    },
    {
      "name": "sender.entityTag.name",
      "value_keyword": "CEX"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xrecipient..."
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xrecipient..."
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1000000000000000000",
        "v1": 1000000000000000000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xtoken..."
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDT"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 1000.0
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockNumber",
      "value_long": 12345678
    },
    {
      "name": "blockTimestamp",
      "value_date": "2024-01-01T12:00:00Z"
    }
  ]
}
```

### Amount Structure

TransferAction has **only `sentAmount`** (no `receivedAmount`):

```
sentAmount:
  - value (bigint) - 전송 금액
  - asset.sameAs (URI) - 토큰 참조
  - asset.symbol (keyword) - 토큰 심볼
  - asset.decimals (long) - 토큰 decimals
  - fiatEquivalent.value (double) - USD 환산
  - fiatEquivalent.currency (keyword) - "USD"
```

### Use Cases

1. **Transaction search**: Find transfers by txHash
2. **Account transfers**: All transfers from/to an address
3. **Token flow tracking**: Trace specific token movements
4. **Value filtering**: Transfers above certain USD value

---

## 3. BlockchainTradeAction

### Purpose

DEX 스왑(토큰 교환) 액션을 표현합니다.

### Entity ID Format

```
https://clairx.ai/BlockchainTradeAction/{network}/{txHash}/{traceIndex}/{logIndex}
```

### Key Predicates

Same as TransferAction, plus:

| Predicate | Type | Description |
|-----------|------|-------------|
| `receivedAmount.value` | bigint | 수령 금액 |
| `receivedAmount.asset.sameAs` | URI | 수령 토큰 URI |
| `receivedAmount.asset.symbol` | keyword | 수령 토큰 심볼 |
| `receivedAmount.asset.decimals` | long | 수령 토큰 decimals |
| `receivedAmount.fiatEquivalent.value` | double | USD 환산 금액 |
| `executedBy` | URI | DEX 프로토콜 URI |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/BlockchainTradeAction/evm.1/0xdef.../-1/50",
  "entity_type": "https://clairx.ai/BlockchainTradeAction",
  "predicates": [
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xtrader..."
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {"v": "100000000", "v1": 100000000, "v2": 0, "v3": 0, "v4": 0, "v5": 0}
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDT"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {"v": "50000000000000000", "v1": 50000000000000000, "v2": 0, "v3": 0, "v4": 0, "v5": 0}
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "ETH"
    },
    {
      "name": "executedBy",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/0xuniswap..."
    }
  ]
}
```

### Amount Structure

TradeAction has **both `sentAmount` and `receivedAmount`**:

```
sentAmount:     (토큰 A 판매)
  - value
  - asset.sameAs
  - asset.symbol

receivedAmount: (토큰 B 구매)
  - value
  - asset.sameAs
  - asset.symbol
```

### Use Cases

1. **DEX volume analysis**: Track trading volumes by DEX
2. **Token pair analysis**: Most traded pairs
3. **Swap pattern detection**: Identify complex swap paths
4. **Price impact tracking**: sentAmount vs receivedAmount ratio

---

## 4. BlockchainBridgeDepositAction

### Purpose

브리지 입금(현재 체인 -> 다른 체인) 액션을 표현합니다.

### Entity ID Format

```
https://clairx.ai/BlockchainBridgeDepositAction/{network}/{txHash}/{traceIndex}/{logIndex}
```

### Key Predicates

Same as TransferAction, plus:

| Predicate | Type | Description |
|-----------|------|-------------|
| `executedBy` | URI | Bridge 프로토콜 URI |
| `recipient` | URI | **다른 체인** 계정 URI |

### Cross-chain Characteristics

```
BridgeDepositAction (Ethereum)
- sender: evm.1/0xaaa...      (현재 체인)
- recipient: evm.56/0xbbb...   (다른 체인: BSC)
```

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0xghi.../-1/200",
  "entity_type": "https://clairx.ai/BlockchainBridgeDepositAction",
  "predicates": [
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xsender..."
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.56/0xrecipient..."
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {"v": "5000000", "v1": 5000000, "v2": 0, "v3": 0, "v4": 0, "v5": 0}
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDC"
    },
    {
      "name": "executedBy",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/0xsymbiosis..."
    }
  ]
}
```

### Amount Structure

BridgeDepositAction has **only `sentAmount`**:

```
sentAmount: (현재 체인에서 전송)
  - value
  - asset.sameAs
  - asset.symbol
```

### Use Cases

1. **Bridge flow tracking**: Track cross-chain fund movements
2. **Bridge protocol analysis**: Volume by bridge provider
3. **Cross-chain pattern detection**: Multi-hop bridge paths
4. **Security monitoring**: Unusual bridge activities

---

## 5. BlockchainBridgeWithdrawAction

### Purpose

브리지 출금(다른 체인 -> 현재 체인) 액션을 표현합니다.

### Entity ID Format

```
https://clairx.ai/BlockchainBridgeWithdrawAction/{network}/{txHash}/{traceIndex}/{logIndex}
```

### Key Predicates

Same as BridgeDepositAction, but:

| Predicate | Type | Description |
|-----------|------|-------------|
| `sender` | URI | **다른 체인** 계정 URI |
| `recipient` | URI | 현재 체인 계정 URI |
| `receivedAmount.value` | bigint | 수령 금액 |

### Cross-chain Characteristics

```
BridgeWithdrawAction (Ethereum)
- sender: cosmos.noble-1/noble...  (다른 체인: Cosmos)
- recipient: evm.1/0xccc...        (현재 체인)
```

### Amount Structure

BridgeWithdrawAction has **only `receivedAmount`**:

```
receivedAmount: (현재 체인에서 수령)
  - value
  - asset.sameAs
  - asset.symbol
```

### Use Cases

1. **Bridge withdrawal monitoring**: Track funds entering the chain
2. **Paired bridge tracking**: Match Deposit/Withdraw pairs
3. **Bridge latency analysis**: Time between deposit and withdrawal
4. **Destination chain analysis**: Where funds are withdrawn

---

## 6. BlockchainProtocolDeployment

### Purpose

DEX, Bridge 등 프로토콜 배포 정보를 표현합니다.

### Entity ID Format

```
https://clairx.ai/BlockchainProtocolDeployment/{network}/{contractAddress}
```

### Key Predicates

| Predicate | Type | Description |
|-----------|------|-------------|
| `rdf:type` | URI | Entity type |
| `identifier` | keyword | Full Entity ID |
| `contractAddress` | keyword | 컨트랙트 주소 |
| `implements` | URI | BridgeProtocol URI (if bridge) |
| `blockNumber` | long | 배포 블록 |
| `blockTimestamp` | date | 배포 시간 |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/0x7a250d5630b4cf539739df2c5dacb4c659f2488d",
  "entity_type": "https://clairx.ai/BlockchainProtocolDeployment",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/0x7a250d5630b4cf539739df2c5dacb4c659f2488d"
    },
    {
      "name": "contractAddress",
      "value_keyword": "0x7a250d5630b4cf539739df2c5dacb4c659f2488d"
    },
    {
      "name": "blockNumber",
      "value_long": 10207858
    }
  ]
}
```

### Protocol Types

**DEX Protocols**:
- Uniswap V2/V3 (Ethereum)
- Sunswap (Tron)

**Bridge Protocols**:
- Symbiosis
- Circle CCTP
- Meson
- Allbridge

### Use Cases

1. **Protocol identification**: Identify DEX/Bridge in transactions
2. **Protocol usage tracking**: Volume by protocol
3. **New protocol detection**: Recently deployed protocols
4. **Cross-protocol analysis**: Multi-protocol transactions

---

## 7. FungibleToken

### Purpose

ERC-20, TRC-20 등 대체 가능 토큰 정보를 표현합니다.

### Entity ID Format

```
https://clairx.ai/FungibleToken/{network}/{contractAddress}
```

### Key Predicates

| Predicate | Type | Description |
|-----------|------|-------------|
| `rdf:type` | URI | Entity type |
| `identifier` | keyword | Full Entity ID |
| `tokenSymbol` | keyword | 토큰 심볼 |
| `tokenName` | keyword | 토큰 이름 |
| `decimals` | long | 토큰 decimals |
| `contractAccount` | URI | 컨트랙트 계정 URI |
| `publisher` | URI | 발행자 계정 URI |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/FungibleToken/evm.1/0xdac17f958d2ee523a2206206994597c13d831ec7",
  "entity_type": "https://clairx.ai/FungibleToken",
  "predicates": [
    {
      "name": "tokenSymbol",
      "value_keyword": "USDT"
    },
    {
      "name": "tokenName",
      "value_keyword": "Tether USD"
    },
    {
      "name": "decimals",
      "value_long": 6
    },
    {
      "name": "contractAccount",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xdac17f958d2ee523a2206206994597c13d831ec7"
    }
  ]
}
```

### Use Cases

1. **Token lookup**: Find token by symbol or contract address
2. **Token metadata**: Get decimals, name for display
3. **Token relationship**: contractAccount, publisher info
4. **Token analysis**: All actions involving specific token

---

## 8. NativeToken

### Purpose

Native 토큰(ETH, TRX 등) 정보를 표현합니다.

### Entity ID Format

```
https://clairx.ai/NativeToken/{network}
```

### Key Predicates

Same as FungibleToken, but:
- No `contractAccount` (not a contract)
- `graph: "graph/common"` (network-independent storage)

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/NativeToken/evm.1",
  "entity_type": "https://clairx.ai/NativeToken",
  "graph": "graph/common",
  "predicates": [
    {
      "name": "tokenSymbol",
      "value_keyword": "ETH"
    },
    {
      "name": "tokenName",
      "value_keyword": "Ether"
    },
    {
      "name": "decimals",
      "value_long": 18
    }
  ]
}
```

### Use Cases

1. **Native token info**: Get ETH/TRX decimals
2. **Network identification**: Map symbol to network
3. **Cross-network comparison**: ETH vs TRX vs BNB

---

## 9. BridgeProtocol

### Purpose

브리지 프로토콜 정의 (cross-chain 브리지의 메타데이터).

### Entity ID Format

```
https://clairx.ai/BridgeProtocol/{protocolName}
```

### Key Predicates

| Predicate | Type | Description |
|-----------|------|-------------|
| `rdf:type` | URI | Entity type |
| `identifier` | keyword | Full Entity ID |
| `schema:name` | keyword | 프로토콜 이름 |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/BridgeProtocol/symbiosis",
  "entity_type": "https://clairx.ai/BridgeProtocol",
  "graph": "graph/common",
  "predicates": [
    {
      "name": "schema:name",
      "value_keyword": "Symbiosis"
    }
  ]
}
```

### Supported Bridges

- Symbiosis
- Circle CCTP
- Meson
- Allbridge

### Use Cases

1. **Bridge protocol lookup**: Get protocol name by URI
2. **Protocol deployment mapping**: Find all deployments of a bridge
3. **Multi-chain bridge analysis**: Track protocol across networks

---

## 10. EntityTag

### Purpose

엔티티 태그 정의 (CEX, DEX, MIXER 등).

### Entity ID Format

```
https://clairx.ai/EntityTag/{tagName}
```

### Key Predicates

| Predicate | Type | Description |
|-----------|------|-------------|
| `rdf:type` | URI | Entity type |
| `identifier` | keyword | Full Entity ID |
| `schema:name` | keyword | 태그 이름 |
| `schema:description` | keyword | 태그 설명 |

### Elasticsearch Document Example

```json
{
  "entity_id": "https://clairx.ai/EntityTag/CEX",
  "entity_type": "https://clairx.ai/EntityTag",
  "graph": "graph/common",
  "predicates": [
    {
      "name": "schema:name",
      "value_keyword": "CEX"
    },
    {
      "name": "schema:description",
      "value_keyword": "Centralized Exchange"
    }
  ]
}
```

### Tag Categories

**Lambda Provider** (auto-detected):
- CEX (Centralized Exchange)
- DEX (Decentralized Exchange)
- BRIDGE (Cross-chain Bridge)
- MIXER (Privacy Mixer)
- HIGH_FREQUENCY (High-frequency Trading)

**Chainabuse Provider** (risk tags):
- SCAM
- PHISHING
- RANSOMWARE
- SANCTIONS

### Use Cases

1. **Tag definition lookup**: Get tag description
2. **Tag-based filtering**: Find all CEX accounts
3. **Risk assessment**: Identify risky entities
4. **Pattern detection**: High-frequency or mixer patterns

---

## Entity Relationships Summary

```
BlockchainAccount
    ^
    +-- sender/recipient (Actions)
    +-- contractAccount (FungibleToken)
    +-- publisher (FungibleToken)

Actions (Transfer, Trade, Bridge)
    +-- sender.sameAs -> BlockchainAccount
    +-- recipient.sameAs -> BlockchainAccount
    +-- sentAmount.asset.sameAs -> FungibleToken/NativeToken
    +-- receivedAmount.asset.sameAs -> FungibleToken/NativeToken (Trade, BridgeWithdraw)
    +-- executedBy -> BlockchainProtocolDeployment (Trade, Bridge)

BlockchainProtocolDeployment
    +-- implements -> BridgeProtocol

EntityTag
    +-- Applied to BlockchainAccount via entityTag.name predicate
```

---

## 다음 단계

- 온톨로지 전체 개요를 보려면 → [Ontology Schemas Hub](./schemas.md)
- 인덱스 구조를 확인하려면 → [Blockchain Index Structure](./blockchain-index-structure.md)
- Predicate 전체 목록은 → [Predicates Reference](./predicates-reference.md)
- 데이터 적재 가이드는 → [Data Ingestion Guide](./data-ingestion-guide.md)
- Entity ID 생성 규칙을 보려면 → [Entity ID System](../entity-id-system.md)

---

**Last Updated**: 2025-11-30 | **Version**: 1.0
