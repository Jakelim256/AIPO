---
title: Elasticsearch 쿼리 최적화 구현 가이드
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/storage"
---
# Elasticsearch 쿼리 최적화 구현 가이드

## TL;DR

Network + EntityType + DateRange 기반 인덱스 선택으로 ES 쿼리 성능 최적화한 구현 가이드입니다.

- **핵심 개선**: Wildcard 70개 → 날짜 범위 필터로 1~3개 인덱스 (95% 감소)
- **아키텍처**: Service → Repository → IndexResolver → Strategy → IndexMetadataService
- **성능 향상**: Graph API 7배, Grouped Search 83% 개선

> **📌 문서 안내**
>
> - **문서 타입**: 실제 구현 기반 가이드
> - **작성일**: 2025-01-16
> - **최종 업데이트**: 2025-01-20 (Phase 7: Graph API 최적화 추가)
> - **목적**: ES 쿼리 최적화 전략의 실제 구현 사항 및 개발자 가이드
> - **대상 독자**: Investigation API 및 Batch 서비스 개발자

---

## 목차

1. [현재 적용된 최적화 전략 개요](#현재-적용된-최적화-전략-개요)
2. [아키텍처 및 주요 컴포넌트](#아키텍처-및-주요-컴포넌트)
3. [서비스 레이어 책임 vs ES 라이브러리 자동 처리](#서비스-레이어-책임-vs-es-라이브러리-자동-처리)
4. [IndexMetadata 시스템](#indexmetadata-시스템)
5. [개발자 가이드](#개발자-가이드)
6. [최적화 적용 매트릭스](#최적화-적용-매트릭스)
7. [성능 측정 결과](#성능-측정-결과)

---

## 현재 적용된 최적화 전략 개요

### 핵심 개선사항

**AS-IS (최적화 전)**:
```kotlin
// 모든 인덱스를 wildcard로 검색
val index = "ethereum_mainnet_blockchain_transfer_action*"
// → 70개+ 인덱스 모두 스캔
```

**TO-BE (최적화 후)**:
```kotlin
// 1. Network + EntityType 기반 인덱스 선택
val index = "ethereum_mainnet_blockchain_transfer_action*"
// → 특정 네트워크만 (Tron, Bitcoin 제외)

// 2. Network + EntityType + DateRange 기반 인덱스 선택
val indices = ["ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201",
               "ethereum_mainnet_blockchain_transfer_action_from20250215to20250228_20250215"]
// → 날짜 범위에 맞는 1~3개 인덱스만 검색 (95% 감소)
```

### 적용된 최적화 기법

| 최적화 기법 | 조건 | 효과 | 구현 상태 |
|------------|------|------|----------|
| **Network 기반 인덱스 선택** | Network 필터 있음 | 다른 네트워크 인덱스 제외 | ✅ 완료 |
| **EntityType 기반 인덱스 선택** | EntityType 지정 | 특정 타입 인덱스만 검색 | ✅ 완료 |
| **DateRange 기반 인덱스 선택** | 날짜 필터 있음 + 메타데이터 있음 | 95% 인덱스 감소 | ✅ 완료 |
| **Multi-Type 병렬 조회** | 여러 EntityType OR 필터 | 타입별 병렬 쿼리 | ✅ 완료 |
| **Account 인덱스 최적화** | Account 타입 | 네트워크별 account 인덱스 | ✅ 완료 |
| **Grouped Search 최적화** | 그룹화된 트랜잭션 조회 | 대표 레코드 제거 + 앱 레벨 그룹화 | ✅ 완료 |
| **Graph API 최적화** | Account Graph pagination | Network + Multiple EntityTypes + lastSeenId 기반 날짜 범위 | ✅ 완료 |

---

## 아키텍처 및 주요 컴포넌트

### 전체 아키텍처

```
┌─────────────────────────────────────────────────────────────────────┐
│  Service Layer (SearchService, GraphService, AutoTraceService)      │
│  - PropertySearchFilters 생성 (network, entityType, dateRange)      │
│  - Repository 호출                                                   │
└────────────────────────────┬────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────────┐
│  ElasticsearchBlockchainEntityRepository                            │
│  - 쿼리에서 network, entityType, dateRange 추출                     │
│  - IndexResolver.resolve() 호출                                     │
│  - IndexCoordinates 생성                                             │
│  - ES 쿼리 실행                                                      │
└────────────────────────────┬────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────────┐
│  DateBasedIndexResolver (Strategy Pattern)                          │
│  - 적절한 IndexGenerationStrategy 선택                              │
│  - Strategy.generate() 호출                                         │
│  - 실패 시 wildcard fallback                                        │
└────────────────────────────┬────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────────┐
│  IndexGenerationStrategy 구현체들                                   │
│  - TransferActionIndexStrategy (IndexMetadataService 사용)          │
│  - TradeActionIndexStrategy                                         │
│  - BridgeActionIndexStrategy                                        │
│  - BitcoinIndexStrategy                                             │
│  - AccountIndexStrategy                                             │
└────────────────────────────┬────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────────┐
│  IndexMetadataService (Investigation API)                           │
│  - 메모리 캐시 (ConcurrentHashMap)                                  │
│  - PostgreSQL 조회                                                   │
│  - 1시간마다 자동 갱신                                               │
└────────────────────────────┬────────────────────────────────────────┘
                             ↓
┌─────────────────────────────────────────────────────────────────────┐
│  PostgreSQL (index_metadata 테이블)                                 │
│  - Batch 서비스가 1시간마다 수집                                     │
│  - starting_date, data_range_to 저장                                │
└─────────────────────────────────────────────────────────────────────┘
```

### 주요 컴포넌트 설명

#### 1. IndexResolver (Strategy Pattern)

**위치**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/index/`

**역할**: 쿼리 컨텍스트에 맞는 인덱스 목록 반환

**구현**:
```kotlin
interface IndexResolver {
    fun resolve(context: IndexResolutionContext): List<String>
}

@Component
class DateBasedIndexResolver(
    private val strategies: List<IndexGenerationStrategy>  // Spring DI로 자동 주입
) : IndexResolver {
    override fun resolve(context: IndexResolutionContext): List<String> {
        // 1. Wildcard가 필요한 경우 즉시 반환
        if (context.requiresWildcard()) {
            return resolveWithWildcard(context)
        }

        // 2. 적절한 Strategy 찾기
        val strategy = strategies.firstOrNull {
            it.supports(context.entityType!!, context.network)
        }

        // 3. Strategy 실행 (실패 시 wildcard fallback)
        return try {
            strategy?.generate(context.network!!, context.entityType!!, context.dateRange)
                ?: resolveWithWildcard(context)
        } catch (e: Exception) {
            resolveWithWildcard(context)
        }
    }
}
```

**핵심 로직**:
- Spring DI로 모든 `IndexGenerationStrategy` 자동 주입
- `supports()` 메서드로 적절한 Strategy 선택
- 실패 시 자동 wildcard fallback (안전성 보장)

#### 2. IndexGenerationStrategy (전략 인터페이스)

**위치**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/index/IndexGenerationStrategy.kt`

**역할**: 엔티티 타입별로 최적화된 인덱스 생성 로직 제공

**인터페이스**:
```kotlin
interface IndexGenerationStrategy {
    /**
     * 이 Strategy가 지원하는 EntityType인지 확인
     */
    fun supports(entityType: EntityType, network: Network?): Boolean

    /**
     * 인덱스 목록 생성
     */
    fun generate(
        network: Network,
        entityType: EntityType,
        dateRange: DateRange?
    ): List<String>
}
```

**구현체 목록**:
- `TransferActionIndexStrategy` - Transfer 액션 (IndexMetadataService 사용)
- `TradeActionIndexStrategy` - Trade 액션 (연도별 인덱스)
- `BridgeActionIndexStrategy` - Bridge 액션 (연도별 인덱스)
- `BitcoinIndexStrategy` - Bitcoin UTXO (월별 인덱스)
- `AccountIndexStrategy` - Account (네트워크별 인덱스)

#### 3. IndexMetadataService

**위치**: `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/service/index/IndexMetadataService.kt`

**역할**: DB에서 인덱스 메타데이터를 조회하여 최적 인덱스 선택

**핵심 기능**:
1. **메모리 캐시** (ConcurrentHashMap)
2. **PostConstruct 초기화** (애플리케이션 시작 시)
3. **1시간마다 자동 갱신** (@Scheduled)
4. **날짜 범위 필터링**

**구현**:
```kotlin
@Service
class IndexMetadataService(
    private val repository: IndexMetadataRepository
) : io.lambda256.clair.blockchain.infra.repository.index.IndexMetadataService {

    // 메모리 캐시: network_type → List<IndexMetadataEntry>
    private val allIndexMetadata = ConcurrentHashMap<String, List<IndexMetadataEntry>>()

    @Volatile
    private var initialized = false

    override suspend fun findIndicesForQuery(
        network: Network,
        managedType: ManagedIndexType,
        from: LocalDate?,
        to: LocalDate?
    ): List<String> {
        // 초기화 전: wildcard fallback
        if (!initialized) {
            return listOf(buildWildcardPattern(network, managedType))
        }

        val cacheKey = "${network.name}_${managedType.name}"
        val metadata = allIndexMetadata[cacheKey]

        if (metadata.isNullOrEmpty()) {
            return listOf(buildWildcardPattern(network, managedType))
        }

        // 날짜 범위 필터링
        val filteredIndices = metadata
            .filter { entry ->
                val rangeFrom = from ?: LocalDate.MIN
                val rangeTo = to ?: LocalDate.MAX
                val entryTo = entry.dataRangeTo ?: LocalDate.MAX

                // 겹치는 구간이 있는지 확인
                entryTo >= rangeFrom && entry.startingDate <= rangeTo
            }
            .map { it.indexName }

        return filteredIndices.ifEmpty {
            listOf(buildWildcardPattern(network, managedType))
        }
    }

    @PostConstruct
    fun init() {
        runBlocking { loadAllMetadata() }
    }

    @Scheduled(fixedDelay = 3600000, initialDelay = 3600000) // 1시간마다
    fun refreshMetadataCache() {
        runBlocking { loadAllMetadata() }
    }
}
```

**성능 특징**:
- DB 조회 없이 메모리에서 즉시 반환 (1~5ms)
- 최대 1시간 lag (Batch 갱신 → Investigation 캐시 갱신)
- wildcard fallback으로 안전성 보장

#### 4. ElasticsearchBlockchainEntityRepository

**위치**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchBlockchainEntityRepository.kt`

**역할**: IndexResolver를 사용하여 최적화된 인덱스 선택 후 쿼리 실행

**핵심 메서드** (Multiple Entity Types 지원):
```kotlin
private fun determineIndexCoordinatesFromFilters(filters: PropertySearchFilters): IndexCoordinates? {
    val network = filters.network ?: return null

    // entityTypes에서 EntityType 목록 추출 (여러 타입 지원)
    val entityTypes = filters.entityTypes?.mapNotNull { entityTypeStr ->
        try {
            EntityType.fromString(entityTypeStr)
        } catch (e: Exception) {
            logger.debug("Failed to convert entity type: $entityTypeStr", e)
            null
        }
    }?.takeIf { it.isNotEmpty() }

    // entityTypes이 없으면 network만으로 인덱스 선택 (wildcard)
    if (entityTypes.isNullOrEmpty()) {
        return when (network) {
            Network.ETHEREUM -> IndexCoordinates.of("ethereum_mainnet_blockchain_*")
            Network.TRON -> IndexCoordinates.of("tron_mainnet_blockchain_*")
            Network.BITCOIN -> IndexCoordinates.of("bitcoin_mainnet_*")
            else -> null
        }
    }

    val dateRange = if (filters.startTime != null || filters.endTime != null) {
        DateRange.of(filters.startTime, filters.endTime)
    } else {
        null
    }

    // 여러 EntityType에 대해 IndexResolver를 통한 최적화된 인덱스 선택
    return try {
        val allIndices = entityTypes.flatMap { entityType ->
            val context = IndexResolutionContext.forSingleNetwork(
                network = network,
                entityType = entityType,
                dateRange = dateRange
            )
            indexResolver.resolve(context)
        }.distinct()

        if (allIndices.isNotEmpty()) {
            logger.info("[determineIndexCoordinatesFromFilters] IndexResolver selected ${allIndices.size} indices for network=${network.name}, types=${entityTypes.size}: $allIndices")
            IndexCoordinates.of(*allIndices.toTypedArray())
        } else {
            null
        }
    } catch (e: Exception) {
        logger.warn("[determineIndexCoordinatesFromFilters] Failed to use IndexResolver: ${e.message}")
        null
    }
}
```

**자동 처리**:
- Network, EntityTypes (복수), DateRange 자동 추출
- **Multiple Entity Types 병렬 처리** (flatMap으로 타입별 인덱스 수집)
- IndexResolver 실패 시 자동 fallback
- 개발자는 `PropertySearchFilters`만 제공하면 됨

**Graph API 사용 예시**:
```kotlin
// 4개 액션 타입을 한 번에 조회
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf(
        "https://clairx.ai/BlockchainTransferAction",
        "https://clairx.ai/BlockchainTradeAction",
        "https://clairx.ai/BlockchainBridgeDepositAction",
        "https://clairx.ai/BlockchainBridgeWithdrawAction"
    ),
    startTime = lastSeenTimestamp,
    endTime = timeRange.to
)

// → Repository가 자동으로:
// 1. 각 타입별 IndexResolver.resolve() 호출
// 2. 4개 타입의 인덱스 목록 수집 (flatMap)
// 3. 중복 제거 (distinct)
// 4. 단일 ES 쿼리로 실행 (IndexCoordinates.of(...))
```

---

## 서비스 레이어 책임 vs ES 라이브러리 자동 처리

### 서비스 레이어 (개발자) 책임

#### 1. PropertySearchFilters 올바르게 설정

**필수 필드**:
```kotlin
data class PropertySearchFilters(
    val network: Network? = null,                // ⚠️ 중요: 최적화 핵심
    val entityTypes: List<String>? = null,       // ⚠️ 중요: 복수 타입 지원 (Graph API에서 4개 타입 병렬 조회)
    val startTime: Instant? = null,              // ⚠️ 중요: 날짜 기반 최적화
    val endTime: Instant? = null,                // ⚠️ 중요: 날짜 기반 최적화
    val direction: TransactionDirection? = null,
    val fromAddress: String? = null,
    val toAddress: String? = null,
    // ...
)
```

**entityTypes 사용 예시**:
```kotlin
// 단일 타입
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction")
)

// 다중 타입 (Graph API)
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf(
        "https://clairx.ai/BlockchainTransferAction",
        "https://clairx.ai/BlockchainTradeAction",
        "https://clairx.ai/BlockchainBridgeDepositAction",
        "https://clairx.ai/BlockchainBridgeWithdrawAction"
    )
)
```

**예시 (Good)**:
```kotlin
// ✅ 최적화된 쿼리 (Network + EntityType + DateRange 모두 제공)
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction"),
    startTime = Instant.parse("2025-02-01T00:00:00Z"),
    endTime = Instant.parse("2025-02-28T23:59:59Z")
)

val results = repository.findByPropertyWithFilters(
    name = "sender.sameAs",
    value = "https://clairx.ai/BlockchainAccount/evm.1/0x1234...",
    filters = filters,
    limit = 50
)
// → 결과: 2개 인덱스만 검색 (95% 개선)
```

**예시 (Bad)**:
```kotlin
// ❌ 비효율적 쿼리 (network 누락)
val filters = PropertySearchFilters(
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction"),
    startTime = Instant.parse("2025-02-01T00:00:00Z"),
    endTime = Instant.parse("2025-02-28T23:59:59Z")
)
// → 결과: 모든 네트워크 인덱스 검색 (Ethereum, Tron, Bitcoin, Polygon 등)

// ❌ 비효율적 쿼리 (entityType 누락)
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    startTime = Instant.parse("2025-02-01T00:00:00Z"),
    endTime = Instant.parse("2025-02-28T23:59:59Z")
)
// → 결과: 모든 타입 인덱스 검색 (transfer, trade, bridge 등)

// ❌ 비효율적 쿼리 (dateRange 누락)
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction")
)
// → 결과: 70개 인덱스 모두 검색 (날짜 필터 없음)
```

#### 2. 쿼리 빌더 올바르게 사용

**Nested 쿼리 필수**:
```kotlin
// ✅ Correct: Nested 쿼리
val queryBuilder = QueryBuilderFactory.createQueryBuilder()
    .withFilter(
        FilterFactory.nested(
            path = "predicates",
            query = QueryFactory.bool()
                .must(FilterFactory.term(FieldFactory.nested("predicates.name"), "transactionId"))
                .must(FilterFactory.term(FieldFactory.nested("predicates.value_keyword"), txHash))
                .build()
        )
    )

// ❌ Wrong: Nested 없이 직접 필터 (동작하지 않음)
val queryBuilder = QueryBuilderFactory.createQueryBuilder()
    .withFilter(
        FilterFactory.term(FieldFactory.standard("predicates.value_keyword"), txHash)
    )
```

**Field 이름 주의**:
```kotlin
// ✅ Correct: predicates.name (이미 keyword 타입)
FilterFactory.term(
    FieldFactory.nested("predicates.name"),
    "transactionId"
)

// ❌ Wrong: predicates.name.keyword (존재하지 않음)
FilterFactory.term(
    FieldFactory.nested("predicates.name.keyword"),
    "transactionId"
)
```

### ES 라이브러리 자동 처리

#### 1. 인덱스 선택 자동화

**ElasticsearchBlockchainEntityRepository가 자동 처리**:
- PropertySearchFilters에서 network, entityType, dateRange 추출
- IndexResolver 호출하여 최적 인덱스 선택
- 실패 시 자동 wildcard fallback
- IndexCoordinates 생성 및 ES 쿼리 실행

**개발자는 신경 쓸 필요 없음**:
```kotlin
// 개발자 코드 (간단)
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf(EntityType.BLOCKCHAIN_TRANSFER_ACTION),
    dateRange = DateRange(...)
)
val results = repository.findByPropertyWithFilters(...)

// 라이브러리가 자동 처리:
// 1. IndexResolver.resolve() 호출
// 2. TransferActionIndexStrategy 선택
// 3. IndexMetadataService.findIndicesForQuery() 호출
// 4. 날짜 범위 필터링
// 5. IndexCoordinates 생성
// 6. ES 쿼리 실행
```

#### 2. Fallback 메커니즘

**3단계 Fallback**:
1. **IndexResolver 실패** → Legacy 로직 (network 기반)
2. **Legacy 로직 실패** → blockchain_documents alias (wildcard)
3. **ES 쿼리 실패** → Empty result 반환 (에러 없음)

**개발자는 에러 처리 불필요**:
```kotlin
// 어떤 경우에도 안전하게 동작 (빈 결과 또는 wildcard fallback)
val results = repository.findByPropertyWithFilters(...)
// → 항상 List<Entity> 반환 (예외 발생 안 함)
```

#### 3. 캐싱 자동화

**IndexMetadataService 캐싱**:
- PostConstruct로 애플리케이션 시작 시 자동 로드
- 1시간마다 자동 갱신
- 개발자는 캐시 관리 불필요

**Caffeine 캐싱** (선택적):
- `@Cacheable` 어노테이션으로 자동 적용
- 예: Native Token 정보, Tag 정보

#### 4. 쿼리 변환 자동화

**ElasticsearchQueryConverter가 자동 처리**:
- EntityQuery → Elasticsearch Query DSL 변환
- Nested 쿼리 자동 생성
- Filter → Must/Should/MustNot 변환
- Sort 자동 적용

**개발자는 QueryBuilder만 사용**:
```kotlin
val queryBuilder = QueryBuilderFactory.createQueryBuilder()
    .withFilter(...)
    .withSort(...)

// 라이브러리가 자동 변환:
// EntityQuery → Elasticsearch Query DSL
```

---

## IndexMetadata 시스템

### 아키텍처

```
┌──────────────────────────────────────────────────────────────┐
│  Batch Service (1시간마다)                                   │
│  - IndexMetadataTaskScheduler: Task 생성                     │
│  - IndexMetadataTaskConsumer: Task 처리                      │
│  - ElasticsearchIndexMetadataCollector: ES 메타데이터 수집   │
└────────────────────────┬─────────────────────────────────────┘
                         ↓
┌──────────────────────────────────────────────────────────────┐
│  PostgreSQL (index_metadata 테이블)                          │
│  - index_name, chain, entity_type                            │
│  - starting_date, data_range_to                              │
│  - doc_count, size_in_bytes                                  │
│  - is_active                                                 │
└────────────────────────┬─────────────────────────────────────┘
                         ↓
┌──────────────────────────────────────────────────────────────┐
│  Investigation API (1시간마다 캐시 갱신)                      │
│  - IndexMetadataService: 메모리 캐시                         │
│  - findIndicesForQuery(): 날짜 범위 필터링                   │
└──────────────────────────────────────────────────────────────┘
```

### DB 스키마

```sql
CREATE TABLE index_metadata (
    id BIGSERIAL PRIMARY KEY,
    index_name VARCHAR(255) NOT NULL,
    chain VARCHAR(50) NOT NULL,
    entity_type VARCHAR(50) NOT NULL,
    starting_date DATE NOT NULL,
    data_range_to DATE,              -- null이면 현재까지
    doc_count BIGINT,
    size_in_bytes BIGINT,
    is_active BOOLEAN DEFAULT true,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE INDEX idx_index_metadata_lookup
ON index_metadata(chain, entity_type, is_active, starting_date, data_range_to);
```

### Batch 수집 주기

**현재 설정**: 1시간마다 수집
```kotlin
@Scheduled(cron = "0 0 * * * *") // 매시 정각
fun createSyncTask()
```

**수집 내용**:
- Elasticsearch `_cat/indices` API 조회
- 인덱스명에서 starting_date 파싱
- Aggregation으로 실제 데이터 종료일(data_range_to) 조회
- doc_count, size_in_bytes 수집

**성능**:
- 소요 시간: ~0.6초 (134개 인덱스)
- DB 부하: 매우 낮음
- ES 부하: 매우 낮음 (metadata API만 사용)

### Investigation API 캐싱 주기

**현재 설정**: 1시간마다 갱신
```kotlin
@Scheduled(fixedDelay = 3600000, initialDelay = 3600000) // 1시간마다
fun refreshMetadataCache()
```

**캐시 구조**:
```kotlin
// ConcurrentHashMap<CacheKey, List<IndexMetadataEntry>>
// CacheKey: "ethereum_TRANSFER_ACTION"
// IndexMetadataEntry: (indexName, startingDate, dataRangeTo)
```

**쿼리 성능**:
- 메모리 조회: 1~5ms
- DB 조회 없음 (캐시 히트)
- 최대 lag: 1시간 (Batch 갱신 → Investigation 캐시 갱신)

---

## 개발자 가이드

### 1. 새로운 검색 API 개발 시

#### 기본 패턴

```kotlin
class SearchService(
    private val repository: BlockchainEntityRepository
) {

    suspend fun searchTransactions(
        network: Network,
        address: String,
        from: Instant?,
        to: Instant?,
        size: Int
    ): List<TransferAction> {

        // 1. PropertySearchFilters 생성 (⚠️ network, entityTypes, startTime/endTime 필수)
        val filters = PropertySearchFilters(
            network = network,  // ⚠️ 필수: 인덱스 최적화
            entityTypes = listOf("https://clairx.ai/BlockchainTransferAction"),  // ⚠️ 필수
            startTime = from,   // ⚠️ 권장: 날짜 기반 최적화
            endTime = to        // ⚠️ 권장: 날짜 기반 최적화
        )

        // 2. Repository 호출 (인덱스 선택 자동 처리)
        val results = repository.findByPropertyWithFilters(
            name = "sender.sameAs",
            value = "https://clairx.ai/BlockchainAccount/${network.idPrefix}/${address}",
            filters = filters,
            limit = size
        )

        // 3. 타입 변환 (필요 시)
        return results.filterIsInstance<TransferAction>()
    }
}
```

#### 체크리스트

- [ ] `PropertySearchFilters`에 `network` 설정 (필수)
- [ ] `PropertySearchFilters`에 `entityTypes` 설정 (필수, 복수 지원)
- [ ] `PropertySearchFilters`에 `startTime`/`endTime` 설정 (권장)
- [ ] Nested 쿼리 사용 (predicates 필터링 시)
- [ ] Field 이름 정확히 사용 (`.keyword` 서픽스 주의)

### 2. 다중 EntityType 조회

**시나리오**: Transfer, Trade, Bridge 모두 조회 (Graph API 패턴)

```kotlin
suspend fun searchAllActions(
    network: Network,
    address: String,
    startTime: Instant?,
    endTime: Instant?
): List<Entity> {

    // ✅ 방법 1: Repository가 자동 병렬 조회 (권장)
    val filters = PropertySearchFilters(
        network = network,
        entityTypes = listOf(
            "https://clairx.ai/BlockchainTransferAction",
            "https://clairx.ai/BlockchainTradeAction",
            "https://clairx.ai/BlockchainBridgeDepositAction",
            "https://clairx.ai/BlockchainBridgeWithdrawAction"
        ),
        startTime = startTime,
        endTime = endTime
    )

    return repository.findByPropertyWithFilters(
        name = "sender.sameAs",
        value = "https://clairx.ai/BlockchainAccount/${network.idPrefix}/${address}",
        filters = filters,
        limit = 100
    )
    // → Repository가 자동으로:
    // 1. 각 타입별 IndexResolver 호출 (flatMap)
    // 2. 타입별 인덱스 목록 수집 및 중복 제거
    // 3. 단일 ES 쿼리로 실행
    // 4. Application-level 정렬 및 필터링
}
```

**성능 특징**:
- 4개 타입의 인덱스를 한 번에 조회 (단일 ES 쿼리)
- 타입별 최적 인덱스 선택 (Transfer: 날짜 범위 인덱스, Trade/Bridge: 연도별 인덱스)
- Network 격리로 다른 네트워크 제외

### 3. 날짜 범위 추출

**API 요청에서 날짜 범위 추출 예시**:

```kotlin
@GetMapping("/transactions")
suspend fun getTransactions(
    @RequestParam network: Network,
    @RequestParam address: String,
    @RequestParam(required = false) from: String?,  // ISO 8601
    @RequestParam(required = false) to: String?     // ISO 8601
): ResponseEntity<List<TransferAction>> {

    // startTime, endTime 파싱
    val startTime = from?.let { Instant.parse(it) }
    val endTime = to?.let { Instant.parse(it) }

    val filters = PropertySearchFilters(
        network = network,
        entityTypes = listOf("https://clairx.ai/BlockchainTransferAction"),
        startTime = startTime,
        endTime = endTime
    )

    val results = searchService.searchTransactions(filters)
    return ResponseEntity.ok(results)
}
```

### 4. Bitcoin 특수 처리

**Bitcoin은 UTXO 모델이므로 다른 처리 필요**:

```kotlin
suspend fun searchBitcoinTransactions(
    address: String,
    startTime: Instant?,
    endTime: Instant?
): List<TransferAction> {

    // Bitcoin은 UTXOMoveAction을 조회
    val filters = PropertySearchFilters(
        network = Network.BITCOIN,
        entityTypes = listOf("https://clairx.ai/UTXOMoveAction"),  // ⚠️ UTXO_MOVE_ACTION
        startTime = startTime,
        endTime = endTime
    )

    val utxoActions = repository.findByPropertyWithFilters(
        name = "account.sameAs",
        value = "https://clairx.ai/BlockchainAccount/bitcoin/${address}",
        filters = filters,
        limit = 100
    )

    // UTXO → TransferAction 변환 (런타임)
    return utxoActions.map { utxo ->
        convertUTXOToTransferAction(utxo)
    }
}
```

### 5. 에러 처리

**기본 원칙**: Repository는 항상 빈 리스트 반환 (예외 발생 안 함)

```kotlin
// ✅ Good: 빈 리스트 체크만
val results = repository.findByPropertyWithFilters(...)
if (results.isEmpty()) {
    return emptyList()
}

// ❌ Bad: try-catch 불필요 (Repository가 예외 발생 안 함)
try {
    val results = repository.findByPropertyWithFilters(...)
} catch (e: Exception) {
    // 이 블록은 실행되지 않음
}
```

**IndexMetadata 초기화 전 동작**:
- IndexMetadataService가 초기화되지 않았으면 자동으로 wildcard 사용
- 개발자는 신경 쓸 필요 없음 (자동 fallback)

### 6. Graph API - Account Graph Pagination

**시나리오**: Account Graph에서 방향별 트랜잭션 조회 + Pagination

```kotlin
class GraphService(
    private val repository: BlockchainEntityRepository
) {

    suspend fun getAccountGraph(
        address: String,
        network: Network,
        direction: String,  // "in", "out", "all"
        lastSeenId: String?,
        limit: Int,
        timeRange: TimeRange
    ): List<Entity> {

        // 1. lastSeenId에서 timestamp 추출하여 날짜 기반 인덱스 최적화
        val lastSeenTimestamp = lastSeenId?.let { id ->
            try {
                val timestampStr = id.split("_").firstOrNull()
                timestampStr?.toLongOrNull()?.let { ts ->
                    java.time.Instant.ofEpochSecond(ts)
                }
            } catch (e: Exception) {
                null
            }
        }

        // 2. Graph API는 모든 액션 타입을 조회 (Transfer, Trade, BridgeDeposit, BridgeWithdraw)
        val actionEntityTypes = listOf(
            "https://clairx.ai/BlockchainTransferAction",
            "https://clairx.ai/BlockchainTradeAction",
            "https://clairx.ai/BlockchainBridgeDepositAction",
            "https://clairx.ai/BlockchainBridgeWithdrawAction"
        )

        // 3. direction에 따라 시간 필터 다르게 적용
        // - out: lastSeenId 이후 데이터 → startTime = lastSeenTimestamp
        // - in: lastSeenId 이전 데이터 → endTime = lastSeenTimestamp
        val searchFilters = when {
            lastSeenTimestamp != null && direction == "out" -> {
                PropertySearchFilters(
                    network = network,
                    entityTypes = actionEntityTypes,
                    startTime = lastSeenTimestamp,  // 이후 데이터
                    endTime = timeRange.to
                )
            }
            lastSeenTimestamp != null && direction == "in" -> {
                PropertySearchFilters(
                    network = network,
                    entityTypes = actionEntityTypes,
                    startTime = timeRange.from,
                    endTime = lastSeenTimestamp     // 이전 데이터
                )
            }
            else -> {
                PropertySearchFilters(
                    network = network,
                    entityTypes = actionEntityTypes,
                    startTime = timeRange.from,
                    endTime = timeRange.to
                )
            }
        }

        // 4. Repository 호출 (자동으로 4개 액션 타입 병렬 조회)
        val esLimit = limit * 50
        val allActions = repository.findByPropertyWithFilters(
            name = if (direction == "out") "sender.sameAs" else "recipient.sameAs",
            value = "https://clairx.ai/BlockchainAccount/${network.idPrefix}/${address}",
            filters = searchFilters,
            limit = esLimit
        )

        // 5. Application-level 필터링 및 정렬
        return allActions
            .filter { isAfterLastSeen(it, lastSeenId, direction) }
            .sortedByDescending { it.blockTimestamp }
            .take(limit)
    }
}
```

**성능 특징**:
- Network 기반 인덱스 선택 (Ethereum만)
- 4개 액션 타입 병렬 조회 (IndexResolver가 자동 처리)
- lastSeenId 기반 날짜 범위 최적화
  - direction=out, lastSeenId=2025-02-28: 2025-02-28 이후 인덱스만 (18개)
  - direction=in, lastSeenId=2025-01-01: 2024-01-01 ~ 2025-01-01 인덱스 (28개)
- **성능 개선**: 46.5초 → 6.3초 (7배 향상)

### 7. 성능 모니터링

**로그 레벨 설정**:
```yaml
logging:
  level:
    io.lambda256.clair.blockchain.infra.repository.index: DEBUG
```

**로그 예시**:
```
[DateBasedIndexResolver] Context requires wildcard: IndexResolutionContext(...)
[TransferActionIndexStrategy] Using DB indices for network=ethereum, dateRange=...: [...]
[IndexResolver] IndexResolver selected 2 indices: [ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201, ...]
```

---

## 최적화 적용 매트릭스

### 조건별 인덱스 선택 로직

| Network | EntityType | DateRange | 인덱스 선택 | 예상 개선 | 구현 상태 |
|---------|------------|-----------|------------|----------|----------|
| ✅ | ✅ | ✅ | DB 조회 (1~3개 인덱스) | **95%** | ✅ 완료 |
| ✅ | ✅ | ❌ | Network-specific wildcard | **좋음** | ✅ 완료 |
| ✅ | Multi | ❌ | 타입별 병렬 쿼리 | **좋음** | ✅ 완료 |
| ✅ | ❌ | ❌ | Network-specific account | **좋음** | ✅ 완료 |
| ❌ | ✅ | ✅ | All-network wildcard | **느림** | Legacy |
| ❌ | ❌ | ❌ | blockchain_documents alias | **가장 느림** | Legacy |

### 실제 인덱스 선택 예시

#### 시나리오 1: 최적 케이스
```kotlin
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction"),
    startTime = Instant.parse("2025-02-01T00:00:00Z"),
    endTime = Instant.parse("2025-02-15T00:00:00Z")
)

// → 인덱스 선택:
// ["ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201"]
// 1개 인덱스 (70개 중 98.5% 감소) ✅
```

#### 시나리오 2: 날짜 없음
```kotlin
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction")
)

// → 인덱스 선택:
// ["ethereum_mainnet_blockchain_transfer_action*"]
// 70개 인덱스 (다른 네트워크는 제외) 🟡
```

#### 시나리오 3: 다중 타입
```kotlin
val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf(
        "https://clairx.ai/BlockchainTransferAction",
        "https://clairx.ai/BlockchainTradeAction",
        "https://clairx.ai/BlockchainBridgeDepositAction"
    ),
    startTime = Instant.parse("2025-02-01T00:00:00Z"),
    endTime = Instant.parse("2025-02-28T23:59:59Z")
)

// → 인덱스 선택:
// [
//   "ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201",
//   "ethereum_mainnet_blockchain_trade_action__20250127",
//   "ethereum_mainnet_blockchain_bridge_deposit_action__20240101"
// ]
// 3개 인덱스 (타입별 병렬 조회) ✅
```

#### 시나리오 4: Network 누락 (Bad)
```kotlin
val filters = PropertySearchFilters(
    entityTypes = listOf("https://clairx.ai/BlockchainTransferAction"),
    startTime = Instant.parse("2025-02-01T00:00:00Z"),
    endTime = Instant.parse("2025-02-28T23:59:59Z")
)

// → 인덱스 선택:
// ["*_mainnet_blockchain_transfer_action*"]
// 모든 네트워크 인덱스 (Ethereum, Tron, Bitcoin, Polygon) ❌
```

#### 시나리오 5: Graph API - Direction 기반 날짜 최적화
```kotlin
// direction=out, lastSeenId=2025-02-28
val lastSeenTimestamp = Instant.parse("2025-02-28T00:00:00Z")

val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf(
        EntityType.BLOCKCHAIN_TRANSFER_ACTION,
        EntityType.BLOCKCHAIN_TRADE_ACTION,
        EntityType.BLOCKCHAIN_BRIDGE_DEPOSIT_ACTION,
        EntityType.BLOCKCHAIN_BRIDGE_WITHDRAW_ACTION
    ),
    startTime = lastSeenTimestamp,  // direction=out → 이후 데이터
    endTime = Instant.parse("2025-03-31T23:59:59Z")
)

// → 인덱스 선택:
// [
//   "ethereum_mainnet_blockchain_transfer_action_from20250301to20250314_20250301",
//   "ethereum_mainnet_blockchain_transfer_action_from20250315to20250331_20250315",
//   "ethereum_mainnet_blockchain_trade_action__20250127",
//   "ethereum_mainnet_blockchain_bridge_deposit_action__20240101",
//   "ethereum_mainnet_blockchain_bridge_withdraw_action__20240101"
// ]
// 18개 인덱스 (2025-02-28 이후) ✅
// 성능: 46.5s → 6.3s (7배 향상)
```

```kotlin
// direction=in, lastSeenId=2025-01-01
val lastSeenTimestamp = Instant.parse("2025-01-01T00:00:00Z")

val filters = PropertySearchFilters(
    network = Network.ETHEREUM,
    entityTypes = listOf(
        EntityType.BLOCKCHAIN_TRANSFER_ACTION,
        EntityType.BLOCKCHAIN_TRADE_ACTION,
        EntityType.BLOCKCHAIN_BRIDGE_DEPOSIT_ACTION,
        EntityType.BLOCKCHAIN_BRIDGE_WITHDRAW_ACTION
    ),
    startTime = Instant.parse("2024-01-01T00:00:00Z"),
    endTime = lastSeenTimestamp  // direction=in → 이전 데이터
)

// → 인덱스 선택:
// 28개 인덱스 (2024-01-01 ~ 2025-01-01)
// 모든 액션 타입 병렬 조회 ✅
```

---

## 성능 측정 결과

### Phase별 개선사항

| Phase | 최적화 기법 | 측정 결과 | 개선율 |
|-------|------------|----------|--------|
| Phase 1 | 날짜 기반 인덱스 선택 | TradeAction: 481ms → 285ms | **40.8%** |
| Phase 1 | 날짜 기반 인덱스 선택 | BridgeAction: 672ms → 541ms | **19.5%** |
| Phase 2 | 네트워크 기반 인덱스 선택 | 다른 네트워크 제외 | **좋음** |
| Phase 3 | 다중 타입 병렬 조회 (ES merge) | Account Transactions: 11s → 8.5s | **23%** |
| Phase 4 | Multi-Type Cursor (App merge) | Grouped Search: 10~11s → 4~5s | **54%** |
| Phase 4-2 | 빠른 Count 추정 | Grouped Search: 4~5s → 1.7~1.9s | **83%** (from baseline) |
| Phase 5 | Account Index Strategy | Account 조회 | **10x~100x faster** (예상) |
| Phase 6 | Batch Size 최적화 | Binance address: 18.83s → 11.42s | **39%** |
| Phase 7 | Graph API 최적화 | Account Graph: 46.5s → 6.3s | **700%** (7배 향상) |

### 전체 성능 개선 요약

**날짜 필터 있음**: 20~40% faster (Phase 1)
**날짜 필터 없음**: 네트워크별 격리 (Phase 2)
**다중 타입 (ES 병합)**: 23% faster (Phase 3)
**다중 타입 (App 병합)**: 54% faster (Phase 4)
**다중 타입 + 빠른 추정**: **83% faster** (Phase 4-2) 🎉
**Account 조회**: 10x~100x faster (Phase 5) ⚡
**Grouped 트랜잭션**: 39% faster (Phase 6) ⚡
**Graph API (Account Graph)**: **700% faster** (Phase 7) 🚀

---

## 관련 문서

- [인덱스 전략](elasticsearch.md) - Alias 및 인덱스 구조
- [데이터 모델](data-model.md) - Elasticsearch 저장 구조
- [인덱스 최적화 (레거시)](optimization.md) - 초기 설계 문서
- [PRD: 인덱스 최적화](../../../docs/PRD/to-do/es-query-optimization/elasticsearch-index-optimization-status.md) - 최신 개선 계획
- [Graph API Pagination](../../investigation/graph/pagination-and-optimization.md) - Graph API Pagination 및 성능 최적화 (Phase 7)
- [Search API Performance](../../investigation/search/performance-optimization.md) - Search API 성능 최적화
- [Naming Convention](../../domain/naming-convention.md) - 도메인 용어
- [Entity ID System](../../domain/entity-id-system.md) - Entity ID 형식
