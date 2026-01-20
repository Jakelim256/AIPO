---
title: blockchain_bridge_withdraw_action ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
related:
  - "./bridge_protocol.md"
---
# blockchain_bridge_withdraw_action ― *predicates* 필드 가이드

## TL;DR

BlockchainBridgeWithdrawAction 인덱스의 predicates[] 필드 상세 가이드입니다.

- **도착 체인**: 브릿지를 통해 자금이 도착하는 끝점
- **식별**: `identifier` (IRI), `transactionId`, `network` (도착 체인)
- **프로토콜**: `bridgeProtocol` (Stargate, Hop 등)
- **출발지**: `sourceNetwork`, `sourceTransaction` (Deposit과 연결)

> **Scope**: 이 문서는 `{network}_blockchain_bridge_withdraw_action` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **브릿지 출금(도착 체인) 액션**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 네트워크 & 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `network` | URI | **도착** 체인 식별자 (예: `…/evm.1`) | `chainId` |
| `identifier` | keyword | **BridgeWithdrawAction** 고유 IRI<br>`https://clairx.ai/BlockchainBridgeWithdrawAction/{network}/{txHash}/{traceIndex}/{logIndex}` | 파생 |
| `transactionId` | keyword | 상위 트랜잭션 해시 | Tx hash |
| `transaction` | URI | 트랜잭션 엔티티 참조 | 파생 |
| `transactionIndex` | long | 블록 내 트랜잭션 순번 | `tx.index` |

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
| `sender.sameAs` | URI | **출발 체인**의 보낸 주소 | Bridge 메시지 |
| `sender.network` | URI | 보낸 주소의 네트워크 | 파생 |
| `sender.accountAddress` | keyword | 보낸 주소 | 주소 |
| `recipient.sameAs` | URI | **현재 체인**의 받는 주소 | 이벤트 `to` |
| `recipient.network` | URI | 받는 주소의 네트워크 | 파생 |
| `recipient.accountAddress` | keyword | 받는 주소 (0x...) | 주소 |
| `recipient.accountType` | keyword URI | 계정 유형 (`…/EOA` or `…/CA`) | 코드 여부 검사 |

> **참고**: sender.accountType은 항상 CA이므로 별도로 저장하지 않습니다.

> **특수 sender 네트워크 형식**:
> - **Bridged 네트워크**: `bridged.{protocol}.{bridgeChainId}` - 브릿지 내부에서 사용하는 chainId로 출발 체인 표현
> - **Unknown 네트워크**: `.unknown/.unknown` - 출발 체인 정보를 알 수 없는 경우
> - **다른 생태계**: `.solana/{address}` - Solana 등 다른 블록체인 생태계에서 전송된 경우

## 5. 수령 자산 (receivedAmount.*)

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `receivedAmount.value` | **bigint** | 브릿지에서 받은 토큰량 | Bridge 이벤트 |
| `receivedAmount.asset.sameAs` | URI | 토큰 컨트랙트 주소 | `address` |
| `receivedAmount.asset.symbol` | keyword | 토큰 심볼 (예: `USDC`) | `symbol()` |
| `receivedAmount.asset.decimals` | long | 토큰 `decimals()` 값 | ABI |
| `receivedAmount.fiatEquivalent.value` | double | 환산 금액 (USD 기준) | `amount × price` |
| `receivedAmount.fiatEquivalent.currency` | keyword | 평가 통화 코드 (예: `USD`) | 환율 소스 |

> **Note**: Withdraw Action은 자산을 받는 액션이므로 `receivedAmount`만 존재하며, `sentAmount`는 없습니다.

---

## 6. Bridged 네트워크 체계

### 표준 형식
- `bridged.{protocol}.{bridgeChainId}`
- bridgeChainId는 각 브릿지 프로토콜 내부에서 사용하는 체인 식별자
- 예시:
    - `bridged.circle-cctp.6`: Circle CCTP 브릿지에서 정의한 chainId 6
    - `bridged.circle-cctp.3`: Circle CCTP 브릿지에서 정의한 chainId 3

### 샘플 브릿지 프로토콜
- **Circle CCTP**: Cross-Chain Transfer Protocol
- **Gnosis Bridge**
- **Base Bridge**
- **Symbiosis**

---

## 7. 데이터 예시

### 예시 1: Circle CCTP를 통한 USDC 수령 (bridgeChainId 6에서)
```json
{
  "entity_id": "https://clairx.ai/BlockchainBridgeWithdrawAction/evm.1/0xe7ebdab9f6ef9c8a3204ebe1a8898d1e5c5655630b87506561ddabae8814719a/-1/121",
  "entity_type": "https://clairx.ai/BlockchainBridgeWithdrawAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "BlockchainBridgeWithdrawAction",
      "value_string": ""
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainBridgeWithdrawAction/evm.1/0xe7ebdab9f6ef9c8a3204ebe1a8898d1e5c5655630b87506561ddabae8814719a/-1/121"
    },
    {
      "name": "logIndex",
      "value_long": 121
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
      "value_date": "2025-02-28T00:01:59+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.sameAs",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/circle-cctp/0xbd3fa81b58ba92a82136038b25adec7066af3155"
    },
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/circle-cctp"
    },
    {
      "name": "executedBy.name",
      "value_string": "circle-cctp"
    },
    {
      "name": "executedBy.contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xbd3fa81b58ba92a82136038b25adec7066af3155"
    },
    {
      "name": "executedBy.contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "0xbd3fa81b58ba92a82136038b25adec7066af3155"
    },
    {
      "name": "executedBy.contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "49922717286",
        "v1": 49922717286,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
    },
    {
      "name": "receivedAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "USDC"
    },
    {
      "name": "receivedAmount.fiatEquivalent.value",
      "value_double": 49915.25688274761
    },
    {
      "name": "receivedAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:01:59+00:00"
    },
    {
      "name": "blockNumber",
      "value_long": 21941130
    },
    {
      "name": "transactionId",
      "value_keyword": "0xe7ebdab9f6ef9c8a3204ebe1a8898d1e5c5655630b87506561ddabae8814719a"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0xe7ebdab9f6ef9c8a3204ebe1a8898d1e5c5655630b87506561ddabae8814719a"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/bridged.circle-cctp.6/0x1682ae6375c4e4a97e4b583bc394c861a46d8962"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/bridged.circle-cctp.6"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x1682ae6375c4e4a97e4b583bc394c861a46d8962"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x4cb69fae7e7af841e44e1a1c30af640739378bb2"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0x4cb69fae7e7af841e44e1a1c30af640739378bb2"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/CA"
    }
  ],
  "sort_order": "000021941130000000480000000000000121",
  "updated_at": "2025-07-17T06:10:36.167914+00:00"
}
```

### 예시 2: Circle CCTP를 통한 USDC 수령 (bridgeChainId 3에서)
```json
{
  "entity_id": "https://clairx.ai/BlockchainBridgeWithdrawAction/evm.1/0x9a3018d0e37d87f22b40680039ed56a1a13d3bb863605560b082c37aa676e6bb/-1/23",
  "entity_type": "https://clairx.ai/BlockchainBridgeWithdrawAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "BlockchainBridgeWithdrawAction",
      "value_string": ""
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainBridgeWithdrawAction/evm.1/0x9a3018d0e37d87f22b40680039ed56a1a13d3bb863605560b082c37aa676e6bb/-1/23"
    },
    {
      "name": "logIndex",
      "value_long": 23
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 5
    },
    {
      "name": "endTime",
      "value_date": "2025-02-28T00:06:11+00:00"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.sameAs",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/circle-cctp/0xbd3fa81b58ba92a82136038b25adec7066af3155"
    },
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/circle-cctp"
    },
    {
      "name": "executedBy.name",
      "value_string": "circle-cctp"
    },
    {
      "name": "executedBy.contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xbd3fa81b58ba92a82136038b25adec7066af3155"
    },
    {
      "name": "executedBy.contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "0xbd3fa81b58ba92a82136038b25adec7066af3155"
    },
    {
      "name": "executedBy.contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "1498186656",
        "v1": 1498186656,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
    },
    {
      "name": "receivedAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "USDC"
    },
    {
      "name": "receivedAmount.fiatEquivalent.value",
      "value_double": 1497.9627684151744
    },
    {
      "name": "receivedAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:06:11+00:00"
    },
    {
      "name": "blockNumber",
      "value_long": 21941150
    },
    {
      "name": "transactionId",
      "value_keyword": "0x9a3018d0e37d87f22b40680039ed56a1a13d3bb863605560b082c37aa676e6bb"
    },
    {
      "name": "transaction",
      "value_uri": "https://clairx.ai/BlockchainTransaction/evm.1/0x9a3018d0e37d87f22b40680039ed56a1a13d3bb863605560b082c37aa676e6bb"
    },
    {
      "name": "sender.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/bridged.circle-cctp.3/0x19330d10d9cc8751218eaf51e8885d058642e08a"
    },
    {
      "name": "sender.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/bridged.circle-cctp.3"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x19330d10d9cc8751218eaf51e8885d058642e08a"
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xf18f923480dc144326e6c65d4f3d47aa459bb41c"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xf18f923480dc144326e6c65d4f3d47aa459bb41c"
    },
    {
      "name": "recipient.accountType",
      "value_keyword": "https://clairx.ai/CA"
    }
  ],
  "sort_order": "000021941150000000050000000000000023",
  "updated_at": "2025-07-17T06:10:36.174609+00:00"
}
```

---

## 8. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BlockchainBridgeWithdrawAction`)
- **sort_order**: 액션 인덱스의 표준 정렬 값
    - 형식: `block_number(12) + transaction_index(8) + trace_index(8) + log_index(8)`
- **updated_at**: 데이터 최종 업데이트 시각
- **graph**: Clair 온톨로지에서 네트워크별 데이터를 담는 그래프
    - 예: `https://clairx.ai/graph/ethereum/mainnet`

---
