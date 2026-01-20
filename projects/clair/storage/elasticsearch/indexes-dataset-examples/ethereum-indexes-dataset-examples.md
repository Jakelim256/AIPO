---
title: Ethereum 인덱스 예시 데이터셋
akb_type: node
status: active
tags:
  - "type/example"
  - "domain/blockchain"
---
# Ethereum 인덱스 예시 데이터셋

## TL;DR

Ethereum ES 인덱스의 실제 데이터 예시입니다.

- **Account**: entity_id, accountAddress, accountType, network
- **TransferAction**: transactionId, sender, recipient, asset, blockTimestamp
- **TradeAction**: DEX swap 데이터, protocol, inputToken, outputToken

본 문서는 Clair 서비스의 Ethereum 블록체인 데이터 모델을 이해하기 위한 실제 예시 데이터를 포함합니다.

## 1. ethereum_mainnet_blockchain_account

Ethereum 네트워크의 계정(주소) 정보를 저장합니다.

### 데이터 구조 예시
```json
{
  "_id": "https://clairx.ai/BlockchainAccount/evm.1/0x5de767188ebe5729da91005a43aaf610522110e9",
  "entity_id": "https://clairx.ai/BlockchainAccount/evm.1/0x5de767188ebe5729da91005a43aaf610522110e9",
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainAccount/evm.1/0x5de767188ebe5729da91005a43aaf610522110e9"
    },
    {
      "name": "accountAddress",
      "value_keyword": "0x5de767188ebe5729da91005a43aaf610522110e9"
    },
    {
      "name": "accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    }
  ]
}
```

### 주요 특징
- **계정 유형**: EOA (Externally Owned Account) 또는 CA (Contract Account)
- **네트워크 식별**: `evm.1`은 Ethereum Mainnet (chainId: 1)
- **주소 형식**: 0x로 시작하는 40자리 hex 주소

## 2. ethereum_mainnet_blockchain_transfer_action_v3

토큰 전송 액션(Native ETH 및 ERC-20 토큰)을 기록합니다.

### 데이터 구조 예시 - Native ETH 전송
```json
{
  "_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0x6f9e52765a9a3f8315beef20b94992c564bb3438625b544314e9845da233a690/0/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "predicates": [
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
      "value_long": 0
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "41233959605285330",
        "v1": 41233959605285330,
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
      "value_double": 96.17954845057812
    },
    {
      "name": "blockNumber",
      "value_long": 21941283
    },
    {
      "name": "transactionId",
      "value_keyword": "0x6f9e52765a9a3f8315beef20b94992c564bb3438625b544314e9845da233a690"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:33:11.000Z"
    },
    {
      "name": "fee.value",
      "value_bigint": {
        "v": "21000.0",
        "v1": 21000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xa35723947d25bdcf0714f19be9bd9779b293128d"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x9cc3d10064d342c73f8d469841bb218290a018e9"
    }
  ]
}
```

### 주요 특징
- **인덱스 구분**:
  - Native ETH: `traceIndex ≠ -1`, `logIndex = -1`
  - ERC-20: `traceIndex = -1`, `logIndex ≠ -1`
- **금액 표현**: Wei 단위로 저장 (ETH는 18 decimals)
- **수수료**: Native 전송만 fee 필드 포함
- **USD 환산**: `fiatEquivalent` 필드에 실시간 USD 가격

## 3. ethereum_mainnet_blockchain_trade_action_v3

DEX(탈중앙화 거래소)에서의 스왑 거래를 기록합니다.

### 데이터 구조 예시 - Uniswap 거래
```json
{
  "_id": "https://clairx.ai/BlockchainTradeAction/evm.1/0xaa6545baba030961f753ac7d68c84e8747aa8927bdcf0f130b7e650e312d9693/-1/22",
  "entity_type": "https://clairx.ai/BlockchainTradeAction",
  "predicates": [
    {
      "name": "logIndex",
      "value_long": 22
    },
    {
      "name": "traceIndex",
      "value_long": -1
    },
    {
      "name": "executedBy",
      "value_uri": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/uniswap/0xf8e349d1d827a6edf17ee673664cfad4ca78c533"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "77712548967973178165186",
        "v1": 19065136733603778,
        "v2": 1078478,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xbdf43ecadc5cef51b7d1772f722e40596bc1788b"
    },
    {
      "name": "receivedAmount.asset.symbol",
      "value_keyword": "SEI"
    },
    {
      "name": "receivedAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "20000000000",
        "v1": 20000000000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDC"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 6
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 19997.01121907702
    },
    {
      "name": "transactionId",
      "value_keyword": "0xaa6545baba030961f753ac7d68c84e8747aa8927bdcf0f130b7e650e312d9693"
    },
    {
      "name": "blockNumber",
      "value_long": 21941121
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xf5213a6a2f0890321712520b8048d9886c1a9900"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0xe592427a0aece92de3edee1f18e0157c05861564"
    }
  ]
}
```

### 주요 특징
- **DEX 프로토콜**: `executedBy` 필드로 DEX 식별 (Uniswap, SushiSwap 등)
- **토큰 페어**: `sentAmount`와 `receivedAmount`로 스왑 정보
- **스왑 라우터**: sender는 주로 DEX 라우터 컨트랙트
- **최종 수령자**: recipient 필드에 실제 토큰 수령자

## 4. ethereum_mainnet_blockchain_bridge_deposit_action_v3

크로스체인 브리지를 통한 입금(deposit) 액션을 기록합니다.

### 데이터 구조 예시 - Base Bridge 입금
```json
{
  "_id": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0x83074ddad55be5794e3ca5037930b24260573e6637f9a28b9e8476bc891c6035/-1/382",
  "entity_type": "https://clairx.ai/BlockchainBridgeDepositAction",
  "predicates": [
    {
      "name": "logIndex",
      "value_long": 382
    },
    {
      "name": "traceIndex",
      "value_long": -1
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
      "name": "executedBy.name",
      "value_string": "base-bridge"
    },
    {
      "name": "executedBy.contractAccount.accountAddress",
      "value_keyword": "0x3154cf16ccdb4c6d922629664174b904d80f2c35"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "11131598288000000000000",
        "v1": 69103426854518784,
        "v2": 154481,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/evm.1/0xcf078da6e85389de507ceede0e3d217e457b9d49"
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "SKAI"
    },
    {
      "name": "sentAmount.asset.decimals",
      "value_long": 18
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 269.07811062591065
    },
    {
      "name": "transactionId",
      "value_keyword": "0x83074ddad55be5794e3ca5037930b24260573e6637f9a28b9e8476bc891c6035"
    },
    {
      "name": "blockNumber",
      "value_long": 21941127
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
    }
  ]
}
```

### 주요 특징
- **브리지 프로토콜**: `executedBy` 필드로 브리지 식별
- **크로스체인 주소**:
  - sender: 현재 체인(Ethereum)의 주소
  - recipient: 목표 체인의 주소 (다른 network URI)
- **체인 ID**: `evm.8453`은 Base 체인 (chainId: 8453)
- **단방향 기록**: Deposit만 기록 (Withdraw는 목표 체인에 기록)

## 5. ethereum_mainnet_blockchain_bridge_withdraw_action_v3

크로스체인 브리지를 통한 출금(withdraw) 액션을 기록합니다.

### 데이터 구조
- Deposit과 유사한 구조
- sender가 다른 체인, recipient가 Ethereum 주소
- 브리지 완료 시점에 기록

## 6. ethereum_mainnet_fungible_token_v3

ERC-20 토큰 정보를 저장합니다.

### 데이터 구조 예시
```json
{
  "_id": "https://clairx.ai/FungibleToken/evm.1/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48",
  "entity_type": "https://clairx.ai/FungibleToken",
  "predicates": [
    {
      "name": "contractAddress",
      "value_keyword": "0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"
    },
    {
      "name": "symbol",
      "value_keyword": "USDC"
    },
    {
      "name": "name",
      "value_string": "USD Coin"
    },
    {
      "name": "decimals",
      "value_long": 6
    },
    {
      "name": "totalSupply",
      "value_bigint": {
        "v": "26937074831476543",
        "v1": 26937074831476543,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    }
  ]
}
```

### 주요 특징
- **토큰 메타데이터**: 심볼, 이름, decimals
- **총 공급량**: totalSupply 필드
- **컨트랙트 주소**: ERC-20 토큰 컨트랙트 주소

## 데이터 모델 관계도

```
BlockchainAccount (계정)
    ├── TransferAction (전송)
    │   ├── sender/recipient → BlockchainAccount
    │   └── asset → FungibleToken/NativeToken
    ├── TradeAction (거래)
    │   ├── executedBy → ProtocolDeployment
    │   ├── sentAmount.asset → FungibleToken
    │   └── receivedAmount.asset → FungibleToken
    └── BridgeAction (브리지)
        ├── executedBy → BridgeProtocol
        └── cross-chain recipient → BlockchainAccount (다른 체인)
```

## Entity ID 체계

### 기본 형식
```
https://clairx.ai/{EntityType}/evm.{chainId}/{identifier}/{traceIndex}/{logIndex}
```

### 예시
- Account: `https://clairx.ai/BlockchainAccount/evm.1/0xaddress`
- Transfer: `https://clairx.ai/BlockchainTransferAction/evm.1/0xtxhash/0/-1`
- Trade: `https://clairx.ai/BlockchainTradeAction/evm.1/0xtxhash/-1/22`
- Token: `https://clairx.ai/FungibleToken/evm.1/0xcontract`

## 쿼리 예시

### 1. 특정 주소의 모든 전송 조회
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
                  {"term": {"predicates.value_keyword": "0xaddress"}}
                ]
              }
            },
            {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "recipient.accountAddress"}},
                  {"term": {"predicates.value_keyword": "0xaddress"}}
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

### 2. 특정 토큰의 거래 조회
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
                  {"term": {"predicates.name": "sentAmount.asset.sameAs"}},
                  {"term": {"predicates.value_uri": "https://clairx.ai/FungibleToken/evm.1/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"}}
                ]
              }
            },
            {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "receivedAmount.asset.sameAs"}},
                  {"term": {"predicates.value_uri": "https://clairx.ai/FungibleToken/evm.1/0xa0b86991c6218b36c1d19d4a2e9eb0ce3606eb48"}}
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

### 3. 브리지 입금 추적
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "executedBy.implements"}},
            {"term": {"predicates.value_uri": "https://clairx.ai/BridgeProtocol/base-bridge"}}
          ]
        }
      }
    }
  }
}
```
