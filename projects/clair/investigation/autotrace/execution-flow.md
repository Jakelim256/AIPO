---
title: AutoTrace Execution Flow
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/investigation"
---
# AutoTrace Execution Flow

## TL;DR

AutoTrace 시스템의 전체 실행 흐름입니다.

- **Queue System**: TransactionGroupQueue + Priority 기반 (Block number 정렬)
- **실행 흐름**: 시작 TX → Queue 추가 → 처리 → 다음 TX 탐색 → 반복
- **종료 조건**: Stopping Point 도달 or 잔액 0

AutoTrace 시스템의 전체 실행 흐름과 아키텍처를 설명합니다.

## 1. Queue System Architecture

### TransactionGroupQueue
**역할**: 처리할 트랜잭션들을 우선순위에 따라 관리

**특징:**
- Priority Queue 구조
- Block number 기준 정렬 (오래된 블록 먼저 처리)
- FIFO 전략과 연계

### TransactionNode
**역할**: 큐에 들어가는 개별 트랜잭션 정보

**구성 요소:**
```kotlin
data class TransactionNode(
    val transactionId: String,
    val depth: Int,
    val parentTransactionId: String?,
    val partialAmount: BigDecimal?,
    val blockNumber: Long,
    val timestamp: Long
)
```

### Batch Processing
- 기본 배치 크기: 10 transactions
- 한 번에 여러 트랜잭션을 묶어서 처리
- Elasticsearch 쿼리 최적화

## 2. Execution Flow

### Step 1: Initialization (초기화)
1. 사용자가 시작 트랜잭션 지정
2. Elasticsearch에서 트랜잭션 조회
3. 모든 Action들을 TransactionGroup으로 구성
4. 큐에 첫 번째 노드 추가

```
User Input: txHash, network, amount
    ↓
Query Elasticsearch
    ↓
Create TransactionGroup
    ↓
Add to Queue (depth=0)
```

### Step 2: Queue Processing (큐 처리)
1. 큐에서 TransactionNode 꺼내기 (poll)
2. Elasticsearch에서 해당 트랜잭션의 모든 Action 조회
3. TransactionGroup 생성
4. Action별로 처리

```kotlin
while (queue.isNotEmpty() && !stoppingCondition) {
    val node = queue.poll()
    val txGroup = fetchTransactionGroup(node.transactionId)
    processTransactionGroup(txGroup, node)
}
```

### Step 3: Action Processing (액션 처리)
각 TransactionGroup의 Action들을 처리:

**일반 TransferAction:**
- FIFO 잔액 확인
- Partial amount 계산
- Recipient 계정의 트랜잭션을 큐에 추가

**DEX_SWAP:**
- Input token 추적 종료
- Output token으로 새로운 추적 시작
- TradeAction으로 분류

**BRIDGE:**
- BridgeDepositAction 감지
- CrossChainTraceRequest 생성
- 타겟 체인에 새로운 TraceTask 생성

**MIXER:**
- 믹서 진입 트랜잭션까지만 추적
- Outgoing transactions 제거
- StoppingPoint 마킹

**WETH_WRAP:**
- ETH ↔ WETH 변환 처리
- 금액 변화 없이 추적 계속

### Step 4: Account Expansion (계정 확장)
처리 완료 후, recipient 계정의 트랜잭션들을 큐에 추가:

1. Recipient 계정 식별
2. 해당 계정의 모든 outgoing 트랜잭션 조회
3. 각 트랜잭션을 TransactionNode로 변환
4. 큐에 추가 (depth + 1)

```kotlin
txGroup.actions.forEach { action ->
    val recipient = action.recipient
    val outgoingTxs = fetchOutgoingTransactions(recipient)
    outgoingTxs.forEach { tx ->
        queue.add(TransactionNode(
            transactionId = tx.id,
            depth = currentDepth + 1,
            parentTransactionId = currentTxId,
            ...
        ))
    }
}
```

### Step 5: Visited Tracking (방문 추적)
이미 처리한 계정/트랜잭션은 스킵:

```kotlin
val visitedAccounts = mutableSetOf<String>()
val visitedTransactions = mutableSetOf<String>()

if (account in visitedAccounts) {
    skip()
}

visitedAccounts.add(account)
```

## 3. Cross-chain Bridge Handling

### Bridge Detection
`BridgeDepositAction` 감지 시:

1. **CrossChainTraceRequest 생성**
   ```kotlin
   CrossChainTraceRequest(
       sourceChain = "ethereum",
       targetChain = "polygon",
       tokenSymbol = "USDT",
       amount = 100.0,
       timestamp = depositTime
   )
   ```

2. **타겟 체인에서 WithdrawAction 검색**
   - Token symbol 일치
   - Amount 90%+ 일치
   - 시간 범위 내 (±24시간)
   - Value similarity 확인

3. **새로운 TraceTask 생성**
   - 타겟 체인에 별도 TraceTask
   - 원본 TaskId 참조 유지

4. **Withdrawal 트랜잭션부터 추적 시작**
   - Withdraw recipient부터 새로운 추적 시작

## 4. Queue Addition Points

큐에 트랜잭션이 추가되는 시점:

1. **Initial transaction** (depth=0)
   - 사용자가 지정한 시작 트랜잭션

2. **Recipient accounts** (depth+1)
   - 각 TransferAction의 recipient 계정

3. **DEX swap outputs** (depth+1)
   - DEX에서 받은 output token의 recipient

4. **Bridge withdrawals** (depth=0, new task)
   - 타겟 체인에서 withdrawal을 받은 계정

5. **WETH unwrap recipients** (depth+1)
   - WETH → ETH 변환 후 ETH를 받은 계정

## 5. Stopping Conditions

다음 조건에서 추적 종료:

1. **잔액 소진**: FIFO 잔액이 0
2. **StoppingPoint 도달**: CEX, MIXER 등
3. **Max depth 도달**: 설정된 최대 depth 초과
4. **큐 비어있음**: 더 이상 처리할 트랜잭션 없음
5. **타임아웃**: 최대 실행 시간 초과

## 6. Result Storage

### PostgreSQL Tables

**trace_tasks:**
- Task 메타데이터
- 상태 (PENDING, PROCESSING, COMPLETED)
- Summary (JSONB)

**trace_processed_entities:**
- 모든 처리된 엔티티
- BFS sequence 번호
- TraceMetadata 포함

**trace_stopping_points:**
- 최종 도착지 정보
- StoppingPoint 타입

### Elasticsearch
- 원본 블록체인 데이터 (변경 없음)
- transfer_action, trade_action 등

## 코드 위치

**핵심 로직:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/service/AutoTraceExecutor.kt`
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/domain/TransactionGroupQueue.kt`

**브리지 처리:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/service/CrossChainBridgeHandler.kt`

## 참고 문서
- [FIFO Strategy](./fifo-strategy.md) - FIFO 전략 상세
- [Stopping Points](./stopping-points.md) - 추적 종료 조건
- `apps/batch/knowledge/autotrace_guide.md` - Handler 개발 가이드
- [Domain Naming Convention](../../domain/naming-convention.md) - 용어 정의
