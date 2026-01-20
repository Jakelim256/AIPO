---
title: Tron 인덱스 예시 데이터셋
akb_type: node
status: active
tags:
  - "type/example"
  - "domain/blockchain"
---
# Tron 인덱스 예시 데이터셋

## TL;DR

Tron ES 인덱스의 실제 데이터 예시입니다.

- **Account**: alternativeAddress 필드 포함 (Tron 주소 ↔ EVM 주소)
- **TransferAction**: TRC-20 토큰 전송, TRX 네이티브 전송
- **특이사항**: evm.728126428 (Tron chainId)

본 문서는 Clair 서비스의 Tron 블록체인 데이터 모델을 이해하기 위한 실제 예시 데이터를 포함합니다.

## 1. tron_mainnet_blockchain_account

Tron 네트워크의 계정 정보를 저장합니다.

### 데이터 구조 예시
```json
{
  "_id": "https://clairx.ai/BlockchainAccount/evm.728126428/TYzihtrKaK4YBDpNHjZcSpibxmPXxua2s6",
  "entity_id": "https://clairx.ai/BlockchainAccount/evm.728126428/TYzihtrKaK4YBDpNHjZcSpibxmPXxua2s6",
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainAccount/evm.728126428/TYzihtrKaK4YBDpNHjZcSpibxmPXxua2s6"
    },
    {
      "name": "accountAddress",
      "value_keyword": "TYzihtrKaK4YBDpNHjZcSpibxmPXxua2s6"
    },
    {
      "name": "accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "alternativeAddress",
      "value_keyword": "0xfc941acd34e34661e1217ec768799c53ed8c25db"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    }
  ]
}
```

### 주요 특징
- **주소 형식**: T로 시작하는 Base58 인코딩 주소
- **대체 주소**: `alternativeAddress`에 0x 형식의 hex 주소도 저장
- **네트워크 식별**: `evm.728126428`은 Tron Mainnet
- **계정 유형**: EOA 또는 CA (스마트 컨트랙트)

## 2. tron_mainnet_blockchain_transfer_action_v3

TRX(네이티브 토큰), TRC-20, TRC-10 토큰 전송을 기록합니다.

### 데이터 구조 예시 - Native TRX 전송
```json
{
  "_id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TRX/4e38bebb0b5f403bc2b9d9591b54f1a6d3be5d14848d64e28886b97a732f9441/-1/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "predicates": [
    {
      "name": "logIndex",
      "value_long": -1
    },
    {
      "name": "internalTxIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 1
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "6500151",
        "v1": 6500151,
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
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 1.4833908054151637
    },
    {
      "name": "blockNumber",
      "value_long": 70016093
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:00:00.000Z"
    },
    {
      "name": "transactionId",
      "value_keyword": "4e38bebb0b5f403bc2b9d9591b54f1a6d3be5d14848d64e28886b97a732f9441"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "TM6RLvLJeHVeBrv4K1agm55KrJbNCaN49B"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "TG4NKQdi1iLoYk4u1MWJUdncvtsmT5WrEZ"
    }
  ]
}
```

### Tron 특수 Entity ID 형식
```
https://clairx.ai/BlockchainTransferAction/evm.728126428/{tokenIdentifier}/{txHash}/{internalTxIndex}/{logIndex}
```
- **tokenIdentifier**: TRX (네이티브), 컨트랙트 주소 (TRC-20), 토큰 ID (TRC-10)
- **internalTxIndex**: Tron 특유의 내부 트랜잭션 인덱스
- **logIndex**: 이벤트 로그 인덱스

### 주요 특징
- **TRX decimals**: 6자리 (ETH의 18자리와 다름)
- **트랜잭션 ID**: 0x 없는 hex 문자열
- **내부 트랜잭션**: `internalTxIndex` 필드로 구분
- **에너지/대역폭**: Tron 특유의 리소스 모델 사용

## 3. tron_mainnet_blockchain_trade_action_v3

Tron DEX(SunSwap 등)에서의 토큰 스왑을 기록합니다.

### 데이터 구조 예시 - TRX/USDT 스왑
```json
{
  "_id": "https://clairx.ai/BlockchainTradeAction/evm.728126428/05ecb3651d2f578db9c5c3954b0e5f7b52e22fcd2b85b5a4690dd5d1ac72482f/-1/1",
  "entity_type": "https://clairx.ai/BlockchainTradeAction",
  "predicates": [
    {
      "name": "logIndex",
      "value_long": 1
    },
    {
      "name": "internalTxIndex",
      "value_long": -1
    },
    {
      "name": "transactionIndex",
      "value_long": 6
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "TQn9Y2khEsLJW1ChVWFMSMeRDow5KcbLSE"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "997000000",
        "v1": 997000000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t"
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "USDT"
    },
    {
      "name": "receivedAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "receivedAmount.fiatEquivalent.value",
      "value_double": 996.1152088851968
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "226604689",
        "v1": 226604689,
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
      "name": "sentAmount.asset.symbol",
      "value_keyword": "TRX"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 51.713154375423386
    },
    {
      "name": "transactionId",
      "value_keyword": "05ecb3651d2f578db9c5c3954b0e5f7b52e22fcd2b85b5a4690dd5d1ac72482f"
    },
    {
      "name": "blockNumber",
      "value_long": 70016093
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "TNMSWQN6qCmmwJj7tcgnJm5ARzquktShxi"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "TNMSWQN6qCmmwJj7tcgnJm5ARzquktShxi"
    }
  ]
}
```

### 주요 특징
- **주요 DEX**: SunSwap (Tron의 주요 DEX)
- **TRX/USDT 페어**: Tron에서 가장 활발한 거래 페어
- **sender = recipient**: 스왑 시 동일 주소가 토큰을 보내고 받음
- **USDT**: Tron의 USDT (TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t)

## 4. tron_mainnet_blockchain_bridge_deposit_action_v3

Tron에서 다른 체인으로의 브리지 입금을 기록합니다.

### 데이터 구조 예시 - Meson Bridge를 통한 USDT 전송
```json
{
  "_id": "https://clairx.ai/BlockchainBridgeDepositAction/evm.728126428/f47ce81fc951c014dfcfb51c0cbc68b2406ddd3c853b4403d32fe75932837ed3/-1/0",
  "entity_type": "https://clairx.ai/BlockchainBridgeDepositAction",
  "predicates": [
    {
      "name": "logIndex",
      "value_long": 0
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "executedBy.sameAs",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.728126428/meson/TKWqpzNucNNBMpfaE47F8CLhA8vzfNndH4"
    },
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/meson"
    },
    {
      "name": "executedBy.name",
      "value_string": "meson"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "TKWqpzNucNNBMpfaE47F8CLhA8vzfNndH4"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "10000000000",
        "v1": 10000000000,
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
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDT"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 9991.125465247711
    },
    {
      "name": "transactionId",
      "value_keyword": "f47ce81fc951c014dfcfb51c0cbc68b2406ddd3c853b4403d32fe75932837ed3"
    },
    {
      "name": "blockNumber",
      "value_long": 70016398
    },
    {
      "name": "recipient.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xfc99f58a8974a4bc36e60e2d490bb8d72899ee9f"
    },
    {
      "name": "recipient.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xfc99f58a8974a4bc36e60e2d490bb8d72899ee9f"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": ""
    }
  ]
}
```

### 주요 특징
- **USDT 브리지**: Tron USDT가 다른 체인으로 이동
- **목표 체인 주소**: recipient는 0x 형식 (Ethereum 등)
- **브리지 프로토콜**: Meson, AllBridge 등 다양한 브리지 지원
- **빈 sender**: 일부 브리지는 sender 주소가 비어있을 수 있음

## 5. tron_mainnet_fungible_token_v3

TRC-20 토큰 정보를 저장합니다.

### 데이터 구조 예시 - USDT (TRC-20)
```json
{
  "_id": "https://clairx.ai/FungibleToken/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t",
  "entity_type": "https://clairx.ai/FungibleToken",
  "predicates": [
    {
      "name": "contractAddress",
      "value_keyword": "TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t"
    },
    {
      "name": "symbol",
      "value_keyword": "USDT"
    },
    {
      "name": "name",
      "value_string": "Tether USD"
    },
    {
      "name": "decimals",
      "value_long": 6
    },
    {
      "name": "totalSupply",
      "value_bigint": {
        "v": "50953318506938000",
        "v1": 50953318506938000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "tokenType",
      "value_keyword": "TRC-20"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    }
  ]
}
```

### 주요 특징
- **TRC-20 표준**: Ethereum의 ERC-20과 유사
- **USDT 우위**: Tron USDT가 전체 USDT 유통량의 상당 부분 차지
- **낮은 수수료**: ETH 대비 매우 낮은 전송 수수료
- **TRC-10**: Tron 네이티브 토큰 표준 (토큰 ID로 식별)

## TRC-10 토큰 특징

### Entity ID 형식
```
https://clairx.ai/BlockchainTransferAction/evm.728126428/{tokenId}/{txHash}/{internalTxIndex}/{logIndex}
```
- **tokenId**: 숫자 형태의 TRC-10 토큰 ID (예: 1002000)

### 주요 TRC-10 토큰
- BTT (BitTorrent Token): 1002000
- WIN (WINkLink): 1002742
- JST (JUST): 1002357

## 데이터 모델 관계도

```
BlockchainAccount (Tron 계정)
    ├── TransferAction (TRX/TRC-20/TRC-10 전송)
    │   ├── internalTxIndex (Tron 특유)
    │   ├── sender/recipient → BlockchainAccount
    │   └── asset → FungibleToken/NativeToken
    ├── TradeAction (SunSwap 거래)
    │   ├── executedBy → ProtocolDeployment
    │   └── TRX ↔ USDT 스왑
    └── BridgeAction (크로스체인)
        ├── Tron → Ethereum/BSC/등
        └── USDT 브리지가 주요 사용 사례
```

## 쿼리 예시

### 1. USDT 전송 추적
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "sentAmount.asset.sameAs"}},
            {"term": {"predicates.value_uri": "https://clairx.ai/FungibleToken/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t"}}
          ]
        }
      }
    }
  }
}
```

### 2. 특정 Tron 주소의 활동
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "should": [
            {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "sender.accountAddress"}},
                  {"term": {"predicates.value_keyword": "TYzihtrKaK4YBDpNHjZcSpibxmPXxua2s6"}}
                ]
              }
            },
            {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "recipient.accountAddress"}},
                  {"term": {"predicates.value_keyword": "TYzihtrKaK4YBDpNHjZcSpibxmPXxua2s6"}}
                ]
              }
            }
          ]
        }
      }
    }
  }
}
```

### 3. SunSwap 거래량 분석
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "executedBy.contractAccount.accountAddress"}},
            {"prefix": {"predicates.value_keyword": "TQ"}}
          ]
        }
      }
    }
  }
}
```
