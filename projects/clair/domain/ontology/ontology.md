---
title: Clair Ontology Hub
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/ontology"
triggers:
  - "온톨로지"
  - "entity 정의"
  - "스키마 설계"
  - "TTL 스키마"
  - "RDF Triple"
---
# Clair Ontology Hub

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

Clair 온톨로지 시스템의 **중앙 네비게이션 허브**입니다.

## TL;DR

- **온톨로지 설계** = Entity가 무엇이고, 어떻게 연결되는지 정의 (RDF Triple, SPARQL)
- **3가지 도메인**: **Blockchain** (온체인) + **KYB** (오프체인 기업) + **Logistics** (물류)
- **저장소**: **Elasticsearch nested predicates**
- **연결고리**: **Place Entity ID** + **ServiceUser**로 KYC-KYB-Logistics 통합
- **응용 시스템**: Nexy, Knowledge Graph 등이 이 온톨로지를 기반으로 동작

---

## 🎯 온톨로지 설계의 역할

> **온톨로지 설계 = Entity 정의 (WHAT) + 관계 정의 (HOW)**
>
> **응용 시스템 (Nexy, KG) = 온톨로지를 사용하는 프로젝트**

### 계층 구조

```
┌─────────────────────────────────────────────┐
│ 온톨로지 설계 (이 Hub)                        │
│ - Entity Type 정의 (BlockchainAccount 등)   │
│ - Predicate 정의 (clair:hasOwner 등)        │
│ - Taxonomy 설계 (FrAML 등)                  │
└─────────────────────────────────────────────┘
                    ↓ (사용)
┌─────────────────────────────────────────────┐
│ 응용 시스템 (별도 Hub 참조)                   │
│ - Nexy: Agentic RAG (nexy.md)              │
│ - Knowledge Graph: 쿼리 엔진                │
│ - Investigation: 조사 시스템                 │
└─────────────────────────────────────────────┘
```

---

## ⚠️ 온톨로지 작업 시작 전 필독

> **새 Entity 추가, 스키마 확장, 온톨로지 기반 쿼리 작성 전에 반드시 읽어야 할 문서**

| 문서 | 내용 | 언제 읽어야 하나 |
|------|------|-----------------|
| 📖 **[Ontology Design Philosophy](./ontology-design-philosophy.md)** | RDFS 기반, Schema.org 재사용, 경량화 철학 | ⭐ **모든 온톨로지 작업 시작 전** (필독) |
| 📖 **[Ontology Design Guide](./ontology-design-guide.md)** | AI와 함께 설계/리뷰하는 프로세스 | ⭐ **새 속성 추가, 리뷰 시** |
| 📖 [Ontology Model](./ontology-model.md) | entity_id, RDF Triple ES 저장 | 구현 세부사항 확인 시 |
| 📖 [FrAML Ontology](./framl-schema-vocabulary.md) | FrAML 도메인 적용 사례 | FrAML 관련 작업 시 |
| 🗺️ [Ontology Diagram](./clair-ontology-diagram.md) | **전체 구조 시각화** (Mermaid) | 큰 그림 파악 시 |

**읽지 않으면?**
- ❌ Schema.org에 있는 속성을 중복 정의
- ❌ OWL 같은 과도한 복잡도 도입
- ❌ Clair의 ES 기반 구현과 충돌하는 설계

---

## 🎯 이 Hub의 역할 (CRITICAL)

> **이 Hub는 "무엇을 정의할 것인가" (WHAT)에 답합니다.**

### ✅ 이 Hub에서 찾을 수 있는 것

| 질문 | 답변 위치 |
|------|----------|
| **왜 RDFS인가? 설계 철학은?** | 📖 [Ontology Design Philosophy](./ontology-design-philosophy.md) |
| 어떤 Entity 타입이 있는가? | [Ontology Reference](./reference/ontology-reference.md) |
| Entity의 속성(Predicate)은? | [schemas/](./schemas/) 폴더 |
| **FrAML Ontology는?** | [FrAML Ontology](./framl-schema-vocabulary.md) |
| **전체 구조를 한눈에?** | 🗺️ [Ontology Diagram](./clair-ontology-diagram.md) |
| Entity ID는 어떻게 생성하는가? | [Entity ID System](../entity-id-system.md) |
| TTL 스키마 구조는? | [TTL Schema Management](./ttl-schema-management.md) |
| RDF Triple이란? | [Ontology Model](./ontology-model.md) |

### ❌ 이 Hub에서 다루지 않는 것

| 질문 | 이동할 곳 |
|------|----------|
| **Nexy는 온톨로지를 어떻게 사용하는가?** | 📖 [Nexy Hub](../../nexy/nexy.md) |
| **Knowledge Graph 쿼리는?** | 📖 [Knowledge Graph Hub](../../knowledge-graph/knowledge-graph.md) |
| 데이터를 어떻게 변환하는가? | 📖 [Data Pipeline Hub](../../data-pipeline/data-pipeline.md) |
| ES에 어떻게 적재하는가? | 📖 [Auto Pipeline Guide](../../data-pipeline/auto-pipeline.md) |

---

## 새 Entity 적재 체크리스트 ⭐

> **작업 시작 전 이 체크리스트를 복사해서 사용하세요.**
>
> 각 Phase별 상세 가이드 문서를 참조하세요.

```markdown
## Entity 적재 체크리스트: [Entity 이름]

작업일: YYYY-MM-DD
담당자:

### Phase 1: 온톨로지 설계 (clair-ontology)
📖 참조: [TTL Schema Management](./ttl-schema-management.md)

- [ ] 1.1 TTL에 클래스 정의 추가 (`clair-v1.ttl`)
  - [ ] `rdfs:Class` 선언
  - [ ] `rdfs:label`, `rdfs:comment` 작성
  - [ ] `rdfs:subClassOf` 상속 관계 정의
- [ ] 1.2 프로퍼티 정의
  - [ ] `schema:domainIncludes` 설정
  - [ ] `schema:rangeIncludes` 타입 지정 (xsd:string, xsd:long 등)
  - [ ] **관계 프로퍼티 식별** (rangeIncludes가 다른 Entity인 경우) ✨
- [ ] 1.3 TTL 문법 검증 (파싱 테스트)

### Phase 2: 변환 설정 (ontology-data)
📖 참조: [Auto Pipeline Guide](../../data-pipeline/auto-pipeline.md)

- [ ] 2.1 Entity 파이프라인 생성 (`entities/{entity_name}.py`)
  - [ ] EntityConfig 정의 (class_name, entity_id_pattern, graph_uri)
  - [ ] `field_mappings`: raw 필드 → predicate 매핑 (**기본 속성만**)
- [ ] 2.2 Transformer 테스트 (기본 속성만 변환되는지 확인)
  ```python
  transformer.transform(sample_data)
  # predicates에 관계가 포함되지 않아야 함!
  ```

### Phase 3: ES Entity 적재
📖 참조: [ES Mapping Generation](../../data-pipeline/es-mapping-generation.md)

- [ ] 3.1 ES 인덱스 확인/생성 (`dataservice_{entity}_YYYYMM`)
  - [ ] `entity-mapping-base.json` 호환 확인
  - [ ] 새 value_* 타입 필요시 추가
- [ ] 3.2 Entity 데이터 변환 및 적재 (기본 속성만)
- [ ] 3.3 적재 검증
  ```bash
  curl -X GET "ES_URL/dataservice_{entity}_YYYYMM/_count"
  ```

### Phase 4: 관계 적재 (Relationship Index) ✨
📖 참조: [Relationship Entity Migration](../../data-pipeline/relationship-entity-migration.md)

> **관계 프로퍼티가 있는 경우에만 필요** (Phase 1.2에서 식별)

- [ ] 4.1 매핑 파일 생성 (`mappings/{relation-name}.json`)
  ```json
  {"source_key": "target_value", ...}
  ```
- [ ] 4.2 `relationships/loader.py`에 RELATIONSHIP_CONFIG 추가
  ```python
  "{relation-name}": {
      "predicate": "clair:predicateName",
      "subject_pattern": "https://clairx.ai/{SubjectType}/{key}",
      "object_pattern": "https://clairx.ai/{ObjectType}/{value}",
  }
  ```
- [ ] 4.3 Relationship 적재
  ```bash
  python -m relationships.loader --mapping {relation-name} --load
  ```
- [ ] 4.4 적재 검증
  ```bash
  curl "ES_URL/dataservice_relationships/_search?q=predicate:{predicateName}"
  ```

### Phase 5: API 검증
📖 참조: [Knowledge Graph Hub](../../knowledge-graph/knowledge-graph.md)

- [ ] 5.1 Knowledge Graph API SPARQL 쿼리 테스트
  - [ ] 기본 속성 조회 (Entity Index)
  - [ ] 관계 조회 (Relationship Index 통합) ✨
- [ ] 5.2 Investigation API 연동 확인 (필요시)

### Phase 6: 문서화 (AKB)
📖 참조: 이 Hub의 schemas/ 폴더

- [ ] 6.1 스키마 문서 작성/업데이트 (`schemas/`)
- [ ] 6.2 `ontology-reference.md` 업데이트
- [ ] 6.3 예시 데이터 추가

### 완료 확인
- [ ] TTL 스키마 정의됨
- [ ] Entity 파이프라인 구현됨
- [ ] Entity Index 적재 성공
- [ ] Relationship Index 적재 성공 (관계 있는 경우)
- [ ] KG API SPARQL 조회 정상
- [ ] 문서화 완료
```

### Phase별 담당 Hub 요약

| Phase | 담당 Hub | 핵심 작업 |
|-------|---------|----------|
| **Phase 1** | **Ontology Hub** (여기) | TTL 스키마 설계 |
| **Phase 2-3** | **Data Pipeline Hub** | Entity 파이프라인, ES 적재 |
| **Phase 4** | **Data Pipeline Hub** | Relationship 적재 ✨ |
| **Phase 5** | **Knowledge Graph Hub** | API 검증 |
| **Phase 6** | **Ontology Hub** (여기) | 문서화 |

---

## clair-ontology 프로젝트 구조

> **저장소**: `~/clair/clair-ontology/` (GitHub: `Lambda256/clair-ontology`)
>
> 📖 **상세 가이드**: `~/clair/clair-ontology/README.md`

### 폴더 구조

```
clair-ontology/
├── README.md                      # 프로젝트 가이드
├── ontology/
│   ├── clair/
│   │   └── clair-v1.ttl          # 메인 온톨로지 (클래스 및 속성 정의)
│   └── schemaorg/
│       └── schema.org.ttl        # schema.org 참조
├── predefined_entities/           # 참조용 마스터 데이터 (고정)
│   ├── blockchain_network.ttl    # 블록체인 네트워크
│   ├── place.ttl                 # 장소 (KYC/KYB/Logistics 공용)
│   └── logistics.ttl             # 물류 참조 데이터
└── entities/                      # 생성되는 데이터 (동적)
    └── entity-data/               # 스크립트 및 생성 데이터
```

> **참고**: `ontology/clair/`에는 `clair.owl.ttl`, `clair.shapes.ttl` 등의 부가 파일이 있지만 직접 관리 대상이 아닙니다. `clair-v1.ttl`만 편집하세요.

### 주요 작업 흐름

**새 Entity 타입 추가:**
1. `ontology/clair/clair-v1.ttl`에 클래스 정의
2. `rdfs:subClassOf`로 schema.org 클래스 상속 확인
3. 속성 정의 (schema.org 재사용 우선)

**참조용 마스터 데이터 추가:**
1. `predefined_entities/{domain}.ttl` 파일에 추가
2. Entity ID 형식: `https://clairx.ai/{EntityType}/{ID}`

**예시:**
```turtle
# 새 클래스 추가 (ontology/clair/clair-v1.ttl)
clair:Insurance a rdfs:Class ;
    rdfs:label "Insurance" ;
    rdfs:subClassOf schema:Service .  # schema.org 상속

# 참조 데이터 추가 (predefined_entities/insurance.ttl)
<https://clairx.ai/Insurance/crypto-shield> a clair:Insurance ;
    schema:identifier "https://clairx.ai/Insurance/crypto-shield"^^xsd:keyword ;
    schema:name "Crypto Shield Insurance" .
```

### 설계 원칙

- ✅ schema.org 속성 우선 재사용 (예: `clair:productCategory` → `schema:category`)
- ✅ 커스텀 속성은 도메인 특화 시에만
- ✅ 모든 클래스는 schema.org 클래스 상속

### 참조 링크

- 📖 상세 가이드: `~/clair/clair-ontology/README.md`
- 📖 TTL Schema Management: [ttl-schema-management.md](./ttl-schema-management.md)

---

## Quick Navigation

### 작업별 진입점

| 작업 | 문서 | 설명 |
|------|------|------|
| ⭐ **온톨로지 설계 철학** | 📖 [Ontology Design Philosophy](./ontology-design-philosophy.md) | RDFS, Schema.org 재사용, 확장 원칙 |
| ⭐ **온톨로지 설계 가이드** | 📖 [Ontology Design Guide](./ontology-design-guide.md) | AI와 함께 설계/리뷰 프로세스 |
| ⭐ **새 Entity 적재** | 위 체크리스트 복사 | 순서대로 진행 |
| ⭐ **핵심 원칙 이해** | 📖 [Ontology Model](./ontology-model.md) | entity_id, RDF Triple, ES 저장 |
| ⭐ **전체 스키마 레퍼런스** | 📖 [Ontology Reference](./reference/ontology-reference.md) | 모든 Entity Type, Predicate |
| **FrAML 온톨로지** | 📖 [FrAML Ontology](./framl-schema-vocabulary.md) | FrAML 도메인 설계 (15개 타입, 5개 쿼리 패턴) |
| **온톨로지 로드맵** | 📖 [Ontology Roadmap](./ontology-roadmap.md) | 확장 계획, Phase 1/2/3 우선순위 |
| **TTL 스키마 관리** | 📖 [TTL Schema Management](./ttl-schema-management.md) | clair-v1 온톨로지, 스키마 확장 가이드 |
| **블록체인 엔티티 이해** | 📖 [Blockchain Entities](./schemas/blockchain.md) | Account, Transfer, Trade, Bridge |
| **한국 기업 데이터** | 📖 [KYB Schema](./schemas/kyb.md) | 한국 기업 온톨로지 |
| **재무 데이터** | 📖 [Financial Schema](./schemas/financial.md) | 재무제표, 배당, XBRL 호환 |
| **고객 데이터 (KYC)** | 📖 [KYC Schema](./schemas/kyc.md) | ServiceUser, 블록체인 연결 |
| **위치 기반 연결** | 📖 [Place Entity](./schemas/place.md) | KYC-KYB 통합 검색용 |
| **물류 온톨로지** | 📖 [Logistics Schema](./schemas/logistics.md) | Order, Shipment, Product, Carrier |
| **엔티티 해소** | 📖 [Entity Resolution](./entity-resolution/) | Matching & deduplication |
| **데이터 파이프라인** | 📖 [Data Pipeline](../../data-pipeline/data-pipeline.md) | TTL → JSON → ES 적재 |
| **n8n 파이프라인** | 📖 [n8n Pipelines](../../data-pipeline/n8n-pipelines.md) | n8n 워크플로우 (Corporation, Person, Schema) |

---

## 📁 Documentation Structure

```
domain/ontology/
├── ontology.md                        # This hub file
├── ontology-design-philosophy.md      # ⭐ 설계 철학 (RDFS, Schema.org 재사용)
├── ontology-design-guide.md           # ⭐ 설계 가이드 (AI와 함께 리뷰 프로세스)
├── ontology-model.md                  # ⭐ 핵심 원칙 (entity_id, RDF Triple, ES 저장)
├── framl-schema-vocabulary.md         # FrAML 온톨로지 (15개 타입, 5개 쿼리 패턴)
├── ttl-schema-management.md           # TTL 스키마 관리 (clair-ontology 리포지토리)
│   # n8n-pipelines.md는 data-pipeline/ 폴더로 이동됨
│
├── schemas/                        # 스키마 정의
│   ├── schemas.md                  # 🆕 스키마 Hub (도메인별 라우팅)
│   ├── advertising.md              # 광고 온톨로지
│   ├── blockchain.md               # 블록체인 ES 구현 상세
│   ├── blockchain-entity.md        # 🆕 FrAML 온톨로지 요약 (Entity)
│   ├── blockchain-action.md        # 🆕 FrAML 액션 요약 (Action)
│   ├── financial.md                # 🆕 재무 온톨로지 (FinancialReport, XBRL)
│   ├── kyb.md                      # 한국 기업 온톨로지 (Organization, Person)
│   ├── kyc.md                      # KYC 온톨로지 (ServiceUser, 블록체인 연결)
│   ├── logistics.md                # 물류 온톨로지 (Order, Shipment, Product)
│   ├── place.md                    # Place Entity (위치 기반 통합)
│   ├── risk-intelligence.md        # 🆕 리스크 인텔리전스 온톨로지
│   └── blockchain-entities/        # 상세 블록체인 엔티티 스키마 (11 files)
│
├── entity-resolution/              # 엔티티 해소 (Entity Resolution)
│   └── entity-resolution.md        # Matching & deduplication 전략
│
├── admin-architecture/             # Lambda Admin 온톨로지
│   └── admin-architecture.md       # Admin vs Investigation 도메인 차이
│
└── reference/                      # 레퍼런스
    ├── ontology-reference.md       # ⭐ 전체 스키마 레퍼런스 (890줄)
    ├── index-structure.md          # ES 인덱스 구조 (10개)
    └── predicates.md               # Predicate 전체 목록

External Repository:
~/clair/clair-ontology/
├── ontology/clair/clair-v1.ttl     # 공식 Clair 온톨로지 스키마 (31KB)
├── entities/index-mapping/*.json   # ES mapping definitions
└── predefined_entities/            # 사전 정의 엔티티 (Uniswap 등)
```

---

## 핵심 개념: 온톨로지란?

### Triple 구조

모든 데이터는 **Subject-Predicate-Object** 트리플로 표현됩니다:

```
Subject (주어)       Predicate (술어)        Object (목적어)
────────────────────────────────────────────────────────────
삼성전자              schema:legalName       "삼성전자"
삼성전자              schema:location        Place/gyeonggi
TransferAction       sender.sameAs          Account/0xabc...
TransferAction       sentAmount.value       100 ETH
```

### Elasticsearch 저장

```json
{
  "entity_id": "https://clairx.ai/Organization/.korea/1248100998",
  "entity_type": "https://clairx.ai/Organization",
  "predicates": [
    {"name": "schema:legalName", "value_string": "삼성전자"},
    {"name": "schema:location", "value_uri": "https://clairx.ai/Place/gyeonggi"}
  ]
}
```

---

## 세 가지 도메인

### 1. Blockchain (온체인)

블록체인 트랜잭션, 계정, 토큰, 태그 정보입니다.

```
Entities:
├── BlockchainAccount         # 지갑 주소
├── BlockchainTransferAction  # 토큰 전송
├── BlockchainTradeAction     # DEX 스왑
├── BlockchainBridgeAction    # 크로스체인 브리지
├── FungibleToken             # ERC-20, TRC-20 토큰
└── EntityTag                 # 범용 태그 정의 (라벨 시스템)
```

> **Tag 데이터**: `dataservice_account_tag_*` ES 인덱스로 관리 (238만 개)

📖 **상세**: [Blockchain Entities](./schemas/blockchain.md) | [EntityTag 온톨로지](./schemas/blockchain-entities/entity_tag.md)

### 2. KYB Korea (오프체인)

한국 상장기업 정보입니다 (DART 기반).

```
Entities:
├── Organization              # 기업 정보 (3,922개)
├── Person                    # 주주/임원 (60,049명)
├── Ownership                 # 지분 관계
└── Place                     # 지역 (17개 시/도)
```

📖 **상세**: [KYB Schema](./schemas/kyb.md)

### 3. Logistics (물류)

이커머스 주문/배송/물류 데이터입니다 (KYC와 연동).

```
Entities:
├── Order                     # 주문 정보 (고객 연결)
├── Shipment                  # 배송 정보
├── Product                   # 상품/SKU
├── Carrier                   # 배송사
└── Warehouse                 # 물류센터
```

**핵심 연결**:
- `Order` → `schema:customer` → `ServiceUser` (KYC)
- `ServiceUser` → `clair:hasBlockchainAccount` → `BlockchainAccount`
- `ServiceUser` → `schema:homeLocation` → `Place` (KYB 연결)

📖 **상세**: [Logistics Schema](./schemas/logistics.md)

---

## Place & ServiceUser: 도메인 간 연결고리

### Place Entity: 위치 기반 통합

Place Entity ID는 **위치 기반으로 KYC와 KYB를 연결**합니다.

```
┌─────────────────────────────────────────────────────────────┐
│                    Place Entity                              │
│           https://clairx.ai/Place/seoul                      │
└─────────────────────────────────────────────────────────────┘
        ↑                                       ↑
        │ schema:location                       │ schema:homeLocation
        │                                       │
┌───────┴───────────┐               ┌──────────┴──────────┐
│  Organization     │               │   ServiceUser       │
│  (KYB - 기업)     │               │   (KYC - 고객)      │
│                   │               │                     │
│  삼성전자          │               │  홍길동              │
│  본사: 서울        │               │  거주지: 서울        │
└───────────────────┘               └─────────────────────┘
```

### ServiceUser: KYC-Logistics-Blockchain 허브

ServiceUser는 **고객 중심으로 Logistics와 Blockchain을 연결**합니다.

```
                    ┌─────────────────────┐
                    │    ServiceUser      │
                    │  (KYC - 고객)       │
                    └──────────┬──────────┘
                               │
       ┌───────────────────────┼───────────────────────┐
       │                       │                       │
       ▼                       ▼                       ▼
┌──────────────┐     ┌─────────────────┐     ┌─────────────────┐
│    Order     │     │ BlockchainAccount│    │     Place       │
│ (Logistics)  │     │  (Blockchain)    │    │ (KYB 연결)      │
│              │     │                  │    │                  │
│ schema:      │     │ clair:has        │    │ schema:home     │
│ customer     │     │ BlockchainAccount│    │ Location        │
└──────────────┘     └─────────────────┘     └─────────────────┘
```

**미래 시나리오 (CI 매칭)**:
```
Person → CI 매칭 → ServiceUser → BlockchainAccount
   │                    │
   ▼                    ▼
실명 확인            지갑 주소 확보
```

📖 **상세**: [Place Entity](./schemas/place.md) | [Logistics](./schemas/logistics.md)

---

## 현재 데이터 현황 (2025-12-06)

### KYB Korea

| Metric | Value |
|--------|-------|
| **총 기업 수** | 3,922개 (KOSPI + KOSDAQ + KONEX) |
| **주주 정보** | 25,138명 |
| **임원 정보** | 34,911명 |
| **Place Entity ID** | 3,884개 (98.9%) |
| **ES 인덱스** | `kyb_korea_organization_202512` |

### 지역별 분포

```
seoul:     1,676 (43.2%)
gyeonggi:  1,037 (26.7%)
chungnam:    149 (3.8%)
busan:       142 (3.7%)
others:      918 (23.6%)
```

---

## 스키마 독립성

새 엔티티나 Predicate를 **코드 수정 없이** 즉시 사용 가능합니다:

- ✅ ES에 적재하면 Knowledge Graph API가 자동 인식
- ✅ Variable binding 완전 동적
- ⚠️ 성능 최적화는 `SimpleQueryOptimizer`에 등록 필요

---

## Storage 영향

Clair는 Triple Store 대신 Elasticsearch를 사용합니다.
이는 온톨로지 설계에 영향을 미칩니다:

- TTL 스키마는 정의되지만 SPARQL 추론 엔진 없음
- 관계 정보(domain/range)를 Data Pipeline에서 활용
- Entity는 적재 시점에 완성된 상태로 준비 필요

📖 **상세**: [Storage Architecture](../architecture/storage-architecture.md)

---

## 다음 단계

- 온톨로지 설계 철학을 이해하려면 → [Ontology Design Philosophy](./ontology-design-philosophy.md) ⭐
- 온톨로지 핵심 원칙 이해가 필요하다면 → [Ontology Model](./ontology-model.md)
- FrAML 도메인 적용 사례를 보려면 → [FrAML Ontology](./framl-schema-vocabulary.md)
- 전체 스키마 레퍼런스를 보려면 → [Ontology Reference](./reference/ontology-reference.md)
- Entity ID 체계를 확인하려면 → [Entity ID System](../entity-id-system.md)
- 도메인 용어 규칙이 궁금하다면 → [Naming Convention](../naming-convention.md)
- ES 인덱스 전략을 파악하려면 → [Elasticsearch Hub](../../storage/elasticsearch/elasticsearch.md)
- 수집/변환/적재 파이프라인을 실행하려면 → [Data Pipeline](../../data-pipeline/data-pipeline.md)

---

*Last Updated: 2026-01-20*
