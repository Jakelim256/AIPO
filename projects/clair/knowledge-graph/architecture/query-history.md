---
title: Knowledge Graph Query History System
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/knowledge-graph"
---
# Knowledge Graph Query History System

## TL;DR

PostgreSQL 기반 쿼리 히스토리 자동 저장 및 재사용.

- **저장 위치**: PostgreSQL (kg_query_history 테이블)
- **API**: `GET /api/v1/knowledge-graph/query-history`
- **기능**: 히스토리 조회, 재실행, 성능 모니터링
- **프론트엔드**: Query Builder UI에서 바로 재사용

⏱️ Reading time: ~8 minutes

---

## 개요

Knowledge Graph 쿼리 실행 히스토리를 자동으로 기록하고 관리하는 시스템입니다. 쿼리 성능 분석, 히스토리 재실행, 쿼리 패턴 분석 등을 지원합니다.

## 아키텍처

### 데이터 저장

**PostgreSQL 테이블: `kg_query_history`**

```sql
-- 위치: db_migration/knowledge-graph/api/src/main/resources/db/migration/
-- V1.0: 초기 테이블 생성
-- V1.1: JSONB → TEXT 변경 (R2DBC 호환성)
-- V1.2: VARCHAR[] → TEXT 변경 (tags 컬럼)

CREATE TABLE kg_query_history (
    id BIGSERIAL PRIMARY KEY,

    -- 쿼리 내용
    query_json TEXT NOT NULL,                    -- 전체 쿼리 (select, where, filter)
    query_hash VARCHAR(64) NOT NULL,             -- WHERE 절 구조의 SHA-256 해시

    -- 실행 정보
    executed_at TIMESTAMP NOT NULL DEFAULT NOW(),
    execution_time_ms INTEGER NOT NULL,
    status VARCHAR(20) NOT NULL,                 -- SUCCESS, TIMEOUT, ERROR
    error_message TEXT,

    -- 결과 정보
    result_count INTEGER,                        -- 최종 결과 바인딩 개수
    binding_count INTEGER,                       -- 중간 바인딩 최대 개수

    -- 최적화 정보 (향후 사용)
    original_triple_order TEXT,                  -- 원본 Triple 순서
    optimized_triple_order TEXT,                 -- 최적화된 Triple 순서
    optimizer_version VARCHAR(20) DEFAULT 'v1',

    -- 메타데이터
    user_id BIGINT,
    session_id VARCHAR(100),
    tags TEXT DEFAULT '{}',                      -- PostgreSQL array 형식 문자열
    notes TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);
```

**인덱스:**
- `idx_kg_query_history_executed_at`: 최신 히스토리 조회용
- `idx_kg_query_history_query_hash`: 동일 패턴 쿼리 그룹화
- `idx_kg_query_history_status`: 상태별 필터링
- `idx_kg_query_history_execution_time`: 느린 쿼리 분석

### Query Hash 생성

**목적:** WHERE 절의 구조만 해시하여 동일한 패턴의 쿼리를 그룹화

**알고리즘:**
```kotlin
// WHERE 절의 구조만 추출 (값은 제외)
val structure = request.where.map { triple ->
    "${if (triple.isSubjectVariable()) "?s" else "s"}-" +
    "${triple.predicate}-" +
    "${if (triple.isObjectVariable()) "?o" else "o"}"
}.joinToString("|")

// SHA-256 해시
val hash = MessageDigest.getInstance("SHA-256")
    .digest(structure.toByteArray())
    .joinToString("") { "%02x".format(it) }
```

**예시:**
```json
// Query 1
{
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "ServiceUser"},
    {"subject": "?user", "predicate": "name", "object": "?name"}
  ]
}

// Query 2 (다른 object 값)
{
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "BlockchainAccount"},
    {"subject": "?user", "predicate": "name", "object": "?name"}
  ]
}

// 두 쿼리의 hash는 동일: "?s-rdf:type-o|?s-name-?o"
// 같은 query_hash로 그룹화됨
```

## 자동 저장 로직

### OntologyQueryService.executeQuery()

모든 쿼리 실행 시 자동으로 히스토리가 저장됩니다.

```kotlin
suspend fun executeQuery(
    request: OntologyQueryRequest,
    userId: Long? = null,
    sessionId: String? = null,
    tags: List<String> = emptyList()
): OntologyQueryResponse {
    val startTime = System.currentTimeMillis()
    var status = QueryStatus.SUCCESS
    var errorMessage: String? = null
    var resultCount: Int? = null
    var bindingCount: Int? = null

    try {
        // 1. Variable binding 실행
        val bindings = variableBindingEngine.execute(request.where, request.filter)
        bindingCount = bindings.size

        // 2. Graph 생성
        val graph = buildGraph(bindings, request.select, request.where)
        resultCount = bindings.size

        // 3. Response 반환
        return OntologyQueryResponse(...)
    } catch (e: TimeoutException) {
        status = QueryStatus.TIMEOUT
        errorMessage = e.message
        throw e
    } catch (e: Exception) {
        status = QueryStatus.ERROR
        errorMessage = e.message
        throw e
    } finally {
        // 4. 히스토리 저장 (예외와 무관하게 항상 실행)
        saveQueryHistory(
            request = request,
            executionTimeMs = (System.currentTimeMillis() - startTime).toInt(),
            status = status,
            errorMessage = errorMessage,
            resultCount = resultCount,
            bindingCount = bindingCount,
            userId = userId,
            sessionId = sessionId,
            tags = tags
        )
    }
}
```

**특징:**
- ✅ `finally` 블록에서 저장 → 예외 발생 시에도 저장
- ✅ 비동기 저장 → 쿼리 성능에 영향 없음
- ✅ 저장 실패 시 로그만 남기고 쿼리 결과는 정상 반환

## API 엔드포인트

### 1. 히스토리 조회

**Endpoint:** `GET /api/v1/knowledge-graph/ontology/query/history`

**Query Parameters:**
- `limit`: 조회할 개수 (기본값: 20)

**Response:**
```json
{
  "data": [
    {
      "id": 3,
      "queryJson": "{\"select\":[\"?tx\"],\"where\":[...]}",
      "queryHash": "311a24bb53b1714c2d21506beaa2b2395dac2a8fe31c9f935b332370c8b6269b",
      "executedAt": "2025-10-25T13:59:32.880683",
      "executionTimeMs": 159,
      "status": "SUCCESS",
      "resultCount": 0,
      "bindingCount": 0,
      "tags": "{}",
      "createdAt": "2025-10-25T13:59:32.880683"
    }
  ],
  "count": 1
}
```

**사용 예시:**
```bash
curl -s http://localhost:8003/api/v1/knowledge-graph/ontology/query/history?limit=10
```

### 2. 쿼리 실행 (히스토리 자동 저장)

**Endpoint:** `POST /api/v1/knowledge-graph/ontology/query`

히스토리 저장은 자동으로 수행되므로 별도 API 호출 불필요.

## 프론트엔드 통합

### Query History UI

**위치:** Query Form 하단

**기능:**
1. ✅ 최근 10개 쿼리 히스토리 자동 로드
2. ✅ 히스토리 항목 클릭 → Query JSON 입력창에 로드
3. ✅ 쿼리 실행 후 자동 새로고침
4. ✅ Refresh 버튼으로 수동 새로고침

**UI 구성:**
```
┌─────────────────────────────────────────┐
│ 📝 Query History          [🔄 Refresh]  │
├─────────────────────────────────────────┤
│ #3 [SUCCESS]                      159ms │
│ {"select":["?tx"],"where":[...]}...     │
│ 2025-10-25 13:59:32                     │
├─────────────────────────────────────────┤
│ #2 [SUCCESS]                     1287ms │
│ {"select":["?transfer"],...}...         │
│ 2025-10-25 13:57:44                     │
└─────────────────────────────────────────┘
```

**구현 코드:**
```javascript
// ~/clair/lambda-clair-fe/apps/knowledge-graph/src/components/QueryForm.js

const [queryHistory, setQueryHistory] = useState([]);

// 히스토리 로드
useEffect(() => {
  loadQueryHistory();
}, []);

const loadQueryHistory = async () => {
  const result = await knowledgeGraphApi.getQueryHistory(10);
  setQueryHistory(result.data || []);
};

// 히스토리 선택 → Query JSON 로드
const loadHistoryQuery = (history) => {
  setQueryJson(history.queryJson);
};
```

## 활용 시나리오

### 1. 쿼리 재실행

**목적:** 이전에 실행했던 쿼리를 다시 실행

**절차:**
1. Query History에서 원하는 히스토리 클릭
2. Query JSON 입력창에 자동 로드
3. Execute Query 버튼 클릭

### 2. 성능 비교

**목적:** 최적화 전후 성능 비교

**절차:**
1. 동일한 `query_hash`를 가진 히스토리 조회:
```sql
SELECT
    id,
    execution_time_ms,
    executed_at,
    optimizer_version
FROM kg_query_history
WHERE query_hash = '311a24bb...'
ORDER BY executed_at DESC;
```

2. 시간순으로 정렬하여 성능 개선 추이 확인

### 3. 느린 쿼리 분석

**목적:** 성능 이슈가 있는 쿼리 패턴 파악

**절차:**
1. Repository 메서드 사용:
```kotlin
// 실행 시간이 1초 이상인 쿼리 조회
val slowQueries = queryHistoryRepository
    .findSlowQueries(thresholdMs = 1000, limit = 50)
    .toList()
```

2. `query_hash`별로 그룹화하여 문제 패턴 파악

### 4. 에러 쿼리 추적

**목적:** 실패한 쿼리 패턴 분석

**절차:**
```kotlin
// 에러 발생 쿼리 조회
val errorQueries = queryHistoryRepository
    .findByStatus(status = "ERROR", limit = 100)
    .toList()

// 공통 패턴 분석
val errorPatterns = errorQueries
    .groupBy { it.queryHash }
    .mapValues { it.value.size }
    .toList()
    .sortedByDescending { it.second }
```

## R2DBC 호환성 주의사항

### JSONB vs TEXT

**문제:** R2DBC는 PostgreSQL의 JSONB 타입에 대해 명시적인 타입 캐스팅이 필요합니다.

**해결책:** JSONB → TEXT로 변경
- `query_json`: TEXT (JSON 문자열)
- `original_triple_order`: TEXT
- `optimized_triple_order`: TEXT

### VARCHAR[] vs TEXT

**문제:** R2DBC는 PostgreSQL의 배열 타입을 직접 지원하지 않습니다.

**해결책:** VARCHAR[] → TEXT로 변경
- `tags`: TEXT (PostgreSQL array 형식 문자열)
- 예: `{tag1,tag2,tag3}` 또는 `{"tag1","tag2","tag3"}`

**변환 코드:**
```kotlin
// Entity에 저장할 때
val tagsArray = if (tags.isEmpty()) {
    "{}"
} else {
    "{" + tags.joinToString(",") { "\"$it\"" } + "}"
}

// Entity에서 읽을 때
fun parsePostgresArray(arrayString: String): List<String> {
    if (arrayString == "{}") return emptyList()

    return arrayString
        .trim('{', '}')
        .split(",")
        .map { it.trim().trim('"') }
        .filter { it.isNotEmpty() }
}
```

## 확장 가능성

### 1. 쿼리 최적화 추적

**향후 구현 시:**
```kotlin
// Triple 순서 최적화 전후 저장
val history = KgQueryHistory(
    originalTripleOrder = objectMapper.writeValueAsString(
        request.where.map { it.predicate }
    ),
    optimizedTripleOrder = objectMapper.writeValueAsString(
        optimizedOrder.map { it.predicate }
    ),
    optimizerVersion = "v2"
)
```

**분석:**
```sql
-- 최적화 효과 분석
SELECT
    optimizer_version,
    AVG(execution_time_ms) as avg_time,
    COUNT(*) as query_count
FROM kg_query_history
WHERE query_hash = 'same_hash'
GROUP BY optimizer_version;
```

### 2. 사용자별 쿼리 패턴

**구현:**
```kotlin
// userId와 함께 저장
ontologyQueryService.executeQuery(
    request = queryRequest,
    userId = currentUser.id
)
```

**분석:**
```sql
-- 사용자별 자주 사용하는 쿼리 패턴
SELECT
    user_id,
    query_hash,
    COUNT(*) as usage_count,
    AVG(execution_time_ms) as avg_time
FROM kg_query_history
GROUP BY user_id, query_hash
ORDER BY usage_count DESC;
```

### 3. 태그 기반 분류

**구현:**
```kotlin
// 쿼리 타입별 태그 추가
ontologyQueryService.executeQuery(
    request = queryRequest,
    tags = listOf("wash-trading", "production")
)
```

**분석:**
```sql
-- 태그별 성능 통계
SELECT
    tags,
    COUNT(*) as count,
    AVG(execution_time_ms) as avg_time,
    MAX(execution_time_ms) as max_time
FROM kg_query_history
WHERE tags != '{}'
GROUP BY tags;
```

## 모니터링 및 유지보수

### 로그 확인

**성공 시:**
```
INFO - Query history saved: hash=311a24bb..., time=159ms, status=SUCCESS
```

**실패 시:**
```
ERROR - Failed to save query history: executeMany; bad SQL grammar [...]
```

### 테이블 크기 관리

**주기적 정리 (예시):**
```sql
-- 6개월 이상 된 SUCCESS 히스토리 삭제
DELETE FROM kg_query_history
WHERE status = 'SUCCESS'
  AND executed_at < NOW() - INTERVAL '6 months';

-- 에러/타임아웃 히스토리는 1년간 보관
DELETE FROM kg_query_history
WHERE status IN ('ERROR', 'TIMEOUT')
  AND executed_at < NOW() - INTERVAL '1 year';
```

### 성능 최적화

**인덱스 모니터링:**
```sql
-- 인덱스 사용 통계
SELECT
    schemaname,
    tablename,
    indexname,
    idx_scan,
    idx_tup_read,
    idx_tup_fetch
FROM pg_stat_user_indexes
WHERE tablename = 'kg_query_history'
ORDER BY idx_scan DESC;
```

## 참고 자료

**관련 파일:**
- Entity: `apps/knowledge-graph/api/.../domain/KgQueryHistory.kt`
- Repository: `apps/knowledge-graph/api/.../repository/KgQueryHistoryRepository.kt`
- Service: `apps/knowledge-graph/api/.../service/OntologyQueryService.kt`
- Handler: `apps/knowledge-graph/api/.../OntologyQueryHandler.kt`
- Router: `apps/knowledge-graph/api/.../OntologyQueryRouter.kt`
- Migration: `db_migration/knowledge-graph/api/src/main/resources/db/migration/V1.0~V1.2`
- Frontend: `~/clair/lambda-clair-fe/apps/knowledge-graph/src/components/QueryForm.js`
- API Client: `~/clair/lambda-clair-fe/apps/knowledge-graph/src/api/knowledgeGraphApi.js`

**데이터베이스:**
- Database: `clair_knowledge_graph_service`
- Table: `kg_query_history`
