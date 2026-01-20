---
title: FRAML (FDS & AML) System
akb_type: hub
status: active
tags:
  - type/hub
  - domain/framl
  - domain/aml
  - domain/fraud-detection
triggers:
  - "FRAML API"
  - "Rule 관리"
  - "Detection 조회"
  - "AML 탐지 시스템"
related:
  - "../investigation/investigation.md"
  - "../domain/ontology/framl-schema-vocabulary.md"
  - "../nexy/domains/framl/framl-ontology-spec.md"
---

# FRAML (FDS & AML) System

> 이 Hub는 **FRAML 백엔드 시스템** (Rule/Detection 관리 API)에 대한 문서입니다.
> FrAML **온톨로지/스키마** 설계는 [framl-schema-vocabulary.md](../domain/ontology/framl-schema-vocabulary.md) 참조

## TL;DR

FRAML은 룰 기반 탐지 로직을 정의하고, 탐지 결과를 운영자가 검토할 수 있도록 구조화하는 시스템입니다.

- **용도**: AML(Anti-Money Laundering) 및 Fraud 탐지
- **핵심 기능**: Rule 관리, Detection 결과 조회, 변경 이력 추적
- **실행 모드**: Batch (일/주간 배치) + Stream (실시간 15분 윈도우)
- **배포**: Investigation API와 별도의 독립 서비스 (Port 8002)

---

## PoC 결정 사항

| 항목 | 결정 | 이유 |
|------|------|------|
| **Rule Template 개수** | 6개 고정 | PoC 범위 한정 |
| **Template 스키마 방식** | **DB 저장** | DP API 1회 조회 -> DB 저장 -> Frontend는 DB 조회 |
| **Template 추가 프로세스** | 커뮤니케이션 후 DB insert | 명시적 제어, 자동 노출 방지 |

### Template 스키마 Flow

```
[초기 세팅 - 1회]
DP API -> Backend -> rule_templates 테이블에 저장

[운영 시]
Frontend -> Backend -> DB 조회 (DP API 호출 없음)
```

---

## 핵심 개념

| 개념 | 설명 | PoC 특징 |
|------|------|----------|
| **Rule Template** | 탐지 조건 템플릿 | 6개 고정, DB 저장 |
| **Rule** | Template 인스턴스 (파라미터 적용) | UI에서 관리하는 단위 |
| **Detection** | Rule 실행 결과 | Hit 이벤트 데이터 |

### Rule Templates (6개)

| Rule Code | 설명 | 실행 모드 |
|-----------|------|-----------|
| AGG_ANOMALY | 집계 기반 이상 탐지 | Batch |
| DORMANT_SPIKE | 휴면 계좌 급증 활동 탐지 | Batch |
| GATHER_SCATTER | Gather-Scatter 패턴 탐지 | Batch |
| REPEAT_ADDRESS_TX | 동일 주소 반복 거래 탐지 | Stream, Batch |
| CIRCULAR_TX | 순환 거래 탐지 | Batch |
| HIGH_VALUE_TX | 고액 거래 탐지 | Stream, Batch |

---

## 아키텍처 개요

FRAML은 **Investigation API와 별도의 독립 서비스**로 배포됩니다.

```
                   Frontend (Next.js)
              Rules Page / Detection Page
          |                                    |
          | (기존 API)                         | (FRAML API)
          v                                    v
+------------------------+        +------------------------+
|  Investigation API     |        |     FRAML API          |
|  (Port 8000)           |        |     (Port 8002)        |
|                        |        |                        |
|  Session / Graph       |        |  Rule / Detection      |
|  Search / Tag          |        |  Template              |
|  AutoTrace             |        |                        |
|                        |        |  +------------------+  |
|  (Clair + LES 공통)    |        |  |  FRAML Service   |  |
+------------------------+        |  +------------------+  |
                                  |  (Clair Only)         |
                                  +------------------------+
                                              |
        +-------------------------------------+-----------+
        v                                     v           v
+--------------+                   +--------------+  +--------------+
|  PostgreSQL  |                   |    DP API    |  |     S3       |
|  (Rule,      |                   | (메타데이터)  |  | (Detection   |
|   History)   |                   |              |  |  Results)    |
+--------------+                   +--------------+  +--------------+
```

---

## 하위 문서

| 문서 | 설명 |
|------|------|
| [backend-design.md](./backend-design.md) | Backend 개발 설계 (DB 스키마, API, 아키텍처) |
| [template-schema-design.md](./template-schema-design.md) | Template Schema 설계 - DB 저장 방식, Rule 등록 Flow |

---

## API Endpoints

### Template API
- `GET /api/v1/framl/templates` - 템플릿 목록 조회 (Rule 생성 Step 1용)

### Rule API
- `GET /api/v1/framl/rules` - 목록 조회
- `POST /api/v1/framl/rules` - 생성
- `GET /api/v1/framl/rules/{ruleId}` - 상세 조회
- `PUT /api/v1/framl/rules/{ruleId}` - 수정
- `POST /api/v1/framl/rules/{ruleId}/duplicate` - 복제
- `PATCH /api/v1/framl/rules/{ruleId}/status` - 상태 토글

### Detection API
- `GET /api/v1/framl/detections` - 목록 조회
- `GET /api/v1/framl/detections/{detectionId}` - 상세 (Side Panel)
- `GET /api/v1/framl/detections/{detectionId}/details` - Drill-Down
- `GET /api/v1/framl/detections/{detectionId}/export` - CSV 다운로드

---

## 권한

| Permission | 설명 |
|------------|------|
| `MANAGE_FRAML_RULES` | Rule CRUD |
| `VIEW_FRAML_DETECTIONS` | Detection 조회 |

---

## 파일 위치 (소스 코드)

| 항목 | 경로 |
|------|------|
| FRAML 모듈 | `apps/framl/api/src/main/kotlin/.../api/` |
| DB 마이그레이션 | `db_migration/framl/api/src/main/resources/db/migration/` |
| 공용 Enum | `libs/blockchain/src/main/kotlin/.../domain/framl/` |

---

## Quick Start

```bash
# FRAML API 실행 (Port 8002)
./gradlew :apps:framl:api:bootRun

# Rule 생성 (templateId + parameters 형식)
curl -X POST http://localhost:8002/api/v1/framl/rules \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d '{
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
  }'

# Detection 목록 조회
curl "http://localhost:8002/api/v1/framl/detections?dateRange=7d" \
  -H "Authorization: Bearer $TOKEN"
```

---

## 관련 문서

### FRAML 시스템
- [Backend 설계](./backend-design.md) - DB 스키마, API 상세
- [Template Schema 설계](./template-schema-design.md) - 프론트엔드 제공 방식

### FrAML 온톨로지 (지식 설계)
- [FrAML 온톨로지 (RDFS)](../domain/ontology/framl-schema-vocabulary.md) - RDFS 기반 스키마 설계
- [FrAML 온톨로지 스펙 (NEXY)](../nexy/domains/framl/framl-ontology-spec.md) - NEXY용 온톨로지 스펙
- [FrAML 시나리오 테스트](../nexy/domains/framl/framl-scenarios.md) - KG AI 테스트 시나리오

### 관련 시스템
- [AutoTrace](../investigation/autotrace/autotrace.md) - 자동 추적 시스템
- [Tag System](../investigation/tag/tag.md) - 태그 시스템
- [Investigation API](../investigation/investigation.md) - Investigation 서비스

---

*마지막 업데이트: 2026-01-19*
*출처: clair-service-api-v2/knowledge/framl/*
