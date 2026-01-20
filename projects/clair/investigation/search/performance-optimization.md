---
title: Investigation API - Search 성능 최적화
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/investigation"
---
# Investigation API - Search 성능 최적화

## TL;DR

Grouped Transaction Search 성능 최적화 내역입니다.

- **Tag 로딩 제거**: 서버 측 tag 처리 제거 (Frontend에서 처리)
- **Connection Pool 20x 확대**: ES 연결 풀 증가
- **Multi-Type Cursor**: Entity 타입별 병렬 쿼리

## 개요

Investigation API의 Grouped Transaction Search는 대량의 트랜잭션을 처리하며, 여러 단계의 최적화를 거쳐 성능을 개선했습니다.

**핵심 최적화:**
1. **Tag 로딩 제거**: 서버 측 tag 처리 제거 (프론트엔드에서 처리)
2. **Connection Pool 확대**: ES 연결 풀 20배 증가
3. **완전 병렬 처리**: Expandability 체크를 완전 병렬로 전환
4. **Multi-Type Cursor 최적화**: Entity 타입별 병렬 쿼리

## 1. Tag 로딩 제거 (Phase 1)

### 문제 상황

서버에서 모든 Entity에 대해 tag 정보를 조회하고 매핑하는 과정이 불필요한 병목을 발생시켰습니다.

### 원인

프론트엔드에서 계정별로 독립적으로 tag를 조회하고 있어, 서버에서 일괄 tag 조회는 중복 작업이었습니다.

### 해결 방법

**ElasticsearchPaginationManager.kt** - Tag 배치 쿼리 제거:

```kotlin
// BEFORE: Tag 배치 조회 및 매핑
val allTagNames = actualHits.flatMap { hit ->
    tagRepository.extractTagNames(hit.content.predicates)
}.distinct()

val allTagDetails = if (allTagNames.isNotEmpty()) {
    tagRepository.findByTagNames(allTagNames)
} else {
    emptyList()
}

val mapped = actualHits.map { hit ->
    val tagNames = tagRepository.extractTagNames(hit.content.predicates)
    val tagDetails = tagNames.flatMap { tagName ->
        tagDetailsByName[tagName] ?: emptyList()
    }
    entityMapper.mapBlockchainDocumentToEntity(hit, tagDetails)
}

// AFTER: Tag 처리 완전 제거
val mapped = actualHits.map { hit ->
    entityMapper.mapBlockchainDocumentToEntity(hit, null)
}
```

**ElasticsearchEntityMapper.kt** - Tag 매핑 로직 제거:

```kotlin
// REMOVED:
} else if (name == "entityTag.name" || name == "recipient.entityTag.name" || name == "sender.entityTag.name") {
    properties["tags"] = tagDetails!!.map { tag ->
        tag.properties
    }
```

### 성능 개선

- **Entity mapping**: 72ms → 1ms (**98.6% 개선**)
- **메모리 사용량**: 대폭 감소 (tag 데이터 로딩 불필요)
- **코드 복잡도**: 단순화

## 2. Connection Pool 확대 (Phase 2)

### 문제 상황

Elasticsearch Connection Pool이 너무 작아서 병렬 쿼리 처리가 제한되었습니다.

### 변경 사항

**application-local-prd.yml & application-local-dev.yml**:

```yaml
# BEFORE (local-prd)
maxConnTotal: 5                # 전체 최대 5개
maxConnPerRoute: 3             # 라우트당 최대 3개

# AFTER
maxConnTotal: 100              # 전체 최대 100개 (20배)
maxConnPerRoute: 50            # 라우트당 최대 50개 (16.7배)
keepAliveMillis: 10000         # Keep-Alive 10초
validateAfterInactivityMillis: 2000
connectionTimeToLiveMinutes: 5
maxRetryAttempts: 3
ioThreadCount: 8
```

### 기대 효과

- **병렬 처리 능력**: 5개 → 100개 동시 연결
- **대기 시간 감소**: Connection pool exhaustion 방지
- **안정성 향상**: 적절한 connection lifecycle 관리

## 3. Expandability 완전 병렬 처리 (Phase 3)

### 문제 상황

`getTransactionExpandability()` 함수가 N+1 쿼리 문제와 부분적 순차 실행으로 인해 심각한 성능 저하를 일으켰습니다.

**측정 결과**:
- 총 ES search 수: 47개
- 소요 시간: 154.62초 (2분 34초!)
- 6번째 쿼리가 120초 소요하여 전체 블로킹

### 원인 분석

**SearchService.kt:2900** - 기존 구현의 문제점:

```kotlin
// BEFORE: Chunk 기반 부분 병렬
txHashes.chunked(10).map { chunk ->
    async {
        chunk.associateWith { txHash ->  // ← 순차 실행!
            // ES 쿼리...
        }
    }
}.awaitAll().flatMap { it.toList() }.toMap()
```

**문제점**:
- `chunked(10)`: 10개씩 묶어서 chunk는 병렬 처리
- **하지만** chunk 내부는 `associateWith`로 **순차 실행**
- 32개 txHash → 4개 chunk → 각 chunk 안에서는 순차!
- 하나의 느린 쿼리(120초)가 전체 chunk를 블로킹

### 해결 방법

**SearchService.kt:2900** - 완전 병렬 처리:

```kotlin
// AFTER: 완전 병렬 처리
private suspend fun getTransactionExpandability(txHashes: List<String>): Map<String, Boolean> {
    if (txHashes.isEmpty()) return emptyMap()

    return try {
        withContext(Dispatchers.IO) {
            // 모든 txHash를 개별적으로 병렬 처리 (chunking 제거)
            txHashes.map { txHash ->
                async {
                    txHash to (
                        // 캐시에서 먼저 확인
                        expandabilityCache.getIfPresent(txHash) ?: try {
                            val queryBuilder = QueryBuilderFactory.createQueryBuilder()
                                .withFilter(
                                    FilterFactory.term(
                                        FieldFactory.predicate("transactionId", ValueType.KEYWORD),
                                        txHash
                                    )
                                )
                                .withPageSize(2) // 2개만 조회하여 성능 최적화

                            val result = blockchainEntityRepository.findByQueryBuilder(queryBuilder)
                            val cursorPageResult = result.toCursorPageResult()

                            // 2개 이상이면 expandable
                            val isExpandable = cursorPageResult.content.size > 1

                            // 결과를 캐시에 저장
                            expandabilityCache.put(txHash, isExpandable)
                            isExpandable
                        } catch (e: Exception) {
                            logUtil.logWithLevel(
                                message = "트랜잭션 expandability 체크 실패: $txHash",
                                logger = logger,
                                level = LogLevel.WARN
                            )
                            false
                        }
                    )
                }
            }.awaitAll().toMap()
        }
    } catch (e: Exception) {
        logUtil.logWithLevel(
            message = "트랜잭션 expandability 조회 중 오류: ${e.message}",
            logger = logger,
            level = LogLevel.ERROR
        )
        // 오류 시 기본값 false로 설정
        txHashes.associateWith { false }
    }
}
```

### 성능 개선

**테스트 환경**:
- API: `/api/v1/search/transactions/by-address/grouped`
- 파라미터: `size=10, fromAddress=0x28C6...bf21d60 (Binance), network=ethereum`
- Connection Pool: `maxConnTotal=100, maxConnPerRoute=50`

**측정 결과**:
- **BEFORE**: 7초 (빠를 때) ~ 154초 (느릴 때)
  - 6번째 쿼리가 120초 소요 시 전체 블로킹
  - 47개 쿼리 순차 실행
- **AFTER**: **약 3.3초**
  - 안정적인 응답 시간
  - 예측 가능한 성능

**성능 개선**:
- 최악의 경우: 154초 → 3.3초 (**97.9% 개선**)
- 평균적인 경우: 7~14초 → 3.3초 (**52~76% 개선**)

### 기술적 장점

✅ **완전 병렬 처리**:
- 모든 expandability 쿼리가 동시 실행
- Connection pool 100개 완전 활용
- 느린 쿼리가 다른 쿼리를 블로킹하지 않음

✅ **예측 가능한 성능**:
- 전체 시간 = 가장 느린 쿼리 시간
- 케이스별 편차 최소화

✅ **스케일 가능**:
- 더 많은 쿼리도 Connection pool 범위 내에서 병렬 처리
- 32개든 47개든 동일한 패턴으로 처리

## 4. Multi-Type Cursor 최적화 (Phase 4 - 기존 최적화)

### 개요

`searchGroupedAccountTransactions()` 함수는 이미 Multi-Type Cursor 최적화가 적용되어 있습니다.

### 구현 위치

**SearchService.kt:637** - `searchGroupedAccountTransactions()`:

```kotlin
// 조건 확인
val isSingleNetwork = validNetwork.size == 1
val useMultiTypeCursor = hasNonBitcoin && !isBitcoinOnly && isSingleNetwork

if (useMultiTypeCursor) {
    // 타입별 병렬 쿼리 실행
    val multiTypeRequest = request.copy(size = batchSize)
    val queryStartTime = System.currentTimeMillis()

    // TRANSFER_ACTION, TRADE_ACTION, BRIDGE_DEPOSIT_ACTION,
    // BRIDGE_WITHDRAW_ACTION 타입을 병렬로 조회
    // ...
}
```

### 동작 방식

- **Single Network** 조건 충족 시 활성화
- 4가지 Entity 타입을 **개별 스레드에서 병렬 실행**
- 로그 확인: `elasticsearch-rest-client-0-thread-2`, `thread-3`, `thread-13` 등이 동시 작동

### 성능 특성

- **Uniswap Router** (트랜잭션 매우 많음): 약 8초
  - 병렬 처리 없었다면 훨씬 더 오래 걸렸을 것
  - 타입별 쿼리가 동시에 실행되어 시간 단축

## 5. 전체 최적화 효과

### 통합 개선 사항

| 최적화 단계 | 개선 내용 | 성능 향상 |
|------------|----------|---------|
| Phase 1 | Tag 로딩 제거 | Entity mapping: 72ms → 1ms (98.6% ↓) |
| Phase 2 | Connection Pool 확대 | 5 → 100 (20배 ↑) |
| Phase 3 | Expandability 완전 병렬 | 154초 → 3.3초 (97.9% ↓) |
| Phase 4 | Multi-Type 병렬 (기존) | 타입별 동시 실행 |

### API 성능 비교

**`/api/v1/search/transactions/by-address/grouped`**:
- BEFORE: 7~154초 (예측 불가능)
- AFTER: **약 3.3초** (안정적)

**`/api/v1/search/account-transactions/grouped`**:
- 타입별 병렬 처리로 최적화됨
- Uniswap Router 같은 대량 트랜잭션: 약 8초

## 6. 추가 개선 가능성

### Option 1: Elasticsearch Multi-Search API

만약 개별 쿼리가 여전히 느리다면 (>1초):

```kotlin
// 개념적 예시
private suspend fun getTransactionExpandability(txHashes: List<String>): Map<String, Boolean> {
    // 32개 쿼리 → 1개 HTTP 요청으로 통합
    val multiSearchRequest = txHashes.map { txHash ->
        // 각 쿼리를 Multi-Search 요청에 추가
    }

    // 하나의 HTTP 요청으로 모든 결과 받기
    val results = elasticsearchClient.msearch(multiSearchRequest)

    return txHashes.zip(results).toMap()
}
```

**예상 효과**:
- 32개 쿼리 → 1개 HTTP 요청
- Network overhead 최소화
- ES 서버에서 최적화된 병렬 처리
- 예상: 3.3초 → 0.5~1초

### Option 2: 느린 쿼리 구조 최적화

- 120초 쿼리 원인 분석
- Index warming 검토
- 캐시 전략 개선

## 7. 관련 파일

**Core Logic**:
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/search/SearchService.kt`
  - Line 637: `searchGroupedAccountTransactions()` (Multi-Type 최적화)
  - Line 2900: `getTransactionExpandability()` (완전 병렬 처리)

**Repository Layer**:
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchPaginationManager.kt`
  - Tag 로딩 제거
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchEntityMapper.kt`
  - Tag 매핑 제거

**Configuration**:
- `apps/investigation/api/src/main/resources/application-local-dev.yml`
- `apps/investigation/api/src/main/resources/application-local-prd.yml`
  - Connection Pool 설정

## 8. 모니터링 및 디버깅

### 성능 로그 확인

```bash
# ES 쿼리 성능 로그
strings /tmp/investigation-api.log | grep "ES_PERF"

# Entity 매핑 성능 로그
strings /tmp/investigation-api.log | grep "Entity mapping"

# Multi-Type 병렬 처리 로그
strings /tmp/investigation-api.log | grep "Multi-Type"
```

### 병렬 처리 확인

```bash
# 스레드별 실행 확인
strings /tmp/investigation-api.log | grep "elasticsearch-rest-client"
```

여러 `thread-2`, `thread-3`, `thread-13` 등이 동시에 로그를 남기면 병렬 처리가 잘 작동하는 것입니다.

## 9. Best Practices

### Connection Pool 설정

```yaml
# 프로덕션 권장 설정
maxConnTotal: 100                       # 전체 최대 연결 수
maxConnPerRoute: 50                     # 라우트당 최대 연결 수
keepAliveMillis: 10000                  # Keep-Alive 10초
validateAfterInactivityMillis: 2000     # 유효성 검사 2초
connectionTimeToLiveMinutes: 5          # 연결 수명 5분
maxRetryAttempts: 3                     # 최대 재시도 3회
ioThreadCount: 8                        # IO 스레드 8개
```

### 병렬 처리 패턴

```kotlin
// ✅ 올바른 패턴: 완전 병렬
items.map { item ->
    async {
        item to processItem(item)
    }
}.awaitAll().toMap()

// ❌ 잘못된 패턴: Chunk 내부 순차
items.chunked(10).map { chunk ->
    async {
        chunk.associateWith { item ->  // 순차 실행!
            processItem(item)
        }
    }
}.awaitAll().flatMap { it.toList() }.toMap()
```

### Expandability 체크 최적화

```kotlin
// ✅ 2개만 조회 (존재 여부만 확인)
.withPageSize(2)

// ❌ 전체 조회 (불필요한 데이터 로딩)
.withPageSize(1000)
```

## 10. Known Issues

### Issue #1: Connection Pool Exhaustion

**증상**:
- `PoolExhaustedException` 또는 요청 대기 시간 증가

**해결**:
- Connection Pool 크기 확인 및 증가
- Connection lifecycle 설정 검토 (TTL, Keep-Alive)

### Issue #2: 느린 개별 쿼리

**증상**:
- 병렬 처리에도 불구하고 전체 시간이 길어짐
- 특정 쿼리가 120초 이상 소요

**원인**:
- ES 서버 부하
- Cold cache
- 비효율적인 쿼리 구조

**해결**:
- ES Multi-Search API 고려
- Query 구조 최적화
- Index warming 전략

## 11. 결론

✅ **현재 상태**: 프로덕션 배포 가능한 수준으로 개선됨

- N+1 쿼리 문제: 부분적으로 해결 (순차 → 병렬)
- Connection pool: 효과적으로 활용
- 응답 시간: 3.3초로 안정화 (이전 7~154초)
- 예측 가능성: 크게 향상

💡 **추가 개선 시 고려사항**: ES Multi-Search API 도입으로 0.5~1초까지 단축 가능
