---
title: Graph API Pagination and Optimization
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/investigation"
---
# Graph API Pagination and Optimization

## TL;DR

Graph API pagination 로직과 성능 최적화 전략입니다.

- **Pagination**: lastSeenId 기반 cursor pagination
- **인덱스 최적화**: direction + lastSeenId로 날짜 범위 추출 → 필요한 인덱스만 스캔
- **성능 개선**: 46.5초 → 6.3초 (7배 향상)

## 개요

Graph API는 블록체인 엔티티 간의 관계 그래프를 조회하는 API입니다. 이 문서는 Graph API의 pagination 로직과 성능 최적화 전략을 설명합니다.

## 주요 엔드포인트

### 1. Account Graph API
특정 계정의 트랜잭션 그래프를 조회합니다.

```
GET /api/v1/graphs/objects/account/{address}
GET /api/v1/sessions/{sessionId}/graph/objects/account/{address}
```

**파라미터:**
- `network`: 블록체인 네트워크 (ethereum, tron, bitcoin 등)
- `direction`: in (입금), out (출금), all (전체)
- `representation`: SIMPLE (직접 엣지만), DETAILED (액션 노드 포함)
- `limit`: 결과 제한 (기본값: 10)
- `sortBy`: 정렬 기준 (기본값: blockTimestamp)
- `sortOrder`: asc, desc (기본값: desc)
- `from`: 시작 시간 (ISO 8601)
- `to`: 종료 시간 (ISO 8601)
- `lastSeenId`: cursor 기반 pagination용

### 2. Transaction Graph API
특정 트랜잭션의 모든 액션 그래프를 조회합니다.

```
GET /api/v1/graphs/actions/transaction/{txHash}
GET /api/v1/sessions/{sessionId}/graph/actions/transaction/{txHash}
```

**파라미터:**
- `network`: 블록체인 네트워크
- `representation`: SIMPLE, DETAILED
- `fromAddress`: 발신자 주소 필터
- `toAddress`: 수신자 주소 필터
- `lastSeenId`: cursor 기반 pagination용
- `sortOrder`: asc, desc

## Pagination 로직

### Direction 기반 필터링

Graph API의 핵심은 **direction과 lastSeenId의 조합**입니다.

#### direction=out (출금)
- **의미**: 해당 계정이 **전송자**인 트랜잭션 조회
- **lastSeenId가 있을 때**: lastSeenId **이후**의 트랜잭션 조회
- **정렬**: sortOrder에 따라 결과 정렬 (desc: 최신 → 과거, asc: 과거 → 최신)

```kotlin
// direction=out 필터링 로직
if (direction == "out" && lastSeenId != null) {
    // entityTimestamp > lastSeenTimestamp인 엔티티만 조회
    if (entityTimestamp > lastSeenTimestamp) {
        true
    } else if (entityTimestamp == lastSeenTimestamp) {
        entitySortOrder > lastSeenSortOrder  // 동일 시간이면 sortOrder 비교
    } else {
        false
    }
}
```

**예시:**
```bash
# lastSeenId = 2024-01-01 00:00:00인 경우
# 결과: 2024-01-01 00:01:11, 00:02:30, ... (모두 이후)
GET /api/v1/graphs/objects/account/0x28c6c06298d514db089934071355e5743bf21d60?direction=out&lastSeenId=1704067200_...
```

#### direction=in (입금)
- **의미**: 해당 계정이 **수신자**인 트랜잭션 조회
- **lastSeenId가 있을 때**: lastSeenId **이전**의 트랜잭션 조회
- **정렬**: sortOrder에 따라 결과 정렬

```kotlin
// direction=in 필터링 로직
if (direction == "in" && lastSeenId != null) {
    // entityTimestamp < lastSeenTimestamp인 엔티티만 조회
    if (entityTimestamp < lastSeenTimestamp) {
        true
    } else if (entityTimestamp == lastSeenTimestamp) {
        entitySortOrder < lastSeenSortOrder
    } else {
        false
    }
}
```

**예시:**
```bash
# lastSeenId = 2025-01-01 00:00:00인 경우
# 결과: 2024-12-31 23:59:59, 23:58:30, ... (모두 이전)
GET /api/v1/graphs/objects/account/0x28c6c06298d514db089934071355e5743bf21d60?direction=in&lastSeenId=1735689600_...
```

#### direction=all (전체)
- **의미**: 해당 계정이 **전송자 또는 수신자**인 모든 트랜잭션 조회
- **lastSeenId가 있을 때**: lastSeenId와 다른 모든 엔티티 조회

### Transaction Graph의 Direction 추론

Transaction Graph API는 `fromAddress`/`toAddress` 파라미터로 direction을 추론합니다:

```kotlin
val inferredDirection = when {
    fromAddress != null && toAddress == null -> "out"  // 발신자 기준
    fromAddress == null && toAddress != null -> "in"   // 수신자 기준
    else -> "all"                                       // 둘 다 또는 둘 다 없음
}
```

## Index 선택 최적화

### Multiple Entity Types

Graph API는 **4개의 액션 타입**을 동시에 조회합니다:

```kotlin
val actionEntityTypes = listOf(
    "https://clairx.ai/BlockchainTransferAction",        // 토큰 전송
    "https://clairx.ai/BlockchainTradeAction",          // DEX 거래
    "https://clairx.ai/BlockchainBridgeDepositAction",  // 브리지 입금
    "https://clairx.ai/BlockchainBridgeWithdrawAction"  // 브리지 출금
)
```

이는 Search API처럼 **병렬 쿼리**로 실행됩니다.

### Network 기반 Index 선택

`PropertySearchFilters`를 통해 네트워크별 인덱스를 선택합니다:

```kotlin
val searchFilters = PropertySearchFilters(
    network = network,                // Ethereum, Tron, Bitcoin 등
    entityTypes = actionEntityTypes,  // 4개 액션 타입
    startTime = timeRange.from,
    endTime = timeRange.to
)
```

**결과:**
- Ethereum 쿼리: `ethereum_mainnet_blockchain_*` (Ethereum 인덱스만)
- Tron 쿼리: `tron_mainnet_blockchain_*` (Tron 인덱스만)
- 기존 (최적화 전): `blockchain_documents` (모든 네트워크 인덱스)

### lastSeenId 기반 날짜 범위 최적화

`lastSeenId`에서 timestamp를 추출하여 인덱스 선택을 최적화합니다:

```kotlin
// lastSeenId 형식: {timestamp}_{blockNumber}_{...}
val lastSeenTimestamp = lastSeenId?.let { id ->
    val timestampStr = id.split("_").firstOrNull()
    timestampStr?.toLongOrNull()?.let { ts ->
        java.time.Instant.ofEpochSecond(ts)
    }
}

// direction에 따라 시간 필터 다르게 적용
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
```

**Index 선택 결과:**
```
# direction=out, lastSeenId=2025-02-28
→ 인덱스: ethereum_mainnet_blockchain_transfer_action_from20250301to20250314_20250301, ...
→ 18개 인덱스 선택 (2025-02-28 이후)

# direction=in, lastSeenId=2025-01-01
→ 인덱스: ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101, ...
→ 28개 인덱스 선택 (2024-01-01 ~ 2025-01-01)
```

### IndexResolver를 통한 최적 인덱스 선택

`ElasticsearchBlockchainEntityRepository`는 `IndexResolver`를 사용하여 최적의 인덱스를 선택합니다:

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

    // 날짜 범위 추출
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

## 성능 최적화 결과

### Account Graph API (direction=out)

**최적화 전:**
```
- 쿼리 시간: 46,527ms (46.5초)
- 조회 엔티티 수: 500개
- 사용 인덱스: blockchain_documents (모든 네트워크)
- 문제: Elasticsearch에서 Ethereum, Tron, Bitcoin 인덱스를 동시에 스캔
```

**최적화 후:**
```
- 쿼리 시간: 6,344ms (6.3초)
- 조회 엔티티 수: 1,000개
- 사용 인덱스: ethereum_mainnet_blockchain_* (18개 인덱스)
- 개선 사항:
  ✅ Network 기반 인덱스 선택
  ✅ lastSeenId 기반 날짜 범위 최적화
  ✅ 4개 액션 타입 병렬 쿼리
  ✅ IndexResolver를 통한 최적 인덱스 선택
```

**성능 향상:**
- **7배 성능 향상** (46.5초 → 6.3초)
- 조회 엔티티 수 2배 증가 (500 → 1,000)
- 실질적 성능 향상: **약 14배**

### ES Limit 최적화

`findByPropertyWithFilters()`의 ES 쿼리 limit도 최적화됩니다:

```kotlin
// esLimit = limit * 50으로 설정
val esLimit = limit * 50

// 예: limit=10이면 ES에서 500개 조회 후 필터링
// 예: limit=50이면 ES에서 2,500개 조회 후 필터링
```

## Transaction Graph 주소 필터링

Transaction Graph에서 `fromAddress`/`toAddress`로 필터링할 때 주의사항:

```kotlin
// 주소 속성은 URI 형식으로 저장됨
val senderUri = entity.properties["sender.sameAs"] as? String
// 예: "https://clairx.ai/BlockchainAccount/evm.1/0x28c6c06298d514db089934071355e5743bf21d60"

// 주소 추출
val senderAddress = senderUri?.substringAfterLast("/")?.lowercase()
// 예: "0x28c6c06298d514db089934071355e5743bf21d60"

// 필터링
if (senderAddress == fromAddress.lowercase()) {
    // 매칭
}
```

**속성 이름:**
- `sender.sameAs`: 발신자 계정 URI
- `recipient.sameAs`: 수신자 계정 URI
- ~~`senderAddress`~~: 존재하지 않음 (오류)
- ~~`recipientAddress`~~: 존재하지 않음 (오류)

## Known Issues

### 1. sortOrder는 정렬만 담당
- `sortOrder=desc`: 결과를 최신 → 과거 순으로 정렬
- `sortOrder=asc`: 결과를 과거 → 최신 순으로 정렬
- **필터링은 direction이 담당** (out=이후, in=이전)

### 2. Multiple Entity Types 필수
Graph API는 반드시 4개 액션 타입을 모두 조회해야 합니다. 단일 타입만 조회하면 Trade, Bridge 액션을 놓칠 수 있습니다.

### 3. Index 선택 검증
ES 쿼리 로그에서 실제 선택된 인덱스를 확인하세요:
```
[determineIndexCoordinatesFromFilters] IndexResolver selected 18 indices for network=ETHEREUM, types=4: [ethereum_mainnet_blockchain_transfer_action_from20250301to20250314_20250301, ...]
```

## 관련 문서

- [Search API Performance Optimization](../search/performance-optimization.md)
- [AutoTrace Execution Flow](../autotrace/execution-flow.md)
- [Index Strategy](../../storage/elasticsearch/elasticsearch.md)
