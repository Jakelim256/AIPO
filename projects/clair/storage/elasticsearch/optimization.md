---
title: Elasticsearch 인덱스 최적화
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/storage"
---
# Elasticsearch 인덱스 최적화

## TL;DR

**날짜 기반 인덱스 선택 전략**의 초기 설계 문서입니다 (레거시).

- **목표**: **Wildcard 83개** → 날짜 범위 필터로 **1~3개 인덱스** 선택
- **패턴**: **Strategy Pattern** (EntityType별 전략)
- **최신 문서**: query-optimization-implementation.md 참조 (실제 구현)

> **📌 문서 안내**
>
> - **문서 타입**: 아키텍처 설계 문서 (레거시)
> - **최신 작업 계획**: [elasticsearch-index-optimization-status.md](../../../docs/PRD/elasticsearch-index-optimization-status.md) 참조
> - **이 문서의 용도**:
>   - 기존 DateBasedIndexResolver 아키텍처 이해
>   - Strategy Pattern 설계 참고
>   - 개발자 온보딩 및 코드 구조 파악
> - **⚠️ 중요**: 이 문서는 초기 설계 기반이며, 실제 구현은 PRD 문서의 최신 계획을 따릅니다.

---

날짜 기반 인덱스 선택 전략을 통한 검색 성능 최적화 설계 및 구현 가이드입니다.

## 목차

1. [최적화 배경 및 목표](#최적화-배경-및-목표)
2. [현재 인덱스 구조 분석](#현재-인덱스-구조-분석)
3. [최적화 전략](#최적화-전략)
4. [클래스 설계](#클래스-설계)
5. [구현 가이드](#구현-가이드)
6. [성능 영향 분석](#성능-영향-분석)
7. [테스트 전략](#테스트-전략)

---

## 최적화 배경 및 목표

### 현재 문제점

**AS-IS: Wildcard 기반 전체 인덱스 검색**
```kotlin
val index = "ethereum_mainnet_blockchain_transfer_action*"
// → 83개 인덱스 모두 검색 (2024년 1월 ~ 2025년 10월)
```

**문제:**
- ⏱️ 검색 대상 인덱스가 과다 (83개+)
- 📊 대부분의 쿼리는 최근 1~3개월 데이터만 필요
- 🔍 불필요한 오래된 인덱스 스캔으로 성능 저하
- 💰 Elasticsearch 클러스터 리소스 낭비

### 최적화 목표

**TO-BE: 메타데이터 기반 스마트 인덱스 선택**
```kotlin
// 쿼리 조건: 2025년 2월 1일 ~ 2025년 2월 15일 데이터
// DB에서 날짜 범위가 겹치는 인덱스 조회
val indices = indexMetadataRepository.findIndicesInRange(
    chain = "ethereum",
    entityType = "transfer_action",
    queryFrom = LocalDate.of(2025, 2, 1),
    queryTo = LocalDate.of(2025, 2, 15)
)
// → 결과: ["ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201"]
// → 1개 인덱스만 검색
```

**효과:**
- ✅ 검색 대상 인덱스 수: 83개 → 1~3개 (95%+ 감소)
- ✅ 쿼리 응답 시간: 예상 50~70% 개선
- ✅ Elasticsearch CPU/Memory 사용량 감소
- ✅ 비용 절감

**핵심 변경점 (레거시 vs 최신):**
- **레거시**: 인덱스명을 코드로 계산하여 생성 ❌
- **최신**: ES 메타데이터를 수집하여 DB에 저장 후 조회 ✅

---

## 현재 인덱스 구조 분석

### 1. Transfer Action 인덱스 (용량 기준 파티셔닝)

**패턴:**
```
{chain}_mainnet_blockchain_transfer_action_{(optional)backfill}_{starting_date}
```

**예시:**
```
ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201
ethereum_mainnet_blockchain_transfer_action_from20250215to20250228_20250215
ethereum_mainnet_blockchain_transfer_action__20251028  # backfill 없음
```

**특징:**
- `from...to...`: 데이터팀 backfill 기록 (Investigation API는 **무시**)
- `_20250201`: starting_date (Investigation API가 사용)
- **실제 데이터 기간**: ES 쿼리로 확인 필요 (용량 기준이라 가변적)
- **총 83개 인덱스 (2024-01 ~ 2025-10)**

### 2. Bridge Action 인덱스 (연도별 파티셔닝)

**패턴:**
```
ethereum_mainnet_blockchain_bridge_deposit_action__{YYYYMMDD}
```

**예시:**
```
ethereum_mainnet_blockchain_bridge_deposit_action__20240101
ethereum_mainnet_blockchain_bridge_withdraw_action__20240101
```

**특징:**
- 연도별 단일 인덱스
- 브리지 트랜잭션은 상대적으로 적음

### 3. Trade Action 인덱스 (연도별 파티셔닝)

**패턴:**
```
ethereum_mainnet_blockchain_trade_action__{YYYYMMDD}
```

**예시:**
```
ethereum_mainnet_blockchain_trade_action__20240101
ethereum_mainnet_blockchain_trade_action__20250127
```

### 4. Bitcoin UTXO 관련 인덱스 (월별 파티셔닝)

**패턴:**
```
bitcoin_mainnet_utxo_move_action__{YYYYMM01}
```

**예시:**
```
bitcoin_mainnet_utxo_move_action__20250201  # 2025년 2월
bitcoin_mainnet_utxo_move_action__20250101  # 2025년 1월
```

### 5. 기타 인덱스 (파티셔닝 없음)

```
ethereum_mainnet_blockchain_account
tron_mainnet_fungible_token
native_token
```

---

## 최적화 전략

### 핵심 아이디어

> **⚠️ 최신 방식 (PRD 참조)**
>
> **레거시 방식 (이 문서):**
> - 인덱스명을 코드로 계산하여 생성 ❌
>
> **최신 방식 (PRD):**
> - ES 메타데이터 Batch 수집 → DB 저장 → 쿼리 시 DB 조회 ✅
> - [상세 구현 계획](../../../docs/PRD/elasticsearch-index-optimization-status.md#phase-1-es-인덱스-메타데이터-수집-시스템-구축)

**날짜 범위 기반 인덱스 필터링 (공통 개념):**
1. 쿼리에 날짜 범위 조건이 있으면 해당 기간의 인덱스만 선택
2. 날짜 범위가 없으면 최근 N개월 인덱스만 검색 (기본 3개월)
3. 엔티티 타입별로 다른 전략 적용

### Strategy Pattern 적용 (아키텍처)

**각 엔티티 타입별로 전용 전략 구현:**

```kotlin
interface IndexGenerationStrategy {
    // 레거시: 인덱스명 생성
    // 최신: DB에서 조회 (IndexMetadataRepository 사용)
    fun generateIndices(context: IndexResolutionContext): List<String>
}

// 구현체
- TransferActionIndexStrategy    # DB 조회 방식으로 변경 필요
- BridgeActionIndexStrategy
- TradeActionIndexStrategy
- BitcoinIndexStrategy
- AccountIndexStrategy
```

### Fallback 메커니즘

인덱스 해석 실패 시 안전하게 처리:

```kotlin
fun resolveIndices(context: IndexResolutionContext): List<String> {
    return try {
        strategy.generateIndices(context)
    } catch (e: Exception) {
        logger.warn("Index resolution failed, fallback to wildcard", e)
        listOf("${context.network}_*_${context.entityType}*")
    }
}
```

---

## 클래스 설계

### 패키지 구조

```
libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/index/
├── IndexResolver.kt                    # Main interface
├── DateBasedIndexResolver.kt           # Main implementation
├── IndexGenerationStrategy.kt          # Strategy interface
├── model/
│   ├── IndexResolutionContext.kt       # Input context
│   ├── DateRange.kt                    # Date range model
│   └── IndexPattern.kt                 # Index naming patterns
└── strategy/
    ├── TransferActionIndexStrategy.kt
    ├── BridgeActionIndexStrategy.kt
    ├── TradeActionIndexStrategy.kt
    ├── BitcoinIndexStrategy.kt
    └── AccountIndexStrategy.kt
```

### 핵심 인터페이스

#### IndexResolver.kt

```kotlin
/**
 * 인덱스 해석기 인터페이스
 */
interface IndexResolver {
    /**
     * 주어진 컨텍스트에 맞는 인덱스 목록 반환
     *
     * @param context 인덱스 해석에 필요한 컨텍스트
     * @return 검색할 인덱스 이름 목록
     */
    fun resolveIndices(context: IndexResolutionContext): List<String>
}
```

#### IndexGenerationStrategy.kt

```kotlin
/**
 * 인덱스 생성 전략 인터페이스
 */
interface IndexGenerationStrategy {
    /**
     * 엔티티 타입별 인덱스 생성
     *
     * @param context 인덱스 해석 컨텍스트
     * @return 생성된 인덱스 패턴 목록
     */
    fun generateIndices(context: IndexResolutionContext): List<String>

    /**
     * 이 전략이 지원하는 엔티티 타입
     */
    fun supports(entityType: String): Boolean
}
```

### Model Classes

#### IndexResolutionContext.kt

```kotlin
/**
 * 인덱스 해석에 필요한 컨텍스트
 */
data class IndexResolutionContext(
    /** 네트워크 (ethereum, tron, bitcoin 등) */
    val network: Network,

    /** 엔티티 타입 (transfer_action, trade_action 등) */
    val entityType: String,

    /** 날짜 범위 (Optional) */
    val dateRange: DateRange? = null,

    /** 기본 검색 기간 (개월 수, 날짜 범위가 없을 때) */
    val defaultMonths: Int = 3
)
```

#### DateRange.kt

```kotlin
/**
 * 날짜 범위 모델
 */
data class DateRange(
    val from: Instant,
    val to: Instant
) {
    init {
        require(from <= to) { "from must be <= to" }
    }

    /**
     * 두 날짜 범위가 겹치는지 확인
     */
    fun overlaps(other: DateRange): Boolean {
        return from <= other.to && to >= other.from
    }

    /**
     * 특정 날짜가 범위 내에 있는지 확인
     */
    fun contains(instant: Instant): Boolean {
        return instant in from..to
    }
}
```

#### IndexPattern.kt

```kotlin
/**
 * 인덱스 명명 패턴
 */
data class IndexPattern(
    val prefix: String,
    val dateFormat: String,
    val suffix: String? = null
) {
    /**
     * 날짜를 포함한 인덱스 이름 생성
     */
    fun format(date: Instant): String {
        val dateStr = DateTimeFormatter
            .ofPattern(dateFormat)
            .withZone(ZoneOffset.UTC)
            .format(date)

        return buildString {
            append(prefix)
            append(dateStr)
            suffix?.let { append(it) }
        }
    }
}
```

---

## 구현 가이드

### DateBasedIndexResolver 구현

```kotlin
@Component
class DateBasedIndexResolver(
    private val strategies: List<IndexGenerationStrategy>
) : IndexResolver {

    private val logger = LoggerFactory.getLogger(javaClass)

    override fun resolveIndices(context: IndexResolutionContext): List<String> {
        // 1. 적합한 전략 찾기
        val strategy = strategies.find { it.supports(context.entityType) }
            ?: return fallbackToWildcard(context)

        // 2. 전략 실행
        return try {
            strategy.generateIndices(context).also {
                logger.debug(
                    "Resolved {} indices for {}/{}: {}",
                    it.size,
                    context.network,
                    context.entityType,
                    it
                )
            }
        } catch (e: Exception) {
            logger.warn("Index resolution failed, fallback to wildcard", e)
            fallbackToWildcard(context)
        }
    }

    private fun fallbackToWildcard(context: IndexResolutionContext): List<String> {
        return listOf("${context.network.lowercase()}_mainnet_blockchain_${context.entityType}*")
    }
}
```

### TransferActionIndexStrategy 구현

> **⚠️ 레거시 구현**: 아래 코드는 인덱스명을 파싱하는 방식입니다.
>
> **최신 구현**: DB 조회 방식으로 변경되었습니다.
> - [PRD 참조](../../../docs/PRD/elasticsearch-index-optimization-status.md#step-1-3-datebasedindexresolver-개선-05일)

```kotlin
@Component
class TransferActionIndexStrategy(
    private val indexMetadataRepository: IndexMetadataRepository  // 최신: DB Repository 추가
) : IndexGenerationStrategy {

    override fun supports(entityType: String): Boolean {
        return entityType == "transfer_action"
    }

    override fun generateIndices(context: IndexResolutionContext): List<String> {
        val dateRange = context.dateRange ?: getDefaultDateRange(context.defaultMonths)

        // ⭐ 최신 방식: DB에서 조회
        return indexMetadataRepository.findIndicesInRange(
            chain = context.network.lowercase(),
            entityType = "transfer_action",
            queryFrom = dateRange.from,
            queryTo = dateRange.to
        ).ifEmpty {
            // 메타데이터 없으면 wildcard fallback
            listOf("${context.network.lowercase()}_mainnet_blockchain_transfer_action*")
        }

        // ❌ 레거시 방식 (더 이상 사용 안 함)
        // return parseExistingIndices(context.network)
        //     .filter { indexInfo ->
        //         indexInfo.dateRange.overlaps(dateRange)
        //     }
        //     .map { it.indexName }
    }

    private fun getDefaultDateRange(months: Int): DateRange {
        val now = Instant.now()
        val from = now.minus(months.toLong() * 30, ChronoUnit.DAYS)
        return DateRange(from, now)
    }

    private fun parseExistingIndices(network: Network): List<IndexInfo> {
        // Elasticsearch API 호출하여 실제 인덱스 목록 조회
        // 인덱스 이름에서 날짜 범위 파싱
        // (구현 생략)
    }

    private data class IndexInfo(
        val indexName: String,
        val dateRange: DateRange
    )
}
```

### Repository Integration

```kotlin
@Repository
class ElasticsearchBlockchainEntityRepository(
    private val elasticsearchOperations: ReactiveElasticsearchOperations,
    private val indexResolver: IndexResolver,
    ...
) : BlockchainEntityRepository {

    override suspend fun findByPropertyWithFilters(
        name: String,
        value: Any,
        filters: PropertySearchFilters,
        limit: Int
    ): List<Entity> {
        // 1. IndexResolutionContext 생성
        val context = IndexResolutionContext(
            network = filters.network ?: Network.ETHEREUM,
            entityType = filters.entityTypes?.firstOrNull() ?: "transfer_action",
            dateRange = filters.dateRange,
            defaultMonths = 3
        )

        // 2. 인덱스 해석
        val indices = indexResolver.resolveIndices(context).joinToString(",")

        // 3. 쿼리 실행
        val queryBuilder = QueryBuilderFactory.createQueryBuilder()
            .withFilter(FilterFactory.term(field, value))
            .withPageSize(limit)

        val searchHits = elasticsearchOperations.search(
            NativeQuery.builder()
                .withQuery(queryConverter.convertToQuery(queryBuilder.build()))
                .build(),
            BlockchainDocument::class.java,
            IndexCoordinates.of(indices)  // ← 해석된 인덱스 사용
        )
            .collectList()
            .awaitSingle()

        return searchHits.map { entityMapper.mapBlockchainDocumentToEntity(it) }
    }
}
```

---

## 성능 영향 분석

### 예상 성능 개선

#### 시나리오 1: 최근 1개월 데이터 조회

**AS-IS (Wildcard):**
```
Index: ethereum_mainnet_blockchain_transfer_action*
검색 대상: 83개 인덱스
응답 시간: ~2000ms
```

**TO-BE (날짜 기반):**
```
Index: ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201,
       ethereum_mainnet_blockchain_transfer_action_from20250215to20250228_20250215
검색 대상: 2개 인덱스
응답 시간: ~500ms (예상)
```

**개선율: 75% 단축**

#### 시나리오 2: 특정 날짜 단일 트랜잭션 조회

**AS-IS:**
```
검색 대상: 83개 인덱스
응답 시간: ~1500ms
```

**TO-BE:**
```
검색 대상: 1개 인덱스
응답 시간: ~300ms (예상)
```

**개선율: 80% 단축**

### 리소스 사용량 예상

| 메트릭 | AS-IS | TO-BE | 개선 |
|--------|-------|-------|------|
| 검색 인덱스 수 | 83개 | 1~3개 | 95%+ 감소 |
| ES CPU 사용량 | 높음 | 낮음 | 60~70% 감소 |
| ES Memory | 높음 | 낮음 | 50~60% 감소 |
| Network I/O | 높음 | 낮음 | 70~80% 감소 |

---

## 테스트 전략

### Unit Test

#### IndexResolver 테스트

```kotlin
@Test
fun `날짜 범위에 맞는 인덱스만 선택`() {
    // Given
    val context = IndexResolutionContext(
        network = Network.ETHEREUM,
        entityType = "transfer_action",
        dateRange = DateRange(
            from = Instant.parse("2025-02-01T00:00:00Z"),
            to = Instant.parse("2025-02-28T23:59:59Z")
        )
    )

    // When
    val indices = indexResolver.resolveIndices(context)

    // Then
    assertThat(indices).hasSize(2)
    assertThat(indices).containsExactlyInAnyOrder(
        "ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201",
        "ethereum_mainnet_blockchain_transfer_action_from20250215to20250228_20250215"
    )
}

@Test
fun `날짜 범위가 없으면 최근 3개월 인덱스 선택`() {
    // Given
    val context = IndexResolutionContext(
        network = Network.ETHEREUM,
        entityType = "transfer_action",
        dateRange = null,
        defaultMonths = 3
    )

    // When
    val indices = indexResolver.resolveIndices(context)

    // Then
    assertThat(indices).hasSizeGreaterThan(0)
    assertThat(indices).hasSizeLessThan(10)  // 3개월 ≈ 6~9개 인덱스
}

@Test
fun `인덱스 해석 실패 시 wildcard로 fallback`() {
    // Given
    val context = IndexResolutionContext(
        network = Network.ETHEREUM,
        entityType = "unknown_type",
        dateRange = null
    )

    // When
    val indices = indexResolver.resolveIndices(context)

    // Then
    assertThat(indices).containsExactly("ethereum_mainnet_blockchain_unknown_type*")
}
```

#### Strategy 테스트

```kotlin
@Test
fun `TransferActionIndexStrategy는 transfer_action 지원`() {
    val strategy = TransferActionIndexStrategy()

    assertThat(strategy.supports("transfer_action")).isTrue()
    assertThat(strategy.supports("trade_action")).isFalse()
}

@Test
fun `BitcoinIndexStrategy는 월별 인덱스 생성`() {
    // Given
    val strategy = BitcoinIndexStrategy()
    val context = IndexResolutionContext(
        network = Network.BITCOIN,
        entityType = "utxo_move_action",
        dateRange = DateRange(
            from = Instant.parse("2025-02-01T00:00:00Z"),
            to = Instant.parse("2025-02-28T23:59:59Z")
        )
    )

    // When
    val indices = strategy.generateIndices(context)

    // Then
    assertThat(indices).containsExactly("bitcoin_mainnet_utxo_move_action__20250201")
}
```

### Integration Test

```kotlin
@Test
fun `날짜 기반 인덱스 선택으로 실제 데이터 조회`() = runBlocking {
    // Given
    val filters = PropertySearchFilters(
        network = Network.ETHEREUM,
        entityTypes = listOf("transfer_action"),
        dateRange = DateRange(
            from = Instant.parse("2025-02-01T00:00:00Z"),
            to = Instant.parse("2025-02-28T23:59:59Z")
        )
    )

    // When
    val results = repository.findByPropertyWithFilters(
        name = "transactionId",
        value = "0xabcd...",
        filters = filters,
        limit = 10
    )

    // Then
    assertThat(results).isNotEmpty()
}
```

---

## 마이그레이션 가이드

### Phase 1: 준비 (1주)

1. IndexResolver 및 Strategy 클래스 구현
2. Unit Test 작성 및 통과
3. 코드 리뷰

### Phase 2: 통합 (1주)

1. ElasticsearchBlockchainEntityRepository에 통합
2. Integration Test 작성
3. 로컬 환경 테스트

### Phase 3: 배포 (2주)

1. DEV 환경 배포 및 모니터링
2. STG 환경 배포 및 부하 테스트
3. PRD 환경 단계적 배포 (Canary)

### Rollback 계획

문제 발생 시 즉시 wildcard로 복원:

```kotlin
// Feature Flag
@Value("\${elasticsearch.index.optimization.enabled:false}")
private val indexOptimizationEnabled: Boolean

fun resolveIndices(context: IndexResolutionContext): List<String> {
    return if (indexOptimizationEnabled) {
        indexResolver.resolveIndices(context)
    } else {
        listOf("${context.network}_*_${context.entityType}*")
    }
}
```

---

## 모니터링 및 알림

### 메트릭 수집

```kotlin
// Micrometer 메트릭
meterRegistry.counter("elasticsearch.index.resolved.count", "type", "optimized").increment(indices.size)
meterRegistry.timer("elasticsearch.query.duration", "index_type", "optimized").record(duration)
```

### 로그 레벨

```yaml
logging:
  level:
    io.lambda256.clair.blockchain.infra.repository.index: DEBUG
```

### Alert 조건

- 인덱스 해석 실패율 > 5%
- Wildcard fallback 사용률 > 10%
- 쿼리 응답 시간 > 2초

---

---

## 구현 완료 내역

### ✅ Phase 1: 날짜 기반 최적화

**조건**: Network + EntityType + DateRange 모두 있음
**결과**: 특정 날짜 범위의 인덱스만 검색

**실측 성능:**
- TradeAction: 481ms → 285ms (**40.8% faster**)
- BridgeAction: 672ms → 541ms (**19.5% faster**)

### ✅ Phase 2: 네트워크 기반 최적화

**조건**: Network + EntityType만 있음 (날짜 없음)
**결과**: 특정 네트워크의 모든 인덱스 검색

**효과**: 다른 네트워크(Tron, Bitcoin, Polygon) 제외

### ✅ Phase 3: 다중 타입 최적화

**조건**: Network + Multiple EntityTypes (OR filter)
**결과**: 각 EntityType별로 네트워크 특정 인덱스 선택

**실측 성능:**
- Account Transactions: 11초 → 8.5초 (**23% faster**)

### ✅ Phase 4: Multi-Type Cursor 최적화

**조건**: 타입별 병렬 쿼리 + Application-level merge
**결과**: MultiTypeCursor 기반 pagination

**실측 성능:**
- searchGroupedAccountTransactions: 10~11초 → 4~5초 (**54% faster**)

### ✅ Phase 4-2: getTotalGroupedCount 빠른 추정

**개선**: Cardinality aggregation (1.5초) → 빠른 추정 (0.01초)

**실측 성능:**
- searchGroupedAccountTransactions: 4~5초 → 1.7~1.9초 (**83% faster** from baseline)
- 5회 평균: 1.78초

### ✅ Phase 5: Account Index Strategy

**개선**: `blockchain_documents` wildcard → network-specific account index

**효과**: 10x~100x faster (예상)

### ✅ Phase 6: Batch Size 최적화

**개선**: `batchSize = min(size * 2, 500)` → `min(max(size * 5, 100), 500)`

**실측 성능:**
- Binance address: 18.83초 → 11.42초 (**39% faster**)

### 최적화 매트릭스

| Network | EntityType | DateRange | 인덱스 패턴 | 효과 | Phase |
|---------|------------|-----------|------------|------|-------|
| ✅ | ✅ | ✅ | `ethereum_..._20240101_20240115` | 🟢 최고 | Phase 1 |
| ✅ | ✅ | ❌ | `ethereum_mainnet_blockchain_transfer_action*` | 🟡 좋음 | Phase 2 |
| ✅ | Multi | ❌ | 타입별 인덱스 (병렬) | 🟡 좋음 | Phase 4 |
| ✅ | ❌ | ❌ | `ethereum_mainnet_blockchain_account` | 🟡 좋음 | Phase 5 |
| ❌ | ✅ | ✅ | `*_blockchain_transfer_action*` | 🔴 느림 | Legacy |
| ❌ | ❌ | ❌ | `blockchain_documents` (alias) | 🔴 가장 느림 | Legacy |

### 전체 성능 개선 요약

- **날짜 필터 있음**: 20~40% faster (Phase 1)
- **날짜 필터 없음**: 네트워크별 격리 (Phase 2)
- **다중 타입 (ES 병합)**: 23% faster (Phase 3)
- **다중 타입 (App 병합)**: 54% faster (Phase 4)
- **다중 타입 + 빠른 추정**: **83% faster** (Phase 4-2) 🎉
- **Account 조회**: 10x~100x faster (Phase 5) ⚡
- **Grouped 트랜잭션**: 39% faster (Phase 6) ⚡

---

---

## 최신 구현 참조

> **⚠️ 이 문서는 레거시 아키텍처 설계 문서입니다.**
>
> **최신 구현 계획 및 실제 작업**은 아래 PRD 문서를 참조하세요:

### 📄 [Elasticsearch 인덱스 최적화 현황 및 개선 계획 (PRD)](../../../docs/PRD/elasticsearch-index-optimization-status.md)

**주요 변경사항:**
1. **인덱스명 생성 방식** → **ES 메타데이터 수집 방식**
2. **Backfill 무시**: `from...to...` 부분은 데이터팀 전용
3. **실제 종료일 확인**: ES aggregation으로 조회
4. **활성 인덱스 관리**: 최신 인덱스만 6시간마다 갱신
5. **DB 기반 조회**: PostgreSQL에 메타데이터 저장 후 쿼리

**구현 단계:**
- Phase 1: ES 인덱스 메타데이터 수집 Batch (2~3일)
- Phase 2: Grouped Search API 쿼리 최적화 (2일)
- Phase 3: 성능 테스트 (3일)

---

---

## 다음 단계

- ES 인덱스 명명 패턴 이해가 필요하면 → [ES Index 명명 규칙](./es-index-rules.md)
- 실제 구현 코드 확인이 필요하면 → [쿼리 최적화 구현](./query-optimization-implementation.md)
- ES 데이터 저장 구조 파악하려면 → [데이터 모델](./data-model.md)
- 전체 인덱스 전략 확인하려면 → [Elasticsearch 인덱스 전략](./elasticsearch.md)
