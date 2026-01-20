---
title: Token Identification
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
---
# Token Identification

## TL;DR

- **Native**: `traceIndex != -1`, `logIndex = -1` (**CallTrace** 기반)
- **ERC-20/TRC-20**: `traceIndex = -1`, `logIndex != -1` (**EventLog** 기반)
- **TRC-10**: **Numeric token ID** (Tron 전용)
- **Tron Entity ID**: 토큰 심볼 포함 (예: `.../{txHash}/USDT/0/-1`)
- **Bitcoin**: **UTXO** 기반, metadata에 asset 정보 포함

블록체인에서 토큰을 식별하고 구분하는 방법을 설명합니다.

## SubIndex 기반 토큰 구분

### Native Tokens
**특징:**
- `traceIndex != -1`
- `logIndex = -1`
- CallTrace 기반 전송

**예시:**
- Ethereum: ETH
- Tron: TRX
- Polygon: MATIC
- Arbitrum: ETH

**Entity ID 형식:**
```
https://clairx.ai/BlockchainTransferAction/evm.1/{txHash}/0/-1
                                                           ^   ^
                                                   traceIndex  logIndex
```

**저장 위치:**
- Elasticsearch: `{network}_blockchain_transfer_action*`
- 토큰 정보: `graph/common` 또는 inline

### ERC-20 / TRC-20 Tokens
**특징:**
- `traceIndex = -1`
- `logIndex != -1`
- EventLog 기반 전송 (Transfer event)

**예시:**
- USDT (ERC-20 on Ethereum)
- USDC (ERC-20 on Ethereum)
- USDT (TRC-20 on Tron)

**Entity ID 형식:**
```
https://clairx.ai/BlockchainTransferAction/evm.1/{txHash}/-1/42
                                                           ^   ^
                                                   traceIndex  logIndex
```

**컨트랙트 주소로 식별:**
- USDT (Ethereum): `0xdac17f958d2ee523a2206206994597c13d831ec7`
- USDC (Ethereum): `0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48`

### TRC-10 Tokens (Tron 전용)
**특징:**
- Numeric token ID로 식별
- Tron 네트워크 전용 표준
- Native-level 전송 (CallTrace 방식)

**예시:**
- Token ID: `1000016`
- Token ID: `1002000`

**식별 방법:**
- 숫자형 ID로 구분
- Tron network predicates에 token ID 포함

## 토큰 정보 조회

### Native Token
Elasticsearch `native_token` 인덱스에서 조회:

```json
{
  "id": "https://clairx.ai/NativeToken/evm.1",
  "predicates": [
    {"name": "symbol", "value_keyword": "ETH"},
    {"name": "name", "value": "Ethereum"},
    {"name": "decimals", "value": 18}
  ]
}
```

### ERC-20 Token
컨트랙트 주소로 조회:

```json
{
  "id": "https://clairx.ai/FungibleToken/evm.1/0xdac17f...USDT",
  "predicates": [
    {"name": "symbol", "value_keyword": "USDT"},
    {"name": "name", "value": "Tether USD"},
    {"name": "decimals", "value": 6},
    {"name": "contractAddress", "value_keyword": "0xdac17f..."}
  ]
}
```

## Tron 특수 케이스

### Entity ID에 토큰 정보 포함
Tron은 동일 트랜잭션에서 여러 토큰 전송이 가능하므로, Entity ID에 토큰 정보를 포함합니다:

```
https://clairx.ai/BlockchainTransferAction/evm.728126428/USDT/{txHash}/0/-1
                                                          ^
                                                    Token Symbol
```

**이유:** Entity ID 유일성 보장

### TRX (Native) vs USDT (TRC-20) 구분

**TRX (Native):**
```json
{
  "id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TRX/{txHash}/0/-1",
  "traceIndex": 0,
  "logIndex": -1
}
```

**USDT (TRC-20):**
```json
{
  "id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/USDT/{txHash}/-1/5",
  "traceIndex": -1,
  "logIndex": 5
}
```

## Bitcoin UTXO 토큰

Bitcoin은 UTXO 모델이므로 토큰 개념이 다릅니다:

**BTC (Native):**
- UTXO 기반 전송
- 가상 BlockchainTransferAction 생성 시에만 token 정보 포함
- Symbol: "BTC"
- Decimals: 8 (satoshi)

**예시:**
```
https://clairx.ai/BlockchainTransferAction/.bitcoin/{txHash}/{sender}/{recipient}/{sequence}
```

**metadata에 토큰 정보 포함:**
```json
{
  "asset": {
    "symbol": "BTC",
    "decimals": 8
  }
}
```

## 코드에서 토큰 식별

### SubIndex 확인
```kotlin
fun isNativeToken(action: TransferAction): Boolean {
    return action.traceIndex != -1 && action.logIndex == -1
}

fun isErc20Token(action: TransferAction): Boolean {
    return action.traceIndex == -1 && action.logIndex != -1
}
```

### 토큰 정보 추출
```kotlin
// ERC-20
val tokenContract = action.predicates
    .find { it.name == "tokenContract" }
    ?.valueKeyword

// Native
val network = EntityIdUtils.extractNetwork(action.id)
val nativeToken = nativeTokenRepository.findByNetwork(network)
```

## 데이터 저장 위치

### Elasticsearch
- **Native Token**: `native_token` 인덱스
- **ERC-20/TRC-20**: `fungible_token` 인덱스 또는 inline
- **Transfer Actions**: `{network}_blockchain_transfer_action*`

### Graph/Common
- Native token 정보는 graph/common에 캐싱
- 빠른 조회를 위한 최적화

## 다음 단계

- Entity ID 체계를 이해하려면 → [Entity ID System](../domain/entity-id-system.md)
- 브리지 패턴을 확인하려면 → [Bridge Patterns](./bridge-patterns.md)
- 네이밍 컨벤션을 보려면 → [Naming Convention](../domain/naming-convention.md)
- Ethereum 인덱스 예시는 → [Ethereum Indexes Examples](../storage/elasticsearch/indexes-dataset-examples/ethereum-indexes-dataset-examples.md)
- Tron 인덱스 예시는 → [Tron Indexes Examples](../storage/elasticsearch/indexes-dataset-examples/tron-indexes-dataset-examples.md)
- Bitcoin UTXO 인덱스 예시는 → [Bitcoin UTXO Indexes Examples](../storage/elasticsearch/indexes-dataset-examples/bitcoin-utxo-indexes-dataset-examples.md)
