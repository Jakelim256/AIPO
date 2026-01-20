---
title: SPARQL-like Query Language Specification
akb_type: node
status: active
tags:
  - "type/spec"
  - "domain/knowledge-graph"
---
# SPARQL-like Query Language Specification

Knowledge Graph API의 쿼리 언어 스펙 및 SPARQL과의 비교

## TL;DR

- ✅ **현재 접근 방식**: SPARQL-like 쿼리 언어
- 🎯 **장기 목표**: SPARQL 1.1 호환성 달성
- 🔄 **마이그레이션 계획**: SPARQL → SPARQL-like Translator 추가 예정
- 📊 **현재 호환성**: ~25% (74개 기능 중 18개 지원) - Phase 1.5 진행 중!
- 🆕 **v1.3**: SPARQL 표현식 필터 지원 (`_expressions` 필드)

⏱️ Reading time: ~15 minutes

> **📅 2025-12-20 v1.3 업데이트**:
> - ✅ **SPARQL 표현식 필터 지원** - `_expressions` 필드로 SPARQL FILTER 표현식 사용 가능!
> - ✅ **논리 연산자 지원** - `&&`, `||`, `!` (AND, OR, NOT)
> - ✅ **BOUND 함수** - 변수 존재 여부 검사
> - ✅ **REGEX 함수** - 정규식 패턴 매칭
> - ✅ **하위 호환성 유지** - 기존 Legacy 필터 형식 100% 동작

> **📅 이전 업데이트 (v1.2)**:
> - ✅ **ORDER BY 작동 확인** - 문서에는 미지원으로 되어 있었으나 실제 구현됨
> - ✅ **DISTINCT 버그 수정** - SELECT 변수 기준 중복 제거로 수정 완료
> - ✅ **CONTAINS 정상 동작** - 문자열 포함 검색 정상 작동 확인
> - ✅ **Multi-hop JOIN 성공** - 4-hop 쿼리까지 정상 동작

---

## 1. 설계 철학

### 현재 방향성: SPARQL-like

**왜 SPARQL-like인가?**
1. **점진적 구현**: SPARQL 전체를 한 번에 구현하기보다 핵심 기능부터 구축
2. **Elasticsearch 최적화**: ES 특성에 맞춘 쿼리 최적화 가능
3. **확장성**: SPARQL에 없는 기능(예: graph visualization) 추가 가능
4. **하위 호환성**: 향후 SPARQL Translator 추가 시에도 기존 쿼리 유지

**장기 목표: SPARQL 호환**
- SPARQL → SPARQL-like Translator 레이어 추가
- 표준 SPARQL 엔진과 상호 운용성 확보
- 오픈소스 도구와의 통합 (Apache Jena, RDF4J 등)

---

## 2. 현재 쿼리 언어 스펙

### 2.1 기본 구조

```json
{
  "select": ["?variable1", "?variable2"],
  "where": [
    {
      "subject": "?variable OR URI",
      "predicate": "predicateName",
      "object": "?variable OR value"
    }
  ],
  "filter": {
    "?variable": {"operator": "value"}
  },
  "limit": 100,
  "allVariables": ["?variable1", "?variable2"]
}
```

### 2.2 지원 기능

#### ✅ SELECT
```json
{
  "select": ["?user", "?account", "?transfer"]
}
```

#### ✅ WHERE (Triple Patterns)
```json
{
  "where": [
    {
      "subject": "?user",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?account"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.sameAs",
      "object": "?account"
    }
  ]
}
```

#### ✅ FILTER *(2025-12-20 업데이트)*

> **⚠️ 중요**: 필터는 반드시 **최상위 `filter` 필드**에 정의해야 합니다.
> Triple 내부의 인라인 필터는 **지원되지 않습니다**.

**올바른 사용법 (최상위 필터)**:
```json
{
  "select": ["?address", "?tags"],
  "where": [
    {"subject": "?account", "predicate": "rdf:type", "object": "BlockchainAccount"},
    {"subject": "?account", "predicate": "accountAddress", "object": "?address"},
    {"subject": "?account", "predicate": "entityTag.name", "object": "?tags"}
  ],
  "filter": {
    "?tags": {"contains": "CEX"}
  },
  "limit": 10
}
```

**❌ 잘못된 사용법 (인라인 필터 - 무시됨!)**:
```json
{
  "where": [
    {
      "subject": "?account",
      "predicate": "entityTag.name",
      "object": "?tags",
      "filter": "CONTAINS(CEX)"  // ❌ Triple DTO에 filter 필드 없음!
    }
  ]
}
```

**지원하는 연산자**:

| 연산자 | 의미 | SPARQL 대응 | 예시 |
|--------|------|-------------|------|
| `eq` | Equal | `=` | `{"?type": {"eq": "CEX"}}` |
| `ne` | Not Equal | `!=` | `{"?a": {"ne": "?b"}}` |
| `gte` | Greater Than or Equal | `>=` | `{"?value": {"gte": "1000000"}}` |
| `lte` | Less Than or Equal | `<=` | `{"?balance": {"lte": "5000"}}` |
| `contains` | 문자열 포함 | `CONTAINS()` | `{"?tags": {"contains": "RISK"}}` |
| `startsWith` | 접두사 검색 | `STRSTARTS()` | `{"?name": {"startsWith": "0x"}}` |
| `endsWith` | 접미사 검색 | `STRENDS()` | `{"?id": {"endsWith": ".eth"}}` |

**테스트 결과** *(2025-12-20)*:
```json
// CEX 태그 필터
{"filter": {"?tags": {"contains": "CEX"}}}
// 결과: Bybit,CEX / bithumb,CEX / Upbit,CEX / Bitget,CEX

// RISK 태그 필터
{"filter": {"?tags": {"contains": "RISK"}}}
// 결과: OTHER_SCAM,RISK / RANSOMWARE,RISK
```

**SPARQL 표현식 필터** *(v1.3 신규 - `_expressions` 필드)*:

> ✅ **구현 완료**: 아래 기능은 `_expressions` 필드를 통해 사용 가능합니다.

| 연산자/함수 | 예시 | 설명 |
|-------------|------|------|
| `>`, `<`, `>=`, `<=` | `?amount > 1000000` | 숫자/문자열 비교 |
| `=`, `!=` | `?type = 'CEX'`, `?a != ?b` | 동등 비교 |
| `&&`, `\|\|`, `!` | `?a > 1000 && BOUND(?b)` | 논리 연산 |
| `CONTAINS` | `CONTAINS(?tags, 'CEX')` | 문자열 포함 |
| `BOUND` | `BOUND(?label)` | 변수 존재 여부 |
| `REGEX` | `REGEX(?addr, '^0x', 'i')` | 정규식 패턴 |
| `STRSTARTS` | `STRSTARTS(?addr, '0x')` | 접두사 검사 |
| `STRENDS` | `STRENDS(?name, '.eth')` | 접미사 검사 |

**사용 예시**:
```json
{
  "filter": {
    "_expressions": [
      "?amount > 1000000",
      "CONTAINS(?tags, 'CEX') || CONTAINS(?tags, 'DEX')",
      "BOUND(?label)"
    ]
  }
}
```

**Hybrid 형식** (Legacy + Expression 혼합):
```json
{
  "filter": {
    "?type": {"eq": "CEX"},
    "_expressions": ["?amount > 1000000 && BOUND(?label)"]
  }
}
```

**여전히 미지원**:
- ❌ `+`, `-`, `*`, `/` (수학 연산)

#### ✅ LIMIT
```json
{
  "limit": 100
}
```

#### ✅ ORDER BY *(2025-12-20 테스트로 확인)*
```json
{
  "orderBy": [
    {"variable": "?name", "direction": "ASC"},
    {"variable": "?value", "direction": "DESC"}
  ]
}
```

**테스트 결과**: 알파벳순 정렬 정상 동작
- `부-스타` → `서부티엔디` → `이상네트웍스` → `풀무원` → `동원산업`

#### ✅ DISTINCT *(수정 완료 - 2025-12-20)*
```json
{
  "distinct": true
}
```

**수정 완료**: SELECT 변수 기준으로 중복 제거 정상 동작
- `distinct: true` → SELECT 변수 값이 같은 행만 중복 제거
- 예: `["?tag"]` 선택 시 tag 값만 비교하여 중복 제거

**테스트 결과**:
- `distinct: false` → 3건 (DEX, DEX, DEX)
- `distinct: true` → 1건 (DEX) ✅

---

## 3. SPARQL vs SPARQL-like 비교

### 3.1 전체 호환성 요약 *(2025-12-20 수정 완료)*

| 카테고리 | 지원 기능 | 전체 기능 | 호환성 | 비고 |
|----------|-----------|-----------|--------|------|
| 기본 쿼리 구조 | 5 | 8 | 62.5% | ORDER BY, DISTINCT 추가 |
| 고급 쿼리 패턴 | 0 | 8 | 0% | |
| 필터 연산자 | 7 | 23 | 30.4% | CONTAINS, startsWith, endsWith 추가 |
| 집계 함수 | 0 | 9 | 0% | |
| 솔루션 수정자 | 2 | 5 | 40% | DISTINCT 수정 완료 |
| 쿼리 형식 | 1 | 4 | 25% | |
| **전체** | **15** | **74** | **~20%** | Phase 1 완료 |

📖 **상세 분석**: [SPARQL Compatibility Roadmap](./roadmap.md)

### 3.2 쿼리 스타일 비교

#### SPARQL 표준
```sparql
PREFIX clair: <https://clairx.ai/>
PREFIX rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#>

SELECT DISTINCT ?user ?value
WHERE {
  ?user clair:hasBlockchainAccount ?account .
  ?transfer sender.sameAs ?account .
  ?transfer sentAmount.value ?value .
  FILTER(?value > 1000000)
}
ORDER BY DESC(?value)
LIMIT 100
OFFSET 0
```

#### SPARQL-like (현재)
```json
{
  "select": ["?user", "?value"],
  "where": [
    {
      "subject": "?user",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?account"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.sameAs",
      "object": "?account"
    },
    {
      "subject": "?transfer",
      "predicate": "sentAmount.value",
      "object": "?value"
    }
  ],
  "filter": {
    "?value": {"gte": "1000000"}
  },
  "limit": 100
}
```

**주요 차이점** *(2025-12-20 업데이트)*:
1. ⚠️ `DISTINCT` 버그 (코드 존재하나 동작 안함)
2. ✅ ~~`ORDER BY` 미지원~~ → **지원됨** (2025-12-20 테스트 확인)
3. ❌ `OFFSET` 미지원 (페이지네이션 불가)
4. ❌ `PREFIX` 미지원 (Full URI만 사용)
5. ⚠️ `FILTER` 제한 (`>` 대신 `gte` 사용)

---

## 4. 치명적인 제약사항

### 🔴 Critical (SPARQL 매핑 불가능한 문제)

#### ~~1. ORDER BY 미지원~~ ✅ 해결됨 (2025-12-20)
```sparql
# ✅ SPARQL
ORDER BY DESC(?value)

# ✅ SPARQL-like (지원됨)
{
  "orderBy": [{"variable": "?value", "direction": "DESC"}]
}
```

#### 2. OPTIONAL 미지원
```sparql
# ❌ SPARQL
OPTIONAL { ?account clair:label ?label }

# 😓 현재: 선택적 조인 불가능
# 라벨 없는 계정은 결과에서 제외됨
```

#### 3. 집계 함수 미지원
```sparql
# ❌ SPARQL
SELECT ?service (COUNT(?user) as ?count)
GROUP BY ?service
HAVING (?count > 10)

# 😓 현재: 집계 완전 불가능
```

#### ~~4. CONTAINS 미지원~~ ✅ 해결됨 (2025-12-20)
```json
// ✅ 최상위 filter 필드에서 정상 동작
{
  "filter": {
    "?tags": {"contains": "CEX"}
  }
}
// 결과: Bybit,CEX / bithumb,CEX / Upbit,CEX ...

// ❌ 주의: Triple 내부 인라인 필터는 무시됨
// Triple DTO에 filter 필드가 없기 때문
```

#### 5. Property Paths 미지원
```sparql
# ❌ SPARQL
?source clair:hasTransfer+ ?target

# 😓 현재: 다단계 경로 탐색 불가능
# WHERE 절에 수동으로 모든 단계 작성 필요
```

### 🟡 Important (중요하지만 회피 가능)

6. **UNION 미지원** - OR 조건 불가
7. ~~DISTINCT 버그~~ ✅ **수정 완료** (2025-12-20)
8. **OFFSET 미지원** - 페이지네이션 제한적
9. **PREFIX 미지원** - 쿼리 가독성 저하

---

## 5. Translator 설계 방향

### 5.1 아키텍처

```
┌─────────────┐
│ SPARQL Query│
└──────┬──────┘
       │
       ▼
┌──────────────────┐
│ SPARQL Parser    │ ← Apache Jena ARQ / Custom Parser
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ Feature Check    │ ← 지원 여부 검증
└──────┬───────────┘
       │
       ├─ ✅ Supported → Translate
       │
       └─ ❌ Unsupported → Error with suggestions
       │
       ▼
┌──────────────────┐
│ SPARQL-like JSON │ ← 현재 포맷으로 변환
└──────┬───────────┘
       │
       ▼
┌──────────────────┐
│ Query Execution  │
└──────────────────┘
```

### 5.2 변환 규칙 예시

#### 5.2.1 SELECT + WHERE
```sparql
# SPARQL
SELECT ?user ?account
WHERE {
  ?user clair:hasBlockchainAccount ?account .
}
```

```json
// SPARQL-like
{
  "select": ["?user", "?account"],
  "where": [
    {
      "subject": "?user",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?account"
    }
  ]
}
```

#### 5.2.2 FILTER 변환
```sparql
# SPARQL
FILTER(?value > 1000000)
FILTER(?account1 != ?account2)
```

```json
// SPARQL-like
{
  "filter": {
    "?value": {"gte": "1000000"},
    "?account1": {"ne": "?account2"}
  }
}
```

**⚠️ 제약**:
- `>` → `gte`로 근사 (같지 않음 주의!)
- `<` → `lte`로 근사
- 정확한 `>`, `<` 연산은 미지원 에러

#### 5.2.3 미지원 기능 처리

```sparql
# SPARQL
SELECT DISTINCT ?user (COUNT(?tx) as ?count)
WHERE { ... }
GROUP BY ?user
ORDER BY DESC(?count)
```

```
❌ Translation Error:
   - DISTINCT: Not supported. Remove or handle client-side.
   - COUNT: Aggregates not supported.
   - GROUP BY: Not supported.
   - ORDER BY: Not supported. Client-side sorting required.

Suggestions:
   - Remove DISTINCT, COUNT, GROUP BY
   - Query all results with LIMIT
   - Sort in client application
```

---

## 6. 우선순위 로드맵

자세한 내용은 📖 [Roadmap](./roadmap.md) 참조

### Phase 1: Critical Fixes (1-2개월) *(완료!)*
1. ✅ **CONTAINS 필터** - **동작 확인** (2025-12-20, 최상위 filter 필드 사용)
2. ✅ **ORDER BY** - **구현 완료** (2025-12-20 확인)
3. ✅ **DISTINCT** - **수정 완료** (2025-12-20 확인)

### Phase 2: Query Expressiveness (3-4개월)
4. ✅ **OPTIONAL** - 선택적 조인
5. ✅ **UNION** - OR 조건
6. ✅ **OFFSET** - 페이지네이션
7. ✅ **>, <** 연산자

### Phase 3: Aggregates (5-6개월)
8. ✅ **COUNT, SUM, AVG**
9. ✅ **GROUP BY**
10. ✅ **HAVING**

### Phase 4: Advanced Features (7-12개월)
11. ✅ **Property Paths**
12. ✅ **Subquery**
13. ✅ **BIND**
14. ✅ **PREFIX**
15. 🔄 **SPARQL Translator** 구현

---

## 7. 개발자 가이드라인

### 7.1 새 기능 추가 시

**체크리스트**:
1. SPARQL 1.1 스펙과 비교
2. Elasticsearch 쿼리로 변환 가능한지 확인
3. `VariableBindingEngine.kt` 확장
4. 테스트 케이스 추가 (`DEMO_SCENARIOS.md`)
5. `nl2sparql_system_prompt.txt` 업데이트
6. 이 문서 업데이트

### 7.2 SPARQL 호환성 유지

**원칙**:
- SPARQL 표준과 다른 동작 금지 (예: `>` 대신 `gte`)
- 미지원 기능은 명확한 에러 메시지
- 변환 가능한 경우만 근사 허용 (문서화 필수)

**예시**:
```kotlin
// ❌ Bad: 다른 의미로 변환
">" -> "gte"  // > 는 1000001부터인데 gte는 1000000부터

// ✅ Good: 명확한 에러
">" -> throw UnsupportedOperatorException(
    "Operator '>' is not supported. Use 'gte' for >= instead."
)
```

---

## 10. 관련 문서

- 📖 [Roadmap](./roadmap.md) - 개발 우선순위 및 일정
- 📖 [Query Engine](./query-engine.md) - Optimizer 아키텍처
- 📖 [Query Best Practices](../guides/query-best-practices.md) - 쿼리 작성 가이드
- 📖 [DEMO Scenarios](../examples/DEMO_SCENARIOS.md) - 실제 쿼리 예제

---

**Last Updated**: 2025-12-20 | **Version**: 1.3

---

## 8. SPARQL 호환 필터 구조 *(v1.3 구현 완료)*

> ✅ **구현 완료**: Option C (하이브리드 방식)가 2025-12-20에 구현되었습니다.
> - 📄 `FilterExpression.kt` - SPARQL 표현식 AST (sealed class)
> - 📄 `ExpressionParser.kt` - Recursive descent parser
> - 📄 `FilterProcessor.kt` - 통합 필터 처리기
> - 📄 80개 단위 테스트 통과

### 8.1 이전 구조의 한계

이전 필터 구조는 **변수 중심(variable-grouped)** 방식이었습니다:

```json
{
  "filter": {
    "?tags": {"contains": "CEX"},
    "?amount": {"gte": "1000000"}
  }
}
```

**문제점**:
1. **복합 조건 표현 불가**: `AND`/`OR`/`NOT` 조합 불가능
2. **변수 간 비교 제한**: 동일 연산자로만 가능 (`ne`)
3. **SPARQL FILTER와 구조 불일치**: 표현식 기반 vs 변수 기반

**표현 불가능한 SPARQL 필터 예시**:
```sparql
# 복합 AND 조건
FILTER(CONTAINS(?tags, "CEX") && ?amount > 1000000)

# OR 조건
FILTER(?type = "CEX" || ?type = "DEX")

# NOT 조건
FILTER(!BOUND(?label))

# 변수 간 복합 비교
FILTER(?var1 != ?var2 || ?var3 > 100)
```

### 8.2 SPARQL 표준 FILTER 구문

```sparql
# SPARQL 1.1 표준
FILTER(expression)

# 다양한 표현식
FILTER(?value > 1000)
FILTER(CONTAINS(?name, "Binance"))
FILTER(?a != ?b && BOUND(?c))
FILTER(REGEX(?address, "^0x[a-f0-9]{40}$", "i"))
```

### 8.3 구현된 필터 구조

#### Option C: 하이브리드 (✅ 구현 완료)

현재 구현된 방식입니다. 기존 Legacy 형식을 100% 유지하면서 `_expressions` 필드로 SPARQL 표현식을 지원합니다.

```json
{
  "filter": {
    // Legacy 방식 (하위 호환 100%)
    "?tags": {"contains": "CEX"},

    // SPARQL 표현식 (신규)
    "_expressions": [
      "?amount > 1000000",
      "BOUND(?label)",
      "!(?type = 'MIXER')"
    ]
  }
}
```

**지원 기능**:
- ✅ 비교 연산자: `=`, `!=`, `>`, `>=`, `<`, `<=`
- ✅ 논리 연산자: `&&`, `||`, `!`
- ✅ 함수: `CONTAINS`, `BOUND`, `REGEX`, `STRSTARTS`, `STRENDS`, `ISURI`, `ISBLANK`
- ✅ 괄호: `(A && B) || C`
- ✅ 변수 간 비교: `?account1 != ?account2`

**구현 파일**:
```
apps/knowledge-graph/api/src/main/kotlin/.../service/
├── FilterProcessor.kt      # 통합 필터 처리기
├── ExpressionParser.kt     # SPARQL 표현식 파서
└── FilterExpression.kt     # AST (sealed class)

apps/knowledge-graph/api/src/test/kotlin/.../service/
├── FilterProcessorTest.kt  # 50+ 테스트
└── ExpressionParserTest.kt # 30+ 테스트
```

---

### 8.4 대안으로 검토된 옵션 (참고용)

#### Option A: SPARQL 표현식 문자열

```json
{
  "filter": [
    "CONTAINS(?tags, 'CEX')",
    "?amount > 1000000"
  ]
}
```

**장점**:
- SPARQL 표준과 1:1 매핑
- Parser 구현이 명확
- 복합 조건 자연스럽게 표현

**단점**:
- 문자열 파싱 필요
- 타입 안정성 낮음

#### Option B: 구조화된 AST (Alternative)

```json
{
  "filter": [
    {
      "fn": "CONTAINS",
      "args": ["?tags", "CEX"]
    },
    {
      "op": ">",
      "left": "?amount",
      "right": 1000000
    },
    {
      "op": "&&",
      "left": {"fn": "BOUND", "args": ["?label"]},
      "right": {"op": "!=", "left": "?a", "right": "?b"}
    }
  ]
}
```

**장점**:
- 타입 안정성 높음
- IDE 자동완성 지원 가능
- 검증 용이

**단점**:
- 구조가 복잡
- SPARQL과 1:1 매핑 아님

#### Option C: 하이브리드 → ✅ **채택 및 구현 완료**

위 8.3 섹션에서 설명한 구현된 방식입니다.

**장점**:
- ✅ 하위 호환성 100% 보장
- ✅ 점진적 확장 가능
- ✅ SPARQL Translator 준비 완료

### 8.5 구현 완료 현황

| 단계 | 작업 | 상태 |
|------|------|------|
| 1 | 현재 구조 유지, 문서화 완료 | ✅ 완료 |
| 2 | 필터 표현식 Parser 구현 (ExpressionParser.kt) | ✅ 완료 |
| 3 | FilterProcessor 통합 필터 처리기 | ✅ 완료 |
| 4 | Option C 하이브리드 방식 구현 | ✅ 완료 |
| 5 | 단위 테스트 80개 작성 | ✅ 완료 |
| 6 | SPARQL → JSON Translator | 🔲 향후 작업 |

### 8.6 향후 확장 계획

1. **SPARQL Translator 레이어**: 표준 SPARQL 문법 → SPARQL-like JSON 자동 변환
2. **추가 함수 지원**: `LANG`, `STR`, `DATATYPE`, `IF` 등
3. **수학 연산자**: `+`, `-`, `*`, `/`

📖 관련 문서: [Query Engine](./query-engine.md)

---

## 9. 테스트된 쿼리 예제 *(2025-12-20)*

### 9.1 Multi-hop JOIN 쿼리 (4-hop)

```json
{
  "select": ["?org1", "?org1Name", "?org2", "?org2Name", "?user", "?wallet", "?account", "?tag"],
  "where": [
    {"subject": "?org1", "predicate": "rdf:type", "object": "Organization"},
    {"subject": "?org1", "predicate": "schema:name", "object": "(주)케이피엠테크"},
    {"subject": "?org1", "predicate": "schema:name", "object": "?org1Name"},
    {"subject": "?org2", "predicate": "rdf:type", "object": "Organization"},
    {"subject": "?org2", "predicate": "schema:name", "object": "(주)텔콘알에프제약"},
    {"subject": "?org2", "predicate": "schema:name", "object": "?org2Name"},
    {"subject": "?org2", "predicate": "schema:ceo", "object": "김지훈"},
    {"subject": "?user", "predicate": "rdf:type", "object": "ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "김지훈"},
    {"subject": "?user", "predicate": "walletAddress", "object": "?wallet"},
    {"subject": "?account", "predicate": "rdf:type", "object": "BlockchainAccount"},
    {"subject": "?account", "predicate": "address", "object": "?wallet"},
    {"subject": "?account", "predicate": "entityTag.name", "object": "?tag"}
  ],
  "limit": 10
}
```

**결과**: 1건 반환 (Organization → Organization CEO → ServiceUser → BlockchainAccount → Tag)

### 9.2 ORDER BY 쿼리

```json
{
  "select": ["?org", "?name", "?city"],
  "where": [
    {"subject": "?org", "predicate": "rdf:type", "object": "Organization"},
    {"subject": "?org", "predicate": "schema:name", "object": "?name"},
    {"subject": "?org", "predicate": "address.addressLocality", "object": "?city"}
  ],
  "orderBy": [{"variable": "?name", "direction": "ASC"}],
  "limit": 20
}
```

**결과**: 알파벳순 정렬 성공

### 9.3 주의사항

1. **문자열 정확 매칭**: `㈜` vs `(주)` 등 유사 문자가 다르면 조인 실패
2. **rdf:type 필수**: 각 엔티티 타입에 `rdf:type` 명시 필요
3. **Variable Binding**: 동일한 변수명 사용으로 엔티티 간 조인
