---
title: blockchain_trade_action ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
related:
  - "./blockchain_account.md"
---
# blockchain_trade_action ― *predicates* 필드 가이드

## TL;DR

BlockchainTradeAction 인덱스의 predicates[] 필드 상세 가이드입니다.

- **식별**: `identifier` (IRI = TxHash/traceIndex/logIndex), `transactionId`, `network`
- **블록 컨텍스트**: `blockNumber`, `blockTimestamp`, `logIndex`, `traceIndex` (항상 -1)
- **당사자**: `sender.*` (스왑 실행자)
- **자산**: `sentAmount.*` (보낸 토큰), `receivedAmount.*` (받은 토큰)

> **Scope**: 이 문서는 `{network}_blockchain_trade_action` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **토큰 교환(스왑) 액션**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 네트워크 & 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `network` | URI | 체인 식별자 (예: `…/evm.1` = Ethereum Mainnet) | `chainId` |
| `identifier` | keyword | **TradeAction** 고유 IRI = `TxHash/traceIndex/logIndex` | 파생 |
| `transactionId` | keyword | 상위 트랜잭션 해시 (32 B) | Tx hash |
| `transaction` | URI | 트랜잭션 엔티티 참조 | 파생 |
| `transactionIndex` | long | 블록 내 트랜잭션 순번 | `tx.index` |

## 2. 블록 컨텍스트

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `blockNumber` | long | 블록 번호 | `block.number` |
| `blockTimestamp` | date | 블록 헤더 타임스탬프 (ISO 8601) | `block.timestamp` |
| `endTime` | date | 액션 완료 시각 (blockTimestamp와 동일) | `block.timestamp` |
| `logIndex` | long | 해당 블록 내 **Swap 이벤트** 순번 | `log.index` |
| `traceIndex` | long | EVM 트레이스 위치 (Trade는 항상 `-1`) | `debug_traceTransaction` |

> **참고**: Trade Action은 Native Token 전송이 아니므로 traceIndex는 항상 -1입니다.

## 3. 교환소(DEX) 정보

### Ethereum 방식
| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `executedBy` | URI | 사용된 AMM/DEX 프로토콜 참조 | 컨트랙트 주소 매핑 |

### Tron 방식
| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `executedBy.contractAccount.sameAs` | URI | DEX 컨트랙트 계정 참조 | 컨트랙트 주소 |
| `executedBy.contractAccount.network` | URI | DEX 컨트랙트의 네트워크 | `chainId` |
| `executedBy.contractAccount.accountAddress` | keyword | DEX 컨트랙트 주소 | 컨트랙트 주소 |
| `executedBy.contractAccount.accountType` | keyword | 계정 유형 (항상 `https://clairx.ai/CA`) | 파생 |

## 4. 참여 계정

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `sender.sameAs` | URI | 스왑 **실행자** 계정 참조 | Tx `from` |
| `sender.network` | URI | 실행자 계정의 네트워크 | `chainId` |
| `sender.accountAddress` | keyword | 실행자 주소 | Tx `from` |
| `sender.accountType` | keyword | `…/EOA` or `…/CA` | 코드 여부 검사 |
| `sender.entityTag.name` | keyword[] | 실행자 주소의 태그 목록 (선택적) | Lambda 태그 |
| `recipient.sameAs` | URI | 스왑 결과 **수령자** 계정 참조 | Router 파라미터·이벤트 |
| `recipient.network` | URI | 수령자 계정의 네트워크 | `chainId` |
| `recipient.accountAddress` | keyword | 수령자 주소 | Router 파라미터·이벤트 |
| `recipient.accountType` | keyword | 계정 유형 | 코드 여부 검사 |
| `recipient.entityTag.name` | keyword[] | 수령자 주소의 태그 목록 (선택적) | Lambda 태그 |

## 5. 자산 – 지불 (sentAmount.*)

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `sentAmount.value` | **bigint** | 지불량 (base unit) | Swap 이벤트 `amountIn` |
| `sentAmount.asset.sameAs` | URI | 지불 토큰 참조 | 컨트랙트 주소 |
| `sentAmount.asset.symbol` | keyword | 토큰 심볼 | `symbol()` |
| `sentAmount.asset.decimals` | long | `decimals()` 값 | ABI |
| `sentAmount.fiatEquivalent.value` | double | 환산 금액 | `amount × price` |
| `sentAmount.fiatEquivalent.currency` | keyword | 평가 통화 코드 (예: `USD`) | 환율 소스 |

## 6. 자산 – 수령 (receivedAmount.*)

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `receivedAmount.value` | **bigint** | 수령량 (base unit) | Swap 이벤트 `amountOut` |
| `receivedAmount.asset.sameAs` | URI | 수령 토큰 참조 | 컨트랙트 주소 |
| `receivedAmount.asset.symbol` | keyword | 토큰 심볼 | `symbol()` |
| `receivedAmount.asset.decimals` | long | `decimals()` 값 | ABI |
| `receivedAmount.fiatEquivalent.value` | double | 환산 금액 | `amount × price` |
| `receivedAmount.fiatEquivalent.currency` | keyword | 평가 통화 코드 | 환율 소스 |

---

## 7. 네트워크별 DEX 프로토콜

### Ethereum (`evm.1`)
- **주요 DEX**: Uniswap V2, Uniswap V3
- **executedBy 예시**: `https://clairx.ai/BlockchainProtocolDeployment/evm.1/uniswap/0x74e6cac32234133fe06bd0f4d8237dee1dede057`
- **executedBy 구조**: 단일 URI

### Tron (`evm.728126428`)
- **주요 DEX**: Sunswap
- **executedBy 예시**: `https://clairx.ai/BlockchainAccount/evm.728126428/TY1Nzu3P89TorQd41icdqWUSYDWkQAKVRb`
- **executedBy 구조**: 중첩된 contractAccount 정보

---

## 8. 데이터 예시

### Ethereum Mainnet 스왑
```json
{
  "entity_id": "https://clairx.ai/BlockchainTradeAction/evm.1/0xa4acb3931a3ad7d3128ed11dbe30d8b777d4b2943196255be38d201003e6f26e/-1/29",
  "entity_type": "https://clairx.ai/BlockchainTradeAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainTradeAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTradeAction/evm.1/0xa4acb3931a3ad7d3128ed11dbe30d8b777d4b2943196255be38d201003e6f26e/-1/29"
    },
    {
      "name": "logIndex",
      "value_long": 29
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 12
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:00:11+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/uniswap/0x15aa01580ae866f9ff4dbe45e06e307941d90c7b"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "708013000000000000",
        "v1": 59494653658648580,
        "v2": 9,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xc02aaa39b223fe8d0a0e5c4f27ead9083c756cc2"
    },
    {
      "name": "receivedAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "WETH"
    },
    {
      "value_double": 1651.5913892365165,
      "name": "receivedAmount.fiatEquivalent.value"
    },
    {
      "name": "receivedAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1928540",
        "v1": 1928540,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xcbb7c0000ab88b473b1f5afd9ef808440eed33bf"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 8
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "cbBTC"
    },
    {
      "value_double": 1624.5929795497,
      "name": "sentAmount.fiatEquivalent.value"
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "transactionId",
      "value_keyword": "0xa4acb3931a3ad7d3128ed11dbe30d8b777d4b2943196255be38d201003e6f26e"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:00:11+00:00"
    },
    {
      "name": "blockNumber",
      "value_long": 21941121
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0xa4acb3931a3ad7d3128ed11dbe30d8b777d4b2943196255be38d201003e6f26e"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xf5213a6a2f0890321712520b8048d9886c1a9900"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xf5213a6a2f0890321712520b8048d9886c1a9900"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xe592427a0aece92de3edee1f18e0157c05861564"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0xe592427a0aece92de3edee1f18e0157c05861564"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/CA"
    }
  ],
  "sort_order": "000021941121000000120000000000000029",
  "updated_at": "2025-07-17T07:50:55.814252+00:00"
}
```

### Tron Mainnet 스왑
```json
{
  "entity_id": "https://clairx.ai/BlockchainTradeAction/evm.728126428/f73fad7274173da3ad6e6866502ce12cb2880ef3a29262ee33a5f684de165106/-1/3",
  "entity_type": "https://clairx.ai/BlockchainTradeAction",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainTradeAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainTradeAction/evm.728126428/f73fad7274173da3ad6e6866502ce12cb2880ef3a29262ee33a5f684de165106/-1/3"
    },
    {
      "name": "logIndex",
      "value_long": 3
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 48
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:01:21+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "executedBy.contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TY1Nzu3P89TorQd41icdqWUSYDWkQAKVRb"
    },
    {
      "name": "executedBy.contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "TY1Nzu3P89TorQd41icdqWUSYDWkQAKVRb"
    },
    {
      "name": "executedBy.contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "73430015749138507191390",
        "v1": 12775164195722334,
        "v2": 1019046,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.728126428/TCFLL5dx5ZJdKnWuesXxi1VPwjLVmWZZy9"
    },
    {
      "name": "receivedAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "JST"
    },
    {
      "value_double": 2341.0064226325558,
      "name": "receivedAmount.fiatEquivalent.value"
    },
    {
      "name": "receivedAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "2342976573",
        "v1": 2342976573,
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
      "value_double": 2340.8972902979112,
      "name": "sentAmount.fiatEquivalent.value"
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:01:21+00:00"
    },
    {
      "name": "blockNumber",
      "value_long": 70016118
    },
    {
      "name": "transactionId",
      "value_keyword": "f73fad7274173da3ad6e6866502ce12cb2880ef3a29262ee33a5f684de165106"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.728126428/f73fad7274173da3ad6e6866502ce12cb2880ef3a29262ee33a5f684de165106"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TQooBX9o8iSSprLWW96YShBogx7Uwisuim"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "TQooBX9o8iSSprLWW96YShBogx7Uwisuim"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TQAvWQpT9H916GckwWDJNhYZvQMkuRL7PN"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "TQAvWQpT9H916GckwWDJNhYZvQMkuRL7PN"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    }
  ],
  "sort_order": "000070016118000000480000000000000003",
  "updated_at": "2025-07-17T07:51:10.373786+00:00"
}
```

---

## 9. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BlockchainTradeAction`)
- **sort_order**: `block_number(12) + transaction_index(8) + trace_index(8) + log_index(8)`
- **updated_at**: 데이터 최종 업데이트 시각

---
