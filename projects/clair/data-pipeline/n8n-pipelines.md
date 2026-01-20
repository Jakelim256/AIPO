---
title: "n8n 데이터 파이프라인"
akb_type: node
status: active
tags:
  - "type/pipeline"
  - "domain/data-pipeline"
  - "tool/n8n"
triggers:
  - "n8n 파이프라인"
  - "데이터 적재"
  - "워크플로우"
related:
  - "./data-pipeline.md"
  - "./auto-pipeline.md"
  - "../domain/ontology/ontology.md"
---

# n8n 데이터 파이프라인

> 온톨로지 데이터 적재를 위한 시각화 워크플로우 도구

## TL;DR

- **n8n**: 온톨로지 데이터 적재 워크플로우 시각화 도구 (localhost:5678)
- **파이프라인 3종**: Corporation_KYB_Load, Person_KYC_Load, Schema_Extract_From_TTL
- **핵심 규칙**: ES `_id` = `entity_id` = `identifier` predicate (모두 동일한 전체 URL)
- **소스 코드**: `~/clair/clair-service-api-v2/ontology-data/n8n/`
- **EntityConfig**: 필드 매핑은 [auto-pipeline.md](./auto-pipeline.md) 참조

---

## Entity-Source Matrix

> 같은 Entity라도 **여러 소스**에서 데이터를 가져올 수 있음 → 소스별 Transform 스크립트 필요
>
> 📖 **설계 원칙**: [Entity Config Design](./entity-config-design.md) - Entity Spec (소스 무관) vs Transform Config (소스별) 분리

| Entity | Source | Transform Script | 상태 |
|--------|--------|------------------|------|
| **Corporation** | DART API | `transform_corp_dart.py` | ✅ 운영 |
| **Corporation** | Mock | `transform_corp_mock.py` | ✅ 운영 |
| **Person** | KYC Sample | `transform_person_kyc.py` | ✅ 운영 |
| **Person** | CSV | `transform_person_csv.py` | 📋 계획 |
| **ServiceUserRole** | KYC + Service | `transform_service_user_role.py` | 📋 계획 |
| **BlockchainAccount** | Chain Data | `transform_blockchain_account.py` | 📋 계획 |

### 워크플로우 명명 규칙

```
{Entity}_{Source}_Load

예시:
- Corporation_DART_Load   # DART에서 Corporation 적재
- Corporation_Mock_Load   # Mock에서 Corporation 적재
- Person_KYC_Load         # KYC 시스템에서 Person 적재
```

---

## 파이프라인 현황

| 워크플로우 | 도메인 | 데이터 소스 | 대상 인덱스 | 상태 |
|-----------|--------|------------|-------------|------|
| Corporation_KYB_Load | KYB | DART, Mock | `dataservice_kyb_korea_corporation_{YYYYMM}` | ✅ 운영 |
| Person_KYC_Load | KYC | Sample | `dataservice_kyc_person_{YYYYMM}` | ✅ 운영 |
| ServiceUserRole_Load | KYC | KYC + Service | `dataservice_kyc_service_user_role_{YYYYMM}` | 📋 계획 |
| Schema_Extract_From_TTL | Schema | TTL File | - (추출만) | ✅ 운영 |

---

## 1. Corporation_KYB_Load

### 목적

DART 전자공시 데이터를 Corporation Entity로 변환하여 ES에 적재

### 플로우

```
[Manual Trigger] → [Select Source] → [Switch Source]
                                          ↓
                   [Source: Mock] ←─ mock ─┼─ dart ─→ [Source: DART]
                          ↓                              ↓
                   [Transform: Mock]              [Transform: DART]
                          └─────────────┬────────────────┘
                                        ↓
                   [Validate] → [ES Bulk Load] → [Summary]
```

### 구성 요소

| 노드 | 역할 |
|------|------|
| Select Source | 소스 선택 (`mock` / `dart`) |
| Source: Mock | 테스트용 목업 데이터 |
| Source: DART | `/home/node/data/raw/kyb/dart/companies/` 읽기 |
| Transform: Mock | `MockCorporationTransformer` 호출 |
| Transform: DART | `DARTCorporationTransformer` 호출 |
| Validate | entity_id, identifier 검증 |
| ES Bulk Load | `_bulk` API로 upsert |

### Entity 구조

```json
{
  "entity_id": "https://clairx.ai/Corporation/.korea/1234567890",
  "entity_type": "https://schema.org/Corporation",
  "graph": "https://clairx.ai/graph/kyb/korea",
  "predicates": [
    { "name": "rdf:type", "value_uri": "https://schema.org/Corporation" },
    { "name": "identifier", "value_keyword": "https://clairx.ai/Corporation/.korea/1234567890" },
    { "name": "schema:name", "value_keyword": "삼성전자" },
    { "name": "schema:taxID", "value_keyword": "1248100998" }
  ]
}
```

### 관련 파일

- 워크플로우: `workflows/Corporation_KYB_Load.json`
- Transform: `scripts/corporation/transform_corp_dart.py`

---

## 2. Person_KYC_Load

### 목적

KYC 데이터를 Person Entity로 변환하여 ES에 적재

> 📖 **저장 패턴**: Entity (필수 + 선택) + Relationship Index (예외)
> - **Entity Index**: 필수 (identifier, rdf:type, name) + 선택 (gender, birthDate, address 등)
> - **Relationship Index**: 예외적 필드만 (소스별 특수 필드, 추후 규제 추가 필드)

### 플로우

```
[Manual Trigger] → [Sample KYC Data] → [Transform to Entity]
                                              ↓
                      [Validate] → [ES Bulk Load] → [Summary]
```

### Entity 구조 (필수 + 선택)

**Entity Index (필수 + 선택)**:

```json
{
  "entity_id": "https://clairx.ai/Person/kyc_001",
  "entity_type": "https://schema.org/Person",
  "graph": "https://clairx.ai/graph/kyc/korea",
  "predicates": [
    // 필수 (Required)
    { "name": "identifier", "value_keyword": "https://clairx.ai/Person/kyc_001" },
    { "name": "rdf:type", "value_uri": "https://schema.org/Person" },
    { "name": "schema:name", "value_keyword": "김민수", "value_string": "김민수" },

    // 선택 (Optional) - 소스에서 제공하는 것만
    { "name": "schema:gender", "value_keyword": "Male" },
    { "name": "schema:birthDate", "value_date": "1990-03-15" },
    { "name": "schema:jobTitle", "value_keyword": "소프트웨어 엔지니어" },
    { "name": "schema:address.streetAddress", "value_keyword": "테헤란로 521" },
    { "name": "schema:address.addressLocality", "value_keyword": "강남구" },
    { "name": "schema:homeLocation", "value_uri": "https://clairx.ai/Place/seoul" },
    { "name": "schema:worksFor", "value_uri": "https://clairx.ai/Organization/.korea/1248100998" }
    // ❌ memberOf 제거됨 → ServiceUserRole 패턴 사용
  ]
}
```

**Relationship Index (예외 - 필요 시)**:

> ⚠️ 표준 정의 필드는 모두 Entity에 저장. Relationship Index는 예외적인 경우만 사용.

```json
// 예시: 소스별 특수 필드 (특정 거래소만 제공하는 VIP 등급)
[
  { "subject": "Person/kyc_001", "predicate": "clair:vipLevel", "object_literal": "Gold", "source": "upbit" }
]
```

### 관련 파일

- 워크플로우: `workflows/Person_KYC_Load.json`
- Transform: `scripts/person/transform_person_kyc.py`
- 스키마 문서: [kyc.md](../domain/ontology/schemas/kyc.md)

---

## 3. ServiceUserRole_Load (계획)

### 목적

서비스(거래소 등) 멤버십과 KYC 메타데이터를 Role 패턴으로 적재

> ⚠️ **memberOf 대체**: Person에서 `schema:memberOf`를 직접 사용하지 않고 ServiceUserRole 패턴 사용
> - **이유**: Person이 여러 서비스의 KYC 유저일 수 있음 → 서비스별 메타데이터(userId, kycStatus) 필요

### 관계 구조

```
BlockchainService (예: Upbit)
     │
     │ clair:hasUser
     ▼
ServiceUserRole (멤버십 + KYC 메타데이터)
     │
     │ clair:user
     ▼
Person (홍길동)
```

### Entity 구조

```json
{
  "entity_id": "https://clairx.ai/ServiceUserRole/upbit/person_001",
  "entity_type": "https://clairx.ai/ServiceUserRole",
  "graph": "https://clairx.ai/graph/kyc/service-user",
  "predicates": [
    { "name": "identifier", "value_keyword": "https://clairx.ai/ServiceUserRole/upbit/person_001" },
    { "name": "rdf:type", "value_uri": "https://clairx.ai/ServiceUserRole" },
    { "name": "clair:userId", "value_keyword": "USER_12345" },
    { "name": "clair:registrationDate", "value_date": "2023-01-15" },
    { "name": "clair:kycStatus", "value_keyword": "verified" },
    { "name": "clair:kycLevel", "value_keyword": "level2" }
  ]
}
```

### Relationship Index

```json
[
  { "subject": "CexService/Upbit", "predicate": "clair:hasUser", "object": "ServiceUserRole/upbit/person_001" },
  { "subject": "ServiceUserRole/upbit/person_001", "predicate": "clair:user", "object": "Person/person_001" }
]
```

### 관련 파일 (계획)

- 워크플로우: `workflows/ServiceUserRole_Load.json`
- Transform: `scripts/service-user/transform_service_user_role.py`
- 스키마 문서: [kyc.md](../domain/ontology/schemas/kyc.md)

---

## 4. Schema_Extract_From_TTL

### 목적

clair-ontology TTL 파일에서 Entity/Property 스키마 추출 (ES 적재 형식 확인용)

### 플로우

```
[Manual Trigger] → [Config] → [Extract Schema] → [Switch Mode]
                                                       ↓
                              [Summary: All] ←─ all ───┼─── class ──→ [Generate Entity Schema]
                                     ↓                                         ↓
                              [Final Output] ←─────────────────────────────────┘
```

### Config 설정

```javascript
const config = {
  ttlPath: '/home/node/clair-ontology/ontology/clair/clair-v1.ttl',
  extractMode: 'all',    // 'all' 또는 'class'
  targetClass: '',       // 'class' 모드일 때 클래스명
};
```

### 출력 예시 (all 모드)

- 총 41개 클래스, 87개 속성 추출
- 도메인별 분류: KYB (Organization, Person), KYC, Blockchain
- 각 클래스의 속성 목록

### 관련 파일

- 워크플로우: `workflows/Schema_Extract_From_TTL.json`
- Python: `scripts/schema/extract_ttl_schema.py`

---

## ES 데이터 적재 규칙

### ID 규칙 (필수)

```
ES _id = entity_id = identifier predicate (모두 동일한 전체 URL)
```

| 필드 | 값 | 예시 |
|------|-----|------|
| ES `_id` | 전체 URL | `https://clairx.ai/Corporation/.korea/1168120163` |
| `entity_id` | 전체 URL | `https://clairx.ai/Corporation/.korea/1168120163` |
| `identifier` predicate | 전체 URL | `https://clairx.ai/Corporation/.korea/1168120163` |

### Value Types (7가지)

| Value Type | 용도 | ES 타입 |
|------------|------|---------|
| `value_keyword` | 정확 매칭 (주소, 해시) | keyword |
| `value_uri` | Entity 참조 (링크) | keyword |
| `value_long` | 정수 (64-bit) | long |
| `value_double` | 실수 | double |
| `value_bigint` | 256-bit 정수 | nested |
| `value_date` | ISO 8601 날짜 | date |
| `value_string` | Full-text 검색 | text |

### Validation Checklist

- [ ] `entity_id`가 `https://`로 시작하는 URL인가?
- [ ] `identifier` predicate == `entity_id`인가?
- [ ] `rdf:type` predicate가 있는가?
- [ ] 모든 value_* 필드가 올바른 타입인가?
- [ ] `graph` 필드가 설정되어 있는가?

---

## 운영 가이드

### n8n 접속

```bash
# n8n 시작
cd ~/clair/clair-service-api-v2/ontology-data/n8n
docker-compose up -d

# 접속
open http://localhost:5678
# ID: admin / PW: ${N8N_PASSWORD:-changeme}
```

### 워크플로우 Import

```bash
docker exec clair-n8n n8n import:workflow --input=/home/node/workflows/Corporation_KYB_Load.json
```

### 워크플로우 재시작

```bash
docker-compose restart
```

---

## 기술 스택

| 구성 요소 | 기술 |
|-----------|------|
| 워크플로우 | n8n (Docker) |
| Transform | Python (child_process) |
| 스키마 파싱 | rdflib (Python) |
| ES 적재 | https 모듈 (Node.js) |

### n8n Code 노드 제약사항

- `process.env` 접근 불가 → 환경변수 하드코딩 또는 command에 포함
- Python 실행 → `child_process.execSync()` 사용
- ES 적재 → HTTP Request 노드 대신 Code 노드 + https 모듈

---

## Related Documentation

- [Data Pipeline Hub](./data-pipeline.md) - 전체 파이프라인 개요
- [Entity Config Design](./entity-config-design.md) - **Entity Spec vs Transform 분리 설계**
- [EntityConfig 가이드](./auto-pipeline.md) - EntityConfig 정책 및 사용법
- [Pipeline Architecture](./pipeline-architecture.md) - 아키텍처 개요
- [온톨로지 Hub](../domain/ontology/ontology.md) - 온톨로지 전체 구조
- [Entity ID 체계](../domain/entity-id-system.md) - URI 기반 식별자

---

*마지막 업데이트: 2026-01-19*
