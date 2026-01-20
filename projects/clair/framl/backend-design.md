---
title: FRAML P1 PoC Backend 개발 설계
akb_type: node
status: active
tags:
  - type/design
  - domain/framl
  - domain/backend
  - domain/api
triggers:
  - "FRAML Backend 설계"
  - "Rule API 스펙"
  - "Detection API 스펙"
  - "FRAML DB 스키마"
related:
  - "./framl.md"
  - "./template-schema-design.md"
prerequisite:
  - "./framl.md"
---

# FRAML P1 PoC Backend 개발 설계 문서

> **상위 Hub**: [framl.md](./framl.md)

## TL;DR

FRAML Phase1 PoC 백엔드 시스템 설계 문서입니다.
- **범위**: Rule CRUD, Detection 결과 조회, Detection History
- **아키텍처**: Handler-Router-Service-Repository 패턴 (Spring WebFlux + Kotlin Coroutines)
- **데이터 소스**: PostgreSQL (Rule), DP API + S3 (Detection Results)

---

## 1. 개요

### 1.1 목적
FRAML(FDS & AML) Phase1 PoC의 백엔드 시스템 설계로, 룰 기반 탐지 로직을 정의하고 탐지 결과를 운영자가 검토할 수 있는 형태로 구조화하는 것을 목표로 함.

### 1.2 범위
- **In Scope**: Rule CRUD, Detection 결과 조회, Detection History
- **Out of Scope**: Case 생성 (P2), Rule 조합 (P3), Alert/알림 시스템 (P2)

### 1.3 핵심 개념
| 개념 | 설명 | PoC 특징 |
|------|------|----------|
| **Rule Template** | 탐지 조건 템플릿 | 6개 템플릿 고정 |
| **Rule** | Template 인스턴스 (파라미터 적용) | UI에서 관리하는 단위 |
| **Detection** | Rule 실행 결과 | Hit 이벤트 데이터 |

---

## 2. 시스템 아키텍처

### 2.1 서비스 분리 구조

FRAML은 **Investigation API와 별도의 독립 서비스**로 배포됩니다.

```
                         Frontend (Next.js)
                  Rules Page / Detection Page
          |                                      |
          | (기존 API)                           | (FRAML API)
          v                                      v
+-------------------------+           +-------------------------+
|  Investigation API      |           |     FRAML API           |
|  (Port 8000)            |           |     (Port 8002)         |
|                         |           |                         |
|  - Session API          |           |  - Rule API             |
|  - Graph API            |           |  - Detection API        |
|  - Search API           |           |  - Template API         |
|  - Tag API              |           |                         |
|  - AutoTrace API        |           |  +-----------------+    |
|                         |           |  |  FRAML Service  |    |
|  (Clair + LES 공통)     |           |  +-----------------+    |
+-------------------------+           |         |               |
                                      |         v               |
                                      |  +-----------------+    |
                                      |  |   Repository    |    |
                                      |  +-----------------+    |
                                      |  (Clair 전용)          |
                                      +-------------------------+
                                                |
        +---------------------------------------+---------------+
        v                                       v               v
+---------------+                    +---------------+  +---------------+
|  PostgreSQL   |                    |   DP API      |  |     S3        |
|  (Rule,       |                    |  (메타데이터)  |  |  (Detection   |
|   History)    |                    |               |  |   Results)    |
+---------------+                    +---------------+  +---------------+
```

### 2.2 서비스 분리 장점

| 항목 | Investigation API 통합 | FRAML 별도 서비스 |
|------|------------------------|-------------------|
| 배포 | Investigation API와 함께 | 독립적 배포 |
| 스케일링 | 공유 리소스 | FRAML 전용 스케일링 |
| LES 영향 | Feature Flag 필요 | 영향 없음 |
| 코드 분리 | 같은 모듈 | 완전 분리 |
| 장애 격리 | 영향 있음 | 완전 격리 |

### 2.3 모듈 배치

```
apps/
├── investigation/api/     # 기존 Investigation API (Clair + LES)
├── batch/                 # AutoTrace Batch
└── framl/                 # FRAML 서비스 (Clair 전용)
    └── api/
        └── src/main/kotlin/.../api/
            ├── config/
            │   └── FramlConfiguration.kt
            ├── dto/
            │   ├── request/
            │   │   ├── CreateRuleRequest.kt
            │   │   ├── UpdateRuleRequest.kt
            │   │   └── DetectionSearchRequest.kt
            │   └── response/
            │       ├── RuleResponse.kt
            │       ├── RuleListResponse.kt
            │       ├── DetectionResponse.kt
            │       ├── DetectionListResponse.kt
            │       └── DetectionDrillDownResponse.kt
            ├── entity/
            │   ├── Rule.kt
            │   ├── RuleHistory.kt
            │   └── Detection.kt (조회용)
            ├── repository/
            │   ├── RuleRepository.kt
            │   ├── RuleHistoryRepository.kt
            │   └── DetectionRepository.kt
            ├── service/
            │   ├── RuleService.kt
            │   ├── DetectionService.kt
            │   ├── TemplateSchemaService.kt
            │   └── impl/
            │       ├── RuleServiceImpl.kt
            │       └── DetectionServiceImpl.kt
            ├── client/
            │   ├── DpApiClient.kt
            │   └── S3DetectionResultFetcher.kt
            ├── FramlRuleHandler.kt
            ├── FramlDetectionHandler.kt
            └── FramlRouter.kt
```

### 2.4 포트 및 배포 구성

| 서비스 | Port | 배포 대상 | 비고 |
|--------|------|----------|------|
| Investigation API | 8000 | Clair, LES | 공통 |
| Batch (AutoTrace) | 8001 | Clair, LES | 공통 |
| **FRAML API** | **8002** | **Clair Only** | 별도 서비스 |

---

## 3. 데이터 모델

### 3.1 DB 스키마 (PostgreSQL)

#### rule_templates 테이블 (Template 메타데이터)
```sql
CREATE TABLE rule_templates (
    id BIGSERIAL PRIMARY KEY,
    dp_template_id UUID NOT NULL UNIQUE,  -- DP API에서 받은 실제 ID
    rule_code VARCHAR(50) NOT NULL,       -- AGG_ANOMALY, REPEAT_ADDRESS_TX 등
    processing_type VARCHAR(20) NOT NULL, -- batch, streaming
    display_name VARCHAR(100) NOT NULL,
    description TEXT,
    parameter_schema JSONB NOT NULL,      -- DP API parameter_schema 그대로 저장
    created_at TIMESTAMP DEFAULT NOW(),
    updated_at TIMESTAMP DEFAULT NOW(),

    UNIQUE(rule_code, processing_type)    -- rule_code + processing_type 조합 unique
);

CREATE INDEX idx_rule_templates_rule_code ON rule_templates(rule_code);
```

> **Note**: DP API 응답 그대로 저장 (rule_code + processing_type별 별도 row)
> API Response 생성 시 rule_code 기준으로 그룹핑

#### rules 테이블
```sql
CREATE TABLE rules (
    id BIGSERIAL PRIMARY KEY,
    rule_id VARCHAR(20) UNIQUE NOT NULL,     -- UI 표시용 숫자 ID (예: 1768193697476)
    dp_rule_id UUID NOT NULL,                -- DP API Rule Mapping ID (외부 연동용)
    template_id BIGINT NOT NULL,             -- rule_templates.id (FK)
    name VARCHAR(30) NOT NULL,
    description TEXT,
    parameters JSONB NOT NULL,               -- DP parameter_schema 형식 그대로 저장
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    detected_count_7d INTEGER DEFAULT 0,     -- 7일 탐지 건수 캐시

    created_by BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),
    updated_by BIGINT,
    updated_at TIMESTAMP DEFAULT (NOW() AT TIME ZONE 'UTC'),
    deleted_at TIMESTAMP,

    FOREIGN KEY (template_id) REFERENCES rule_templates(id),
    FOREIGN KEY (created_by) REFERENCES users(id),
    FOREIGN KEY (updated_by) REFERENCES users(id)
);

CREATE INDEX idx_rules_is_active ON rules(is_active) WHERE deleted_at IS NULL;
CREATE INDEX idx_rules_template_id ON rules(template_id) WHERE deleted_at IS NULL;
CREATE INDEX idx_rules_dp_rule_id ON rules(dp_rule_id);
```

#### rule_histories 테이블 (변경 이력)
```sql
CREATE TABLE rule_histories (
    id BIGSERIAL PRIMARY KEY,
    rule_id BIGINT NOT NULL,
    action_type VARCHAR(20) NOT NULL,        -- CREATED, UPDATED
    changed_fields JSONB,                    -- 변경된 필드 목록
    previous_values JSONB,                   -- 이전 값
    new_values JSONB,                        -- 새 값
    actor_id BIGINT NOT NULL,
    created_at TIMESTAMP NOT NULL DEFAULT (NOW() AT TIME ZONE 'UTC'),

    FOREIGN KEY (rule_id) REFERENCES rules(id) ON DELETE CASCADE,
    FOREIGN KEY (actor_id) REFERENCES users(id)
);

CREATE INDEX idx_rule_histories_rule ON rule_histories(rule_id);
```

### 3.2 Rule Type & Conditions 스키마

#### Rule Types (6개 템플릿)
```kotlin
enum class RuleType(
    val code: String,                        // DP API Rule Code
    val displayName: String,
    val executionModes: List<ExecutionMode>,
    val primaryMetric: String
) {
    AGG_ANOMALY("AGG_ANOMALY", "집계 기반 이상 탐지", listOf(BATCH), "Transaction count"),
    DORMANT_SPIKE("DORMANT_SPIKE", "휴면 계좌 급증 활동 탐지", listOf(BATCH), "Post-Dormant Transaction Count"),
    GATHER_SCATTER("GATHER_SCATTER", "Gather-Scatter 패턴 탐지", listOf(BATCH), "Gather Address Count"),
    REPEAT_ADDRESS_TX("REPEAT_ADDRESS_TX", "동일 주소 반복 거래 탐지", listOf(STREAM, BATCH), "Transfer count"),
    CIRCULAR_TX("CIRCULAR_TX", "순환 거래 탐지", listOf(BATCH), "Circular Transfer Count"),
    HIGH_VALUE_TX("HIGH_VALUE_TX", "고액 거래 탐지", listOf(STREAM, BATCH), "Transfer Amount (USD)")
}
```

#### Threshold 기준값 (적극/균형/보수)

| Rule Type | Parameter | 적극 | 균형 | 보수 |
|-----------|-----------|------|------|------|
| AGG_ANOMALY | daily_count_threshold | 200 | 2,000 | 20,000 |
| AGG_ANOMALY | weekly_count_threshold | 600 | 8,000 | 80,000 |
| DORMANT_SPIKE | recent_transfer_threshold | 150 | 1,250 | 12,000 |
| GATHER_SCATTER | gather_unique_sources_threshold | 25 | 130 | 1,600 |
| GATHER_SCATTER | scatter_unique_destinations_threshold | 30 | 175 | 2,000 |
| REPEAT_ADDRESS_TX | transfer_count_threshold | 140 | 700 | 5,500 |
| CIRCULAR_TX | min_transfer_count | 170 | 900 | 6,500 |
| HIGH_VALUE_TX | usd_value_threshold | 300,000 | 1,000,000 | 10,000,000 |

#### Conditions JSON 스키마 (DP API 기준)

**1. AGG_ANOMALY (집계 기반 이상 탐지)**
```json
{
  "time_windows": {
    "daily_range": { "unit": "day", "value": 1 },
    "weekly_range": { "unit": "day", "value": 7 }
  },
  "daily_count_threshold": 2000,
  "weekly_count_threshold": 8000
}
```

**2. DORMANT_SPIKE (휴면 계좌 급증 활동 탐지)**
```json
{
  "time_windows": {
    "recent_range": { "unit": "day", "value": 1 },
    "dormant_range": { "unit": "day", "value": 30 }
  },
  "dormant_threshold": 1,
  "recent_transfer_threshold": 1250
}
```

**3. GATHER_SCATTER (Gather-Scatter 패턴 탐지)**
```json
{
  "time_windows": {
    "window_range": { "unit": "day", "value": 1 }
  },
  "gather_unique_sources_threshold": 130,
  "scatter_unique_destinations_threshold": 175
}
```

**4. REPEAT_ADDRESS_TX (동일 주소 반복 거래 탐지)**
```json
{
  "time_windows": {
    "window_range": { "unit": "day", "value": 1 }  // BATCH: 1일, STREAM: 15분
  },
  "transfer_count_threshold": 700
}
```

**5. CIRCULAR_TX (순환 거래 탐지)**
```json
{
  "time_windows": {
    "window_range": { "unit": "day", "value": 1 }
  },
  "time_gap_minutes_threshold": 1440,
  "min_transfer_count": 900
}
```

**6. HIGH_VALUE_TX (고액 거래 탐지)**
```json
// BATCH 모드
{
  "time_windows": {
    "window_range": { "unit": "day", "value": 1 }
  },
  "usd_value_threshold": 1000000
}

// STREAM 모드 (time_windows 없음)
{
  "usd_value_threshold": 1000000
}
```

### 3.3 Detection Results 필드 (DP API 응답)

| Rule Type | Detection Result 필드 |
|-----------|----------------------|
| AGG_ANOMALY | start_time, end_time, address, daily_count, weekly_count |
| DORMANT_SPIKE | start_time, end_time, first_time, address, dormant_period, post_dormant_transaction_count, post_dormant_received_usd_amount, post_dormant_sent_usd_amount |
| GATHER_SCATTER | start_time, end_time, address, gather_address_count, gather_usd_amount, scatter_address_count, scatter_usd_amount |
| REPEAT_ADDRESS_TX | start_time, end_time, address1, address2, transfer_count, transfer_usd_amount, first_transfer_time, last_transfer_time |
| CIRCULAR_TX | start_time, end_time, source_address, target_address, first_circular_time, last_circular_time, avg_time_gap, source_transfer_usd_amount, target_transfer_usd_amount, circular_transfer_count |
| HIGH_VALUE_TX | start_time, end_time, transaction_hash, from_address, to_address, transfer_usd_amount, transaction_time |

### 3.4 Detection 데이터 조회 아키텍처

Detection 결과는 **DP(Data Pipeline) API**를 통해 조회하며, 실제 데이터는 **S3**에 JSON 파일로 저장됨.

```
+--------------+     +--------------+     +--------------+
|  Backend     |---->|   DP API     |---->|     S3       |
|  (Detection  |     |  (메타데이터) |     |  (JSON 파일) |
|   Service)   |<----|              |     |              |
+--------------+     +--------------+     +--------------+
       |                                         |
       +-----------------------------------------+
                   S3 URL로 직접 조회
```

#### Detection 조회 Flow
1. Backend -> DP API 호출 (Rule ID, 기간 등 필터)
2. DP API -> Detection 메타데이터 + S3 URL 반환
3. Backend -> S3에서 JSON 파일 다운로드
4. Backend -> 파싱 + Context Summary 생성 + 응답

### 3.5 Context Summary 생성

Context Summary는 Detection 조회 시 Backend Service Layer에서 **동적으로 생성**합니다.

**생성 규칙:**
| Rule Type | Context Summary 형식 |
|-----------|---------------------|
| AGG_ANOMALY | "탐지 기간 동안 일일 최대 {N}건, 주간 최대 {M}건의 비정상적인 거래 빈도가 감지되었습니다." |
| HIGH_VALUE_TX | "탐지 기간 동안 총 ${amount} 규모의 고액 거래가 감지되었습니다." |
| DORMANT_SPIKE | "휴면 기간 {N}일 후 {M}건의 거래가 감지되었습니다." |
| GATHER_SCATTER | "{N}개 주소에서 자금을 모아 {M}개 주소로 분산되었습니다." |
| REPEAT_ADDRESS_TX | "동일 주소 간 {N}회 반복 거래가 감지되었습니다." |
| CIRCULAR_TX | "{N}회의 순환 거래가 평균 {M}분 간격으로 발생했습니다." |

---

## 4. API 설계

### 4.1 Rule API (Rules 페이지)

#### 4.1.1 Rule 목록 조회
```
GET /api/v1/framl/rules
Query Parameters:
  - status: all | on | off (default: all)
  - cursor: string (페이지네이션)
  - size: int (default: 20, max: 100)

Response:
{
  "data": [
    {
      "ruleId": "rule-aggregation-001",
      "displayRuleId": "1768193697476",       // 표시용 Rule ID (숫자)
      "name": "집계 기반 이상 탐지",
      "ruleSummary": "Ethereum에서 일일 거래 2,000회 이상 또는 주간 거래 8,000회 이상 발생한 주소",
      "ruleType": "AGG_ANOMALY",
      "executionMode": "BATCH",
      "isActive": true,
      "detected7d": 23,
      "updatedAt": "2025-01-02T11:30:00Z"
    }
  ],
  "nextCursor": "...",
  "hasNext": true
}
```

#### 4.1.2 Rule Template 목록 조회

```
GET /api/v1/framl/templates

Response (ruleCode 기준 그룹핑):
{
  "data": [
    {
      "ruleCode": "AGG_ANOMALY",
      "displayName": "집계 기반 이상 탐지",
      "description": "지갑별 일간/주간 거래 횟수를 집계하여 과도한 주소 탐지",
      "executionModes": {
        "batch": {
          "templateId": "a3abfce3-c587-4383-ab38-e69ef7eca0fe",
          "parameterSchema": { ... }
        }
      }
    }
  ]
}
```

#### 4.1.3 Rule 생성 (2-Step Modal)

```
POST /api/v1/framl/rules
Request:
{
  "name": "집계 기반 이상 탐지_01",
  "description": "Custom threshold for high activity",
  "templateId": "a3abfce3-c587-4383-ab38-e69ef7eca0fe",  // DP template ID
  "parameters": {
    "time_windows": {
      "daily_range": { "unit": "day", "value": 1 },
      "weekly_range": { "unit": "day", "value": 7 }
    },
    "daily_count_threshold": 2000,
    "weekly_count_threshold": 8000
  }
}

Response: 201 Created
{
  "ruleId": "rule-aggregation-002",
  "displayRuleId": "1768193697476",
  "name": "집계 기반 이상 탐지_01",
  "dpRuleId": "uuid-...",
  ...
}
```

#### 4.1.4 Rule 조회 (View Rule Modal)
```
GET /api/v1/framl/rules/{ruleId}

Response:
{
  "ruleId": "rule-aggregation-001",
  "displayRuleId": "1768193697476",
  "name": "집계 기반 이상 탐지_01",
  "template": {
    "ruleCode": "AGG_ANOMALY",
    "displayName": "집계 기반 이상 탐지",
    "templateId": "a3abfce3-c587-4383-ab38-e69ef7eca0fe"
  },
  "executionMode": "BATCH",
  "parameters": { ... },
  "isActive": true,
  "history": [
    {
      "timestamp": "2026-01-12T13:54:00Z",
      "actor": "user@example.com",
      "actionType": "UPDATED",
      "changedFields": ["parameters.daily_count_threshold"],
      "valueDiff": { "daily_count_threshold": { "from": 1000, "to": 2000 } }
    }
  ]
}
```

#### 4.1.5 Rule 수정
```
PUT /api/v1/framl/rules/{ruleId}
Request:
{
  "name": "Updated Name",
  "description": "Updated description",
  "parameters": { ... }
}
// Note: templateId, executionMode는 수정 불가
```

#### 4.1.6 Rule 복제
```
POST /api/v1/framl/rules/{ruleId}/duplicate

Response: 201 Created
{
  "ruleId": "rule-aggregation-003",  // 새 ID 발급
  ...
}
```

#### 4.1.7 Rule 상태 토글
```
PATCH /api/v1/framl/rules/{ruleId}/status
Request:
{
  "isActive": false
}
```

### 4.2 Detection API (Detection 페이지)

#### 4.2.1 Detection 목록 조회
```
GET /api/v1/framl/detections
Query Parameters:
  - dateRange: 24h | 7d | 30d (default: 7d)
  - ruleType: string (optional, 단일 Rule Type 필터)
  - search: string (optional, Detection ID 검색)
  - cursor: string
  - size: int (default: 20)

Response:
{
  "summary": {
    "totalCount": 1250,
    "byRuleType": [
      { "ruleType": "AGG_ANOMALY", "displayName": "집계 기반 이상 탐지", "count": 500 },
      { "ruleType": "DORMANT_SPIKE", "displayName": "휴면 계좌 급증 활동 탐지", "count": 200 },
      ...
    ]
  },
  "data": [
    {
      "detectionId": "det_9a3f2b1c",
      "detectionTimeframe": {
        "start": "2026-01-01T00:00:00Z",
        "end": "2026-01-02T00:00:00Z"
      },
      "ruleName": "집계 기반 이상 탐지",
      "ruleId": "rule-aggregation-001",
      "displayRuleId": "1768193697476",
      "executionMode": "BATCH",
      "primaryMetric": { "name": "Transaction Count", "value": 2500 },
      "contextSummary": "Ethereum에서 일일 거래 312회, 주간 거래 1,124회로 설정된 임계치를 초과한..."
    }
  ],
  "nextCursor": "...",
  "hasNext": true
}
```

#### 4.2.2 Detection 상세 (Side Panel)
```
GET /api/v1/framl/detections/{detectionId}

Response:
{
  "detectionId": "det_9a3f2b1c",
  "ruleInfo": {
    "ruleId": "rule-aggregation-001",
    "displayRuleId": "1768193697476",
    "ruleName": "집계 기반 이상 탐지",
    "executionMode": "BATCH"
  },
  "detectionTimeframe": { ... },
  "ruleContext": {
    "primaryMetric": "Transaction Count",
    "additionalMetrics": ["Daily Count", "Weekly Count"]
  },
  "contextSummary": "...",
  "detectionResults": [ ... ],
  "detectionEvidence": [ ... ]
}
```

#### 4.2.3 Detection Drill-Down
```
GET /api/v1/framl/detections/{detectionId}/details
Query Parameters:
  - search: string (Address 검색)
  - sortBy: string (정렬 기준)
  - sortOrder: asc | desc
  - cursor: string
  - size: int
```

#### 4.2.4 Detection CSV 다운로드
```
GET /api/v1/framl/detections/{detectionId}/export
Query Parameters:
  - format: csv (default: csv)

Response Headers:
  Content-Type: text/csv; charset=UTF-8
  Content-Disposition: attachment; filename="detection_{detectionId}_{timestamp}.csv"
```

**CSV 컬럼 (Rule Type별)**:

| Rule Type | CSV 컬럼 |
|-----------|----------|
| AGG_ANOMALY | Address, Daily Count, Weekly Count, Start Time, End Time |
| DORMANT_SPIKE | Address, Dormant Period, Post-Dormant Tx Count, Received USD, Sent USD, First Time, Start Time, End Time |
| GATHER_SCATTER | Address, Gather Address Count, Gather USD Amount, Scatter Address Count, Scatter USD Amount, Start Time, End Time |
| REPEAT_ADDRESS_TX | Address1, Address2, Transfer Count, Transfer USD Amount, First Transfer Time, Last Transfer Time, Start Time, End Time |
| CIRCULAR_TX | Source Address, Target Address, Circular Transfer Count, Avg Time Gap, Source Transfer USD, Target Transfer USD, First Circular Time, Last Circular Time, Start Time, End Time |
| HIGH_VALUE_TX | Transaction Hash, From Address, To Address, Transfer USD Amount, Transaction Time, Start Time, End Time |

---

## 5. 권한 설계

### 5.1 Permission 추가
```kotlin
enum class Permission {
    // 기존 권한...

    // FRAML 권한
    MANAGE_FRAML_RULES,      // Rule CRUD
    VIEW_FRAML_DETECTIONS,   // Detection 조회
}
```

### 5.2 API별 권한 매핑
| API | Permission |
|-----|------------|
| GET /framl/templates | MANAGE_FRAML_RULES |
| GET /framl/rules | MANAGE_FRAML_RULES |
| POST /framl/rules | MANAGE_FRAML_RULES |
| PUT /framl/rules/* | MANAGE_FRAML_RULES |
| PATCH /framl/rules/*/status | MANAGE_FRAML_RULES |
| POST /framl/rules/*/duplicate | MANAGE_FRAML_RULES |
| GET /framl/detections | VIEW_FRAML_DETECTIONS |
| GET /framl/detections/* | VIEW_FRAML_DETECTIONS |
| GET /framl/detections/*/export | VIEW_FRAML_DETECTIONS |

---

## 6. Stream 모드 설계

### 6.1 Stream vs Batch 비교
| 항목 | Batch | Stream |
|------|-------|--------|
| 실행 주기 | 일일/주간 배치 | 실시간 (15분 윈도우) |
| 지원 템플릿 | 전체 6개 | 동일 주소 반복 거래, 고액 거래 |
| Time Window | 1일 고정 | 15분 (반복 거래), 단일 Tx (고액) |
| 데이터 소스 | DP Batch 결과 | DP Stream 결과 |

### 6.2 Stream 특이사항
- **동일 주소 반복 거래**: Stream 모드에서 time_window = 15분
- **고액 거래**: Stream 모드에서 time_window 없음 (단일 Tx 기준)
- Detection 결과 조회 API는 동일, executionMode 필터로 구분

---

## 7. DP API 연동 설계

### 7.1 DP API 엔드포인트 (OpenAPI 기준)

#### Templates API (읽기 전용 - 6개 고정 템플릿)
| Method | Endpoint | 설명 |
|--------|----------|------|
| GET | `/api/v1/templates` | 템플릿 목록 조회 |
| GET | `/api/v1/templates/{template_id}` | 템플릿 상세 조회 |
| GET | `/api/v1/templates/{template_id}/parameter_schema` | 파라미터 JSON Schema 조회 |

#### Rules API (Backend Rule <-> DP Rule 매핑)
| Method | Endpoint | 설명 |
|--------|----------|------|
| POST | `/api/v1/rules` | 룰 생성 (template_id + parameters) |
| GET | `/api/v1/rules` | 룰 목록 조회 |
| GET | `/api/v1/rules/{rule_id}` | 룰 상세 조회 |
| DELETE | `/api/v1/rules/{rule_id}` | 룰 삭제 |
| GET | `/api/v1/rules/{rule_id}/results` | **Detection 결과 조회** |

### 7.2 Backend <-> DP 엔티티 매핑

```
+---------------------------------------------------------------------+
|                        Backend (FRAML API)                           |
+---------------------------------------------------------------------+
|  Rule                       |  Detection                            |
|  - id (PK)                  |  - detectionId (from DP)              |
|  - rule_id (표시용 숫자 ID)  |  - ruleId (FK)                        |
|  - dp_rule_id (UUID) <------+---> rule_id                           |
|  - name, description        |  - s3_path -> 결과 파일               |
|  - conditions (parameters)  |  - executed_at                        |
+---------------------------------------------------------------------+
                                        |
                                        v
+---------------------------------------------------------------------+
|                        DP API (Data Pipeline)                        |
+---------------------------------------------------------------------+
|  Template                   |  Rule (Mapping)                       |
|  - id (UUID)                |  - id (UUID) = rule_id                |
|  - rule_code (AGG_ANOMALY)  |  - template_id (FK)                   |
|  - chain                    |  - parameters (JSON)                  |
|  - processing_type          |                                       |
|  - parameter_schema         |  RuleResult                           |
|                             |  - rule_id                            |
|                             |  - detection_id                       |
|                             |  - s3_path                            |
|                             |  - executed_at, row_count             |
+---------------------------------------------------------------------+
```

### 7.3 DP API 클라이언트 구현

```kotlin
@Component
class DpApiClient(
    private val webClient: WebClient,
    @Value("\${dp.api.base-url}") private val dpApiBaseUrl: String
) {
    // Template 조회
    suspend fun getTemplates(): DpTemplateListResponse
    suspend fun getTemplate(templateId: String): DpTemplateResponse
    suspend fun getTemplateParameterSchema(templateId: String): JsonNode?

    // Rule 관리 (Backend Rule 생성 시 호출)
    suspend fun createRule(request: DpRuleCreateRequest): DpRuleMappingResponse
    suspend fun getRule(ruleId: UUID): DpRuleMappingResponse
    suspend fun deleteRule(ruleId: UUID)

    // Detection 결과 조회
    suspend fun getRuleResults(
        ruleId: UUID,
        startDate: Instant?,
        endDate: Instant?,
        offset: Int = 0,
        limit: Int = 20
    ): DpRuleResultListResponse
}
```

---

## 8. 검증 방법

### 8.1 FRAML API 실행
```bash
# FRAML API 실행 (Port 8002)
./gradlew :apps:framl:api:bootRun

# Health Check
curl http://localhost:8002/management/health
```

### 8.2 Rule API 검증
```bash
# Rule 생성
curl -X POST http://localhost:8002/api/v1/framl/rules \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
    "name": "집계 기반 이상 탐지_01",
    "templateId": "a3abfce3-c587-4383-ab38-e69ef7eca0fe",
    "parameters": { ... }
  }'

# Rule 목록 조회
curl http://localhost:8002/api/v1/framl/rules \
  -H "Authorization: Bearer $TOKEN"
```

### 8.3 Detection API 검증
```bash
# Detection 목록 조회
curl "http://localhost:8002/api/v1/framl/detections?dateRange=7d" \
  -H "Authorization: Bearer $TOKEN"

# Detection 상세 조회
curl http://localhost:8002/api/v1/framl/detections/{detectionId} \
  -H "Authorization: Bearer $TOKEN"
```

### 8.4 단위 테스트 실행
```bash
./gradlew :apps:framl:api:test
```

---

## Related Documentation

- [FRAML Hub](./framl.md) - 개요
- [Template Schema 설계](./template-schema-design.md) - Frontend 제공 방식

---

*마지막 업데이트: 2026-01-19*
*출처: clair-service-api-v2/knowledge/framl/backend-design.md*
