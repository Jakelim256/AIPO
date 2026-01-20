---
title: SPARQL Compatibility Roadmap
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/knowledge-graph"
---
# SPARQL Compatibility Roadmap

SPARQL 1.1 호환성 달성을 위한 개발 로드맵

## TL;DR

- 🎯 **목표**: SPARQL-like → SPARQL 90% 호환
- 📅 **기간**: 12개월 (4개 Phase)
- 🔄 **최종 결과물**: SPARQL → SPARQL-like Translator
- 📊 **현재 상태**: ~15% 호환 (74개 기능 중 11개)

⏱️ Reading time: ~10 minutes

> **📅 2025-12-20 테스트 및 수정 결과 반영**:
> - ✅ ORDER BY: 구현 완료 (알파벳순 정렬 확인)
> - ✅ DISTINCT: **버그 수정 완료** (SELECT 변수 기준 중복 제거)
> - ✅ CONTAINS: 정상 동작 확인 (문자열 포함 검색)
> - ✅ Multi-hop JOIN: 4-hop 쿼리까지 성공 (KYB → KYC → Account → Tag)

---

## 1. 현재 상태 (Baseline)

### 1.1 지원하는 기능 (~15%)

✅ **기본 쿼리**:
- SELECT
- WHERE (Triple Patterns)
- LIMIT
- ORDER BY *(2025-12-20 테스트로 확인)*

✅ **Multi-hop JOIN** *(2025-12-20 테스트로 확인)*:
- Variable binding을 통한 크로스 엔티티 조인 (최대 4-hop 확인)
- Cartesian product 기반 결과 생성
- 예: Organization → ServiceUser → BlockchainAccount → Tag

⚠️ **제한적 FILTER**:
- `eq`, `ne`, `gte`, `lte` 연산자만

### 1.2 치명적인 Gap

🔴 **Critical** (해결됨):
1. ~~ORDER BY 미지원~~ ✅ **구현 완료** (2025-12-20 확인)
2. ~~CONTAINS/REGEX 미지원~~ ✅ **CONTAINS 정상 동작 확인** (2025-12-20)
3. ~~DISTINCT 버그~~ ✅ **버그 수정 완료** (2025-12-20)

🔴 **Critical** (미해결):
4. OPTIONAL 미지원 (선택적 조인 불가)
5. 집계 함수 완전 미지원 (COUNT, SUM 등)

🟡 **Important**:
6. OFFSET 미지원 (페이지네이션 제한)
7. UNION 미지원 (OR 조건 불가)
8. REGEX 미지원 (정규식 패턴 매칭)

📖 **상세 분석**: [Query Language Spec](./query-language.md)

---

## 2. Phase별 로드맵

### Phase 1: Critical Fixes (1-2개월) 🔴 ✅ COMPLETED

**목표**: 즉시 필요한 기능 구현 → **25% → 40% 호환**

**상태**: ✅ **2025-12-20 완료**

#### 1.1 CONTAINS 필터 ✅ WORKING (2025-12-20 확인)

> **테스트 결과**: 정상 동작 확인
> - `{"contains": "풀무원"}` → 1건 `"(주)풀무원"` 반환 ✅
> - `{"contains": "xyz없는단어"}` → 0건 반환 ✅ (빈 배열)

**구현 위치**:
```kotlin
// VariableBindingEngine.kt - 이미 올바르게 구현됨
when (operator) {
    "contains" -> value.contains(actualFilterValue.toString())
    "startsWith" -> value.startsWith(actualFilterValue.toString())
    "endsWith" -> value.endsWith(actualFilterValue.toString())
}
```

**API 사용법**:
```json
{
  "select": ["?org", "?name"],
  "where": [
    {"subject": "?org", "predicate": "rdf:type", "object": "Organization"},
    {"subject": "?org", "predicate": "schema:name", "object": "?name"}
  ],
  "filter": {
    "?name": {"contains": "풀무원"}
  },
  "limit": 10
}
```

**상태**: ✅ 정상 동작

#### 1.2 ORDER BY 구현 ✅ DONE (2025-12-20 확인)

> **테스트 결과**: 알파벳순 정렬 성공 확인
> - `부-스타` → `서부티엔디` → `이상네트웍스` → `풀무원` → `동원산업`

**API 사용법**:
```json
{
  "select": ["?user", "?value"],
  "where": [...],
  "orderBy": [
    {"variable": "?value", "direction": "DESC"},
    {"variable": "?user", "direction": "ASC"}
  ],
  "limit": 100
}
```

**구현 위치**:
- `OntologyQueryRequest.kt`: orderBy 필드
- `VariableBindingEngine.kt`: 정렬 로직

**상태**: ✅ 구현 완료

#### 1.3 DISTINCT 구현 ✅ FIXED (2025-12-20 수정 완료)

> **테스트 결과 (수정 후)**:
> - `"distinct": false` → 3개 결과 (DEX, DEX, DEX 중복)
> - `"distinct": true` → 1개 결과 (DEX) ✅
> - **결론**: SELECT 변수 기준 중복 제거 정상 동작

**버그 원인**:
- 기존 코드: 전체 바인딩 변수로 중복 판단 (잘못됨)
- 수정 코드: SELECT 변수만으로 중복 판단 (SPARQL 표준)

**수정 내용** (`VariableBindingEngine.kt`):
```kotlin
private fun applyDistinct(
    bindings: List<Map<String, String>>,
    selectVariables: List<String>?
): List<Map<String, String>> {
    return bindings.distinctBy { binding ->
        if (selectVariables.isNullOrEmpty()) {
            // SELECT 변수가 없으면 전체 바인딩으로 중복 판단 (fallback)
            binding.entries.sortedBy { it.key }.map { it.value }
        } else {
            // SELECT 변수만으로 중복 판단 (SPARQL 표준)
            selectVariables.map { variable -> binding[variable] ?: "" }
        }
    }
}
```

**API 사용법**:
```json
{
  "select": ["?tag"],
  "distinct": true,
  "where": [
    {"subject": "?account", "predicate": "rdf:type", "object": "BlockchainAccount"},
    {"subject": "?account", "predicate": "entityTag.name", "object": "?tag"}
  ],
  "limit": 30
}
```

**상태**: ✅ **수정 완료**

---

### Phase 2: Query Expressiveness (3-4개월) 🟡

**목표**: 쿼리 표현력 확장 → **40% → 60% 호환**

#### 2.1 OPTIONAL 구현 (Month 3)
**SPARQL**:
```sparql
OPTIONAL { ?account clair:label ?label }
```

**SPARQL-like**:
```json
{
  "where": [
    {
      "subject": "?account",
      "predicate": "clair:label",
      "object": "?label",
      "optional": true
    }
  ]
}
```

**구현 전략**:
1. Triple에 `optional` 플래그 추가
2. Matching 실패 시 빈 바인딩 유지 (제거 안 함)
3. OPTIONAL 변수는 null 허용

**우선순위**: ⭐⭐⭐⭐⭐

#### 2.2 UNION 구현 (Month 3)
**SPARQL**:
```sparql
{
  { ?user schema:memberOf <Service1> }
  UNION
  { ?user schema:memberOf <Service2> }
}
```

**SPARQL-like**:
```json
{
  "where": [
    {
      "union": [
        [
          {"subject": "?user", "predicate": "schema:memberOf", "object": "Service1"}
        ],
        [
          {"subject": "?user", "predicate": "schema:memberOf", "object": "Service2"}
        ]
      ]
    }
  ]
}
```

**우선순위**: ⭐⭐⭐⭐

#### 2.3 OFFSET 구현 (Month 4)
**API**:
```json
{
  "limit": 100,
  "offset": 200
}
```

**구현**:
```kotlin
bindings.drop(offset).take(limit)
```

**주의사항**:
- OFFSET은 성능 이슈 (전체 스캔 필요)
- Cursor 기반 페이지네이션이 더 효율적

**우선순위**: ⭐⭐⭐

#### 2.4 추가 비교 연산자 (Month 4)
**구현**:
```kotlin
when (operator) {
    "gt" -> compareValues(value, actualFilterValue) > 0   // >
    "lt" -> compareValues(value, actualFilterValue) < 0   // <
    "gte" -> compareValues(value, actualFilterValue) >= 0 // >= (existing)
    "lte" -> compareValues(value, actualFilterValue) <= 0 // <= (existing)
}
```

**우선순위**: ⭐⭐⭐

---

### Phase 3: Aggregates (5-6개월) 🟢

**목표**: 집계 쿼리 지원 → **60% → 75% 호환**

#### 3.1 기본 집계 함수 (Month 5)
**API**:
```json
{
  "select": [
    {"variable": "?user"},
    {"aggregate": "COUNT", "variable": "?tx", "as": "?count"},
    {"aggregate": "SUM", "variable": "?value", "as": "?total"}
  ],
  "where": [...],
  "groupBy": ["?user"]
}
```

**지원 함수**:
- COUNT
- SUM
- AVG
- MIN
- MAX

**우선순위**: ⭐⭐⭐⭐⭐

#### 3.2 GROUP BY (Month 5)
**구현 전략**:
1. groupBy 변수로 바인딩 그룹화
2. 각 그룹에 집계 함수 적용
3. 새로운 바인딩 세트 생성

**우선순위**: ⭐⭐⭐⭐⭐

#### 3.3 HAVING (Month 6)
**API**:
```json
{
  "groupBy": ["?service"],
  "having": {
    "?count": {"gt": "10"}
  }
}
```

**구현**:
- 집계 후 필터링
- FILTER와 동일한 연산자 사용

**우선순위**: ⭐⭐⭐

---

### Phase 4: Advanced Features (7-12개월) 🔵

**목표**: 고급 기능 및 완전성 → **75% → 90% 호환**

#### 4.1 Property Paths (Month 7-8)
**SPARQL**:
```sparql
?source clair:hasTransfer+ ?target   # one or more
?source clair:hasTransfer* ?target   # zero or more
?source clair:hasTransfer? ?target   # zero or one
```

**구현 전략**:
1. Recursive Graph Traversal
2. BFS/DFS로 경로 탐색
3. Cycle 감지 및 방지

**우선순위**: ⭐⭐⭐⭐

#### 4.2 Subquery (Month 9)
**SPARQL**:
```sparql
{
  SELECT ?user WHERE {
    ?user rdf:type clair:ServiceUser
  }
}
```

**SPARQL-like**:
```json
{
  "where": [
    {
      "subquery": {
        "select": ["?user"],
        "where": [...]
      }
    }
  ]
}
```

**우선순위**: ⭐⭐⭐

#### 4.3 BIND (Month 10)
**SPARQL**:
```sparql
BIND(?value * 1.1 AS ?valueWithTax)
```

**구현**:
- 표현식 평가기 필요
- 수학 연산, 문자열 함수 등

**우선순위**: ⭐⭐

#### 4.4 PREFIX (Month 11)
**SPARQL**:
```sparql
PREFIX clair: <https://clairx.ai/>

SELECT ?user WHERE {
  ?user clair:hasBlockchainAccount ?account
}
```

**구현**:
- 쿼리 전처리로 Full URI 변환
- 프론트엔드 편의 기능

**우선순위**: ⭐⭐

#### 4.5 SPARQL Translator (Month 12)
**최종 목표**:
```
SPARQL Query (Text)
    ↓
Parser (Apache Jena ARQ)
    ↓
Feature Validation
    ↓
SPARQL-like JSON
    ↓
Execution
```

**API**:
```bash
POST /api/v1/knowledge-graph/ontology/sparql
Content-Type: text/plain

PREFIX clair: <https://clairx.ai/>
SELECT ?user ?value
WHERE {
  ?user clair:hasBlockchainAccount ?account .
  ?transfer sender.sameAs ?account .
  ?transfer sentAmount.value ?value .
  FILTER(?value > 1000000)
}
ORDER BY DESC(?value)
LIMIT 100
```

**우선순위**: ⭐⭐⭐⭐⭐

---

## 3. 마일스톤

| Phase | 기간 | 목표 호환성 | 핵심 기능 | 상태 (2025-12-20) |
|-------|------|-------------|-----------|-------------------|
| **Baseline** | - | 13.5% | SELECT, WHERE, LIMIT | ✅ |
| **Phase 1** | 1-2개월 | 40% | CONTAINS, ORDER BY, DISTINCT | ✅ **완료** |
| **Phase 2** | 3-4개월 | 60% | OPTIONAL, UNION, OFFSET, >, < | - |
| **Phase 3** | 5-6개월 | 75% | COUNT, SUM, GROUP BY, HAVING | - |
| **Phase 4** | 7-12개월 | 90% | Property Paths, SPARQL Translator | - |

---

## 4. 우선순위 결정 기준

### 4.1 Impact Score

| 기능 | 사용 빈도 | 대체 가능성 | 난이도 | 점수 | 상태 |
|------|-----------|-------------|--------|------|------|
| **ORDER BY** | ⭐⭐⭐⭐⭐ | ❌ (클라이언트 측) | 낮음 | 9/10 | ✅ 완료 |
| **CONTAINS** | ⭐⭐⭐⭐⭐ | ❌ | 낮음 | 9/10 | ✅ 완료 |
| **DISTINCT** | ⭐⭐⭐⭐ | ⚠️ (수동 제거) | 낮음 | 8/10 | ✅ 완료 |
| **OPTIONAL** | ⭐⭐⭐⭐⭐ | ❌ | 중간 | 8/10 | ❌ 미구현 |
| **COUNT** | ⭐⭐⭐⭐⭐ | ❌ | 중간 | 8/10 | ❌ 미구현 |
| **UNION** | ⭐⭐⭐⭐ | ⚠️ (여러 쿼리) | 중간 | 7/10 | ❌ 미구현 |
| **Property Paths** | ⭐⭐⭐ | ⚠️ (수동 작성) | 높음 | 6/10 | ❌ 미구현 |

### 4.2 Phase 1 집중 이유

**CONTAINS + ORDER BY + DISTINCT = Quick Wins**
- 낮은 난이도 (2-4주 구현 가능)
- 높은 사용 빈도
- 즉각적인 사용성 개선
- 호환성 25% → 40% 점프

---

## 5. 성공 지표 (KPI)

### 5.1 정량적 지표

| 지표 | Baseline | Phase 1 | Phase 2 | Phase 3 | Phase 4 |
|------|----------|---------|---------|---------|---------|
| **SPARQL 호환성** | 13.5% | 40% | 60% | 75% | 90% |
| **지원 연산자 수** | 4 | 10 | 16 | 25 | 35 |
| **지원 기능 수** | 10 | 22 | 38 | 52 | 67 |

### 5.2 정성적 지표

- [ ] SPARQL 쿼리 예제 중 50% 이상 실행 가능
- [ ] Apache Jena/RDF4J와 결과 일치
- [ ] Translator로 자동 변환 성공률 80% 이상

---

## 6. 리스크 및 대응

### 6.1 기술적 리스크

#### Risk 1: Elasticsearch 제약
**문제**: SPARQL 기능 중 ES로 표현 불가능한 것
**대응**:
- Post-processing으로 해결 (ORDER BY, DISTINCT)
- Application-level 구현 (Property Paths)

#### Risk 2: 성능 저하
**문제**: OPTIONAL, UNION으로 인한 쿼리 복잡도 증가
**대응**:
- Query Optimizer 강화
- Elasticsearch 쿼리 최적화
- 캐싱 전략

#### Risk 3: SPARQL Translator 복잡도
**문제**: SPARQL 파싱 및 변환 복잡성
**대응**:
- Apache Jena ARQ 활용
- 단계적 기능 추가
- 지원 안 되는 기능 명확한 에러

---

## 7. 참고 자료

### 7.1 SPARQL 표준
- [SPARQL 1.1 Query Language](https://www.w3.org/TR/sparql11-query/)
- [SPARQL 1.1 Protocol](https://www.w3.org/TR/sparql11-protocol/)

### 7.2 참고 구현
- [Apache Jena](https://jena.apache.org/) - SPARQL 엔진
- [RDF4J](https://rdf4j.org/) - RDF Framework
- [Blazegraph](https://blazegraph.com/) - Graph Database

### 7.3 관련 문서
- 📖 [Query Language Spec](./query-language.md) - SPARQL-like 스펙
- 📖 [Query Engine](./query-engine.md) - Optimizer
- 📖 [SPARQL Compatibility Analysis](/tmp/sparql_compatibility_analysis.md) - 상세 분석

---

## 8. Graph RAG Features: User Story-Driven Roadmap

> **📅 2025-12-30 추가**: 유저 스토리 기반 우선순위 재평가
>
> SPARQL 호환성과 별개로, **Graph RAG 관점**에서 실제 사용자 가치를 기준으로 5개 핵심 기능의 우선순위를 재설정했습니다.

### 8.1 5개 핵심 기능 개요

| 기능 | 목적 | Graph RAG 역할 | 사용자 가치 |
|------|------|----------------|------------|
| **Property Path** | 다단계 경로 자동 탐색 | Multi-hop Reasoning | 자금 흐름 추적 자동화 |
| **OPTIONAL** | 선택적 조인 | 데이터 완전성 | 누락 데이터 방지 |
| **Community Detection** | 노드 군집화 + 요약 | Global Search | 즉시 응답, 대시보드 |
| **Query History RAG** | 쿼리 재활용 | 생산성 | 쿼리 생성 시간 단축 |
| **Federated Query** | 분산 KG 통합 | Virtual KG | 외부 데이터 통합 |

---

### 8.2 핵심 발견: 의존성 고려

> **중요**: Community Detection은 Property Path와 OPTIONAL이 있어야 **비로소 의미**를 가집니다.

```
Community Detection 단독:
  "믹서 태그 1,234개 주소" ✅
  → 그래서 뭐? ❌ (경로 탐색 불가, 데이터 불완전)

Property Path + OPTIONAL:
  "믹서 → 거래소 모든 경로" ✅
  "경로상 주소 정보 (라벨 포함)" ✅
  → 완전한 조사 가능 ✅

모두 있을 때:
  빠른 응답 + 자동 탐색 + 완전한 데이터 ⭐⭐⭐⭐⭐
```

---

### 8.3 수정된 우선순위 (유저 스토리 기반)

#### Tier 1: Core Investigation (필수, 2-4개월) 🔥

**목표**: 실제 조사를 가능하게 만들기

| 순위 | 기능 | 구현 기간 | ROI | 핵심 이유 |
|------|------|----------|-----|----------|
| **🥇 1-A** | **Property Path** | 2-3개월 | ⭐⭐⭐⭐⭐ | 자금 흐름 추적의 핵심 |
| **🥇 1-B** | **OPTIONAL** | 1개월 | ⭐⭐⭐⭐⭐ | 데이터 완전성 보장 |

**가능해지는 유저 스토리**:
- ✅ US-4: 자금 흐름 자동 추적 (A → B 모든 경로)
- ✅ US-5: 연관 네트워크 탐지 (간접 연결)
- ✅ US-6: 순환 거래 탐지 (자전거래)
- ✅ US-13: 라벨 없는 주소도 포함
- ✅ US-14: 부분 정보로 조사 가능

**비즈니스 임팩트**:
- 조사 효율성: 수동 → 자동
- 탐지 정확도: 놓치는 경로 없음
- 데이터 누락 방지: 100% 완전성

**구현 전략**:
```
Option A (순차):
  Month 1: OPTIONAL (quick win)
  Month 2-4: Property Path

Option B (병렬, 권장):
  Team A: Property Path (2-3개월)
  Team B: OPTIONAL (1개월) → Community Detection
```

---

#### Tier 2: Performance Optimization (최적화, 1-2개월) ⚡

**목표**: 빠르고 효율적으로 만들기

| 순위 | 기능 | 구현 기간 | ROI | 핵심 이유 |
|------|------|----------|-----|----------|
| **🥈 2** | **Community Detection** | 1개월 | ⭐⭐⭐⭐ | 응답 속도 10배 개선 |

**전제 조건**: Property Path + OPTIONAL 먼저 구현 필요

**가능해지는 유저 스토리**:
- ✅ US-1: 태그별 위험도 현황 즉시 파악 (5초 → 0.5초)
- ✅ US-2: 트렌드 비교 분석 (믹서 vs 거래소 vs 도박)
- ✅ US-3: 대시보드 실시간 업데이트

**비즈니스 임팩트**:
- 응답 속도: 10배 개선 (5초 → 0.5초)
- LLM 비용: 90% 감소
- 확장성: 데이터 증가해도 일정 성능

**구현**:
```sql
-- Tag-based Community Summary 테이블
CREATE TABLE tag_community_summary AS
SELECT
  tag,
  COUNT(DISTINCT address_id) as total_addresses,
  SUM(total_received) as total_volume,
  AVG(total_received) as avg_volume,
  MAX(last_seen) as last_activity
FROM addresses a
JOIN address_tags t ON a.id = t.address_id
GROUP BY tag;

-- Global Search API
GET /kg-api/community/tag/{tag}/summary
```

---

#### Tier 3: Productivity (생산성, 1-2개월) 📈

**목표**: 반복 작업 자동화

| 순위 | 기능 | 구현 기간 | ROI | 핵심 이유 |
|------|------|----------|-----|----------|
| **🥉 3** | **Query History RAG** | 1-2개월 | ⭐⭐⭐ | 쿼리 생성 시간 80% 단축 |

**가능해지는 유저 스토리**:
- ✅ US-7: 과거 조사 재활용 (10초 → 2초)
- ✅ US-8: 베스트 프랙티스 학습
- ✅ US-9: 쿼리 품질 개선

**비즈니스 임팩트**:
- 생산성: 쿼리 생성 시간 80% 단축
- 정확도: 검증된 쿼리 재활용 (+15%)
- 학습 곡선: 신입 교육 시간 단축

**구현**:
```
1. 쿼리 히스토리 임베딩 (Vector DB)
2. 유사 질문 검색 (Semantic Search)
3. SPARQL 재활용 + 수정
4. UI: 쿼리 템플릿 제공
```

---

#### Tier 4: Advanced Integration (고급, 3-4개월) 🚀

**목표**: 외부 데이터 통합

| 순위 | 기능 | 구현 기간 | ROI | 핵심 이유 |
|------|------|----------|-----|----------|
| **4** | **Federated Query** | 3-4개월 | ⭐⭐ | 외부 소스 통합 (장기) |

**가능해지는 유저 스토리**:
- ✅ US-10: 외부 데이터 통합 조사 (Chainalysis, Elliptic)
- ✅ US-11: 기업 정보 보강 (Wikidata)
- ✅ US-12: 지역 리스크 분석 (DBpedia)

**비즈니스 임팩트**:
- 데이터 풍부성: 외부 소스 통합
- 정확도: 다중 소스 검증
- 경쟁 차별화: Virtual KG

**구현**:
```sparql
# 예시: Nexy + Chainalysis 통합
SELECT ?addr ?tag ?riskScore
WHERE {
  # Nexy KG
  ?addr tag ?tag .

  # Chainalysis KG
  SERVICE <https://chainalysis.com/sparql> {
    ?addr risk:score ?riskScore .
  }
}
```

---

### 8.4 최종 로드맵 (9개월)

```
┌─────────────────────────────────────────────────────────────┐
│ Month 1-4: Tier 1 (Core Investigation) 🔥                   │
├─────────────────────────────────────────────────────────────┤
│ Month 1: OPTIONAL 구현                                       │
│   → 데이터 완전성 확보 (quick win)                            │
│                                                              │
│ Month 2-4: Property Path 구현                                │
│   → BFS/DFS 탐색, Cycle 감지                                 │
│   → +, *, ? 연산자 지원                                       │
│                                                              │
│ ✅ Milestone: 완전한 조사 가능                                │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Month 5: Tier 2 (Performance Optimization) ⚡               │
├─────────────────────────────────────────────────────────────┤
│ Community Detection 구현                                     │
│   → Tag-based Summary 테이블                                 │
│   → Global Search API                                        │
│   → 대시보드 통합                                             │
│                                                              │
│ ✅ Milestone: 빠른 응답 (5초 → 0.5초)                        │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Month 6-7: Tier 3 (Productivity) 📈                         │
├─────────────────────────────────────────────────────────────┤
│ Query History RAG 구현                                       │
│   → 쿼리 임베딩 + 검색                                        │
│   → 재활용 UI                                                │
│                                                              │
│ ✅ Milestone: 쿼리 생성 시간 80% 단축                         │
└─────────────────────────────────────────────────────────────┘
                        ↓
┌─────────────────────────────────────────────────────────────┐
│ Month 8-9: Tier 4 (Advanced, Optional) 🚀                   │
├─────────────────────────────────────────────────────────────┤
│ Federated Query 구현 (선택)                                  │
│   → SERVICE 키워드                                            │
│   → 외부 SPARQL 엔드포인트 연동                                │
└─────────────────────────────────────────────────────────────┘
```

---

### 8.5 비즈니스 가치 비교

| 기능 | 영향 사용자 | 일일 사용 빈도 | 절약 시간/조회 | 연간 ROI |
|------|------------|--------------|---------------|---------|
| **Property Path** | AML 분석가 (60%) | 20회 | 5분 | ⭐⭐⭐⭐⭐ 매우 높음 |
| **OPTIONAL** | 전체 (100%) | 30회 | 2분 | ⭐⭐⭐⭐⭐ 매우 높음 |
| **Community Detection** | 전체 (100%) | 50회 | 4.5초 | ⭐⭐⭐⭐ 높음 |
| **Query History RAG** | 전체 (100%) | 40회 | 8초 | ⭐⭐⭐ 중간 |
| **Federated Query** | 고급 사용자 (20%) | 5회 | 10분 | ⭐⭐ 낮음 |

---

### 8.6 Graph RAG 점수 변화 예측

| 단계 | 구현 기능 | Graph RAG 점수 | 설명 |
|------|----------|---------------|------|
| **현재** | - | 8.0/10 | Community 부재 |
| **Tier 1 완료** | Property Path + OPTIONAL | 9.0/10 | 핵심 조사 가능 |
| **Tier 2 완료** | + Community Detection | 9.5/10 | 완전한 Graph RAG |
| **Tier 3 완료** | + Query History RAG | 9.5/10 | 생산성 향상 |
| **Tier 4 완료** | + Federated Query | 10/10 | Virtual KG 완성 |

---

### 8.7 핵심 메시지

> **Property Path + OPTIONAL이 먼저!**
>
> Community Detection은 그 자체로는 "현황 요약"일 뿐입니다.
>
> 태그 커뮤니티에서 출발해서 **실제 조사**를 하려면:
> - Property Path로 **경로 탐색**
> - OPTIONAL로 **완전한 데이터 수집**
>
> 이 두 기능이 있어야 Community Detection이 **진정한 가치**를 발휘합니다.

---

## 9. 다음 단계 (Updated 2025-12-30)

### ✅ Completed (2025-12-20)
1. ✅ CONTAINS 필터 - 정상 동작 확인
2. ✅ ORDER BY - 이미 구현 완료
3. ✅ DISTINCT 버그 수정 - SELECT 변수 기준으로 중복 제거
4. ✅ Phase 1 완료!

### Next: Graph RAG Features (우선)

**Tier 1 (필수, 4개월)**:
5. ⏳ Month 1: OPTIONAL 구현
6. ⏳ Month 2-4: Property Path 구현
   - BFS/DFS Graph Traversal
   - Cycle 감지
   - `+`, `*`, `?` 연산자

**Tier 2 (최적화, 1개월)**:
7. ⏳ Month 5: Community Detection
   - Tag-based Summary
   - Global Search API

**Tier 3 (생산성, 2개월)**:
8. ⏳ Month 6-7: Query History RAG

### Mid-term: SPARQL 호환성 (기존 Phase 2-3)
9. ⏳ UNION 구현
10. ⏳ 집계 함수 (COUNT, SUM, GROUP BY)

### Long-term (12개월)
11. ⏳ Federated Query (선택)
12. ⏳ SPARQL Translator 구현

---

**Last Updated**: 2025-12-30 | **Version**: 2.0 (User Story-Driven)

---

## 10. 테스트 이력

### 2025-12-20 Phase 1 완료 테스트

**테스트 환경**: PRD ES (dataservice_kyb_*, dataservice_kyc_*, dataservice_account_tag_*)

**Phase 1 최종 결과**:

| 기능 | 테스트 전 | 테스트 후 (수정 완료) | 비고 |
|------|----------|----------------------|------|
| **ORDER BY** | ✅ 동작 | ✅ 동작 | 이미 구현됨 |
| **CONTAINS** | ⚠️ 버그로 기록됨 | ✅ 동작 | 실제로는 정상이었음 |
| **DISTINCT** | ❌ 버그 | ✅ 수정 완료 | SELECT 변수 기준으로 변경 |

**DISTINCT 버그 수정 상세**:
- **원인**: 전체 바인딩 변수로 중복 판단 → 모든 행이 고유하게 판정
- **수정**: SELECT 변수만으로 중복 판단 (SPARQL 표준)
- **수정 파일**: `VariableBindingEngine.kt`, `OntologyQueryService.kt`

**CONTAINS 테스트 결과**:
- `{"contains": "풀무원"}` → 1건 `"(주)풀무원"` ✅
- `{"contains": "xyz없는단어"}` → 0건 (빈 배열) ✅

### 2025-12-20 Multi-hop JOIN 테스트

**테스트 결과**:

| 쿼리 유형 | 결과 | 소요 시간 | 비고 |
|-----------|------|-----------|------|
| 1-hop (Organization → name) | ✅ 성공 | ~10s | 단일 엔티티 조회 |
| 2-hop (Organization → ServiceUser) | ✅ 성공 | ~15s | 크로스 엔티티 조인 |
| 3-hop (Org → User → Account → Tag) | ✅ 성공 (3건) | ~22s | Variable binding 정상 |
| 4-hop (Org1 → Org2 → User → Account → Tag) | ✅ 성공 (1건) | ~20s | 복잡한 조인 성공 |
| ORDER BY | ✅ 성공 | - | 알파벳순 정렬 확인 |
| DISTINCT | ✅ 성공 (수정 후) | - | SELECT 변수 기준 중복 제거 |

**해결된 문제**:
1. ✅ **DISTINCT 버그**: SELECT 변수 기준으로 수정 완료
2. ⚠️ **문자열 매칭**: `㈜` vs `(주)` 등 유사 문자 불일치 (향후 개선)
3. ✅ **성능**: 4-hop 쿼리도 ~20초 내 완료 (허용 범위)
