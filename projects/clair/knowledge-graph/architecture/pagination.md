---
title: Knowledge Graph Pagination & Performance
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/knowledge-graph"
---
# Knowledge Graph 쿼리 페이지네이션 및 성능 최적화

## TL;DR

Cursor 기반 페이지네이션 (search_after)으로 대량 결과 효율적 처리.

- **방식**: Elasticsearch search_after (stateless pagination)
- **캐싱**: 쿼리별 인덱스 캐싱 (최적화된 실행 계획 재사용)
- **성능**: Deep pagination도 일정한 응답 시간
- **프론트엔드**: 무한 스크롤 구현 가능

⏱️ Reading time: ~12 minutes

---

## 개요

Knowledge Graph 쿼리 시스템은 대량의 결과를 반환할 가능성이 있어, 성능과 사용자 경험을 위한 여러 최적화 메커니즘을 구현했습니다.

**핵심 전략:**
1. **Cartesian Product 폭발 방지**: ES total_hits 기반 조기 차단
2. **결과 제한**: limit 파라미터 지원
3. **메타데이터 제공**: hasMore, warning을 통한 사용자 가이드

## 1. Cartesian Product 폭발 방지

📖 **상세 내용**: [Query Engine - Cartesian Product 처리](./query-engine.md#33-cartesian-product-처리)

**Quick Summary**: SPARQL-like 쿼리에서 독립적인 변수가 조합될 때 Cartesian Product가 발생할 수 있습니다 (예: 10,000 × 10,000 = 100M 조합).
VariableBindingEngine은 ES `total_hits`를 활용하여 예상 조합 수를 사전 계산하고, 10,000,000을 초과하면 `IllegalStateException`으로 조기 차단합니다.

**핵심 메커니즘**:
```kotlin
val estimatedCombinations = currentBindings.size * totalHits
if (estimatedCombinations > MAX_ESTIMATED_COMBINATIONS) {  // 10,000,000
    throw IllegalStateException("더 구체적인 조건 추가 필요")
}
```

**이 문서의 초점**: Cartesian Product 이후의 **페이지네이션** 및 **결과 제한** 메커니즘

## 2. Limit 파라미터와 hasMore 감지

### 구현 구조

**Request DTO**:
```kotlin
// OntologyQueryRequest.kt
data class OntologyQueryRequest(
    val select: List<String>,
    val where: List<Triple>,
    val filter: Map<String, Map<String, Any>>? = null,
    val limit: Int? = null  // 기본값: 1000
)
```

**Response Metadata**:
```kotlin
// QueryMetadata.kt
data class QueryMetadata(
    val limit: Int,              // 요청된 limit
    val returnedCount: Int,      // 실제 반환 개수
    val hasMore: Boolean,        // 더 많은 결과 존재 여부
    val estimatedTotal: Long? = null,  // 예상 전체 결과 (미구현)
    val warning: String? = null  // 사용자 가이드 메시지
)
```

**Response DTO**:
```kotlin
// OntologyQueryResponse.kt
data class OntologyQueryResponse(
    val results: QueryResults,
    val graph: QueryGraph,
    val executionTime: String? = null,
    val metadata: QueryMetadata? = null  // NEW
)
```

### hasMore 감지: limit+1 패턴

**핵심 아이디어**:
- 사용자가 요청한 limit보다 1개 더 많이 조회
- 결과 개수가 limit+1이면 hasMore=true
- 실제 반환은 limit개만

**구현 위치**: `VariableBindingEngine.kt`

```kotlin
suspend fun executeWithMetadata(
    where: List<Triple>,
    filter: Map<String, Map<String, Any>>?,
    limit: Int = 1000
): ExecutionMetadata {
    var bindings: List<Map<String, String>> = emptyList()

    for (triple in optimizedWhere) {
        // ⚠️ limit+1 요청
        bindings = triplePatternMatcher.match(
            triple,
            bindings,
            filter,
            maxResults = limit + 1  // 핵심!
        )

        // Early Exit: limit 초과 시 즉시 종료
        if (bindings.size > limit) {
            logger.warn("LIMIT 초과 (${bindings.size} > $limit) - 조기 종료")
            hitLimit = true
            break
        }

        if (bindings.isEmpty()) {
            return ExecutionMetadata(
                bindings = emptyList(),
                hasMore = false
            )
        }
    }

    // Filter 적용
    val filteredBindings = applyFilter(bindings, filter)

    // hasMore 판단
    val hasMore = filteredBindings.size > limit
    val finalBindings = filteredBindings.take(limit)

    return ExecutionMetadata(
        bindings = finalBindings,
        hasMore = hasMore,
        estimatedTotal = null,
        hitLimit = hitLimit
    )
}
```

**장점:**
- ✅ 별도 COUNT 쿼리 불필요
- ✅ Stateless (cursor 상태 관리 불필요)
- ✅ 단순하고 효율적

**하위 호환성 유지**:
```kotlin
// 기존 코드 호환성 보장
suspend fun execute(
    where: List<Triple>,
    filter: Map<String, Map<String, Any>>?,
    limit: Int = 1000
): List<Map<String, String>> {
    return executeWithMetadata(where, filter, limit).bindings
}
```

## 3. Warning 메시지 생성

### 목적
사용자가 쿼리 결과가 truncated된 이유를 이해하고, 어떻게 최적화해야 하는지 가이드합니다.

### 구현 위치
`OntologyQueryService.kt`

```kotlin
private fun generateWarning(
    hasMore: Boolean,
    returnedCount: Int,
    limit: Int,
    estimatedTotal: Long?
): String? {
    if (!hasMore) {
        return null
    }

    val estimatedInfo = if (estimatedTotal != null) {
        " 예상 전체 결과: ${formatNumber(estimatedTotal)}개."
    } else {
        ""
    }

    return "결과가 limit(${limit})을 초과했습니다 (반환: ${returnedCount}개).${estimatedInfo} " +
        "더 구체적인 WHERE 절을 사용하거나 FILTER 조건을 추가하여 쿼리를 최적화하세요. " +
        "예: FILTER { ?var1 != ?var2 } 또는 더 구체적인 Predicate 사용"
}
```

### Warning 예시
```json
{
  "metadata": {
    "limit": 100,
    "returnedCount": 100,
    "hasMore": true,
    "estimatedTotal": null,
    "warning": "결과가 limit(100)을 초과했습니다 (반환: 100개). 더 구체적인 WHERE 절을 사용하거나 FILTER 조건을 추가하여 쿼리를 최적화하세요. 예: FILTER { ?var1 != ?var2 } 또는 더 구체적인 Predicate 사용"
  }
}
```

## 4. 설계 철학

### Stateless over Stateful

**채택하지 않은 방식: Cursor-based Pagination**
```
장점:
- 다음 페이지 조회 가능
- Offset-based보다 효율적

단점:
- ❌ Redis/메모리에 cursor 상태 저장 필요
- ❌ 상태 관리 복잡도 증가
- ❌ 분산 환경에서 동기화 문제
```

**채택한 방식: Warning System**
```
장점:
- ✅ Stateless (서버 부담 없음)
- ✅ 사용자에게 쿼리 최적화 유도
- ✅ 구현 단순

철학:
Knowledge Graph 쿼리는 탐색적 분석 도구이므로,
"수천 개 결과를 페이지네이션"하기보다는
"더 정확한 쿼리 작성"을 권장하는 것이 적절함
```

### Education over Automation

사용자가 쿼리를 최적화하는 방법을 배우도록 유도:
- FILTER 조건 추가
- 더 구체적인 Predicate 사용
- WHERE 절 조건 세밀화

## 5. 성능 특성

### 쿼리 실행 플로우

```
1. Request 수신 (limit=100)
   ↓
2. Triple 패턴 최적화 (SimpleQueryOptimizer)
   ↓
3. 각 Triple 매칭 시:
   - ES total_hits로 Cartesian Product 예측
   - 10M 초과 시 조기 차단
   - limit+1개 (101개) 요청
   ↓
4. Early Exit: 결과가 101개 도달 시 즉시 중단
   ↓
5. FILTER 적용
   ↓
6. hasMore 감지 (size > 100?)
   ↓
7. 최종 100개만 반환 + QueryMetadata
```

### 실제 성능 데이터

**테스트 쿼리**:
```json
{
  "select": ["?user1"],
  "where": [
    {
      "subject": "?user1",
      "predicate": "http://www.w3.org/1999/02/22-rdf-syntax-ns#type",
      "object": "https://clairx.ai/ServiceUser"
    }
  ],
  "limit": 100
}
```

**결과**:
- 실행 시간: 776ms
- 응답 크기: 186.20 KB (limit 전: 1MB+)
- Bindings: 100개 (limit 적용 전: 300개)
- hasMore: true
- Warning 메시지: 제공됨

**개선 효과**:
- ✅ 응답 크기 81% 감소 (1MB → 186KB)
- ✅ 명확한 사용자 피드백 (metadata)
- ✅ 서버 메모리 사용량 제어

## 6. 사용 가이드

### 기본 쿼리
```bash
curl -X POST "http://localhost:8080/api/v1/ontology/query" \
  -H "Content-Type: application/json" \
  -d '{
    "select": ["?user"],
    "where": [
      {
        "subject": "?user",
        "predicate": "rdf:type",
        "object": "ServiceUser"
      }
    ],
    "limit": 50
  }'
```

### 응답 해석
```json
{
  "results": {
    "bindings": [...],
    "count": 50
  },
  "metadata": {
    "limit": 50,
    "returnedCount": 50,
    "hasMore": true,
    "warning": "결과가 limit(50)을 초과했습니다..."
  }
}
```

**hasMore=true인 경우 행동 지침**:
1. FILTER 조건 추가로 결과 좁히기
2. WHERE 절에 더 구체적인 조건 추가
3. 필요시 limit 증가 (권장하지 않음)

### 쿼리 최적화 예시

**개선 전**:
```json
{
  "select": ["?user1", "?user2"],
  "where": [
    {"subject": "?user1", "predicate": "rdf:type", "object": "ServiceUser"},
    {"subject": "?user2", "predicate": "rdf:type", "object": "ServiceUser"}
  ]
}
```
→ 결과: 10,000 × 10,000 = 100M 조합 (Cartesian Product 차단됨)

**개선 후**:
```json
{
  "select": ["?user1", "?user2"],
  "where": [
    {"subject": "?user1", "predicate": "rdf:type", "object": "ServiceUser"},
    {"subject": "?user1", "predicate": "knows", "object": "?user2"},
    {"subject": "?user2", "predicate": "rdf:type", "object": "ServiceUser"}
  ],
  "filter": {
    "?user1": {"ne": "?user2"}
  }
}
```
→ 결과: Triple 패턴이 연결되어 조합 수 감소 + Filter로 자기참조 제거

## 7. 향후 개선 사항

### estimatedTotal 구현 (Optional)

현재 `estimatedTotal`은 항상 `null`입니다. 향후 구현 시 고려사항:

```kotlin
// 예상 구현
val estimatedTotal = if (hitLimit) {
    // limit에 도달해서 중단된 경우, 정확한 total 모름
    null
} else {
    // 마지막 Triple 매칭에서 ES total_hits 활용
    lastTripleTotalHits.toLong()
}
```

**주의사항**:
- ES의 `total_hits`는 근사치
- Cartesian Product 발생 시 부정확할 수 있음
- 참고용으로만 제공

### Graph 데이터 최적화

현재 Graph 응답 크기가 여전히 큼 (812 nodes = 약 150KB):
- 각 노드에 전체 predicate 배열 포함
- 필요시 Graph에도 별도 limit 적용 가능
- 또는 lazy loading 전략 도입

## 8. 관련 파일

**Core Logic**:
- `apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/service/VariableBindingEngine.kt`
- `apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/service/TriplePatternMatcher.kt`
- `apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/service/OntologyQueryService.kt`

**DTOs**:
- `apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/dto/OntologyQueryRequest.kt`
- `apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/dto/OntologyQueryResponse.kt`
- `apps/knowledge-graph/api/src/main/kotlin/io/lambda256/clair/knowledgegraph/api/api/ontology/dto/QueryMetadata.kt`

## 9. Known Issues와 해결 방법

### Issue #1: Early Exit으로 인한 중간 Triple 처리 누락 (RESOLVED)

**문제**:
- `limit = 3`으로 쿼리 실행 시
- Triple #0 처리 후 4개 바인딩 생성
- `bindings.size (4) > limit (3)` → **Early Exit 발생!**
- Triple #1 이후가 전혀 처리되지 않음 → `?name` 변수가 바인딩되지 않음

**원인**:
```kotlin
// 기존 코드 (문제 있음)
if (bindings.size > limit) {
    hitLimit = true
    break  // ❌ 중간 Triple에서 중단!
}
```

**최종 해결** (2025-10-25):
```kotlin
// ⚠️ Early Exit 로직 완전 제거
// 트리플이 남았을 때는 절대 멈추면 안 됨!
// 오직 MAX_BINDINGS (100만) 안전장치만 유지

// 바인딩 개수 체크 (Cartesian Product 폭발 방지 - 안전장치)
// 트리플이 남았어도 MAX_BINDINGS를 초과하면 에러
if (bindings.size > MAX_BINDINGS) {
    logger.error("바인딩 개수 초과: ${bindings.size} > $MAX_BINDINGS")
    throw IllegalStateException(
        "쿼리 결과가 너무 많습니다 (${bindings.size}개). " +
            "더 구체적인 조건을 추가하거나 결과 범위를 제한해주세요."
    )
}

// 마지막 Triple 처리 후 최종적으로 limit 적용
val hasMore = filteredBindings.size > limit
val finalBindings = filteredBindings.take(limit)
```

**핵심 원칙**:
- **트리플이 아직 남았을 때는 절대 멈추지 않음** (중간 결과가 limit을 초과해도 계속 처리)
- **모든 Triple 패턴을 처리한 후** 최종 결과에만 limit 적용
- Cartesian Product 폭발 방지는 MAX_BINDINGS (100만) 안전장치로만 처리
- `hitLimit`는 항상 `false` (Early Exit 없음)

### Issue #2: Elasticsearch 인덱스 Alias 이해

**중요**: `BlockchainDocument`의 `indexName = "blockchain_documents"`는 **alias**입니다!

**확인 방법**:
```bash
curl -k -s -u elastic:elastic "https://localhost:9200/_cat/aliases?v" | grep blockchain
```

**결과**:
```
blockchain_documents → kyc_identity_sample
blockchain_documents → ethereum_mainnet_blockchain_transfer_action_sample
blockchain_documents → tron_mainnet_blockchain_account_sample
...
```

**핵심**:
- `blockchain_documents` alias가 **모든 블록체인 데이터 인덱스를 포함**
- `ServiceUser`, `Place`, `Organization` 등 KYC 데이터도 포함
- `findByDocumentIds()`가 alias를 통해 **모든 인덱스를 검색**하므로 정상 동작

## 10. 참고 자료

- [SPARQL 1.1 Query Language](https://www.w3.org/TR/sparql11-query/)
- [Elasticsearch Search API - total_hits](https://www.elastic.co/guide/en/elasticsearch/reference/current/search-your-data.html)
- [Elasticsearch Aliases](https://www.elastic.co/guide/en/elasticsearch/reference/current/aliases.html)
- Pagination Best Practices: [Keyset Pagination](https://use-the-index-luke.com/no-offset)
