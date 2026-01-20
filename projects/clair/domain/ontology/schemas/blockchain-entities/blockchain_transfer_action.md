---
title: blockchain_transfer_action ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
related:
  - "./blockchain_trade_action.md"
---
# blockchain_transfer_action ― *predicates* 필드 가이드

## TL;DR

BlockchainTransferAction 인덱스의 predicates[] 필드 상세 가이드입니다.

- **식별**: `identifier` (IRI), `transactionId` (해시), `network` (체인)
- **블록 컨텍스트**: `blockNumber`, `blockTimestamp`, `logIndex`, `traceIndex`
- **당사자**: `sender.*` (보내는 측), `recipient.*` (받는 측)
- **자산**: `sentAmount.*` (수량, 토큰 주소, 심볼, 소수점)

> **Scope**: 이 문서는 `{network}_blockchain_transfer_action` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **토큰 전송 액션**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 네트워크 & 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `network` | URI | 체인 식별자 (예: `…/evm.1` = Ethereum Mainnet) | `chainId` |
| `identifier` | keyword | **TransferAction** 자체의 고유 IRI | 파생 |
| `transactionId` | keyword | 상위 트랜잭션 해시 (32 B Keccak-256) | Tx hash |
| `transaction` | URI | 트랜잭션 엔티티 참조 | 파생 |
| `transactionIndex` | long | 블록 내 트랜잭션 순번 | `tx.index` |

## 2. 블록 컨텍스트

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `blockNumber` | long | 블록 번호 | `block.number` |
| `blockTimestamp` | date | 블록 헤더 타임스탬프 (ISO 8601) | `block.timestamp` |
| `endTime` | date | 액션 완료 시각 (blockTimestamp와 동일) | `block.timestamp` |
| `logIndex` | long | 해당 블록 내 **이벤트 로그** 순번 | `log.index` |
| `traceIndex` | long | EVM 트레이스 스택 위치 | `debug_traceTransaction` |

> **⚠️ 토큰 유형 식별**: 네트워크마다 다름! [Section 5](#5-네트워크별-특수-필드-및-토큰-유형) 참조

## 3. 참여 계정

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `sender.sameAs` | URI | 토큰을 **보낸** 계정 참조 | `from` |
| `sender.network` | URI | 보낸 계정의 네트워크 | `chainId` |
| `sender.accountAddress` | keyword | 보낸 계정 주소 | `from` |
| `sender.accountType` | keyword | `…/EOA` or `…/CA` (계정 유형) | 코드 존재 여부 |
| `sender.entityTag.name` | keyword[] | 보낸 주소의 태그 목록 | Lambda 태그 |
| `recipient.sameAs` | URI | 토큰을 **받은** 계정 참조 | `to` |
| `recipient.network` | URI | 받은 계정의 네트워크 | `chainId` |
| `recipient.accountAddress` | keyword | 받은 계정 주소 | `to` |
| `recipient.accountType` | keyword | 계정 유형 | 코드 존재 여부 |
| `recipient.entityTag.name` | keyword[] | 받은 주소의 태그 목록 | Lambda 태그 |

## 4. 전송 자산 (sentAmount.*)

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `sentAmount.value` | **bigint** | 토큰 전송량 (base unit) | `Transfer` 이벤트 `value` |
| `sentAmount.asset.sameAs` | URI | 토큰 참조 URI | 토큰 유형별 상이 |
| `sentAmount.asset.symbol` | keyword | 토큰 심볼 | `symbol()` or 네이티브 |
| `sentAmount.asset.decimals` | long | 토큰 소수점 자릿수 | `decimals()` or 프로토콜 정의 |
| `sentAmount.fiatEquivalent.value` | double | 통화 환산 금액 | `amount × price` |
| `sentAmount.fiatEquivalent.currency` | keyword | 평가 통화 코드 (예: `USD`) | 환율 소스 |

### 수수료 (fee.*) - Native Token 전송 시
| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `fee.value` | **string** | 트랜잭션 수수료 (정보성 데이터) | Gas used × Gas price |
| `fee.asset` | URI | 수수료 토큰 (항상 Native Token) | 네트워크 네이티브 토큰 |

> **asset.sameAs URI 패턴**:
> - **Native Token**: `https://clairx.ai/NativeToken/evm.{chainId}`
> - **ERC-20/TRC-20**: `https://clairx.ai/FungibleToken/evm.{chainId}/0x...`
> - **TRC-10**: `https://clairx.ai/FungibleToken/evm.728126428/{tokenId}`

> **BigInt 저장 방식**
>
> `value_bigint` 객체는 256-bit 정수를 다섯 개 조각 (`v, v1 … v5`)으로 저장합니다.
> ES 집계/정렬 성능을 위해서이며, 원래 값과 동일한 의미입니다.

## 5. 네트워크별 토큰 유형 식별 (traceIndex / logIndex)

> **⚠️ 중요**: 네트워크마다 토큰 유형을 구분하는 방법이 다릅니다!

### Ethereum (`evm.1`)

| 토큰 유형 | traceIndex | logIndex | 구분 방법 |
|-----------|-----------|----------|----------|
| **Native Token (ETH)** | `≠ -1` (0, 1, 2, ...) | `-1` | Internal Call Trace |
| **ERC-20 Token** | `-1` | `≠ -1` (0, 1, 2, ...) | Event Log (Transfer 이벤트) |

**식별 로직 (Ethereum)**:
```
if (traceIndex != -1 && logIndex == -1) {
    // Native Token (ETH)
} else if (traceIndex == -1 && logIndex != -1) {
    // ERC-20 Token
}
```

### Tron (`evm.728126428`)

| 토큰 유형 | traceIndex | logIndex | 구분 방법 |
|-----------|-----------|----------|----------|
| **Native Token (TRX)** | `-1` | `-1` | entity_id에 "TRX" 포함 |
| **TRC-10 Token** | `-1` | `-1` | entity_id에 토큰 ID (숫자) 포함 |
| **TRC-20 Token** | `-1` | `≠ -1` (0, 1, 2, ...) | Event Log (Transfer 이벤트) |

**식별 로직 (Tron)**:
```
if (traceIndex == -1 && logIndex == -1) {
    // TRX 또는 TRC-10
    if (entity_id.contains("TRX")) {
        // Native Token (TRX)
    } else {
        // TRC-10 Token (entity_id에 토큰 ID 있음)
    }
} else if (traceIndex == -1 && logIndex != -1) {
    // TRC-20 Token
}
```

**Entity ID 예시**:
- TRX: `.../evm.728126428/TRX/0x.../−1/−1`
- TRC-10: `.../evm.728126428/1005047/0x.../−1/−1`
- TRC-20: `.../evm.728126428/0x.../0x.../−1/0`

> **핵심 차이점**:
> - **Ethereum**: `traceIndex/logIndex`만으로 토큰 유형 구분 가능
> - **Tron**: `traceIndex/logIndex`가 같은 경우 (`-1/-1`), **entity_id 또는 asset.sameAs로 추가 구분 필요**

---

## 6. Entity ID 구조

### 기본 패턴
Entity ID는 다음과 같은 패턴을 따릅니다:
- **기본 형식**: `https://clairx.ai/BlockchainTransferAction/{network}/{txId}/{traceIndex}/{logIndex}`
- **Ethereum 예시**: `https://clairx.ai/BlockchainTransferAction/evm.1/0x2dfc.../−1/1`

### Tron의 특수한 Entity ID 구조
Tron 네트워크에서는 토큰 전송의 고유성을 보장하기 위해 entity ID에 토큰 정보를 포함합니다:

- **패턴**: `https://clairx.ai/BlockchainTransferAction/{network}/{tokenIdentifier}/{txId}/{traceIndex}/{logIndex}`
- **이유**: 동일한 트랜잭션에서 여러 토큰 전송이 발생할 수 있으며, 토큰 정보 없이는 고유한 ID를 생성할 수 없음

**토큰별 tokenIdentifier**:
- **TRC-20**: 토큰 컨트랙트 주소 (예: `TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t`)
- **TRC-10**: 토큰 ID (예: `1005047`)
- **Native TRX**: `TRX` 문자열

**예시**:
- TRC-20: `https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/6208ecd9.../-1/0`
- TRC-10: `https://clairx.ai/BlockchainTransferAction/evm.728126428/1005047/64e1b75c.../-1/-1`
- Native TRX: `https://clairx.ai/BlockchainTransferAction/evm.728126428/TRX/556e4480.../-1/-1`

## 7. 데이터 예시

### Ethereum Mainnet (`evm.1`)

#### ERC-20 Token 전송
```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0x2dfc8766c6091bb296a0e44dfde71141c7e0940c9b3ec43c8ffc0b70f2e614c6/-1/1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "BlockchainTransferAction",
      "value_string": ""
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTransferAction/evm.1/0x2dfc8766c6091bb296a0e44dfde71141c7e0940c9b3ec43c8ffc0b70f2e614c6/-1/1"
    },
    {
      "name": "logIndex",
      "value_long": 1
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 0
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T01:14:11+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "146959285338999994564801",
        "v1": 56084061144858820,
        "v2": 2039469,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0x31429d1856ad1377a8a0079410b297e1a9e214c2"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "ANGLE"
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 1834.0088044291574
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockNumber",
      "value_long": 21941488
    },
    {
      "name": "transactionId",
      "value_keyword": "0x2dfc8766c6091bb296a0e44dfde71141c7e0940c9b3ec43c8ffc0b70f2e614c6"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T01:14:11+00:00"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0x2dfc8766c6091bb296a0e44dfde71141c7e0940c9b3ec43c8ffc0b70f2e614c6"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x51c2841333fbbab53b7c2c442cc265bf16430d6d"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0x51c2841333fbbab53b7c2c442cc265bf16430d6d"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xca74f404e0c7bfa35b13b511097df966d5a65597"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0xca74f404e0c7bfa35b13b511097df966d5a65597"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "recipient.entityTag.name",
      "value_keyword": [
        "DEX",
        "Uniswap V3",
        "ANGLE-WETH",
        "Uniswap",
        "CA"
      ]
    }
  ],
  "sort_order": "000021941488000000000000000000000000",
  "updated_at": "2025-07-17T06:10:12.813995+00:00"
}
```

#### Native ETH 전송
```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0x0bc753901dce8c07d3310976a623cc286c52fdb4fa460138d50bbb98b77fff9e/0/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "BlockchainTransferAction",
      "value_string": ""
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTransferAction/evm.1/0x0bc753901dce8c07d3310976a623cc286c52fdb4fa460138d50bbb98b77fff9e/0/-1"
    },
    {
      "name": "logIndex",
      "value_long": -1
    },
    {
      "name": "traceIndex",
      "value_long": 0
    },
    {
      "name": "transactionIndex",
      "value_long": 4
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T01:14:11+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "21941488",
        "v1": 21941488,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/NativeToken/evm.1"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "ETH"
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 5.117923256400725e-8
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockNumber",
      "value_long": 21941488
    },
    {
      "name": "transactionId",
      "value_keyword": "0x0bc753901dce8c07d3310976a623cc286c52fdb4fa460138d50bbb98b77fff9e"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T01:14:11+00:00"
    },
    {
      "name": "fee.value",
      "value_string": "134041.0"
    },
    {
      "name": "fee.asset",
      "value_uri": "https://clairx.ai/NativeToken/evm.1"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0x0bc753901dce8c07d3310976a623cc286c52fdb4fa460138d50bbb98b77fff9e"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x68d3a973e7272eb388022a5c6518d9b2a2e66fbf"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0x68d3a973e7272eb388022a5c6518d9b2a2e66fbf"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x93793bd1f3e35a0efd098c30e486a860a0ef7551"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x93793bd1f3e35a0efd098c30e486a860a0ef7551"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/CA"
    }
  ],
  "sort_order": "000021941488000000040000000000000000",
  "updated_at": "2025-07-17T06:10:12.782212+00:00"
}
```

### Tron Mainnet (`evm.728126428`)
#### TRC-10 Token 전송
```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/1005047/64e1b75c494f84844ad320ded7cf8963e884bbbf8685fd4bf53c12da67d6f619/-1/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainTransferAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTransferAction/evm.728126428/1005047/64e1b75c494f84844ad320ded7cf8963e884bbbf8685fd4bf53c12da67d6f619/-1/-1"
    },
    {
      "name": "logIndex",
      "value_long": -1
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 24
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:00:00+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "888800000",
        "v1": 888800000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.728126428/1005047"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "HASH8NET"
    },
    {
      "name": "blockNumber",
      "value_long": 70016093
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:00:00+00:00"
    },
    {
      "name": "transactionIndex",
      "value_long": 24
    },
    {
      "name": "transactionId",
      "value_keyword": "64e1b75c494f84844ad320ded7cf8963e884bbbf8685fd4bf53c12da67d6f619"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.728126428/64e1b75c494f84844ad320ded7cf8963e884bbbf8685fd4bf53c12da67d6f619"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TSrDaTTmH35qBCz1CWsZiXX7Zaj6mAiZbn"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "TSrDaTTmH35qBCz1CWsZiXX7Zaj6mAiZbn"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TGf4CUAGCSU2JmDUWqzuCdUf2hCc49BUjo"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "TGf4CUAGCSU2JmDUWqzuCdUf2hCc49BUjo"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    }
  ],
  "sort_order": "000070016093000000240000000000000000",
  "updated_at": "2025-07-17T07:51:27.740384+00:00"
}
```

#### TRC-20 Token 전송
```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/6e641c15407f653f4ef2e7a10bb8afa8c6139b877dbf459bbf8319be34652fce/-1/0",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainTransferAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/6e641c15407f653f4ef2e7a10bb8afa8c6139b877dbf459bbf8319be34652fce/-1/0"
    },
    {
      "name": "logIndex",
      "value_long": 0
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 61
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:00:00+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "101000000",
        "v1": 101000000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDT"
    },
    {
      "value_double": 100.91036719900188,
      "name": "sentAmount.fiatEquivalent.value"
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockNumber",
      "value_long": 70016093
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:00:00+00:00"
    },
    {
      "name": "transactionIndex",
      "value_long": 61
    },
    {
      "name": "transactionId",
      "value_keyword": "6e641c15407f653f4ef2e7a10bb8afa8c6139b877dbf459bbf8319be34652fce"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.728126428/6e641c15407f653f4ef2e7a10bb8afa8c6139b877dbf459bbf8319be34652fce"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TAXJRgHa4eizT1BwNTgv7mqt1idjtg5xUU"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "TAXJRgHa4eizT1BwNTgv7mqt1idjtg5xUU"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TMism4WwZMq7Ea86J3HnFCMvEjuEZVtSzB"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "TMism4WwZMq7Ea86J3HnFCMvEjuEZVtSzB"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    }
  ],
  "sort_order": "000070016093000000610000000000000000",
  "updated_at": "2025-07-17T07:51:27.760716+00:00"
}
```

#### Native TRX 전송
```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TRX/556e4480237468e943714efb7ee9173be8331050bf4eef9978a3f539ddab2eba/-1/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainTransferAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TRX/556e4480237468e943714efb7ee9173be8331050bf4eef9978a3f539ddab2eba/-1/-1"
    },
    {
      "name": "logIndex",
      "value_long": -1
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 77
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:00:00+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "48000",
        "v1": 48000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/NativeToken/evm.728126428"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "TRX"
    },
    {
      "value_double": 0.010954016092845823,
      "name": "sentAmount.fiatEquivalent.value"
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockNumber",
      "value_long": 70016093
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:00:00+00:00"
    },
    {
      "name": "transactionIndex",
      "value_long": 77
    },
    {
      "name": "transactionId",
      "value_keyword": "556e4480237468e943714efb7ee9173be8331050bf4eef9978a3f539ddab2eba"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.728126428/556e4480237468e943714efb7ee9173be8331050bf4eef9978a3f539ddab2eba"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TEJUVqioFmBiHCaF5vuAd2BefNrHLHHHHH"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "TEJUVqioFmBiHCaF5vuAd2BefNrHLHHHHH"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TMTwMMhmZKz6Ay1TnzTMdDzAxDV5H66666"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "TMTwMMhmZKz6Ay1TnzTMdDzAxDV5H66666"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    }
  ],
  "sort_order": "000070016093000000770000000000000000",
  "updated_at": "2025-07-17T07:51:27.752860+00:00"
}
```

---

## 8. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BlockchainTransferAction`)
- **sort_order**: `block_number(12) + transaction_index(8) + trace_index(8) + log_index(8)`
    - 예: `000022599028000000000000000000000000`
- **updated_at**: 데이터 최종 업데이트 시각

---
