---
title: Bridge Protocol Patterns
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
---
# Bridge Protocol Patterns

## TL;DR

- **크로스체인 브리지**: **Source Chain Deposit** → **Target Chain Withdraw** 패턴
- **BridgeDepositAction**: `sentAmount`만 존재, `recipient`에 **타겟 체인 주소** 포함
- **BridgeWithdrawAction**: `receivedAmount`만 존재, `sender`에 **bridged.{protocol}.{chainId}** 형식
- **AutoTrace 브리지 처리**: Deposit 감지 → Target chain에서 Withdraw 검색 → 새 **TraceTask** 생성
- **매칭 조건**: 토큰 일치 + **금액 90%** 이상 + **24시간 내** + recipient 일치

크로스체인 브리지 프로토콜의 패턴과 처리 방식을 설명합니다.

## 브리지 개념

**Bridge**: 서로 다른 블록체인 간 자산 이동을 가능하게 하는 프로토콜

**동작 방식:**
1. **Source Chain**: 토큰을 브리지 컨트랙트에 예치 (Deposit)
2. **Target Chain**: 동일/유사한 토큰을 수령 (Withdraw)

## Deposit vs Withdraw

### Deposit (Source Chain)

**특징:**
- 현재 체인에서 발생
- 다른 체인의 recipient 정보 포함
- `sentAmount`만 존재 (`receivedAmount` 없음)

**Predicate 구조:**
```json
{
  "type": "BridgeDepositAction",
  "predicates": [
    {
      "name": "sender",
      "value_keyword": "0xabc..."  // 현재 체인 주소
    },
    {
      "name": "recipient",
      "value": "https://clairx.ai/BlockchainAccount/evm.137/0xdef..."  // 다른 체인 주소
    },
    {
      "name": "sentAmount",
      "value": {"type": "BigInt", "value": [100, 0, 0, 0, 0]}
    },
    {
      "name": "bridgedNetwork",
      "value_keyword": "evm.137"  // Target chain
    }
  ]
}
```

**Entity ID 예시:**
```
https://clairx.ai/BridgeDepositAction/evm.1/{txHash}/0/-1
```

### Withdraw (Target Chain)

**특징:**
- 타겟 체인에서 발생
- 브리지 네트워크에서 온 sender 정보 포함
- `receivedAmount`만 존재 (`sentAmount` 없음)

**Predicate 구조:**
```json
{
  "type": "BridgeWithdrawAction",
  "predicates": [
    {
      "name": "sender",
      "value": "https://clairx.ai/BlockchainAccount/bridged.allbridge.evm.1/0xabc..."
    },
    {
      "name": "recipient",
      "value_keyword": "0xdef..."  // 현재 체인 주소
    },
    {
      "name": "receivedAmount",
      "value": {"type": "BigInt", "value": [99, 0, 0, 0, 0]}
    },
    {
      "name": "bridgedNetwork",
      "value_keyword": "evm.1"  // Source chain
    }
  ]
}
```

**Entity ID 예시:**
```
https://clairx.ai/BridgeWithdrawAction/evm.137/{txHash}/-1/5
```

## Special Network Formats

### bridged.{protocol}.{chainId}
브리지 프로토콜의 내부 체인 ID

**형식:**
```
bridged.{protocol}.{bridgeChainId}
```

**예시:**
- `bridged.allbridge.evm.1`: Allbridge를 통한 Ethereum
- `bridged.allbridge.evm.137`: Allbridge를 통한 Polygon
- `bridged.hop.evm.42161`: Hop Protocol을 통한 Arbitrum

**의미:**
- 브리지 내부에서 사용하는 네트워크 식별자
- 실제 체인과 다를 수 있음 (브리지마다 고유한 매핑)

### .unknown/.unknown
알 수 없는 소스 체인

**사용 사례:**
- 브리지 프로토콜 정보가 불충분한 경우
- 온톨로지에 등록되지 않은 브리지
- 매핑 정보 부족

**예시:**
```
https://clairx.ai/BlockchainAccount/.unknown/.unknown/0xabc...
```

### .solana/{address}
Cross-ecosystem 브리지 (Solana 등)

**사용 사례:**
- EVM ↔ Solana 브리지
- 다른 생태계와의 브리지

**예시:**
```
https://clairx.ai/BlockchainAccount/.solana/SolanaAddressHere.../
```

**지원 브리지:**
- Wormhole (EVM ↔ Solana)
- Allbridge (Multi-chain)

## 브리지 프로토콜 정의

### Elasticsearch: bridge_protocol

```json
{
  "id": "https://clairx.ai/BridgeProtocol/allbridge",
  "type": "BridgeProtocol",
  "predicates": [
    {
      "name": "protocolName",
      "value": "Allbridge"
    },
    {
      "name": "supportedChains",
      "value": ["evm.1", "evm.137", "evm.56", ".solana"]
    },
    {
      "name": "depositContract",
      "value_keyword": "0xbridge..."
    }
  ]
}
```

## AutoTrace에서 브리지 처리

### 1. Deposit 감지
```kotlin
if (action is BridgeDepositAction) {
    // 1. CrossChainTraceRequest 생성
    val crossChainRequest = CrossChainTraceRequest(
        sourceChain = currentNetwork,
        targetChain = action.bridgedNetwork,
        tokenSymbol = action.token.symbol,
        amount = action.sentAmount,
        timestamp = action.timestamp,
        sourceTransactionId = action.transactionId
    )

    // 2. 타겟 체인에서 Withdraw 검색
    val withdrawAction = searchWithdrawAction(crossChainRequest)

    // 3. 새로운 TraceTask 생성 (타겟 체인)
    if (withdrawAction != null) {
        createNewTraceTask(
            startingTransaction = withdrawAction.transactionId,
            network = targetNetwork,
            parentTaskId = currentTaskId
        )
    }
}
```

### 2. Withdraw 매칭 조건
```kotlin
fun matchWithdrawAction(
    deposit: BridgeDepositAction,
    withdraw: BridgeWithdrawAction
): Boolean {
    return withdraw.tokenSymbol == deposit.tokenSymbol &&
           withdraw.amount >= deposit.amount * 0.9 &&  // 90% 이상 일치
           withdraw.timestamp in (deposit.timestamp - 24h)..(deposit.timestamp + 24h) &&
           withdraw.recipient == deposit.recipient
}
```

## 브리지 패턴 예시

### Ethereum → Polygon (Allbridge)

**Ethereum (Source):**
```json
{
  "type": "BridgeDepositAction",
  "sender": "0xuser...",
  "recipient": "https://clairx.ai/BlockchainAccount/evm.137/0xuser...",
  "sentAmount": "100 USDT",
  "bridgedNetwork": "evm.137"
}
```

**Polygon (Target):**
```json
{
  "type": "BridgeWithdrawAction",
  "sender": "https://clairx.ai/BlockchainAccount/bridged.allbridge.evm.1/0xbridge...",
  "recipient": "0xuser...",
  "receivedAmount": "99.5 USDT",
  "bridgedNetwork": "evm.1"
}
```

### Ethereum → Solana (Wormhole)

**Ethereum (Source):**
```json
{
  "type": "BridgeDepositAction",
  "sender": "0xuser...",
  "recipient": "https://clairx.ai/BlockchainAccount/.solana/SolanaAddress.../",
  "sentAmount": "1 ETH",
  "bridgedNetwork": ".solana"
}
```

**Solana (Target):**
```json
{
  "type": "BridgeWithdrawAction",
  "sender": "https://clairx.ai/BlockchainAccount/bridged.wormhole.evm.1/...",
  "recipient": "SolanaAddress...",
  "receivedAmount": "0.995 ETH",
  "bridgedNetwork": "evm.1"
}
```

## 데이터 흐름

```
User (Ethereum)
    ↓
Deposit to Bridge Contract
    ↓
BridgeDepositAction (Elasticsearch)
    ↓
AutoTrace detects bridge
    ↓
Search for matching WithdrawAction (Polygon)
    ↓
Create new TraceTask on Polygon
    ↓
Continue tracing on Polygon
```

## 코드 위치

**브리지 처리:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/service/CrossChainBridgeHandler.kt`

**브리지 감지:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/detector/BridgePatternDetector.kt`

## 다음 단계

- AutoTrace에서 브리지 처리 전체 플로우를 확인하려면 → [AutoTrace Execution Flow](../investigation/autotrace/execution-flow.md)
- Bridged network ID 형식 (`bridged.{protocol}.{chainId}`)을 이해하려면 → [Entity ID System](../domain/entity-id-system.md)
- 토큰 식별 패턴을 확인하려면 → [Token Identification](./token-identification.md)
- AutoTrace 시스템 전체 개요가 필요하면 → [AutoTrace](../investigation/autotrace/autotrace.md)
