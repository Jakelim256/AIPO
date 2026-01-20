---
title: FIFO Transaction Tracking Strategy
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# FIFO Transaction Tracking Strategy

## TL;DR

**FIFO (First-In-First-Out)** 기반 자금 추적 전략입니다.

- **선입선출 원칙**: 먼저 들어온 자금이 먼저 나감
- **Balance Tracking**: 유입 시 잔액 증가, 유출 시 잔액 감소
- **종료 조건**: 잔액 0 또는 **Stopping Point** 도달

## 기본 원칙

### 1. 선입선출 (First-In-First-Out)
계정에 들어온 자금 순서대로 나간 것으로 간주합니다.

**예시:**
```
계정 A에 자금 유입:
- 100 USDT (시간 T1)
- 500 USDT (시간 T2)
- 200 USDT (시간 T3)

계정 A에서 300 USDT 유출 (시간 T4):
→ 100 USDT (T1 자금 전체) + 200 USDT (T2 자금 일부)
```

### 2. Balance Tracking
각 계정의 잔액을 실시간으로 추적합니다:
- 유입 트랜잭션: 잔액 증가
- 유출 트랜잭션: 잔액 감소
- 잔액이 0이 되면 해당 계정의 추적 종료

### 3. Partial Tracking (부분 추적)
전체 금액이 아닌 일부만 추적하는 경우를 지원합니다.

**예시:**
```
추적 대상: 1000 USDT

트랜잭션 발생:
1. 300 USDT → 300 USDT 추적 (잔여: 700)
2. 8000 USDT → 700 USDT만 추적 (잔여: 0, 추적 종료)
3. 400 USDT → 추적하지 않음
4. 200 USDT → 추적하지 않음
```

## 특수 케이스 처리

### 1. DEX Swap
DEX에서 토큰 스왑이 발생하면:
- Input token 추적 종료
- Output token으로 새로운 추적 시작
- `TradeAction`으로 분류

**예시:**
```
1000 USDT → DEX → 0.5 ETH
- USDT 추적 종료
- 0.5 ETH 추적 시작
```

### 2. WETH Wrapping/Unwrapping
ETH ↔ WETH 변환 시:
- 동일한 자산으로 간주
- 추적 계속 진행

**예시:**
```
1 ETH → WETH Contract → 1 WETH
- 금액 변화 없이 추적 계속
```

### 3. Bridge
크로스체인 브리지 발생 시:
- 소스 체인 추적 종료
- 타겟 체인에 새로운 추적 태스크 생성
- `CrossChainTraceRequest` 생성

**예시:**
```
Ethereum: 100 USDT → Allbridge
           ↓
Polygon:   99 USDT 도착 (새로운 TraceTask)
```

### 4. Mixer
믹서 진입 시:
- 믹서 진입 트랜잭션까지 추적
- 믹서에서 나가는 트랜잭션은 추적하지 않음
- `StoppingPoint`로 마킹

## FundMovement 데이터 구조

```kotlin
data class FundMovement(
    val transactionId: String,
    val sender: String,
    val recipient: String,
    val amount: BigDecimal,
    val partialAmount: BigDecimal?,  // 부분 추적 시
    val depth: Int,
    val parentTransactionId: String?,
    val sequence: Int
)
```

## 처리 순서

1. **계정 잔액 조회**: 현재 계정의 추적 가능 잔액 확인
2. **트랜잭션 정렬**: Block number, transaction index 기준 정렬
3. **FIFO 적용**: 시간 순서대로 트랜잭션 처리
4. **잔액 업데이트**: 각 트랜잭션 처리 후 잔액 갱신
5. **추적 종료 조건 확인**: 잔액 0 또는 StoppingPoint 도달

## 코드 위치

**FIFO 구현:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/domain/FifoBalanceTracker.kt`

**관련 서비스:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/service/FundMovementService.kt`

## 다음 단계

- FIFO가 적용되는 전체 플로우를 보려면 → [execution-flow.md](./execution-flow.md)
- 추적 종료 조건을 확인하려면 → [stopping-points.md](./stopping-points.md)
- FIFO 온톨로지 스키마가 필요하다면 → [fifo.md](../../domain/ontology/schemas/blockchain-entities/fifo.md)
