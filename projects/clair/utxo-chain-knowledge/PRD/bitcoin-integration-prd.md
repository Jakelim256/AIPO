---
title: Bitcoin Integration PRD (Updated)
akb_type: node
status: active
tags:
  - "type/spec"
  - "domain/blockchain"
triggers:
  - "Bitcoin 통합 PRD 확인할 때"
  - "UTXO → Transfer 추상화 설계 볼 때"
  - "Bitcoin AutoTrace 요구사항 파악할 때"
related:
  - "../UTXO-ontology-knowledge.md"
---

## TL;DR

- **목표**: UTXO 개념 없이 EVM처럼 From/To 구조로 추상화
- **이중 구조**: UTXOMoveAction(전체 요약) + AccountAssetMovementInTransaction(주소별 상세)
- **비례배분**: 저장하지 않고 UI에서 실시간 계산, Change address 미구분
# Bitcoin Integration PRD (Updated)

> UTXO기반 자금전송을 시각화하고, 자동추적방법을 적용한다 (BTC, Doge)

## 1. 문제인식 및 해결 전략

### UTXO구조의 Transfer 추적 어려움
- UTXO구조로 Input 주소들, Output 주소들 간 정확히 어떤 주소로 이동했는지 파악이 어려움
- 전체 input 금액 및 주소, 전체 output금액 및 주소만 보여줄 뿐이지, Input주소 → Output주소 이동을 정확히 매핑할 수 없음
- Change address(잔돈 주소) 식별이 대부분의 경우 불가능

### 핵심 해결 전략: UTXO 추상화
- **목표: 사용자가 UTXO 개념을 몰라도 되도록 From/To 구조로 추상화**
- 기존 EVM 체인과 동일한 Transfer 개념 유지
- From 주소들과 To 주소들을 분리하여 독립적으로 표시
- 불확실성은 비례배분(Pari Passu) 방식으로 UI에서만 표시 (저장하지 않음)
- Change address는 구분하지 않고 모든 output을 일반 전송으로 처리

### 구현 방향
- **Transfer 형식 유지**: EVM과 동일한 Transfer Action으로 표현
- **이중 구조**: UTXOMoveAction(전체 요약) + AccountAssetMovementInTransaction(세부 내역)
- **From/To 분리 표시**: 직접 연결 대신 각각 독립적으로 나열
- **비례배분**: 저장하지 않고 UI에서 실시간 계산
- **UI 일관성**: 검색결과, 상세패널 등 모든 UI에서 EVM과 유사한 경험 제공

## 2. 데이터 구조 및 저장 방식

### 2-1. UTXO → Transfer Action 변환 구조

#### 계층 구조
```
Bitcoin Transaction
    ↓
UTXOMoveAction (트랜잭션 전체 통계)
    ↓
AccountAssetMovementInTransaction × N개 (각 주소별 실제 이동)
```

#### UTXOMoveAction (트랜잭션 레벨)
- **역할**: Bitcoin 트랜잭션 전체를 하나의 Transfer Action으로 표현
- **저장 위치**: `bitcoin_mainnet_utxo_move_action` 인덱스
- **주요 필드**:
  ```json
  {
    "transactionId": "a1b2c3d4...",
    "blockNumber": 850000,
    "sentAmount": {
      "value": 180050000,        // 총 input 금액 (satoshi)
      "UTXOCount": 3,            // input UTXO 개수
      "numberOfAccounts": 2      // 고유 송신 주소 수 (N-to-M 판별용)
    },
    "receivedAmount": {
      "value": 180000000,        // 총 output 금액 (satoshi)
      "UTXOCount": 4,            // output UTXO 개수
      "numberOfAccounts": 3      // 고유 수신 주소 수 (N-to-M 판별용)
    },
    "fee": 50000                // 수수료 (satoshi)
  }
  ```

#### AccountAssetMovementInTransaction (주소별 세부)
- **역할**: EVM의 internal transaction/eventlog와 유사, 각 주소 관점의 실제 transfer
- **저장 위치**: `bitcoin_mainnet_account_asset_movement` 인덱스
- **주요 필드**:
  ```json
  {
    "transactionId": "a1b2c3d4...",
    "accountAddress": "bc1q_alice",
    "sentAmount": 150000000,      // 이 주소가 보낸 금액
    "receivedAmount": 49950000    // 이 주소가 받은 금액 (change 포함)
  }
  ```

### 2-2. N-to-M 트랜잭션 타입 판별

```kotlin
// UTXOMoveAction에서 트랜잭션 타입 판별
fun getTransactionType(utxoMove: UTXOMoveAction): String {
    val inputAccounts = utxoMove.sentAmount.numberOfAccounts
    val outputAccounts = utxoMove.receivedAmount.numberOfAccounts
    
    return when {
        inputAccounts == 1 && outputAccounts == 1 -> "1-to-1"
        inputAccounts == 1 && outputAccounts > 1 -> "1-to-N"
        inputAccounts > 1 && outputAccounts == 1 -> "N-to-1"
        inputAccounts > 1 && outputAccounts > 1 -> "N-to-M"
        else -> "UNKNOWN"
    }
}
```

### 2-3. Change Address 처리 방침
- **식별 불가능**: 대부분의 경우 change address 구분 불가
- **처리 방법**: 모든 output을 일반 전송으로 동일하게 처리
- **예외 케이스**:
    - 동일 주소로 되돌아오는 경우 → 여전히 일반 전송으로 표시
    - HD 지갑 패턴 → 분석하지 않음

## 3. 정책 및 화면 설계

### 3-1. 검색결과

> **핵심 원칙: UTXO 복잡성을 숨기고 EVM과 동일한 사용자 경험 제공**
> - 사용자는 UTXO 개념을 알 필요 없이 From/To Transfer로 이해
> - 비트코인도 기존 EVM의 Transfer Action 형식으로 표현
> - From과 To를 독립적으로 표시하여 불확실성 문제 해결

#### 주소 및 Tx로 검색

1. **주소 개요 및 필터 영역**
    - 핵심 변경사항
        - 비트코인 심볼 적용
        - EOA 대신 `Address` 라벨 삽입 (※ 이는 그래프 영역에서도 일괄 적용 필요)

2. **검색결과 테이블 영역 (Transfer Action으로 표현)**
    - **접었을 때**: UTXOMoveAction 정보 표시
    - **펼쳤을 때**: AccountAssetMovementInTransaction 목록 표시

   **접었을 때의 칼럼정보 (UTXOMoveAction 요약)**
3. 
   | 칼럼명 | 정의 | 예시 |
   | --- | --- | --- |
   | From | From address의 개수 | 284 Addresses |
   | Time(UTC) / Block | Transfer 발생 시간 | 2025-08-24 16:56:23 / 123,456 |
   | Amount / Token | Transfer 총 금액 | 0.234 BTC |
   | Value | Transfer 총 USD 가치 | $20.12345K |
   | To | To address의 개수 | 2 Addresses |
   | Tx hash | 트랜잭션 아이디 | c6ebd4a21…4c051c16aab |

   **펼쳤을 때의 칼럼 정보 (AccountAssetMovement 실제 내역)**
4. 
   | 칼럼명 | 정의 | 예시 |
   | --- | --- | --- |
   | From | 각 From address (실제 input) | bc123…123 |
   | Amount / Token | 각 From address의 실제 금액 | 0.0234 BTC |
   | Trace 버튼 (From 주소별) | 각 From address를 시작으로 추적 | → |
   | Trace 버튼 (To 주소별) | 각 To address를 목적지로 추적 | ← |
   | To | 각 To address (실제 output) | bc456…456 |
   | Amount / Token | 각 To address의 실제 금액 | 0.0234 BTC |

   **중요**:
    - From과 To는 직접 연결이 아닌 독립적 목록으로 표시
    - **비례배분 정보는 표시하지 않음** (실제 발생한 transfer만 표시)
    - Change address도 일반 output으로 표시

3. **같은 주소는 합쳐서 하나의 row로 보여준다**
    - 가령, bc123이라는 한 tx안에 From address 사이드에 3개가 있는 경우, 이를 합쳐서 하나의 주소 bc123으로 보여준다. (금액은 합산)

### 3-2. Trace Map

> **핵심: UTXO를 Transfer Action으로 추상화하여 EVM과 동일한 추적 경험 제공**
> - N-to-M 트랜잭션은 그래프에서 제외하고 추적 중단
> - 비례배분은 엣지 호버 모달에서만 실시간 계산하여 표시

#### 트랜잭션 타입별 처리

- Type1: 1 → 1 (일반적인 전송) - 정상 추적
- Type2: 1 → N (한 주소에서 여러 주소로) - 모든 output 추적
- Type3: N → 1 (여러 주소에서 한 주소로) - 정상 추적
- Type4: N → M (여러 주소에서 여러 주소로) - **추적 중단**

### 비트코인 노드 및 엣지 표현 방식

**노드**
- 이더리움과 큰 차이 없음
- 라벨: EOA → `Address` 로 교체
- 네트워크: 각 체인별 노출 (비트코인, 도지코인 등)

**엣지 (중요 변경)**
- **엣지는 address-to-address 레벨에서 모든 트랜잭션 집계**
- **호버 모달에서 각 트랜잭션별 비례배분(Pari Passu) 비율 표시**

#### 엣지 호버 모달 상세
```
┌─────────────────────────────────────────┐
│ 2025-02-28 18:22:39 ~ 2025-03-31 08:23:53│
│ $130,279,031    3 Txs                    │
│                                           │
│ Tx1   4 BTC        40%                   │
│ Tx2   2 BTC        10%                   │
│ Tx3   3 BTC        75%                   │
│                                           │
│ BTC ▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬▬             │
└─────────────────────────────────────────┘
```

- A → B로 이동한 여러 트랜잭션에 대한 비례배분 비율 각각 명시
- 엣지 호버 모달에 각 tx별로 보낸 amount와 기여도(백분율) 노출
- **비례배분은 실시간 계산** (저장하지 않음)

### 3-3. Node 상세 패널

- 조회한 대상 주소의 In/Out transfer 흐름에 대한 추이를 라인차트로 노출
- 파이차트 제거 (UTXO에서는 송신자 특정 불가)
- 조회한 대상 주소의 이전 Transaction 목록 표시
- AccountAssetMovementInTransaction 기반으로 실제 발생한 transfer만 표시

### 3-4. Edge 상세 패널

- **기존 이더리움/트론 대비 추가되는 데이터**
    - In/Out 칼럼: Input, Output 주소 개수 (예: 4:10)
    - 툴팁: "해당 Transaction의 Input 주소 수와 Output 주소 수를 표시합니다."
- **기존 대비 삭제되는 것**
    - 두 주소간의 Aggregation 데이터 (UTXO에서는 의미 없음)

### 3-5. Auto trace 수행 및 결과

#### Auto trace 시작 시 설정 정보

비트코인의 경우 특별한 설정 추가:

- **Title**: Maximum distribution targets
- **Description**: N-to-M 트랜잭션 수동 선택 시 추적할 최대 주소 수
- **Default**: 5개
- **Note**: N-to-M은 자동 추적 중단되며, 수동 선택 시에만 적용

#### Auto trace 결과 화면

- Remaining Accounts 테이블에 네트워크 정보 추가
- N-to-M으로 중단된 경우 "UTXO_MIXING" 사유 표시

## 4. 기술적 구현 방향

### UTXO 트랜잭션 타입별 추적 전략

#### 1-to-1 Transfer (Single Transfer)
✅ 추적: 확실히 가능
- Owner address 확인 가능
- 송신자 → 수신자 명확
- Attribution 100% 확실

#### 1-to-N Transfer (단일 송신자, 다중 수신자)
✅ 추적: 확실히 가능
- 한 명이 여러 곳에 분배
- 모든 output이 같은 송신자로부터
- Attribution 100% 확실
- Change address 구분 없이 모든 output 추적

#### N-to-1 Transfer (다중 송신자, 단일 수신자)
✅ 추적: 확실히 가능
- 여러 input이 하나의 수신자에게
- 모든 송신자가 동일한 수신자에게 전송
- Attribution 100% 확실

#### N-to-M Transfer (다중 송신자, 다중 수신자)
⚠️ 추적: 불가능 (자동 추적 중단)
- Attribution 불가능
- 기여 가능성 = (input 금액 / 전체 input) × 100
- **UI에서만 비례배분 표시** (저장하지 않음)

예시:
```
Inputs:                    Outputs:
Alice: 1.5 BTC (30%) ┐    ┌→ Upbit: 1.8 BTC
Bob: 1.0 BTC (20%)   ├────┤→ Unknown: 1.5 BTC  
Charlie: 1.2 BTC (24%)├────┘→ Unknown: 1.7 BTC
Dave: 0.8 BTC (16%)  │
Eve: 0.5 BTC (10%)   ┘

각 input → Upbit 기여 가능성:
- Alice → Upbit: 30% 가능성 (UI 표시용)
- Eve → Upbit: 10% 가능성 (UI 표시용)
```

### AutoTrace UTXO 추적 방법론

**자동 추적 정책**:

1. **확실한 케이스만 자동 추적**
    - ✅ **1-to-1**: 계속 추적
    - ✅ **1-to-N**: 모든 output 추적 (change 구분 없이)
    - ✅ **N-to-1**: 단일 수신자 추적
    - ⛔ **N-to-M**: 추적 중단 (UTXO_MIXING)

2. **N-to-M 트랜잭션 처리**
   ```kotlin
   // UTXOMoveAction에서 N-to-M 감지
   if (sentAmount.numberOfAccounts > 1 && receivedAmount.numberOfAccounts > 1) {
       stopTracking("UTXO_MIXING")
       // 비례배분은 저장하지 않음
       // UI에서 필요시 실시간 계산
   }
   ```

3. **추적 중단점 (Stopping Points)**
    - **CEX**: 거래소 입금 감지
    - **MIXER**: CoinJoin 패턴 감지
    - **UTXO_MIXING**: N-to-M 트랜잭션 (신규)
    - **HIGH_FREQUENCY**: 과도한 트랜잭션

4. **수동 추적 재개 옵션**
   ```
   N-to-M 중단 후 사용자 선택:
   1. 특정 output 주소 선택
   2. 해당 주소부터 추적 재개
   3. 비례배분은 참고용으로만 표시
   ```

### 엣지 표현 전략

**기본 원칙**:
- 실제 발생한 transfer만 저장
- 비례배분은 UI에서 실시간 계산

#### 추적 가능한 케이스 (1-to-1, 1-to-N, N-to-1)
```
엣지 표현: 1.5 BTC (실제 전송량)
스타일: 실선, 명확한 색상
데이터: AccountAssetMovementInTransaction 기반
```

#### 추적 불가능한 케이스 (N-to-M)
```
그래프에 표시하지 않음 (추적 중단)
호버 모달에서만 비례배분 참고 정보 제공
```

### 비례배분 계산 (UI 전용)

```kotlin
// UI에서 실시간 계산 (저장하지 않음)
fun calculatePariPassu(
    utxoMove: UTXOMoveAction,
    movements: List<AccountAssetMovementInTransaction>
): Map<String, Double> {
    val totalInput = utxoMove.sentAmount.value
    
    return movements
        .filter { it.sentAmount > 0 }
        .associate { movement ->
            movement.accountAddress to (movement.sentAmount.toDouble() / totalInput * 100)
        }
}
```

### CoinJoin 및 특수 패턴 감지

**CoinJoin 감지 조건**:
- 동일 금액 output이 3개 이상
- Input이 5개 이상
- 추적 중단 (MIXER로 분류)

**대량 트랜잭션 처리**:
- 100+ inputs/outputs → 요약 표시
- 추적 중단 (HIGH_FREQUENCY)

## 5. UI/UX 설계

### 트랜잭션 타입별 엣지 표현

1. **추적 가능한 케이스 (1-to-1, 1-to-N, N-to-1)**
   ```
   일반 상태: Alice → Bob: 1.5 BTC
   호버 동작: 개별 엣지만 하이라이트
   호버 정보: AccountAssetMovement 기반 실제 전송 정보
   ```

2. **추적 불가능한 케이스 (N-to-M)**
   ```
   그래프: 표시하지 않음 (추적 중단점)
   
   중단점 노드 호버 시:
   - "N-to-M 트랜잭션으로 추적 중단"
   - "수동으로 특정 주소 선택 가능"
   - 비례배분 참고 정보 (실시간 계산)
   ```

### 시각적 구분
- **확실한 엣지**: 실선, 실제 전송량 표시
- **N-to-M 중단점**: 특별한 노드 아이콘으로 표시
- **Change address**: 구분 없이 일반 output으로 표시

### 증빙 표현 방식

| 표현 | 의미 | 사용 예시 |
| --- | --- | --- |
| **"X BTC 수신 확인"** | AccountAssetMovement 기반 실제 수신 | Upbit이 1.8 BTC 수신 |
| **"트랜잭션 참여"** | UTXOMoveAction에 포함됨 | 해당 트랜잭션에 참여 |
| **"비례배분 참고"** | UI 계산값 (저장 안됨) | 30% 기여 가능성 (참고용) |

## 6. 데이터 흐름 및 처리

### 데이터 처리 플로우

```
1. 블록체인 원본 데이터
   ↓
2. UTXO 파싱 및 온톨로지 생성
   - UTXOMoveAction 생성 (전체 통계)
   - UTXORecord 생성 (각 UTXO)
   - SpentUTXORecord 생성 (소비된 UTXO)
   - AccountAssetMovementInTransaction 생성 (실제 transfer)
   ↓
3. Elasticsearch 인덱싱
   - bitcoin_mainnet_utxo_move_action
   - bitcoin_mainnet_account_asset_movement
   - bitcoin_mainnet_utxo_record
   - bitcoin_mainnet_spent_utxo_record
   ↓
4. API 조회 시 (BE는 이것만)
   - 검색: AccountAssetMovement 기반
   - 통계: UTXOMoveAction 활용
   - N-to-M 판별: numberOfAccounts 확인
   ↓
5. UI 표시
   - 실제 transfer만 표시
   - 비례배분은 실시간 계산
   - Change는 일반 output으로 표시
```

### API 응답 구조

#### 트랜잭션 조회
```json
{
  "transaction": {
    "id": "a1b2c3d4...",
    "type": "N-to-M",  // UTXOMoveAction 기반 판별
    "summary": {
      "totalInput": 5000000000,
      "totalOutput": 4999950000,
      "fee": 50000,
      "inputAddresses": 3,
      "outputAddresses": 5
    },
    "movements": [  // AccountAssetMovementInTransaction
      {
        "address": "bc1q_alice",
        "sent": 1500000000,
        "received": 0
      },
      {
        "address": "bc1q_upbit",
        "sent": 0,
        "received": 1800000000
      }
    ]
  }
}
```

#### AutoTrace 중단 응답
```json
{
  "traceStatus": "STOPPED",
  "reason": "UTXO_MIXING",
  "details": {
    "transactionId": "a1b2c3d4...",
    "type": "N-to-M",
    "message": "N-to-M 트랜잭션으로 자동 추적 중단",
    "possibleOutputs": [
      {"address": "bc1q_upbit", "amount": 1800000000},
      {"address": "bc1q_unknown1", "amount": 1500000000}
    ]
  }
}
```

## 7. 구현 체크리스트

### 백엔드
- [x] UTXO 온톨로지 정의 (UTXOMoveAction, AccountAssetMovement 등)
- [ ] N-to-M 트랜잭션 타입 판별 로직
- [ ] AutoTrace에서 N-to-M 중단 처리
- [ ] Change address는 구분하지 않고 일반 output 처리
- [ ] 비례배분 계산 API (UI 전용, 저장 안함)

### 프론트엔드
- [ ] 검색결과 테이블 접기/펼치기 (UTXOMoveAction ↔ AccountAssetMovement)
- [ ] 엣지 호버 모달에 트랜잭션별 비례배분 표시
- [ ] N-to-M 중단점 특별 표시
- [ ] Change address 일반 output으로 표시
- [ ] AutoTrace 설정에 N-to-M 관련 옵션 추가

### 데이터
- [ ] Elasticsearch 인덱스 생성
- [ ] 기존 비트코인 데이터 마이그레이션
- [ ] 실시간 인덱싱 파이프라인 구축
    - 실시간 비례배분 계산 최적화
