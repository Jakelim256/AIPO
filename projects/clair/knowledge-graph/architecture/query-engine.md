---
title: SPARQL Query Engine - Architecture Summary
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/knowledge-graph"
---
# SPARQL Query Engine - Executive Summary

## TL;DR

SimpleQueryOptimizer 기반 SPARQL-like 쿼리 엔진 아키텍처.

- **핵심**: Variable binding dependency 기반 selectivity scoring
- **최적화**: Cartesian Product 회피, 이미 바인딩된 변수 우선
- **성능**: 복잡한 JOIN 쿼리도 < 500ms 응답
- **개선점**: Variable dependency graph, Cost-based optimization

⏱️ Reading time: ~12 minutes

---

> **문서 목적**: Knowledge Graph SPARQL Query Engine 아키텍처 개요 및 현황
> **대상**: 기술 리더십 / 의사결정자
> **최종 수정**: 2025-11-26

---

## 1. 시스템 개요

### 목적
블록체인 온톨로지 데이터에서 **복잡한 관계 패턴**을 조회하는 SPARQL-like 쿼리 엔진

### 핵심 차별점 (vs Investigation API)

| 기능 | Investigation API | Knowledge Graph |
|-----|-------------------|-----------------|
| 쿼리 방식 | RESTful 엔드포인트 | SPARQL-like Triple 패턴 |
| Variable Binding | ❌ | ✅ `?user`, `?account` |
| Self-join | ❌ | ✅ 동일 사용자의 다중 계정 |
| AI 통합 | 보조적 | 핵심 (NL2SPARQL) |

### 주요 사용 시나리오
- **자전거래(Wash Trading) 탐지**: 동일 사용자의 계정 간 순환 거래
- **내부자 거래 탐지**: 같은 회사 직원 간 거래 패턴
- **지역 기반 분석**: 동일 지역 사용자 간 거래 집중도

### 스키마 독립성 (Schema Independence)

| 항목 | 지원 | 비고 |
|-----|:----:|------|
| 새 Entity 타입 쿼리 | ✅ | ES 적재만 하면 즉시 사용 가능 |
| 새 Predicate 쿼리 | ✅ | ES 적재만 하면 즉시 사용 가능 |
| Variable Binding | ✅ | 완전 동적 (스키마 무관) |
| 쿼리 최적화 | ⚠️ | `HIGH_SELECTIVITY_PREDICATES` 등록 필요 |

**동작 원리**:
```kotlin
// 1. 타입 검색 - ES의 type 필드로 동적 검색
findByType(typeName)  // "ServiceUser", "CustomEntity" 모두 가능

// 2. Predicate 검색 - nested predicates에서 동적 검색
findByPredicate(predicateName, value)  // 어떤 predicate든 가능

// 3. Properties 조회 - Map에서 동적 접근
entity.properties[triple.predicate]  // 런타임에 predicate명 결정
```

**최적화 등록이 필요한 경우** (`SimpleQueryOptimizer.kt`):
```kotlin
// 새 predicate가 높은 선택성을 가진다면 여기에 추가
private val HIGH_SELECTIVITY_PREDICATES = setOf(
    "transactionHash",      // 기존
    "sender.sameAs",        // 기존
    "recipient.sameAs",     // 기존
    "newHighSelectivityPredicate"  // 신규 추가
)
```

> **결론**: 백엔드 수정 없이 새로운 온톨로지 데이터 쿼리 가능.
> 단, 대용량 데이터의 성능 최적화가 필요하면 `HIGH_SELECTIVITY_PREDICATES` 등록 권장.

---

## 2. 아키텍처

```mermaid
flowchart TB
    subgraph Frontend
        UI[React UI :3003]
    end

    subgraph Backend
        API[KG API :8003<br/>Kotlin/Spring]
        AI[AI Assistant :8004<br/>Python/FastAPI]
    end

    subgraph QueryEngine[SPARQL Query Engine]
        OPT[SimpleQueryOptimizer<br/>Triple 재정렬]
        VBE[VariableBindingEngine<br/>WHERE 절 처리]
        TPM[TriplePatternMatcher<br/>패턴 매칭]
    end

    subgraph Storage
        ES[(Elasticsearch<br/>온톨로지 데이터)]
        PG[(PostgreSQL<br/>쿼리 히스토리)]
    end

    UI --> API
    UI --> AI
    AI -->|NL2SPARQL| API
    API --> OPT
    OPT --> VBE
    VBE --> TPM
    TPM --> ES
    API --> PG
```

---

## 3. 쿼리 엔진 상세

### 3.1 전체 실행 흐름

```mermaid
sequenceDiagram
    participant C as Client
    participant S as OntologyQueryService
    participant O as SimpleQueryOptimizer
    participant V as VariableBindingEngine
    participant T as TriplePatternMatcher
    participant E as Elasticsearch

    C->>S: executeQuery(SELECT, WHERE, FILTER, LIMIT)
    S->>O: reorderTriples(WHERE)
    O-->>S: optimizedTriples (선택성 기준 재정렬)

    S->>V: executeWithMetadata(optimizedTriples, FILTER, LIMIT)

    loop 각 Triple 패턴
        V->>T: match(triple, currentBindings, filter, maxResults)

        alt 첫 번째 Triple (빈 바인딩)
            T->>E: findByType() or findByPredicate()
            E-->>T: 초기 Entity 목록
        else 이후 Triple (바인딩 확장)
            T->>E: findByIds() [배치 조회]
            E-->>T: 캐시된 Entity
            T->>T: matchWithBindingUsingCache()
        else Cartesian Product 필요
            T->>E: findByTypeWithTotal() [total + data]
            E-->>T: SearchResult(items, totalHits)
            T->>T: performCartesianProduct()
        end

        T-->>V: 확장된 바인딩 목록
    end

    V-->>S: ExecutionMetadata(bindings, hasMore, estimatedTotal)
    S->>S: buildGraph(bindings, SELECT)
    S-->>C: OntologyQueryResponse
```

### 3.2 컴포넌트별 상세

#### SimpleQueryOptimizer - 쿼리 재정렬

**목적**: Triple 패턴 실행 순서 최적화로 중간 결과 집합 크기 최소화

**선택성(Selectivity) 점수 체계**:

| 점수 | 패턴 유형 | 설명 |
|:----:|----------|------|
| -2 | 양방향 바인딩 검증 | Subject, Object 모두 이미 바인딩됨 → 단순 검증 |
| -1 | Subject 바인딩 JOIN | Subject가 이미 바인딩됨 → 기존 집합 좁히기 |
| 0 | HIGH_SELECTIVITY 역방향 JOIN | `sender.sameAs`, `transactionHash` 등 고선택 predicate |
| 1 | `rdf:type` + 고정값 | 가장 구체적인 타입 필터 |
| 2 | Subject, Object 모두 고정 | 단일 관계 확인 |
| 3 | HIGH_SELECTIVITY predicate | 결과를 빠르게 좁히는 속성 |
| 4 | Subject 변수, Object 고정 | 역방향 검색 |
| 5 | Subject 고정, Object 변수 | 정방향 검색 |
| **10** | **둘 다 새 변수** | **⚠️ Cartesian Product 발생** |

**재정렬 알고리즘**:
```
1. boundVars = {} (바인딩된 변수 집합)
2. while remaining triples:
   a. 실행 가능한 triple 필터링 (canExecute)
   b. 선택성 점수가 가장 낮은 triple 선택
   c. 선택된 triple의 변수를 boundVars에 추가
   d. result에 추가
3. return result
```

#### VariableBindingEngine - Accumulator 패턴

**핵심 알고리즘**: 순차적 Triple 매칭으로 바인딩 집합 확장

```
bindings = []  // 초기: 빈 바인딩

Triple 1: ?user hasBlockchainAccount ?account1
  → bindings = [{?user: U1, ?account1: A1}, {?user: U2, ?account1: A2}, ...]

Triple 2: ?user hasBlockchainAccount ?account2
  → 기존 바인딩 × 새 매칭 (Cartesian Product)
  → bindings = [{?user: U1, ?account1: A1, ?account2: A3}, ...]

Triple 3: ?account1 sentTo ?account2
  → 검증: 실제로 A1 → A3 송금이 있는지 확인
  → 매칭되는 바인딩만 유지
```

**안전 장치**:
- `MAX_BINDINGS = 100,000` - 바인딩 수 초과 시 에러
- `limit + 1` 요청으로 `hasMore` 판단
- Filter 조건 조기 적용 (매칭 중 실시간)

#### TriplePatternMatcher - 패턴 매칭 전략

**3가지 매칭 모드**:

| 모드 | 조건 | 처리 방식 |
|-----|------|----------|
| **초기 바인딩** | `currentBindings.isEmpty()` | `findByType()` or `findByPredicate()` |
| **배치 조인** | Subject가 이미 바인딩됨 | `findByIds()` 배치 조회 → 캐시 매칭 |
| **Cartesian Product** | Subject가 새 변수 | 전체 탐색 + 조합 생성 |

### 3.3 Cartesian Product 처리

#### 발생 조건
새로운 독립 변수가 등장할 때 발생 (기존 바인딩과 연결 고리 없음)

```json
{
  "where": [
    {"subject": "?user1", "predicate": "rdf:type", "object": "ServiceUser"},
    {"subject": "?user2", "predicate": "rdf:type", "object": "ServiceUser"},  // ⚠️ ?user2는 ?user1과 무관
    {"subject": "?user1", "predicate": "worksAt", "object": "?company"},
    {"subject": "?user2", "predicate": "worksAt", "object": "?company"}       // ?company로 연결
  ]
}
```

**실행 순서 분석**:
```
Triple 1: ?user1 = ServiceUser
  → bindings: 1,000개 ServiceUser

Triple 2: ?user2 = ServiceUser (Cartesian Product!)
  → 1,000 × 1,000 = 1,000,000 조합 ⚠️

Triple 3: ?user1 worksAt ?company
  → 1,000,000개에서 worksAt 관계 있는 것만 필터링

Triple 4: ?user2 worksAt ?company
  → 같은 회사 소속인 쌍만 남음
```

#### 폭발 방지 메커니즘

```mermaid
flowchart TD
    A[Cartesian Product 요청] --> B{예상 조합 수 계산}
    B -->|totalHits 조회| C[estimatedCombinations = 현재바인딩 × totalHits]
    C --> D{> 10,000,000?}
    D -->|Yes| E[❌ IllegalStateException<br/>더 구체적인 조건 추가 요청]
    D -->|No| F[조합 생성 시작]
    F --> G{results.size >= maxResults?}
    G -->|Yes| H[⚠️ Early Exit<br/>조기 종료]
    G -->|No| I[다음 조합 생성]
    I --> J{Filter 통과?}
    J -->|Yes| K[results에 추가]
    J -->|No| L[filteredCount++]
    K --> G
    L --> G
    H --> M[결과 반환]
```

**핵심 코드 (`TriplePatternMatcher.kt:292-361`)**:

```kotlin
private suspend fun performCartesianProduct(
    triple: Triple,
    existingBinding: Map<String, String>,
    filter: Map<String, Map<String, Any>>?,
    maxResults: Int
): List<Map<String, String>> {
    // 1. WithTotal 메서드로 total + data 동시 취득
    val searchResult = ontologyRepository.findByTypeWithTotal(objectValue, limit = maxResults)

    // 2. 조합 수 사전 검증
    val estimatedCombinations = 1L * searchResult.totalHits
    if (estimatedCombinations > MAX_ESTIMATED_COMBINATIONS) {  // 10,000,000
        throw IllegalStateException("Cartesian Product 조합 수가 너무 큽니다...")
    }

    // 3. 조합 생성 (Filter + Early Exit)
    for (entity in searchResult.items) {
        if (results.size >= maxResults) break  // Early Exit

        val newBinding = existingBinding.toMutableMap()
        newBinding[triple.subject] = entity.id

        if (matchesFilter(newBinding, filter)) {
            results.add(newBinding)
        }
    }

    return results
}
```

#### 최적화 전략: Cartesian Product 회피

**1. 쿼리 재작성 (권장)**
```json
// Before: 두 개의 독립적인 ServiceUser 조회
{"subject": "?user1", "predicate": "rdf:type", "object": "ServiceUser"}
{"subject": "?user2", "predicate": "rdf:type", "object": "ServiceUser"}

// After: 공통 연결 고리를 먼저 명시
{"subject": "?user1", "predicate": "worksAt", "object": "?company"}
{"subject": "?user2", "predicate": "worksAt", "object": "?company"}
{"subject": "?user1", "predicate": "rdf:type", "object": "ServiceUser"}  // 검증용
```

**2. Filter 조기 적용**
```json
{
  "filter": {
    "?user1": {"ne": "?user2"}  // 동일 사용자 제외 → 조합 수 감소
  }
}
```

**3. LIMIT 활용**
- 작은 limit으로 시작하여 점진적 확대
- `hasMore: true`면 추가 조회

---

## 4. 실제 쿼리 예시

### 자전거래(Wash Trading) 탐지

```json
{
  "select": ["?user", "?account1", "?account2"],
  "where": [
    {"subject": "?user", "predicate": "hasBlockchainAccount", "object": "?account1"},
    {"subject": "?user", "predicate": "hasBlockchainAccount", "object": "?account2"},
    {"subject": "?account1", "predicate": "sentTo", "object": "?account2"}
  ],
  "filter": {"?account1": {"ne": "?account2"}}
}
```

**의미**: 동일 사용자(`?user`)가 소유한 서로 다른 두 계정(`?account1` ≠ `?account2`) 간에 송금이 발생한 패턴 탐지

---

## 5. 개선 히스토리 & 향후 과제

### 5.1 완료된 개선사항 ✅

#### JOIN 쿼리 0개 결과 문제 (2025-10-28 해결)

📖 **상세 내용**: [SPARQL Query Debugging - JOIN Test Case](../guides/sparql-query-debugging-join-test.md)

**문제**: Query Optimizer가 rdf:type 패턴을 먼저 실행하여 독립적인 first-N 조회 → JOIN 실패로 0개 결과 반환

**해결**: SimpleQueryOptimizer에 Variable binding dependency 우선순위 추가
```kotlin
// 추가된 selectivity scoring
-2: 양방향 바인딩 검증 (Subject, Object 모두 이미 바인딩)
-1: Subject 바인딩 JOIN (이미 바인딩된 Subject 좁히기)
```

**효과**: JOIN 쿼리가 정상적으로 연결된 결과 반환

---

#### Early Exit 중간 Triple 처리 누락 (2025-10-25 해결)

📖 **상세 내용**: [Pagination & Performance - Issue #1](./pagination-and-performance.md#issue-1-early-exit으로-인한-중간-triple-처리-누락-resolved)

**문제**: limit 초과 시 중간 Triple에서 Early Exit 발생 → 이후 Triple 미처리 → 변수 바인딩 누락

**해결**: Early Exit 로직 완전 제거
```kotlin
// 기존: 중간에 멈춤 (문제)
if (bindings.size > limit) break

// 수정: 모든 Triple 처리 후 최종 limit 적용
val finalBindings = filteredBindings.take(limit)
```

**효과**: 모든 변수가 올바르게 바인딩됨

---

### 5.2 현재 Known Issues ❌

#### 집합군 편향 문제 (Bucket Bias)

**현상**: Cartesian Product 시 첫 번째 바인딩이 limit을 채우면 나머지 집합군 무시

**문제 코드 (`TriplePatternMatcher.kt:100-108`)**:
```kotlin
for (binding in currentBindings) {
    if (results.size >= maxResults) {
        break  // ⚠️ 첫 binding이 limit 채우면 여기서 종료
    }
    val extended = matchWithBindingUsingCache(...)
    results.addAll(extended)
}
```

**구체적 예시**:
```
currentBindings = [User1, User2, User3, ..., User10]  // 10개 집합군
maxResults = 100

User1 확장 → 150개 결과 생성 → 100개 채움 → break
User2~User10 → 전혀 처리 안 됨 ❌

결과: User1의 관계만 100개 반환
      User2~10은 각각 50개씩 관계가 있어도 무시됨
```

**영향**: 결과 다양성 심각하게 저하, 특정 Entity에 편향된 결과

**개선안: Fair Distribution**
```kotlin
// 각 binding에 quota 균등 분배
val quotaPerBinding = maxResults / currentBindings.size + 1

for (binding in currentBindings) {
    val extended = matchWithBindingUsingCache(..., maxResults = quotaPerBinding)
    results.addAll(extended.take(quotaPerBinding))
}

// 남은 quota로 추가 채우기 (round-robin)
```

### 5.2 정적 휴리스틱 한계

**현상**: 선택성 점수가 실제 데이터 분포를 반영하지 못함

**문제 코드 (`SimpleQueryOptimizer.kt`)**:
```kotlin
private fun estimateSelectivity(triple: Triple, boundVars: Set<String>): Int {
    return when {
        triple.predicate == "rdf:type" -> 1  // 가정: rdf:type이 항상 선택적
        triple.predicate in HIGH_SELECTIVITY_PREDICATES -> 3
        // ...
    }
}
```

**구체적 예시**:
```
// 휴리스틱 판단
rdf:type = BlockchainTransferAction  → 점수 1 (높은 우선순위)
transactionHash = "0xabc..."         → 점수 3 (낮은 우선순위)

// 실제 데이터
BlockchainTransferAction 개수: 50,000,000개
transactionHash "0xabc..." 개수: 1개

// 결과: 5천만 건 먼저 조회 후 1건과 조인 (비효율)
```

**개선안: 카디널리티 기반 최적화**
```kotlin
// 실행 전 각 패턴의 실제 크기 조회
suspend fun estimateSelectivityWithCardinality(triple: Triple): Pair<Int, Long> {
    val count = when {
        triple.predicate == "rdf:type" ->
            ontologyRepository.countByType(triple.`object`)
        else ->
            ontologyRepository.countByPredicate(triple.predicate, triple.`object`)
    }
    return Pair(count.toInt(), count)
}

// 카디널리티가 작은 순서로 실행
val optimizedOrder = triples.sortedBy { estimateSelectivityWithCardinality(it).second }
```

### 5.3 미해결 이슈 우선순위

| 순위 | 이슈 | 영향도 | 구현 복잡도 | 예상 효과 |
|:----:|-----|:------:|:----------:|----------|
| 1 | 집합군 편향 | 🔴 높음 | 낮음 | 결과 다양성 대폭 개선 |
| 2 | 정적 휴리스틱 | 🟡 중간 | 중간 | 대용량 쿼리 성능 개선 |
| 3 | Stratified Sampling | 🟢 낮음 | 높음 | 통계적 대표성 보장 |

---

## 관련 문서

- 📖 [Query Best Practices](../guides/query-best-practices.md) - Entity ID 설계 원칙
- 📖 [SPARQL Query Debugging](../guides/sparql-query-debugging-join-test.md) - JOIN 문제 해결 사례
- 📖 [Pagination & Performance](./pagination-and-performance.md) - 페이지네이션 메커니즘
- 📖 [Knowledge Graph Spec (PRD)](./knowledge-graph-spec-prd.md) - 전체 시스템 설계
- 📖 [SPARQL Compatibility Roadmap](./roadmap.md) - SPARQL 호환성 로드맵
- 📖 [Query Language Spec](./query-language.md) - SPARQL-like 쿼리 언어

---

## 6. 최신 테스트 결과 (2025-12-20)

### 6.1 Multi-hop JOIN 테스트

**테스트 환경**: PRD Elasticsearch
- `dataservice_kyb_korea_organization_202512`: 488,944 docs
- `dataservice_kyc_identity_202512`: 240 docs
- `dataservice_account_tag_202512`: 284 docs

**테스트 결과**:

| 쿼리 | 결과 | 소요 시간 |
|------|------|-----------|
| 1-hop (Organization → name) | ✅ 성공 | ~10s |
| 2-hop (Organization → ServiceUser) | ✅ 성공 | ~15s |
| 3-hop (Org → User → Account → Tag) | ✅ 3건 | ~22s |
| 4-hop (Org1 → Org2 → User → Account → Tag) | ✅ 1건 | ~20s |

**핵심 발견**:
1. ✅ Variable binding을 통한 크로스 엔티티 JOIN 정상 작동
2. ✅ Cartesian product 기반 결과 생성 정상
3. ✅ ORDER BY 구현 완료 (알파벳순 정렬 확인)
4. ⚠️ DISTINCT 버그: 코드 존재하나 동작하지 않음

### 6.2 ORDER BY / DISTINCT 테스트

**ORDER BY**: ✅ 정상 작동
```json
{
  "orderBy": [{"variable": "?name", "direction": "ASC"}]
}
```
결과: `부-스타` → `서부티엔디` → `이상네트웍스` 순으로 정렬됨

**DISTINCT**: ❌ 버그 - 동작 안함
```json
{
  "distinct": true
}
```
결과: 중복 제거 안됨 (코드에 파라미터 존재하나 실제 로직 미적용)

### 6.3 발견된 이슈

1. **DISTINCT 버그** (긴급)
   - 코드: `OntologyQueryRequest.kt`에 `distinct: Boolean?` 필드 존재
   - 문제: 실제 중복 제거 로직이 적용되지 않음
   - 수정 필요: `VariableBindingEngine.kt`에 distinctBy 로직 추가

2. **문자열 매칭 정확성**
   - `㈜` vs `(주)` 등 유사 문자가 다르면 JOIN 실패
   - 한글 정규화 또는 fuzzy matching 필요할 수 있음
