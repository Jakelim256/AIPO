---
title: BTC UTXO 온톨로지 구조 분석
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
triggers:
  - "Bitcoin UTXO 온톨로지 구조 이해할 때"
  - "UTXOMoveAction 스키마 확인할 때"
  - "UTXO 트랜잭션 ES 데이터 구조 파악할 때"
related:
  - "./PRD/bitcoin-integration-prd.md"
---

## TL;DR

- **UTXOMoveAction**: 트랜잭션 레벨 집계 (N input → M output 관계)
- **URI 패턴**: `https://clairx.ai/UTXOMoveAction/.bitcoin/{block_height}/{tx_index}`
- **핵심 필드**: sentAmount(input 합계), receivedAmount(output 합계), fee
# BTC UTXO 온톨로지 구조 분석

## 1. UTXOMoveAction (트랜잭션 레벨)

### 역할
- **Bitcoin 트랜잭션 전체 구조**를 표현
- N개의 input UTXO → M개의 output UTXO 관계를 집계 정보로 표현
- 트랜잭션 수수료 및 송수신 금액 통계 포함

### URI 패턴
```
https://clairx.ai/UTXOMoveAction/.bitcoin/{block_height}/{transaction_index}
```

### 주요 속성
```turtle
<https://clairx.ai/UTXOMoveAction/.bitcoin/850000/5> a clair:UTXOMoveAction ;
    # 트랜잭션 ID
    clair:transactionId "a1b2c3d4..."^^xsd:keyword ;
    
    # 블록 정보
    clair:blockNumber "850000"^^xsd:integer ;
    clair:blockTimestamp "2024-06-01T12:00:00Z"^^xsd:dateTime ;
    
    # 트랜잭션 인덱스
    clair:transactionIndex "5"^^xsd:integer ;
    
    # 수수료
    clair:fee [
        schema:value "50000"^^xsd:biginteger ;  # satoshi
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "30.5"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] ;
    
    # 송신 금액 집계 (input UTXO들의 합계)
    clair:sentAmount [
        schema:value "180050000"^^xsd:biginteger ;  # 총 input 금액
        clair:UTXOCount "3"^^xsd:integer ;  # input UTXO 개수
        clair:numberOfAccounts "2"^^xsd:integer ;  # 고유 송신 주소 수
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "108030.0"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] ;
    
    # 수신 금액 집계 (output UTXO들의 합계)
    clair:receivedAmount [
        schema:value "180000000"^^xsd:biginteger ;  # 총 output 금액
        clair:UTXOCount "4"^^xsd:integer ;  # output UTXO 개수
        clair:numberOfAccounts "3"^^xsd:integer ;  # 고유 수신 주소 수
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "108000.0"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] .
```

### 용도
- **N-to-M 트랜잭션 타입 판별** (UTXOCount와 numberOfAccounts 활용)
- **CoinJoin 등 특수 패턴 감지**
- **트랜잭션 규모 및 복잡도 파악**

---

## 2. UTXORecord (개별 UTXO)

### 역할
- **개별 UTXO(Unspent Transaction Output)** 정보
- 각 UTXO의 소유자, 금액, 스크립트 정보
- UTXO의 생명주기 추적 (생성 시점)

### URI 패턴
```
https://clairx.ai/UTXORecord/.bitcoin/{block_height}/{transaction_index}/{vout_index}
```

### 주요 속성
```turtle
<https://clairx.ai/UTXORecord/.bitcoin/850000/5/0> a clair:UTXORecord ;
    # UTXO 고유 식별자
    schema:identifier ".../UTXORecord/.bitcoin/850000/5/0"^^xsd:keyword ;
    
    # 생성한 트랜잭션 정보
    clair:transactionId "a1b2c3d4..."^^xsd:keyword ;
    clair:transactionIndex "5"^^xsd:integer ;
    
    # Output 인덱스 (vout)
    clair:voutIndex "0"^^xsd:integer ;
    
    # 소유자 주소
    clair:owner <https://clairx.ai/BlockchainAccount/.bitcoin/bc1q_upbit_address> ;
    
    # 블록 정보
    clair:blockNumber "850000"^^xsd:integer ;
    clair:blockTimestamp "2024-06-01T12:00:00Z"^^xsd:dateTime ;
    
    # 스크립트 (잠금 조건)
    clair:scriptPubKey "0014abcd..."^^xsd:keyword ;
    
    # UTXO 금액
    clair:sentAmount [
        schema:value "180000000"^^xsd:biginteger ;  # 1.8 BTC in satoshi
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "108000.0"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] .
```

### 용도
- **UTXO 소유권 추적**
- **미사용 UTXO 관리**
- **잔액 계산** (특정 주소의 모든 UTXO 합계)

---

## 3. SpentUTXORecord (소비된 UTXO)

### 역할
- **소비된 UTXO** 정보 기록
- 원본 UTXO와 소비 트랜잭션 간 연결
- UTXO 생명주기의 종료 시점 추적

### URI 패턴
```
https://clairx.ai/SpentUTXORecord/.bitcoin/{original_block_height}/{original_tx_index}/{vout_index}
```

### 주요 속성
```turtle
<https://clairx.ai/SpentUTXORecord/.bitcoin/849990/10/0> a clair:SpentUTXORecord ;
    # 고유 식별자
    schema:identifier ".../SpentUTXORecord/.bitcoin/849990/10/0"^^xsd:keyword ;
    
    # 원본 UTXO 참조
    clair:outputUTXORecord <https://clairx.ai/UTXORecord/.bitcoin/849990/10/0> ;
    
    # 소유자 주소
    clair:owner <https://clairx.ai/BlockchainAccount/.bitcoin/bc1q_alice> ;
    
    # 소비된 블록 정보
    clair:blockNumber "850000"^^xsd:integer ;
    clair:blockTimestamp "2024-06-01T12:00:00Z"^^xsd:dateTime ;
    
    # 소비된 금액
    clair:sentAmount [
        schema:value "150000000"^^xsd:biginteger ;
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "90000.0"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] ;
    
    # 소비한 트랜잭션 정보
    clair:transactionId "b2c3d4e5..."^^xsd:keyword ;
    clair:vinIndex "0"^^xsd:integer ;
    clair:transactionIndex "5"^^xsd:integer .
```

### 용도
- **UTXO 체인 추적** (이전 UTXO → 현재 트랜잭션)
- **Double spending 방지 검증**
- **트랜잭션 input 상세 정보 제공**

---

## 4. AccountAssetMovementInTransaction (계정 관점)

### 역할
- **특정 주소 관점**에서 트랜잭션 참여 내역
- 한 트랜잭션에서 특정 주소가 보내거나 받은 금액
- Account 모델과의 호환성 제공

### URI 패턴
```
https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/{block}/{tx_index}/{address}/{vout_block}/{vout_tx}/{vout_index}
```

### 주요 속성
```turtle
<https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/850000/5/bc1q_alice/849990/10/0> 
    a clair:AccountAssetMovementInTransaction ;
    
    # 고유 식별자
    schema:identifier ".../850000/5/bc1q_alice/849990/10/0"^^xsd:keyword ;
    
    # 트랜잭션 ID
    clair:transactionId "a1b2c3d4..."^^xsd:keyword ;
    
    # 계정 주소 (address가 '-1'이 아닌 경우에만)
    clair:accountAddress "bc1q_alice"^^xsd:keyword ;
    
    # 블록 정보
    clair:blockNumber "850000"^^xsd:integer ;
    clair:blockTimestamp "2024-06-01T12:00:00Z"^^xsd:dateTime ;
    
    # 보낸 금액 (이 주소가 input으로 참여한 경우)
    clair:sentAmount [
        schema:value "150000000"^^xsd:biginteger ;  # 1.5 BTC
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "90000.0"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] ;
    
    # 받은 금액 (이 주소가 output으로 받은 경우 - 보통 change)
    clair:receivedAmount [
        schema:value "49950000"^^xsd:biginteger ;  # 0.4995 BTC (change)
        clair:asset <https://clairx.ai/NativeToken/.bitcoin> ;
        clair:fiatEquivalent [
            schema:value "29970.0"^^xsd:double ;
            schema:currency "USD"^^xsd:keyword
        ]
    ] .
```

### 용도
- **계정별 트랜잭션 히스토리 조회**
- **특정 주소의 입출금 내역 추적**
- **ETH와 유사한 UX 제공** (sender/recipient 관점)

---

## 5. BlockchainAccount (계정 정보)

### 역할
- **블록체인 주소** 엔티티 표현
- 주소와 네트워크 정보 관리
- 다른 온톨로지에서 참조되는 기본 엔티티

### URI 패턴
```
https://clairx.ai/BlockchainAccount/.bitcoin/{address}
```

### 주요 속성
```turtle
<https://clairx.ai/BlockchainAccount/.bitcoin/bc1q_alice> a clair:BlockchainAccount ;
    # 고유 식별자
    schema:identifier "https://clairx.ai/BlockchainAccount/.bitcoin/bc1q_alice"^^xsd:keyword ;
    
    # 계정 주소
    clair:accountAddress "bc1q_alice"^^xsd:keyword ;
    
    # 네트워크 정보
    clair:network <https://clairx.ai/BlockchainNetwork/.bitcoin> .
```

### 생성 조건
- `none`, `unknown`, `coinbase` 주소는 제외
- 유효한 비트코인 주소만 생성

### 용도
- **주소 기본 정보 관리**
- **네트워크별 주소 구분**
- **다른 온톨로지의 owner 참조 대상**

---

## 온톨로지 간 관계

### 데이터 흐름
```mermaid
graph TB
    TX[Bitcoin Transaction] --> UMA[UTXOMoveAction<br/>통계 정보]
    
    TX --> |input| SUR1[SpentUTXORecord #1]
    TX --> |input| SUR2[SpentUTXORecord #2]
    
    TX --> |output| UR3[UTXORecord #3]
    TX --> |output| UR4[UTXORecord #4]
    
    SUR1 --> |outputUTXORecord| UR1[UTXORecord #1<br/>이전 블록]
    SUR2 --> |outputUTXORecord| UR2[UTXORecord #2<br/>이전 블록]
    
    TX --> |Alice 관점| AAM1[AccountAssetMovement<br/>Alice]
    TX --> |Bob 관점| AAM2[AccountAssetMovement<br/>Bob]
    TX --> |Upbit 관점| AAM3[AccountAssetMovement<br/>Upbit]
    
    UR1 --> |owner| ACC1[BlockchainAccount<br/>Alice]
    UR2 --> |owner| ACC2[BlockchainAccount<br/>Bob]
    UR3 --> |owner| ACC3[BlockchainAccount<br/>Upbit]
    SUR1 --> |owner| ACC1
    SUR2 --> |owner| ACC2
    
    ACC1 --> |network| NET[BlockchainNetwork<br/>.bitcoin]
    ACC2 --> |network| NET
    ACC3 --> |network| NET
```

### 사용 시나리오별 선택

| 시나리오 | 사용 온톨로지 | 이유 |
|---------|------------|------|
| **Transaction 통계** | UTXOMoveAction | sentAmount/receivedAmount의 UTXOCount, numberOfAccounts 활용 |
| **N-to-M 트랜잭션 감지** | UTXOMoveAction | numberOfAccounts로 빠른 판별 |
| **UTXO 체인 추적** | SpentUTXORecord + UTXORecord | 소비된 UTXO와 생성된 UTXO 연결 |
| **알 수 없는 Address** | UTXORecord / SpentUTXORecord | address 없는 경우 UTXO 자체를 노드로 활용 |
| **주소별 거래 내역** | AccountAssetMovementInTransaction | 그래프 조회, 검색시에 계정/TX 관점 빠른 조회 |
| **주소 정보 조회** | BlockchainAccount | 네트워크별 주소 관리 |

---

## AutoTrace 구현 전략

### 1단계: 빠른 스캔 (AccountAssetMovementInTransaction)
```kotlin
// 특정 주소와 관련된 모든 트랜잭션 찾기
val movements = search("accountAddress = bc1q_alice")
val txIds = movements.map { it.transactionId }
```

### 2단계: 구조 분석 (UTXOMoveAction)
```kotlin
// 각 트랜잭션의 N-to-M 여부 판별
for (txId in txIds) {
    val utxoMove = getUTXOMoveAction(txId)
    
    // 통계 정보로 N-to-M 판별
    val isNtoM = utxoMove.sentAmount.numberOfAccounts > 1 && 
                  utxoMove.receivedAmount.numberOfAccounts > 1
    
    if (isNtoM) {
        // UTXO_MIXING으로 추적 중단
        stopTracking("N-to-M detected")
    }
}
```

### 3단계: UTXO 추적 (SpentUTXORecord + UTXORecord)
```kotlin
// 추적 가능한 경우, 현재 트랜잭션의 output UTXO들 찾기
val outputUTXOs = getUTXORecords(txId)

for (utxo in outputUTXOs) {
    val owner = utxo.owner  // 다음 추적할 주소
    
    // 이 UTXO가 나중에 소비되었는지 확인
    val spentRecord = findSpentUTXORecord(utxo.identifier)
    if (spentRecord != null) {
        // 소비한 트랜잭션으로 추적 계속
        trackTransaction(spentRecord.transactionId)
    }
}
```

---

## 핵심 차이점: ETH vs BTC

| 측면 | ETH (Account Model) | BTC (UTXO Model) |
|------|-------------------|------------------|
| **기본 단위** | Account Balance | Individual UTXO |
| **전송 표현** | TransferAction<br/>(sender → recipient) | UTXOMoveAction (통계)<br/>+ SpentUTXORecord/UTXORecord (상세) |
| **잔액 계산** | 계정별 단일 잔액 | 미사용 UTXO 합계 |
| **N-to-M** | 거의 없음 | 자주 발생 |
| **추적 복잡도** | 단순 (1:1 관계) | 복잡 (N:M 관계) |
| **Attribution** | 항상 가능 | N-to-M에서 불가능 |
| **소비 추적** | 불필요 | SpentUTXORecord로 관리 |
| **계정 엔티티** | 동일 (BlockchainAccount) | 동일 (BlockchainAccount) |

---

## 결론

BTC의 5가지 온톨로지는 **상호 보완적** 관계:

1. **UTXOMoveAction**: 트랜잭션 전체 통계 (빠른 분석)
2. **UTXORecord**: 생성된 UTXO 상태 (소유권과 금액)
3. **SpentUTXORecord**: 소비된 UTXO 정보 (체인 연결)
4. **AccountAssetMovementInTransaction**: 계정 관점 요약 (UX 최적화)
5. **BlockchainAccount**: 주소 기본 정보 (네트워크 구분)

AutoTrace 구현 시 **다섯 가지를 모두 활용**해야:
- 빠른 검색은 AccountAssetMovement로
- 트랜잭션 타입 판별은 UTXOMoveAction의 통계로
- UTXO 체인 추적은 SpentUTXORecord + UTXORecord로
- 주소별 히스토리는 AccountAssetMovement로
- 주소 정보는 BlockchainAccount로

이 설계는 UTXO 모델의 복잡성을 완전히 보존하면서도:
- 트랜잭션 레벨에서는 효율적인 통계 정보 제공
- UTXO 레벨에서는 완전한 추적 가능성 보장
- Account 모델에 익숙한 사용자에게 친숙한 인터페이스 제공
- 네트워크별 주소 관리 체계 구축

**균형잡힌 온톨로지 구조**입니다.
