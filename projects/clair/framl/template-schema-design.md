---
title: Template Schema 설계 - Frontend 제공 방식
akb_type: node
status: active
tags:
  - type/design
  - domain/framl
  - domain/template
  - domain/api
triggers:
  - "Template Schema"
  - "Rule Template"
  - "Frontend Schema"
  - "Parameter Schema"
related:
  - "./framl.md"
  - "./backend-design.md"
prerequisite:
  - "./framl.md"
---

# Template Schema 설계 - Frontend 제공 방식

> **상위 Hub**: [framl.md](./framl.md)

## TL;DR

Rule Template Schema를 Frontend에 제공하는 방식 설계입니다.

- **PoC 결정**: DB 저장 방식 (DP API 1회 조회 -> DB 저장 -> Frontend는 DB 조회)
- **6개 템플릿 고정**, Template 추가 시 커뮤니케이션 후 DB insert

---

## 1. PoC 결정: DB 저장 방식

### 1.1 개요

DP API에서 template 정보를 **1회만 조회**하여 DB에 저장하고, Frontend 요청 시 DB에서 조회합니다.

```
[초기 세팅 - 1회]
DP API -> Backend -> rule_templates 테이블에 저장

[운영 시]
Frontend -> Backend -> DB 조회 (DP API 호출 없음)
```

### 1.2 장점

| 항목 | 설명 |
|------|------|
| **실제 template_id** | DP에서 발급한 UUID 사용 (하드코딩 아님) |
| **빠른 응답** | DB 조회만 (DP API 호출 없음) |
| **유지보수** | Template 추가 시 DB insert만 |
| **명시적 제어** | DP 추가해도 자동 노출 안됨 |

### 1.3 DB 스키마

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

### 1.4 parameter_schema JSONB 구조

DP API의 `parameter_schema` 그대로 저장 (JSON Schema 형식):

```json
{
  "type": "object",
  "$schema": "http://json-schema.org/draft-07/schema#",
  "required": ["time_windows", "daily_count_threshold", "weekly_count_threshold"],
  "properties": {
    "time_windows": {
      "type": "object",
      "required": ["daily_range", "weekly_range"],
      "properties": {
        "daily_range": {
          "type": "object",
          "required": ["unit", "value"],
          "properties": {
            "unit": { "enum": ["day", "hour", "minute"], "type": "string" },
            "value": { "type": "integer", "minimum": 1 }
          }
        },
        "weekly_range": { ... }
      }
    },
    "daily_count_threshold": { "type": "integer", "minimum": 1 },
    "weekly_count_threshold": { "type": "integer", "minimum": 1 }
  }
}
```

### 1.5 Template 추가 프로세스

```
DP에서 Template 추가
    |
    v
DP <-> Backend <-> Frontend 팀 커뮤니케이션
    |
    v
Backend: rule_templates 테이블에 INSERT
    |
    v
Frontend: 필요시 UI 조정
```

---

## 2. Rule 등록 Flow

### 2.1 핵심 원칙

**Frontend -> Backend -> DP API: `parameter_schema` 형식 그대로 전달**

Backend에서 파라미터 변환 없이 DP API의 `parameter_schema` 형식을 그대로 사용합니다.

```
Frontend                    Backend                     DP API
   |                           |                           |
   |  POST /framl/rules        |                           |
   |  {                        |                           |
   |    templateId: "uuid",    |                           |
   |    parameters: {...}      |   POST /rules             |
   |  }                        |   {                       |
   | ------------------------->|     template_id: "uuid",  |
   |                           |     parameters: {...}     |
   |                           |   }                       |
   |                           | ------------------------->|
   |                           |                           |
```

### 2.2 예시: AGG_ANOMALY Rule 생성

**Frontend -> Backend:**
```json
POST /api/v1/framl/rules
{
  "name": "집계 기반 이상 탐지_01",
  "templateId": "a3abfce3-c587-4383-ab38-e69ef7eca0fe",
  "parameters": {
    "time_windows": {
      "daily_range": { "unit": "day", "value": 1 },
      "weekly_range": { "unit": "day", "value": 7 }
    },
    "daily_count_threshold": 2000,
    "weekly_count_threshold": 8000
  }
}
```

**Backend -> DP API:**
```json
POST /api/v1/rules
{
  "template_id": "a3abfce3-c587-4383-ab38-e69ef7eca0fe",
  "parameters": {
    "time_windows": {
      "daily_range": { "unit": "day", "value": 1 },
      "weekly_range": { "unit": "day", "value": 7 }
    },
    "daily_count_threshold": 2000,
    "weekly_count_threshold": 8000
  }
}
```

### 2.3 PoC 대상 템플릿 (6개)

| Rule Code | processing_type | required parameters |
|-----------|----------------|---------------------|
| AGG_ANOMALY | batch | time_windows, daily_count_threshold, weekly_count_threshold |
| DORMANT_SPIKE | batch | time_windows, dormant_threshold, recent_transfer_threshold |
| GATHER_SCATTER | batch | time_windows, gather_unique_sources_threshold, scatter_unique_destinations_threshold |
| REPEAT_ADDRESS_TX | batch/streaming | time_windows, transfer_count_threshold |
| CIRCULAR_TX | batch | time_windows, time_gap_minutes_threshold, min_transfer_count |
| HIGH_VALUE_TX | batch/streaming | time_windows, usd_value_threshold |

> **Note**: SANCTION_TX는 parameter_schema가 null이므로 PoC 제외

---

## 3. API Endpoint

### 3.1 Template 목록 조회

```
GET /api/v1/framl/templates
```

**Response** (rule_code 기준 그룹핑):
```json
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
    },
    {
      "ruleCode": "REPEAT_ADDRESS_TX",
      "displayName": "동일 주소 반복 거래 탐지",
      "description": "동일한 두 지갑 간에 짧은 시간 동안 반복적으로 발생하는 거래 패턴을 탐지합니다.",
      "executionModes": {
        "stream": {
          "templateId": "c3d4e5f6-5a6b-7c8d-9e0f-1a2b3c4d5e6f",
          "parameterSchema": { ... }
        },
        "batch": {
          "templateId": "18d96ff4-2824-43da-b4cc-fbab394e7347",
          "parameterSchema": { ... }
        }
      }
    },
    {
      "ruleCode": "HIGH_VALUE_TX",
      "displayName": "고액 거래 탐지",
      "description": "설정된 임계값 이상의 고액 자금을 한 번에 전송하는 거래를 탐지",
      "executionModes": {
        "stream": {
          "templateId": "f8a7b2c1-3d4e-5f6a-7b8c-9d0e1f2a3b4c",
          "parameterSchema": { ... }
        },
        "batch": {
          "templateId": "cd6ba0dc-a3de-40cd-8fe7-91f6afaeceaa",
          "parameterSchema": { ... }
        }
      }
    }
  ]
}
```

### 3.2 Frontend UI Flow

**Step 1**: Rule Template 선택 (드롭다운 - 6개 ruleCode)
**Step 2**:
- Execution Mode 선택 (Stream / Batch 라디오 버튼)
- Rule Name, Parameters 입력

```
Step 1: 드롭다운에서 "동일 주소 반복 거래 탐지" 선택
          |
          v
Step 2: executionModes 키 기반으로 라디오 버튼 렌더링
        - Stream - "Evaluated continuously in near real-time"
        - Batch  - "Evaluated periodically in scheduled batches"
          |
          v
        선택한 mode의 templateId + parameterSchema 사용
```

---

## 4. 고려했던 다른 옵션들

PoC에서는 DB 저장 방식을 선택했지만, 향후 확장 시 고려할 수 있는 옵션들입니다.

| 옵션 | 방식 | 적합 상황 |
|------|------|----------|
| **Pass-through** | 매 요청마다 DP API 조회 + 캐싱 | 템플릿 빈번 변경 시 |
| **Hybrid** | 메타데이터(한글명)는 Backend, Schema는 DP | 한글화 필요 + 동적 스키마 |

---

## Related Documentation

- [FRAML Hub](./framl.md) - 개요
- [Backend 설계](./backend-design.md) - 전체 시스템 설계

---

*마지막 업데이트: 2026-01-19*
*출처: clair-service-api-v2/knowledge/framl/template-schema-design.md*
