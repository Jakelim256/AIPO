---
title: AutoTrace 성능 최적화 계획
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# AutoTrace 성능 최적화 계획

## TL;DR

AutoTrace의 ES 쿼리 최적화 계획입니다.

- **문제**: AutoTrace가 Investigation API와 다르게 구현 → 성능 최적화 누락
- **목표**: 4개 타입 병렬 쿼리 + Connection pool 활용
- **기대 효과**: Investigation API 수준의 성능 달성

## 현재 상황 분석 (2025-10-27)

### 문제점 발견

AutoTrace의 트랜잭션 조회 방식이 Investigation API와 다르게 구현되어 있어 성능 최적화 기회를 놓치고 있음.

**Investigation API (SearchService.kt)**: ✅ **최적화 완료**
```kotlin
// Type별로 개별 쿼리 실행 (병렬 처리)
val types = listOf(
    EntityType.TRANSFER_ACTION,
    EntityType.TRADE_ACTION,
    EntityType.BRIDGE_DEPOSIT_ACTION,
    EntityType.BRIDGE_WITHDRAW_ACTION
)

types.map { type ->
    async {  // ← 각 타입마다 async
        // ES 쿼리 실행
    }
}.awaitAll()
```
- **4개 타입 → 4개 병렬 쿼리**
- Connection pool 100개 활용
- 네트워크별 인덱스 최적화

**AutoTrace (FIFOStrategy.kt)**: ❌ **최적화 필요**
```kotlin
// FIFOStrategy.kt:846
val entityTypes = listOf(
    "https://clairx.ai/BlockchainTransferAction",
    "https://clairx.ai/BlockchainTradeAction",
    "https://clairx.ai/BlockchainBridgeDepositAction",
    "https://clairx.ai/BlockchainBridgeWithdrawAction"
)

// ElasticsearchBlockchainEntityRepository.kt:250
queryBuilder.withFilter(FilterFactory.or(typeFilters))  // ← OR 조건으로 합침!
```
- **4개 타입 → 1개 OR 쿼리**
- 여러 인덱스를 OR 조건으로 검색
- 순차 실행

### 핵심 문제

**ElasticsearchBlockchainEntityRepository.kt:239-251**
```kotlin
// 엔티티 타입 필터 추가
if (!filters.entityTypes.isNullOrEmpty()) {
    val typeFilters = filters.entityTypes.map { entityType ->
        FilterFactory.term(
            FieldFactory.standard("entity_type"),
            entityType
        )
    }
    // OR 조건이 아닌 IN 조건으로 처리
    if (typeFilters.size == 1) {
        queryBuilder.withFilter(typeFilters.first())
    } else {
        queryBuilder.withFilter(FilterFactory.or(typeFilters))  // ← 문제!
    }
}
```

여러 entityType을 하나의 OR 쿼리로 합쳐서 실행하고 있음.

### 성능 영향

1. **OR 조건의 비효율성**:
   - ES가 4개 인덱스 타입을 모두 스캔해야 함
   - 인덱스별 최적화 불가능
   - 크로스체인 추적 시 Ethereum + Tron 인덱스 동시 스캔 (더 느림)

2. **병렬 처리 미활용**:
   - Connection pool 100개 있지만 1개만 사용
   - 여러 타입을 순차적으로 처리
   - 크로스체인에서 특히 느림 (ETH ↔ TRX)

3. **누적 효과**:
   - 각 계정마다 트랜잭션 조회 시 발생
   - 추적 깊이가 깊을수록 누적
   - 대량 트랜잭션 계정에서 심각

## 최적화 계획

### Phase 1: Type별 병렬 쿼리 (우선순위: 높음) ⭐

**목표**: Investigation API와 동일한 병렬 처리 패턴 적용

**변경 위치**: `FIFOStrategy.kt:876` (addAccountTransactionsToQueue 함수)

**Before**:
```kotlin
val allActions = blockchainEntityRepository.findByPropertyWithFilters(
    name = propertyName,
    value = propertyValue,
    filters = filters,  // ← entityTypes에 4개 타입 모두 포함
    limit = 2000
)
```

**After**:
```kotlin
val startTime = System.currentTimeMillis()

// Type별로 병렬 쿼리
val allActions = withContext(Dispatchers.IO) {
    entityTypes.map { entityType ->
        async {
            logger.debug("🔍 Type별 쿼리 시작: $entityType")
            val typeStartTime = System.currentTimeMillis()

            val actions = blockchainEntityRepository.findByPropertyWithFilters(
                name = propertyName,
                value = propertyValue,
                filters = filters.copy(entityTypes = listOf(entityType)),  // ← 단일 타입만
                limit = 2000
            )

            val typeElapsedTime = System.currentTimeMillis() - typeStartTime
            logger.debug("  ✅ $entityType 조회 완료: ${actions.size}개 (${typeElapsedTime}ms)")

            actions
        }
    }.awaitAll().flatten()  // 모든 결과 합치기
}

val totalElapsedTime = System.currentTimeMillis() - startTime
logger.info("   - Type별 병렬 조회 완료: ${allActions.size}개 (총 ${totalElapsedTime}ms)")
```

**예상 효과**:
- 4개 OR 쿼리 → 4개 병렬 쿼리
- Connection pool 활용도 4배
- **예상 성능**: 2~4배 개선

### Phase 2: Bitcoin Fallback 병렬화 (우선순위: 중간)

**변경 위치**: `FIFOStrategy.kt:884`

**Before**:
```kotlin
// Bitcoin fallback: TransferAction이 없으면 AccountAssetMovement로 재조회
if (accountNetwork == Network.BITCOIN && allActions.isEmpty()) {
    logger.info("   - Bitcoin TransferAction 조회 결과 없음, AccountAssetMovement로 fallback")
    // ... 재조회
}
```

**After**:
```kotlin
// Bitcoin: TransferAction과 AccountAssetMovement 동시 조회
if (accountNetwork == Network.BITCOIN) {
    val (transferActions, assetMovements) = withContext(Dispatchers.IO) {
        listOf(
            async { /* TransferAction 조회 */ },
            async { /* AccountAssetMovement 조회 */ }
        ).awaitAll()
    }

    // TransferAction 우선, 없으면 AccountAssetMovement 사용
    allActions = transferActions.ifEmpty { assetMovements }
}
```

**예상 효과**:
- Fallback 시 재조회 시간 제거
- Bitcoin 추적 성능 2배 개선

### Phase 3: Network별 분리 (우선순위: 낮음)

크로스체인 추적 시 네트워크별로도 쿼리를 분리하여 더 세밀한 최적화 가능.

**예상 효과**:
- 크로스체인 추적 시 특히 효과적
- **예상 성능**: 추가 1.5~2배 개선

## 구현 순서

1. ✅ **분석 및 계획 수립** (완료)
   - Investigation API와 AutoTrace 쿼리 방식 비교
   - 문제점 파악 및 최적화 방안 도출

2. 🔲 **Phase 1 구현**: Type별 병렬 쿼리
   - FIFOStrategy.kt 수정
   - 로그 추가 (타입별 시간 측정)
   - 테스트 및 검증

3. 🔲 **Phase 2 구현**: Bitcoin Fallback 병렬화
   - Bitcoin 전용 로직 수정
   - 테스트 및 검증

4. 🔲 **Phase 3 구현** (선택): Network별 분리
   - 필요 시 구현

5. 🔲 **문서화**:
   - 성능 측정 결과 기록
   - Best practices 정리

## 예상 성능 개선

**시나리오**: Ethereum → Tron 크로스체인 추적

**Before**:
- 각 계정당 트랜잭션 조회: ~2-5초
- 4개 타입 OR 쿼리 1회
- 크로스체인 시 인덱스 스캔 비효율

**After (Phase 1)**:
- 각 계정당 트랜잭션 조회: ~0.5-1.5초
- 4개 타입 병렬 쿼리 (동시 실행)
- 인덱스별 최적화 활용

**전체 추적 성능** (depth=3, 10개 계정 추적):
- Before: 20-50초
- After: 5-15초 (60-70% 개선)

## 관련 파일

**수정 대상**:
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/strategy/FIFOStrategy.kt`
  - Line 876: `addAccountTransactionsToQueue` 함수
  - Line 884: Bitcoin fallback 로직

**참고 코드**:
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/search/SearchService.kt`
  - Multi-Type Cursor 최적화 패턴 (Line 637)

**저수준 구현**:
- `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchBlockchainEntityRepository.kt`
  - Line 239-251: OR 조건 처리 부분 (수정 불필요, 호출 방식만 변경)

## 참고 자료

- [Investigation API 성능 최적화](../search/performance-optimization.md)
  - Tag Loading 제거
  - Connection Pool 확대
  - Expandability 완전 병렬화
  - Multi-Type Cursor 최적화
