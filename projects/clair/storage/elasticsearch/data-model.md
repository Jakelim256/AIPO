---
title: Elasticsearch 데이터 모델 및 흐름
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/storage"
---
# Elasticsearch 데이터 모델 및 흐름

## TL;DR

ES에 저장된 **온톨로지 기반 블록체인 데이터**의 구조와 변환 과정입니다.

- **저장 구조**: Entity → **predicates[] 배열** (name-value 쌍)
- **타입별 value**: **value_keyword**, **value_long**, **value_date**, **value_uri** 등
- **변환 흐름**: BlockchainDocument → EntityType별 비즈니스 객체 (TransferAction 등)

Elasticsearch에 저장된 블록체인 데이터의 구조와 비즈니스 로직으로의 변환 과정을 설명합니다.

## 목차

1. [Ontology 기반 데이터 구조](#ontology-기반-데이터-구조)
2. [데이터 흐름 개요](#데이터-흐름-개요)
3. [BlockchainDocument 구조](#blockchaindocument-구조)
4. [Predicates 배열 구조](#predicates-배열-구조)
5. [데이터 타입 변환](#데이터-타입-변환)
6. [Entity ID 추출](#entity-id-추출)
7. [성능 최적화](#성능-최적화)
8. [에러 처리](#에러-처리)

---

## Ontology 기반 데이터 구조

Clair Service는 **Schema.org** 기반 온톨로지 모델을 사용하여 블록체인 데이터를 저장합니다.

### 핵심 개념

**Entity (엔티티):**
- 블록체인의 모든 객체 (Account, Transaction, Token 등)
- 고유한 URI 식별자 보유
- Predicates로 속성 표현

**Predicate (술어):**
- Entity의 속성을 표현하는 키-값 쌍
- Name-Value 구조
- 타입별 value 필드 (value_keyword, value_long, value_date 등)

**Triple (삼중항):**
- Subject (주어) - Predicate (술어) - Object (목적어)
- 예: `Account --owns--> Token`
- 그래프 관계 표현

### 예시: BlockchainTransferAction

```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "0xabcd..."
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x1234..."
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0x5678..."
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1000000000000000000",
        "v1": 1000000000000000000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "USDT"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-01-15T10:30:00.000Z"
    },
    {
      "name": "blockNumber",
      "value_long": 19123456
    }
  ],
  "sort_order": "000019123456000000010000000000000002",
  "updated_at": "2025-01-15T11:00:00.000Z"
}
```

---

## 데이터 흐름 개요

```
┌─────────────────────────────────────────────────────────────┐
│  Elasticsearch (Raw Data)                                   │
│  - BlockchainDocument with predicates array                 │
└──────────────────────┬──────────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────────┐
│  ElasticsearchEntityMapper                                  │
│  - Predicates → Domain Properties 변환                      │
│  - BigInt → BigDecimal 변환                                 │
│  - Entity ID 파싱                                           │
│  - Tag Enrichment 적용                                      │
└──────────────────────┬──────────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────────┐
│  Domain Objects (Kotlin Data Class)                        │
│  - TransferAction, TradeAction, BridgeAction               │
│  - Account, Token                                           │
└──────────────────────┬──────────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────────┐
│  Business Logic (Service Layer)                            │
│  - GraphService, SearchService, AutoTraceService           │
└──────────────────────┬──────────────────────────────────────┘
                       ↓
┌─────────────────────────────────────────────────────────────┐
│  API Response (JSON)                                        │
└─────────────────────────────────────────────────────────────┘
```

---

## BlockchainDocument 구조

Spring Data Elasticsearch 매핑:

```kotlin
@Document(indexName = "blockchain_documents")
data class BlockchainDocument(
    @Id
    @Field(type = FieldType.Keyword, name = "entity_id")
    val entityId: String,

    @Field(type = FieldType.Keyword, name = "entity_type")
    val entityType: String,

    @Field(type = FieldType.Keyword, name = "graph")
    val graph: String,

    @Field(type = FieldType.Nested)
    val predicates: List<EntityPredicate> = emptyList(),

    @Field(type = FieldType.Keyword, name = "sort_order")
    val sortOrder: String? = null,

    @Field(type = FieldType.Keyword, name = "updated_at")
    val updatedAt: String? = null
)
```

### 필드 설명

**entity_id (String):**
- Entity의 고유 식별자 (URI 형식)
- 예: `https://clairx.ai/BlockchainTransferAction/evm.1/{txHash}/{traceIndex}/{logIndex}`
- Document ID로도 사용

**entity_type (String):**
- Entity의 타입 (URI 형식)
- 예: `https://clairx.ai/BlockchainTransferAction`
- 타입별 필터링에 사용

**graph (String):**
- 소속 그래프 (URI 형식)
- 예: `https://clairx.ai/graph/ethereum/mainnet`
- 네트워크 식별

**predicates (List<EntityPredicate>):**
- Entity의 속성 배열 (Nested 타입)
- 모든 필드가 동적으로 저장

**sort_order (String, Optional):**
- 정렬용 복합 키
- 형식: `{blockNumber:12자리}{txIndex:6자리}{traceIndex:6자리}{logIndex:6자리}`
- 예: `000019123456000000010000000000000002`

**updated_at (String, Optional):**
- 마지막 업데이트 시간 (ISO 8601)

---

## Predicates 배열 구조

### EntityPredicate 모델

```kotlin
data class EntityPredicate(
    @Field(type = FieldType.Keyword, name = "name")
    val name: String,

    @Field(type = FieldType.Keyword, name = "value_keyword")
    val valueKeyword: String? = null,

    @Field(type = FieldType.Text, name = "value_string")
    val valueString: String? = null,

    @Field(type = FieldType.Long, name = "value_long")
    val valueLong: Long? = null,

    @Field(type = FieldType.Double, name = "value_double")
    val valueDouble: Double? = null,

    @Field(type = FieldType.Keyword, name = "value_date")
    val valueDate: String? = null,

    @Field(type = FieldType.Keyword, name = "value_uri")
    val valueUri: String? = null,

    @Field(type = FieldType.Object, name = "value_bigint")
    val valueBigint: BigIntValue? = null,

    @Field(type = FieldType.Boolean, name = "value_boolean")
    val valueBoolean: Boolean? = null,

    @Field(type = FieldType.Keyword, name = "value_type")
    val valueType: String? = null,

    @Field(type = FieldType.Keyword, name = "language")
    val language: String? = null,

    @Field(type = FieldType.Keyword, name = "graph")
    val graph: String? = null
)
```

### 타입별 Value 필드

| 타입 | 필드명 | 설명 | 예시 |
|-----|--------|-----|-----|
| Keyword | value_keyword | 정확한 매칭 (주소, 해시, 심볼 등) | "0xabcd...", "USDT" |
| String | value_string | Full-text 검색 | "Ethereum Mainnet" |
| Long | value_long | 정수 | 19123456 (blockNumber) |
| Double | value_double | 실수 | 1000.5 (fiatValue) |
| Date | value_date | ISO 8601 날짜 | "2025-01-15T10:30:00.000Z" |
| URI | value_uri | URI 참조 | "https://clairx.ai/..." |
| BigInt | value_bigint | 큰 정수 (5개 long) | Amount 값 |
| Boolean | value_boolean | True/False | true, false |

### Nested 쿼리 필수

Predicates는 **Nested 타입**이므로 반드시 nested 쿼리를 사용해야 합니다:

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "transactionId"}},
            {"term": {"predicates.value_keyword": "0xabcd..."}}
          ]
        }
      }
    }
  }
}
```

---

## 데이터 타입 변환

### BigInt → BigDecimal

BigInt 값은 **5개의 long 값** (v1 ~ v5)으로 분할 저장됩니다:

**Elasticsearch 저장:**
```json
{
  "name": "sentAmount.value",
  "value_bigint": {
    "v": "1000000000000000000",
    "v1": 1000000000000000000,
    "v2": 0,
    "v3": 0,
    "v4": 0,
    "v5": 0
  }
}
```

**Kotlin 변환:**
```kotlin
data class BigIntValue(
    val v: String,
    val v1: Long,
    val v2: Long,
    val v3: Long,
    val v4: Long,
    val v5: Long
)

fun convertBigIntToDecimal(
    bigIntValue: BigIntValue,
    decimals: Int
): BigDecimal {
    // v (String) 사용 (정확도 최고)
    val bigInteger = BigInteger(bigIntValue.v)

    // Decimals 적용
    return bigInteger.toBigDecimal()
        .divide(BigDecimal.TEN.pow(decimals))
}

// 사용 예시
val sentAmount = convertBigIntToDecimal(
    bigIntValue = predicates.find { it.name == "sentAmount.value" }?.valueBigint!!,
    decimals = 18
)
// → BigDecimal("1.0") (1 ETH)
```

### Amount Fields 변환

ElasticsearchEntityMapper에서 Amount 객체로 변환:

```kotlin
class ElasticsearchEntityMapper {
    fun mapToTransferAction(esDocument: BlockchainDocument): TransferAction {
        val predicates = esDocument.predicates

        // sentAmount 추출
        val sentAmount = extractAmount(predicates, "sentAmount")

        return TransferAction(
            id = esDocument.entityId,
            sentAmount = sentAmount,
            ...
        )
    }

    private fun extractAmount(
        predicates: List<EntityPredicate>,
        prefix: String
    ): Amount {
        val amountValue = predicates
            .find { it.name == "$prefix.value" }
            ?.valueBigint
            ?: throw IllegalStateException("Missing $prefix.value")

        val decimals = predicates
            .find { it.name == "$prefix.asset.decimals" }
            ?.valueLong?.toInt()
            ?: 18

        val symbol = predicates
            .find { it.name == "$prefix.asset.symbol" }
            ?.valueKeyword
            ?: "UNKNOWN"

        return Amount(
            amount = convertBigIntToDecimal(amountValue, decimals),
            token = Token(
                symbol = symbol,
                decimals = decimals,
                ...
            )
        )
    }
}
```

### Timestamp 변환

```kotlin
val blockTimestamp = predicates
    .find { it.name == "blockTimestamp" }
    ?.valueDate
    ?.let { Instant.parse(it) }
```

### Boolean 변환

```kotlin
val isStoppingPoint = predicates
    .find { it.name == "isStoppingPoint" }
    ?.valueBoolean
    ?: false
```

---

## Entity ID 추출

### EntityIdUtils 사용

Entity ID (URI)에서 필요한 정보를 추출합니다:

```kotlin
// Entity ID 예시
val entityId = "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1"

// 주소 추출
val address = EntityIdUtils.extractAddress(entityId)
// → "0xabcd..."

// 트랜잭션 해시 추출
val txHash = EntityIdUtils.extractTransactionId(entityId)
// → "0xabcd..."

// Network 추출
val network = EntityIdUtils.extractNetwork(entityId)
// → Network.ETHEREUM (evm.1)

// SubIndex 추출
val traceIndex = EntityIdUtils.extractTraceIndex(entityId)
// → 0
val logIndex = EntityIdUtils.extractLogIndex(entityId)
// → -1
```

### SubIndex 의미

**traceIndex / logIndex:**
- Native Token (ETH): `traceIndex ≠ -1, logIndex = -1`
- ERC-20 Token: `traceIndex = -1, logIndex ≠ -1`
- 동일 트랜잭션 내 여러 전송 구분

---

## 성능 최적화

### 1. _source 필터링

필요한 필드만 조회하여 네트워크 트래픽 감소:

```json
{
  "_source": {
    "includes": [
      "entity_id",
      "predicates.name",
      "predicates.value_keyword",
      "predicates.value_long"
    ]
  },
  "query": { ... }
}
```

### 2. Batch 조회

여러 엔티티를 한 번에 조회:

```kotlin
override suspend fun findByDocumentIds(
    ids: List<String>,
    batchSize: Int = 100
): Map<String, Entity> {
    val results = mutableMapOf<String, Entity>()

    // Mini-batch 방식으로 청킹
    ids.chunked(batchSize).forEach { chunk ->
        val queryBuilder = QueryBuilderFactory.createQueryBuilder()
            .withFilter(
                FilterFactory.terms(
                    FieldFactory.standard("entity_id"),
                    chunk
                )
            )
            .withPageSize(chunk.size)

        val searchHits = elasticsearchOperations.search(...)
        searchHits.forEach { hit ->
            val entity = entityMapper.mapBlockchainDocumentToEntity(hit)
            results[entity.id] = entity
        }
    }

    return results
}
```

### 3. 캐싱

자주 조회하는 데이터는 Caffeine 캐시 사용:

```kotlin
@Cacheable("native-tokens")
fun getNativeToken(network: String): NativeToken {
    return elasticsearchClient.search(...)
}
```

### 4. Predicate 검색 패턴

효율적인 predicate 값 추출:

```kotlin
fun extractPredicateValue(
    predicates: List<EntityPredicate>,
    name: String
): String? {
    return predicates
        .find { it.name == name }
        ?.valueKeyword
}

// 사용 예시
val sender = extractPredicateValue(predicates, "sender.accountAddress")
val recipient = extractPredicateValue(predicates, "recipient.accountAddress")
val tokenSymbol = extractPredicateValue(predicates, "sentAmount.asset.symbol")
```

---

## 에러 처리

### 필수 필드 검증

```kotlin
fun mapToTransferAction(esDocument: BlockchainDocument): TransferAction {
    val predicates = esDocument.predicates

    require(predicates.isNotEmpty()) {
        "Missing predicates in entity: ${esDocument.entityId}"
    }

    val sentAmount = extractAmount(predicates, "sentAmount")
        ?: throw IllegalStateException("Missing sentAmount")

    return TransferAction(
        id = esDocument.entityId,
        sentAmount = sentAmount,
        ...
    )
}
```

### Null 안전성

```kotlin
val recipient = predicates
    .find { it.name == "recipient.accountAddress" }
    ?.valueKeyword
    ?: run {
        logger.warn("Missing recipient in entity: ${esDocument.entityId}")
        "UNKNOWN"
    }
```

### BigInt 변환 에러 처리

```kotlin
fun convertBigIntToDecimal(
    bigIntValue: BigIntValue?,
    decimals: Int
): BigDecimal {
    if (bigIntValue == null) {
        logger.error("BigIntValue is null")
        return BigDecimal.ZERO
    }

    return try {
        BigInteger(bigIntValue.v)
            .toBigDecimal()
            .divide(BigDecimal.TEN.pow(decimals))
    } catch (e: NumberFormatException) {
        logger.error("Invalid BigInt format: ${bigIntValue.v}", e)
        BigDecimal.ZERO
    }
}
```

---

## 코드 위치

**Mapper:**
```
libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchEntityMapper.kt
```

**Document Model:**
```
libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/BlockchainEntity.kt
```

**Utils:**
```
libs/core/src/main/kotlin/io/lambda256/clair/core/utils/EntityIdUtils.kt
```

**Repository:**
```
libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchBlockchainEntityRepository.kt
```

---

---

## 다음 단계

- 온톨로지 모델 상세 구조 확인하려면 → [Ontology Model](../../domain/ontology/ontology-model.md)
- Entity ID 형식과 파싱 이해가 필요하면 → [Entity ID System](../../domain/entity-id-system.md)
- ES 인덱스 구조와 Alias 확인하려면 → [Elasticsearch 인덱스 전략](./elasticsearch.md)
- 인덱스 최적화 전략 파악하려면 → [인덱스 최적화](./optimization.md)
