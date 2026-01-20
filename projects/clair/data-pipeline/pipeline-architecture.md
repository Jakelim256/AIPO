---
title: Pipeline Architecture
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/data-pipeline"
triggers:
  - "TTL 파이프라인 아키텍처"
  - "데이터 파이프라인 구조"
related:
  - "./data-pipeline.md"
  - "./ttl-to-json.md"
  - "./es-mapping-generation.md"
---

# Pipeline Architecture

> TTL 기반 온톨로지 데이터 파이프라인 아키텍처

---

## TL;DR

- **TTL = Source of Truth**: 모든 스키마 정보는 `clair-v1.ttl`에서 파생
- **단방향 흐름**: TTL → JSON Entity → ES Index
- **엔티티 중심**: 36개 클래스별 독립적 변환/적재

---

## 아키텍처 개요

```
                          Source of Truth
                                │
                    ┌───────────┴───────────┐
                    │      clair-v1.ttl     │
                    │   (36 Classes, 971줄)  │
                    └───────────┬───────────┘
                                │
            ┌───────────────────┼───────────────────┐
            │                   │                   │
            ▼                   ▼                   ▼
    ┌───────────────┐   ┌───────────────┐   ┌───────────────┐
    │  Class Defs   │   │ Property Defs │   │  DataType     │
    │ (rdfs:Class)  │   │ (rdf:Property)│   │  Mappings     │
    └───────┬───────┘   └───────┬───────┘   └───────┬───────┘
            │                   │                   │
            └───────────────────┼───────────────────┘
                                │
                ┌───────────────┴───────────────┐
                │                               │
                ▼                               ▼
    ┌───────────────────────┐       ┌───────────────────────┐
    │     Transformer       │       │  Relationship Loader  │
    │  (기본 속성 변환)      │       │  (관계 별도 적재) ✨   │
    └───────────┬───────────┘       └───────────┬───────────┘
                │                               │
                ▼                               ▼
    ┌───────────────────────┐       ┌───────────────────────┐
    │     JSON Entity       │       │  Relationship Doc     │
    │  entity_id, predicates│       │  subject, predicate,  │
    │  (기본 속성만)         │       │  object               │
    └───────────┬───────────┘       └───────────┬───────────┘
                │                               │
                ▼                               ▼
    ┌───────────────────────┐       ┌───────────────────────┐
    │    Entity Index       │       │  Relationship Index   │
    │  dataservice_*_YYYYMM │       │dataservice_relationships│
    └───────────────────────┘       └───────────────────────┘
                │                               │
                └───────────────┬───────────────┘
                                │
                                ▼
                    ┌───────────────────────┐
                    │      KG API           │
                    │  (통합 SPARQL 쿼리)    │
                    └───────────────────────┘
```

### 핵심 변경 (2026-01-12)

| Before | After |
|--------|-------|
| Transformer에서 관계도 함께 변환 | Transformer는 기본 속성만 |
| Entity에 관계 embed (predicates.append) | 관계는 Relationship Index에 별도 저장 |
| Entity 수정 시 재적재 필요 | 관계만 독립적으로 수정 가능 |

> 📖 **상세**: [Relationship Entity Migration](./relationship-entity-migration.md)

---

## TTL = Source of Truth 원칙

### 왜 TTL이 Source of Truth인가?

| 이유 | 설명 |
|------|------|
| **표준화** | RDF/OWL 표준 기반, 도구 호환성 |
| **명시적** | 클래스 계층, 프로퍼티 도메인/레인지 정의 |
| **검증 가능** | SHACL로 데이터 검증 가능 |
| **확장성** | 새 클래스/프로퍼티 추가 용이 |

### TTL에서 정의하는 것

```turtle
# 클래스 정의
clair:BlockchainAccount a rdfs:Class ;
    rdfs:label "Blockchain Account" ;
    rdfs:subClassOf clair:BlockchainProduct .

# 프로퍼티 정의
clair:accountAddress a rdf:Property, owl:FunctionalProperty ;
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes xsd:keyword .
```

---

## 데이터 흐름

> **상세 변환 규칙**: [TTL to JSON](./ttl-to-json.md) 참조

| Step | 처리 | 담당 컴포넌트 |
|------|------|-------------|
| **1. TTL 파싱** | 클래스/프로퍼티 추출 | `ttl_parser.py` |
| **2. Entity 변환** | Entity ID, 기본 속성 predicates 생성 | `transformer.py` |
| **3. Entity 적재** | Entity Index에 Bulk 적재 | `es_loader.py` |
| **4. 관계 적재** | Relationship Index에 별도 적재 ✨ | `relationships/loader.py` |

---

## 파이프라인 예시: KYB (Organization)

KYB(Know Your Business) 데이터를 적재하는 전체 플로우:

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                         1. Schema 정의 (TTL)                                 │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│  clair-v1.ttl                                                               │
│                                                                              │
│  schema:Organization a rdfs:Class .                                          │
│                                                                              │
│  clair:businessNumber a rdf:Property ;                                       │
│      schema:domainIncludes schema:Organization ;                             │
│      schema:rangeIncludes xsd:keyword .                                      │
│                                                                              │
│  clair:operatesExchange a rdf:Property ;                                     │
│      schema:domainIncludes schema:Organization ;                             │
│      schema:rangeIncludes clair:CexService .                                 │
└─────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         2. Data Sources                                      │
└─────────────────────────────────────────────────────────────────────────────┘
         │                          │                          │
         ▼                          ▼                          ▼
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────────┐
│   DART API      │      │   공공데이터     │      │   내부 DB/CSV       │
│ (전자공시시스템)  │      │ (사업자등록정보)  │      │  (거래소 매핑)       │
└─────────────────┘      └─────────────────┘      └─────────────────────┘
         │                          │                          │
         └──────────────────────────┼──────────────────────────┘
                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                      3. Transformer (TTL 기반 변환)                          │
└─────────────────────────────────────────────────────────────────────────────┘

  Input (DART):                         Output (JSON Entity):
  {                                     {
    "corp_name": "주식회사 두나무",          "entity_id": "https://clairx.ai/Organization/.korea/1234567890",
    "bizr_no": "1234567890"       →        "entity_type": "https://clairx.ai/Organization",
  }                                        "graph": "https://clairx.ai/graph/kyb/korea",
                                           "predicates": [
  + Exchange Mapping:                        {"name": "schema:name", "value_keyword": "두나무"},
  {"두나무": "Upbit"}                         {"name": "clair:businessNumber", "value_keyword": "1234567890"},
                                             {"name": "clair:operatesExchange",
                                              "value_uri": "https://clairx.ai/CexService/Upbit"}
                                           ]
                                         }

                                    │
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                         4. ES Bulk Load                                      │
└─────────────────────────────────────────────────────────────────────────────┘

  Index: dataservice_kyb_korea_organization_202512
```

### KYB Transformer 코드 예시

#### ✅ 현재 패턴 (Relationship Entity)

```python
# entities/cex_service.py - Entity 변환 (기본 속성만)
class OrganizationTransformer:
    def transform(self, dart_data: dict) -> dict:
        company_name = dart_data["corp_name"].replace("주식회사 ", "")
        biz_no = dart_data["bizr_no"]

        # 기본 속성만 변환 (관계는 Relationship Index에서 관리)
        predicates = [
            {"name": "identifier",
             "value_keyword": f"https://clairx.ai/Organization/.korea/{biz_no}"},
            {"name": "schema:name",
             "value_keyword": company_name,
             "value_string": company_name},
            {"name": "clair:businessNumber",
             "value_keyword": biz_no},
        ]

        # ❌ 관계는 여기서 추가하지 않음!
        # Relationship Index에서 관리 (relationships/loader.py)

        return {
            "entity_id": f"https://clairx.ai/Organization/.korea/{biz_no}",
            "entity_type": "https://clairx.ai/Organization",
            "graph": "https://clairx.ai/graph/kyb/korea",
            "predicates": predicates
        }
```

```python
# relationships/loader.py - 관계 별도 적재
RELATIONSHIP_CONFIGS = {
    "exchange-operator": {
        "predicate": "clair:operatesExchange",
        "subject_pattern": "https://clairx.ai/Organization/.korea/{key}",
        "object_pattern": "https://clairx.ai/CexService/{value}",
    }
}

# 매핑 파일: mappings/exchange-operator.json
# {"1188801011": "Upbit", "1068726858": "Bithumb", ...}
```

#### ❌ 이전 패턴 (Deprecated)

```python
# 이전에는 Transformer에서 관계도 함께 처리 (더 이상 사용 안 함)
if company_name in exchange_map:
    predicates.append({  # ❌ 수동 append
        "name": "clair:operatesExchange",
        "value_uri": f"https://clairx.ai/CexService/{exchange_name}"
    })
```

> 📖 **이전 패턴 → 현재 패턴 전환**: [Relationship Entity Migration](./relationship-entity-migration.md)

---

## 주요 컴포넌트

| 컴포넌트 | 역할 | 현재 상태 | 파일 |
|----------|------|----------|------|
| **TTL Parser** | TTL 스키마 파싱 | ✅ 구현됨 | `ttl_parser.py` |
| **Entity Transformer** | EntityConfig 기반 변환 (기본 속성) | ✅ 구현됨 | `transformer.py` |
| **ES Loader** | ES 자동 적재 | ✅ 구현됨 | `es_loader.py` |
| **Relationship Loader** | 관계 별도 적재 ✨ | ✅ 구현됨 | `relationships/loader.py` |
| **Validator** | 엔티티 검증 | ✅ 구현됨 | `validator.py` |
| **Config Loader** | JSON 설정 로드 | 📋 중기 계획 | - |
| **Auto Transformer** | Zero-Config 자동화 | 📋 중기 계획 | - |

### 파일 위치

**현재 구현**:
```
ontology-data/
├── data-pipeline/core/
│   ├── ttl_parser.py           # ✅ TTL 파싱 (rdflib 기반)
│   ├── transformer.py          # ✅ EntityConfig 기반 변환 (기본 속성만)
│   ├── es_loader.py            # ✅ ES Bulk 적재
│   └── validator.py            # ✅ 엔티티 검증
│
├── relationships/
│   └── loader.py               # ✅ 관계 별도 적재 ✨
│
└── mappings/
    ├── exchange-operator.json  # ✅ Organization → CexService
    ├── user-service.json       # ✅ ServiceUser → Service
    ├── user-location.json      # ✅ ServiceUser → Place
    ├── user-organization.json  # ✅ ServiceUser → Organization
    └── user-blockchain-account.json  # ✅ ServiceUser → BlockchainAccount
```

**향후 계획** (📋 중기):
```
ontology-data/data-pipeline/core/
├── config_loader.py        # JSON 설정 로드
└── auto_transformer.py     # Zero-Config 자동 변환

ontology-data/config/
└── entity-transform-config.json  # Entity별 변환 규칙
```

---

## 클래스 계층 구조

```
schema:Thing
├── schema:Intangible
│   ├── clair:BlockchainTransaction
│   └── clair:TransactionNote
│
├── schema:Action
│   └── clair:BlockchainAction
│       └── clair:DigitalAssetMovement
│           ├── clair:BlockchainTransferAction
│           ├── clair:BlockchainTradeAction
│           ├── clair:BlockchainBridgeDepositAction
│           ├── clair:BlockchainBridgeWithdrawAction
│           └── clair:UTXOMoveAction
│
├── schema:Service
│   └── clair:BlockchainProduct
│       ├── clair:BlockchainAccount
│       ├── clair:BlockchainNetwork
│       ├── clair:DigitalAsset
│       │   ├── clair:NativeToken
│       │   └── clair:FungibleToken
│       └── clair:BlockchainService
│           ├── clair:BlockchainExchangeService
│           │   └── clair:CexService
│           └── clair:BlockchainProtocol
│               ├── clair:BridgeProtocol
│               └── clair:DexProtocol
│
├── schema:Person
│   └── clair:ServiceUser (KYC)
│
├── schema:Organization (KYB)
│
└── schema:StructuredValue
    ├── clair:UTXORecord
    ├── clair:SpentUTXORecord
    └── clair:AccountAssetMovementInTransaction
```

---

## 구현 단계

### ✅ Phase 1: 핵심 파이프라인 구축 (완료)

**목표**: TTL 기반 데이터 변환 파이프라인 구축
**기간**: 2025-12 ~ 2026-01

**완료 항목**:
- TTL 파싱 (rdflib 기반)
- EntityConfig 기반 엔티티 변환
- ES 자동 인덱스 생성 및 Bulk 적재
- 엔티티 검증
- 경로 이식성 개선 (Path.home() 사용)

**제약사항**: EntityConfig 하드코딩 (코드 수정 필요)

---

### 📋 Phase 2: Config 외부화 (중기 계획)

**목표**: JSON 설정 기반 Zero-Config 변환

**계획 항목**:
- [ ] EntityConfig JSON 외부화 (`entity-transform-config.json`)
- [ ] Config Loader 구현
- [ ] Auto Transformer 구현
- [ ] 코드 수정 없이 새 엔티티 추가 가능

---

### 🔮 Phase 3: AI 자동화 (장기 비전)

**목표**: AI 기반 자동 크롤링/분류/변환

**상세**: [AI 자동화 파이프라인](./ai-automation.md) 참조

---

### 프로젝트 역할 분리

| 프로젝트 | 역할 | 파일 |
|---------|------|------|
| **clair-ontology** | 온톨로지 정의 (TTL 스키마) | `clair-v1.ttl` |
| **ontology-data** | 데이터 파이프라인 (변환/적재) | `ttl_parser.py`, `transformer.py`, `es_loader.py` |

---

## Storage 제약

Elasticsearch의 Document Store 특성상:

- Entity를 적재 시점에 완성된 상태로 준비
- 조건부 관계는 매핑 테이블/조인 로직 필요
- Triple Store와 달리 관계를 나중에 추가 불가

📖 **상세**: [Storage Architecture](../architecture/storage-architecture.md)

---

## Related Documentation

- [TTL-Based Pipeline Guide](./auto-pipeline.md) - 현재 구현 사용법
- [Relationship Entity Migration](./relationship-entity-migration.md) - 관계 별도 적재 패턴 ✨
- [AI Automation (장기 비전)](./ai-automation.md) - AI 자동화 파이프라인
- [TTL → JSON 변환](./ttl-to-json.md) - 변환 규칙 상세
- [ES 매핑 생성](./es-mapping-generation.md) - ES 인덱스 전략
- [온톨로지 모델](../domain/ontology/ontology-model.md) - 온톨로지 개요

---

*마지막 업데이트: 2026-01-12*
