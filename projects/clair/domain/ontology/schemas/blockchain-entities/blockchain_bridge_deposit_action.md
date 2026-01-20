---
title: blockchain_bridge_deposit_action ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
related:
  - "./bridge_protocol.md"
---
# blockchain_bridge_deposit_action ― *predicates* 필드 가이드

## TL;DR

BlockchainBridgeDepositAction 인덱스의 predicates[] 필드 상세 가이드입니다.

- **출발 체인**: 브릿지를 통해 자금이 나가는 시작점
- **식별**: `identifier` (IRI), `transactionId`, `network` (출발 체인)
- **프로토콜**: `bridgeProtocol` (Stargate, Hop 등)
- **목적지**: `destinationNetwork`, `destinationAddress`

> **Scope**: 이 문서는 `{network}_blockchain_bridge_deposit_action` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **브릿지 입금(출발 체인) 액션**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 네트워크 & 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `network` | URI | **출발** 체인 식별자 (예: `…/evm.1`) | `chainId` |
| `identifier` | keyword | **BridgeDepositAction** 고유 IRI<br>`https://clairx.ai/BlockchainBridgeDepositAction/{network}/{txHash}/{traceIndex}/{logIndex}` | 파생 |
| `transactionId` | keyword | 상위 트랜잭션 해시 | Tx hash |
| `transaction` | URI | 트랜잭션 엔티티 참조 | 파생 |

## 2. 블록 컨텍스트

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `blockNumber` | long | 블록 번호 | `block.number` |
| `blockTimestamp` | date | 블록 헤더 타임스탬프 (ISO 8601) | `block.timestamp` |
| `endTime` | date | 액션 완료 시각 (blockTimestamp와 동일) | `block.timestamp` |
| `logIndex` | long | 해당 블록 내 이벤트 로그 순번 | `log.index` |
| `traceIndex` | long | EVM 트레이스 위치 (`-1` = 로그 기반) | `debug_traceTransaction` |

## 3. 브릿지 프로토콜

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `executedBy.sameAs` | URI | 브릿지 프로토콜 배포 참조 | 컨트랙트 주소 매핑 |
| `executedBy.implements` | URI | 구현하는 브릿지 프로토콜 | 프로토콜 타입 |
| `executedBy.name` | string | 브릿지 프로토콜 이름 | 설정값 |
| `executedBy.contractAccount.sameAs` | URI | 브릿지 컨트랙트 계정 | 파생 |
| `executedBy.contractAccount.network` | URI | 컨트랙트 네트워크 | 파생 |
| `executedBy.contractAccount.accountAddress` | keyword | 컨트랙트 주소 | 주소 |
| `executedBy.contractAccount.accountType` | keyword | 항상 `…/CA` | 상수 |

## 4. 참여 계정 (크로스체인)

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `sender.sameAs` | URI | **현재 체인**의 보내는 주소 | Tx `from` |
| `sender.network` | URI | 보내는 주소의 네트워크 | 파생 |
| `sender.accountAddress` | keyword | 보내는 주소 (0x...) | 주소 |
| `sender.accountType` | keyword URI | `…/EOA` or `…/CA` | 코드 여부 검사 |
| `recipient.sameAs` | URI | **목적지 체인**의 받는 주소 | Bridge 파라미터 |
| `recipient.network` | URI | 받는 주소의 네트워크 | 파생 |
| `recipient.accountAddress` | keyword | 받는 주소 (크로스체인 시 빈 문자열) | 주소 |

> **참고**: recipient.accountType은 크로스체인 특성상 확인할 수 없으므로 포함되지 않습니다.

> **크로스체인 특징**:
> - `recipient.sameAs`는 다른 네트워크의 계정을 참조합니다.
> - 예: Ethereum → Gnosis Chain 브릿지 시, recipient는 `evm.100`의 계정
> - 특정 수신 주소가 없는 경우 `recipient.sameAs`는 네트워크 경로만 포함합니다.
    >   - 예: `https://clairx.ai/BlockchainAccount/evm.100/` (주소 부분이 비어있음)
> - 이 경우 `recipient.accountAddress`는 빈 문자열("")로 표시됩니다.

## 5. 전송 자산 (sentAmount.*)

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `sentAmount.value` | **bigint** | 브릿지로 전송한 토큰량 | Bridge 이벤트 |
| `sentAmount.asset.sameAs` | URI | 토큰 컨트랙트 주소 | `address` |
| `sentAmount.asset.symbol` | keyword | 토큰 심볼 (예: `SAFE`, `PAL`) | `symbol()` |
| `sentAmount.asset.decimals` | long | 토큰 `decimals()` 값 | ABI |
| `sentAmount.fiatEquivalent.value` | double | 환산 금액 (USD 기준) | `amount × price` |
| `sentAmount.fiatEquivalent.currency` | keyword | 평가 통화 코드 (예: `USD`) | 환율 소스 |

> **Note**: Deposit Action은 자산을 보내는 액션이므로 `sentAmount`만 존재하며, `receivedAmount`는 없습니다.

---

## 6. 샘플 브릿지 프로토콜 및 경로

### Ethereum (`evm.1`)에서 확인된 프로토콜
- **Gnosis Bridge**: Ethereum → Gnosis Chain (`evm.100`)
- **Base Bridge**: Ethereum → Base (`evm.8453`)
- **Symbiosis**
- **Circle CCTP**
- **Connext**
- **Celer**

---

## 7. 데이터 예시

### 예시 1: Ethereum → Gnosis Chain (SAFE 토큰)
```json
{
  "entity_id": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0xa0a6292d6c44bd50264191fa5997faf4b1bca1dec83bb29bf2db074ead9753b2/-1/350",
  "entity_type": "https://clairx.ai/BlockchainBridgeDepositAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainBridgeDepositAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0xa0a6292d6c44bd50264191fa5997faf4b1bca1dec83bb29bf2db074ead9753b2/-1/350"
    },
    {
      "name": "logIndex",
      "value_long": 350
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 73
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:02:47+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.sameAs",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/gnosis-bridge/0x88ad09518695c6c3712ac10a214be5109a655671"
    },
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/gnosis-bridge"
    },
    {
      "value_string": "gnosis-bridge",
      "name": "executedBy.name"
    },
    {
      "name": "executedBy.contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x88ad09518695c6c3712ac10a214be5109a655671"
    },
    {
      "name": "executedBy.contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "0x88ad09518695c6c3712ac10a214be5109a655671"
    },
    {
      "name": "executedBy.contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "3312491362482109825758",
        "v1": 3764558562607838,
        "v2": 45970,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0x5afe3855358e112b5647b952709e6165e1c1eeee"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "SAFE"
    },
    {
      "value_double": 1557.9468952630762,
      "name": "sentAmount.fiatEquivalent.value"
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:02:47+00:00"
    },
    {
      "name": "blockNumber",
      "value_long": 21941133
    },
    {
      "name": "transactionId",
      "value_keyword": "0xa0a6292d6c44bd50264191fa5997faf4b1bca1dec83bb29bf2db074ead9753b2"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0xa0a6292d6c44bd50264191fa5997faf4b1bca1dec83bb29bf2db074ead9753b2"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.100/0x8678f58ac6c4748b5289d0db70e627eef395dead"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.100"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0x8678f58ac6c4748b5289d0db70e627eef395dead"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x8678f58ac6c4748b5289d0db70e627eef395dead"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x8678f58ac6c4748b5289d0db70e627eef395dead"
    },
    {
      "name": "sender.accountType",
      "value_keyword": "https://clairx.ai/CA"
    }
  ],
  "sort_order": "000021941133000000730000000000000350",
  "updated_at": "2025-07-17T07:40:13.415099+00:00"
}
```

### 예시 2: Ethereum → Base (PAL 토큰)
```json
{
  "entity_id": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0xdcf6f66282d95942ed27b474503c45c46d9c2bfc49df347cfb1f7db5318d2ad9/-1/44",
  "entity_type": "https://clairx.ai/BlockchainBridgeDepositAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainBridgeDepositAction"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0xdcf6f66282d95942ed27b474503c45c46d9c2bfc49df347cfb1f7db5318d2ad9/-1/44"
    },
    {
      "name": "logIndex",
      "value_long": 44
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 10
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:08:47+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.sameAs",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/base-bridge/0x3154cf16ccdb4c6d922629664174b904d80f2c35"
    },
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/base-bridge"
    },
    {
      "value_string": "base-bridge",
      "name": "executedBy.name"
    },
    {
      "name": "executedBy.contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x3154cf16ccdb4c6d922629664174b904d80f2c35"
    },
    {
      "name": "executedBy.contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "0x3154cf16ccdb4c6d922629664174b904d80f2c35"
    },
    {
      "name": "executedBy.contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1083583789000000000000",
        "v1": 53747451677626370,
        "v2": 15037,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xab846fb6c81370327e784ae7cbb6d6a6af6ff4bf"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "PAL"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:08:47+00:00"
    },
    {
      "name": "blockNumber",
      "value_long": 21941163
    },
    {
      "name": "transactionId",
      "value_keyword": "0xdcf6f66282d95942ed27b474503c45c46d9c2bfc49df347cfb1f7db5318d2ad9"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0xdcf6f66282d95942ed27b474503c45c46d9c2bfc49df347cfb1f7db5318d2ad9"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.8453/0xca74f404e0c7bfa35b13b511097df966d5a65597"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.8453"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xca74f404e0c7bfa35b13b511097df966d5a65597"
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
    }
  ],
  "sort_order": "000021941163000000100000000000000044",
  "updated_at": "2025-07-17T07:40:13.421829+00:00"
}
```

---

## 8. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BlockchainBridgeDepositAction`)
- **sort_order**: 액션 인덱스의 표준 정렬 값
    - 형식: `block_number(12) + transaction_index(8) + trace_index(8) + log_index(8)`
- **updated_at**: 데이터 최종 업데이트 시각
- **graph**: Clair 온톨로지에서 네트워크별 데이터를 담는 그래프
    - 예: `https://clairx.ai/graph/ethereum/mainnet`

---
