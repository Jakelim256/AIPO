---
title: TTL-Based Pipeline Guide
akb_type: node
status: active
tags:
  - "domain/data-pipeline"
  - "type/guide"
triggers:
  - "ttl pipeline"
  - "entity transformer"
  - "현재 구현"
  - "entity transform"
related:
  - "./pipeline-architecture.md"
  - "./data-pipeline.md"
  - "../domain/ontology/ontology.md"
---
# TTL-Based Pipeline Guide

> 현재 구현 상태 및 사용법

---

## TL;DR

- **현재 구현**: TTL Parser + EntityConfig 기반 변환 + ES 자동 적재 (✅ 완료)
- **사용법**: `EntityTransformer(parser, config).transform(raw_data)`
- **제약사항**: EntityConfig 하드코딩 (향후 JSON 외부화 예정)
- **필드 정책**: Entity Index (필수 + 선택) + Relationship Index (예외)

---

## EntityConfig 관리 정책 (CRITICAL)

> ⚠️ **Single Source of Truth**: EntityConfig가 실제 적재되는 필드를 결정합니다.
> 스키마 문서(kyc.md, kyb.md)는 설계 의도를 설명하지만, **실제 구현은 EntityConfig를 따릅니다.**

### 설계 개선 방향 (2026-01 추가)

> 📖 **상세**: [Entity Config Design](./entity-config-design.md)

**핵심 원칙**: Entity Spec (온톨로지) ≠ Transform Config (소스별)

```
현재 문제:
entity-configs.json에 소스 필드명(corp_name, bizr_no)이 직접 포함
→ 다른 소스에서 재사용 불가

개선 방향:
1. Entity Spec (entity-spec.json): 어떤 필드/관계가 있는지 (소스 무관)
2. Transform Config (transforms/*.json): 소스 → Entity 필드 변환 (소스별)
```

| 구분 | 역할 | 소스 의존성 |
|------|------|-------------|
| **Entity Spec** | 필드/관계 정의 | ❌ 없음 |
| **Transform Config** | 소스 필드 변환 | ✅ 소스별 |

### 필드 저장 위치 정책

| 저장 위치 | 필드 종류 | 예시 |
|----------|----------|------|
| **Entity Index** | 필수 (Required) | identifier, rdf:type, schema:name |
| **Entity Index** | 선택 (Optional) | gender, birthDate, address.*, jobTitle 등 |
| **Relationship Index** | 예외 | 소스별 특수 필드, 추후 규제 추가 필드 |

### EntityConfig 구조 (Phase 2 목표)

```json
{
  "Person": {
    "entity_id_pattern": "Person/{identifier}",
    "graph_uri": "https://clairx.ai/graph/kyc/korea",
    "entity_fields": {
      "required": ["identifier", "rdf:type", "schema:name"],
      "optional": [
        "schema:gender", "schema:birthDate", "schema:nationality",
        "schema:telephone", "schema:email", "schema:jobTitle",
        "schema:address.streetAddress", "schema:address.addressLocality",
        "schema:homeLocation", "schema:worksFor", "schema:memberOf"
      ]
    },
    "relationship_fields": {
      "sources": {
        "upbit": ["clair:vipLevel", "clair:kycTier"],
        "bithumb": ["clair:memberGrade"]
      }
    }
  }
}
```

### 스키마 문서 vs EntityConfig

```
┌─────────────────────────────────────────────────────────────────────────┐
│  TTL 스키마 (clair-v1.ttl)                                               │
│  "이런 속성이 존재할 수 있다" (Schema.org 상속 포함)                         │
└───────────────────────────────┬─────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  스키마 문서 (kyc.md, kyb.md)                                            │
│  "이 도메인에서 이 속성들을 사용한다" (설계 의도)                             │
└───────────────────────────────┬─────────────────────────────────────────┘
                                │
                                ▼
┌─────────────────────────────────────────────────────────────────────────┐
│  EntityConfig (transformer.py → entity-config.json)                     │
│  "실제로 이 필드들을 적재한다" (구현 = Source of Truth)                      │
└─────────────────────────────────────────────────────────────────────────┘
```

### 현재 제약사항

- EntityConfig가 `transformer.py`에 **하드코딩**됨
- 새 필드 추가 시 코드 수정 + 배포 필요
- 스키마 문서와 EntityConfig **동기화 수동** → 불일치 가능

### Phase 2 목표: JSON 외부화

- `entity-config.json`으로 EntityConfig 분리
- 코드 수정 없이 필드 추가/변경 가능
- 스키마 문서에서 EntityConfig 참조

---

## Architecture Overview

### 현재 아키텍처 (As-Is - Phase 1)

> **현재 상태**: Pipeline은 완성. 새 Entity 추가 시 수동 개발 필요

---

#### 새 Entity 추가 워크플로우 (현재)

```mermaid
graph TB
    Start[👤 새 Entity 필요<br/>예: CexService 거래소]

    subgraph "Step 1: TTL 스키마 작성"
        S1[👤 clair-v1.ttl 열기]
        S1_1[👤 rdfs:Class 정의 작성<br/>clair:CexService]
        S1_2[👤 rdf:Property 작성<br/>clair:exchangeType 등]
    end

    subgraph "Step 2: EntityConfig 코딩"
        S2[👤 transformer.py 열기]
        S2_1[👤 EntityConfig 작성<br/>class_name, entity_id_pattern<br/>field_mappings, extra_predicates]
        S2_2[👤 하드코딩 추가<br/>CEX_SERVICE_CONFIG]
    end

    subgraph "Step 3: 데이터 수집 스크립트"
        S3[👤 load_cex_data.py 생성]
        S3_1[👤 TTLParser 초기화]
        S3_2[👤 EntityTransformer 생성]
        S3_3[👤 Raw Data 수집 코드<br/>API/CSV 파싱]
        S3_4[👤 ESLoader 호출]
    end

    subgraph "Step 4: 실행 및 검증"
        S4[👤 python load_cex_data.py]
        S4_1[ES 확인<br/>데이터 정상 적재?]
        S4_2{성공?}
        S4_3[👤 Git Commit & Push]
    end

    subgraph "Pipeline 실행 (완성됨) ✅"
        Pipeline[TTLParser → EntityTransformer<br/>→ EntityValidator → ESLoader<br/>→ Elasticsearch]
    end

    Start --> S1 --> S1_1 --> S1_2
    S1_2 --> S2 --> S2_1 --> S2_2
    S2_2 --> S3 --> S3_1 --> S3_2 --> S3_3 --> S3_4
    S3_4 --> S4 --> S4_1 --> S4_2
    S4_2 -->|Yes| S4_3
    S4_2 -->|No| S3_3

    S4 ==>|내부 실행| Pipeline

    style Start fill:#fff3cd
    style S1 fill:#fff3cd
    style S1_1 fill:#fff3cd
    style S1_2 fill:#fff3cd
    style S2 fill:#fff3cd
    style S2_1 fill:#fff3cd
    style S2_2 fill:#fff3cd
    style S3 fill:#fff3cd
    style S3_1 fill:#fff3cd
    style S3_2 fill:#fff3cd
    style S3_3 fill:#fff3cd
    style S3_4 fill:#fff3cd
    style S4 fill:#fff3cd
    style S4_1 fill:#fff3cd
    style S4_3 fill:#fff3cd
    style Pipeline fill:#d4edda
```

---

#### 실제 작업 예시 (CexService)

**Step 1: TTL 스키마 작성**
```turtle
# clair-ontology/ontology/clair/clair-v1.ttl

clair:CexService a rdfs:Class ;
    rdfs:label "Centralized Exchange Service" ;
    rdfs:subClassOf clair:BlockchainExchangeService .

clair:exchangeType a rdf:Property ;
    schema:domainIncludes clair:CexService ;
    schema:rangeIncludes xsd:keyword .
```

**Step 2: EntityConfig 코딩**
```python
# ontology-data/data-pipeline/core/transformer.py

CEX_SERVICE_CONFIG = EntityConfig(
    class_name="CexService",
    entity_id_pattern="CexService/{name}",
    graph_uri="https://clairx.ai/graph/service/exchange",
    field_mappings={
        "name": "schema:name",
        "exchangeType": "clair:exchangeType",
        "country": "clair:operatesInCountry"
    },
    extra_predicates=[]
)
```

**Step 3: 데이터 수집 스크립트**
```python
# ontology-data/scripts/load_cex_data.py

from pathlib import Path
from core.ttl_parser import TTLParser
from core.transformer import EntityTransformer, CEX_SERVICE_CONFIG
from core.es_loader import ESLoader

# 1. Parser 초기화
parser = TTLParser()
parser.load(Path.home() / "clair/clair-ontology/ontology/clair/clair-v1.ttl")

# 2. Transformer 생성
transformer = EntityTransformer(parser, CEX_SERVICE_CONFIG)

# 3. Raw Data 수집 (수동 작성)
raw_data = [
    {"name": "Upbit", "exchangeType": "cex", "country": "korea"},
    {"name": "Bithumb", "exchangeType": "cex", "country": "korea"},
]

# 4. 변환 및 적재
entities = [transformer.transform(data) for data in raw_data]
loader = ESLoader()
result = loader.bulk_index("dataservice_cex_service_202512", entities)
print(f"Indexed: {result['indexed']}, Errors: {result['errors']}")
```

**Step 4: 실행**
```bash
cd ~/clair/clair-service-api-v2/ontology-data
python scripts/load_cex_data.py
```

---

#### 현재 제약사항

| 제약사항 | 영향 |
|---------|------|
| ⚠️ **EntityConfig 하드코딩** | transformer.py 수정 + 배포 필요 |
| ⚠️ **수동 스크립트 작성** | Entity마다 새 Python 파일 작성 |
| ⚠️ **Git 커밋/리뷰 필요** | 코드 변경이므로 리뷰 프로세스 필요 |
| ⚠️ **빠른 실험 어려움** | 새 Entity 테스트에 시간 소요 |

**특징**:
- ✅ TTL 기반 스키마 파싱
- ✅ EntityConfig 기반 변환
- ✅ ES 자동 인덱스 생성 및 적재
- ✅ **Pipeline 자체는 완성됨**

---

#### 설계 vs 적재 (Phase별 차이)

```mermaid
graph TB
    subgraph "Phase 1: 현재 (모두 수동)"
        subgraph "설계 단계 (One-time per Entity)"
            P1_D1[👤 TTL 스키마 작성<br/>clair-v1.ttl]
            P1_D2[👤 EntityConfig 코딩<br/>transformer.py]
        end

        subgraph "적재 단계 (Repeatable)"
            P1_L1[👤 데이터 수집 스크립트<br/>load_*.py]
            P1_L2[👤 Python 실행]
            P1_L3[Pipeline<br/>Parser → Transformer<br/>→ Validator → Loader]
            P1_L4[(Elasticsearch)]
        end

        P1_D1 --> P1_D2
        P1_D2 --> P1_L1
        P1_L1 --> P1_L2
        P1_L2 --> P1_L3
        P1_L3 --> P1_L4
    end

    subgraph "Phase 2: 중기 (Config 외부화)"
        subgraph "설계 단계 (One-time per Entity) "
            P2_D1[👤 TTL 스키마 작성<br/>clair-v1.ttl]
            P2_D2[👤 JSON 파일 편집<br/>entity-config.json]
        end

        subgraph "적재 단계 (Repeatable) "
            P2_L1[👤 데이터 수집 스크립트<br/>load_*.py]
            P2_L2[👤 Python 실행]
            P2_L3[Pipeline<br/>Parser → Transformer<br/>→ Validator → Loader]
            P2_L4[(Elasticsearch)]
        end

        P2_D1 --> P2_D2
        P2_D2 --> P2_L1
        P2_L1 --> P2_L2
        P2_L2 --> P2_L3
        P2_L3 --> P2_L4
    end

    subgraph "Phase 3: 장기 (AI 자동화)"
        subgraph "설계 단계 (One-time per Entity)  "
            P3_D1[🤖 AI: TTL 생성<br/>→ 👤 승인]
            P3_D2[🤖 AI: JSON 생성<br/>entity-config.json]
        end

        subgraph "적재 단계 (Repeatable)  "
            P3_L1[🤖 AI: 스크립트 생성<br/>load_*.py]
            P3_L2[👤 Python 실행<br/>or Admin UI]
            P3_L3[Pipeline<br/>Parser → Transformer<br/>→ Validator → Loader]
            P3_L4[(Elasticsearch)]
        end

        P3_D1 --> P3_D2
        P3_D2 --> P3_L1
        P3_L1 --> P3_L2
        P3_L2 --> P3_L3
        P3_L3 --> P3_L4
    end

    style P1_D1 fill:#fff3cd
    style P1_D2 fill:#fff3cd
    style P1_L1 fill:#fff3cd
    style P1_L2 fill:#fff3cd
    style P1_L3 fill:#d4edda
    style P1_L4 fill:#d4edda

    style P2_D1 fill:#fff3cd
    style P2_D2 fill:#fff3cd
    style P2_L1 fill:#fff3cd
    style P2_L2 fill:#fff3cd
    style P2_L3 fill:#d4edda
    style P2_L4 fill:#d4edda

    style P3_D1 fill:#ffe6e6
    style P3_D2 fill:#ffe6e6
    style P3_L1 fill:#ffe6e6
    style P3_L2 fill:#fff3cd
    style P3_L3 fill:#d4edda
    style P3_L4 fill:#d4edda
```

**핵심 구분**:

| 구분 | 빈도 | Phase 1 | Phase 2 | Phase 3 |
|------|------|---------|---------|---------|
| **설계 단계** | Entity당 1회 | 👤 TTL + 코딩 | 👤 TTL + JSON | 🤖 AI 생성 → 👤 승인 |
| **적재 단계** | 반복 실행 | 👤 스크립트 + 실행 | 👤 스크립트 + 실행 | 🤖 스크립트 생성 → 👤 실행 |
| **Pipeline** | 변경 없음 | ✅ 완성 | ✅ 동일 | ✅ 동일 |

**설계 단계**는 Entity 타입 추가 시 1회만, **적재 단계**는 데이터 갱신 시마다 반복됩니다.

---

### 미래 아키텍처 (To-Be - Phase 3 with AI)

> **핵심**: Pipeline 자체는 완성됨. AI는 **새 Entity 추가 시 개발 작업을 자동화**

---

#### 새 Entity 추가 워크플로우 비교

```mermaid
graph TB
    subgraph "Phase 1: 현재 (수동 개발)"
        H1[👤 Human: 새 Entity 필요<br/>예: DeFiProtocol]

        H2[👤 Human<br/>clair-v1.ttl 수정<br/>Class/Property 작성]

        H3[👤 Human<br/>transformer.py 수정<br/>EntityConfig 코딩]

        H4[👤 Human<br/>데이터 수집 스크립트 작성<br/>load_defi_data.py]

        H5[👤 Human<br/>python 실행]

        H1 --> H2 --> H3 --> H4 --> H5
    end

    subgraph "Phase 3: 미래 (AI 개발 지원)"
        A1[👤 Human: 새 Entity 필요<br/>예: DeFiProtocol]

        A2[🤖 AI Assistant<br/>TTL 스키마 생성<br/>+ rdfs:comment]
        A2_Review[👤 Human Review & 승인]

        A3[🤖 AI Assistant<br/>entity-config.json 생성<br/>자동 매핑 규칙]

        A4[🤖 AI Assistant<br/>데이터 수집 스크립트 생성<br/>load_defi_data.py]

        A5[👤 Human<br/>python 실행<br/>or Admin Dashboard]

        A1 --> A2 --> A2_Review --> A3 --> A4 --> A5
    end

    subgraph "Pipeline 실행 (양쪽 동일) ✅"
        Pipeline[TTLParser → EntityTransformer<br/>→ EntityValidator → ESLoader<br/>→ Elasticsearch]
    end

    H5 ==>|실행| Pipeline
    A5 ==>|실행| Pipeline

    style H1 fill:#fff3cd
    style H2 fill:#fff3cd
    style H3 fill:#fff3cd
    style H4 fill:#fff3cd
    style H5 fill:#fff3cd
    style A1 fill:#fff3cd
    style A2 fill:#ffe6e6
    style A2_Review fill:#fff3cd
    style A3 fill:#ffe6e6
    style A4 fill:#ffe6e6
    style A5 fill:#fff3cd
    style Pipeline fill:#d4edda
```

**차이점 요약**:

| 작업 | Phase 1 (현재) | Phase 3 (AI 지원) |
|------|----------------|-------------------|
| TTL 스키마 작성 | 👤 Human이 직접 작성 | 🤖 AI가 생성 → 👤 승인 |
| EntityConfig 작성 | 👤 transformer.py 코딩 | 🤖 JSON 파일 자동 생성 |
| 수집 스크립트 작성 | 👤 Python 스크립트 작성 | 🤖 스크립트 자동 생성 |
| 실행 | 👤 python 실행 | 👤 실행 or Admin UI |
| **Pipeline 실행** | ✅ Parser → Transformer → Validator → Loader | ✅ **동일** |

---

#### AI Assistant 상세 역할

```mermaid
graph TB
    subgraph "Human Input"
        Req[👤 요구사항<br/>"DeFi 프로토콜과<br/>Liquidity Pool 추적"]
    end

    subgraph "AI Development Assistant"
        Analyzer[🤖 요구사항 분석<br/>Entity/Property 추출]
        TTLGen[🤖 TTL 생성기<br/>Schema.org 패턴 적용]
        ConfigGen[🤖 Config 생성기<br/>Field Mapping 추론]
        ScriptGen[🤖 Script 생성기<br/>데이터 소스 분석]
    end

    subgraph "Generated Artifacts"
        TTL[clair-v1.ttl<br/>+ DeFiProtocol Class<br/>+ hasLiquidityPool Property]
        Config[entity-config.json<br/>+ field_mappings<br/>+ entity_id_pattern]
        Script[load_defi_data.py<br/>+ API 호출 코드<br/>+ 변환 로직]
    end

    subgraph "Existing Pipeline (재사용)"
        Parser[TTLParser]
        Transformer[EntityTransformer]
        Validator[EntityValidator]
        Loader[ESLoader]
    end

    Req --> Analyzer
    Analyzer --> TTLGen
    Analyzer --> ConfigGen
    Analyzer --> ScriptGen

    TTLGen -->|생성| TTL
    ConfigGen -->|생성| Config
    ScriptGen -->|생성| Script

    TTL -.->|참조| Parser
    Config -.->|사용| Transformer
    Script -.->|실행시| Parser

    Parser --> Transformer
    Transformer --> Validator
    Validator --> Loader

    style Req fill:#fff3cd
    style Analyzer fill:#ffe6e6
    style TTLGen fill:#ffe6e6
    style ConfigGen fill:#ffe6e6
    style ScriptGen fill:#ffe6e6
    style TTL fill:#e1f5ff
    style Config fill:#e1f5ff
    style Script fill:#e1f5ff
    style Parser fill:#d4edda
    style Transformer fill:#d4edda
    style Validator fill:#d4edda
    style Loader fill:#d4edda
```

**AI가 생성하는 것**:

1. **TTL 스키마** (clair-v1.ttl):
```turtle
clair:DeFiProtocol a rdfs:Class ;
    rdfs:subClassOf clair:BlockchainProtocol ;
    rdfs:comment "Decentralized Finance protocol providing lending, trading services" .

clair:hasLiquidityPool a rdf:Property ;
    schema:domainIncludes clair:DeFiProtocol ;
    schema:rangeIncludes clair:LiquidityPool .
```

2. **Entity Config** (entity-config.json):
```json
{
  "DeFiProtocol": {
    "entity_id_pattern": "DeFiProtocol/{protocol_name}",
    "graph_uri": "https://clairx.ai/graph/defi",
    "field_mappings": {
      "protocol_name": "schema:name",
      "tvl": "clair:totalValueLocked",
      "chain": "clair:onBlockchainNetwork"
    }
  }
}
```

3. **데이터 수집 스크립트** (load_defi_data.py):
```python
# AI가 생성한 스크립트
from pathlib import Path
from core.ttl_parser import TTLParser
from core.transformer import EntityTransformer
from core.config_loader import load_entity_config

# Config 로드 (AI가 만든 JSON 사용)
config = load_entity_config("DeFiProtocol")
parser = TTLParser()
parser.load(Path.home() / "clair/clair-ontology/ontology/clair/clair-v1.ttl")

# DeFiLlama API에서 데이터 수집 (AI가 소스 찾음)
import requests
data = requests.get("https://api.llama.fi/protocols").json()

# 변환 및 적재
transformer = EntityTransformer(parser, config)
entities = [transformer.transform(item) for item in data]
loader.bulk_index("dataservice_defi_protocol_202601", entities)
```

---

#### Phase별 진화

| Phase | TTL 작성 | Config 작성 | 스크립트 작성 | Pipeline 실행 |
|-------|---------|------------|--------------|--------------|
| **Phase 1 (현재)** | 👤 수동 | 👤 코딩 | 👤 수동 | ✅ 완성 |
| **Phase 2 (중기)** | 👤 수동 | 👤 JSON 편집 | 👤 수동 | ✅ 동일 |
| **Phase 3 (장기)** | 🤖 AI 생성 → 👤 승인 | 🤖 AI 생성 | 🤖 AI 생성 | ✅ 동일 |

**주기적 실행 (스케줄링)**: 나중에 Admin Dashboard에서 처리 예정

> **참고**: AI 자동화는 장기 비전입니다. 상세 설계는 [AI Automation (장기 비전)](./ai-automation.md) 참조

---

## 프로젝트 역할 분리

```
┌─────────────────────────────────────────────────────────────────┐
│                      clair-ontology                             │
│   (온톨로지 정의 = Single Source of Truth)                          │
│                                                                 │
│  clair-v1.ttl        class-config.json    value-type-map.json   │
│  (스키마 정의)          (ES 인덱스 설정)        (타입 매핑)             │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                       ontology-data                             │
│  (데이터 파이프라인)                                                 │
│                                                                 │
│  entity-transform-config.json  →  AutoTransformer  →  ESLoader  │
│  (변환 규칙)                       (자동 변환)          (ES 적재)     │
└─────────────────────────────────────────────────────────────────┘
```

---

## 새 Entity 타입 추가 절차

### Step 1: TTL 스키마 정의 (clair-ontology)

```turtle
# clair-ontology/ontology/clair/clair-v1.ttl

clair:NewEntity a rdfs:Class ;
    rdfs:label "New Entity" ;
    rdfs:subClassOf schema:Thing .

clair:someProperty a rdf:Property ;
    schema:domainIncludes clair:NewEntity ;
    schema:rangeIncludes xsd:string .
```

### Step 2: EntityConfig 추가 (transformer.py)

```python
# ontology-data/data-pipeline/core/transformer.py

NEW_ENTITY_CONFIG = EntityConfig(
    class_name="NewEntity",
    entity_id_pattern="NewEntity/{id}",
    graph_uri="https://clairx.ai/graph/new",
    field_mappings={
        "id": "identifier",
        "someProperty": "clair:someProperty"
    },
    extra_predicates=[]
)
```

### Step 3: 변환 및 적재 스크립트 작성

```python
from pathlib import Path
from core.ttl_parser import TTLParser
from core.transformer import EntityTransformer, NEW_ENTITY_CONFIG
from core.es_loader import ESLoader

# Parser 초기화
parser = TTLParser()
parser.load(Path.home() / "clair/clair-ontology/ontology/clair/clair-v1.ttl")

# Transformer 생성
transformer = EntityTransformer(parser, NEW_ENTITY_CONFIG)

# 데이터 변환
raw_data = {"id": "123", "someProperty": "value"}
entity = transformer.transform(raw_data)

# ES 적재
loader = ESLoader()
result = loader.bulk_index("dataservice_new_entity_202601", [entity])
```

---

## 사용 예시

### 기본 사용

```python
from pathlib import Path
from core.ttl_parser import TTLParser
from core.transformer import EntityTransformer, CEX_SERVICE_CONFIG
from core.es_loader import ESLoader

# 1. TTL Parser 초기화
parser = TTLParser()
parser.load(Path.home() / "clair/clair-ontology/ontology/clair/clair-v1.ttl")

# 2. Transformer 생성
transformer = EntityTransformer(parser, CEX_SERVICE_CONFIG)

# 3. 데이터 변환
raw_data = {"name": "Upbit", "exchangeType": "cex", "country": "korea"}
entity = transformer.transform(raw_data)

print(entity)
# {
#   "entity_id": "https://clairx.ai/CexService/Upbit",
#   "entity_type": "https://clairx.ai/CexService",
#   "graph": "https://clairx.ai/graph/service/exchange",
#   "predicates": [
#     {"name": "identifier", "value_keyword": "...", "value_uri": "..."},
#     {"name": "schema:name", "value_keyword": "Upbit", "value_string": "Upbit"},
#     {"name": "clair:exchangeType", "value_keyword": "cex"}
#   ]
# }

# 4. ES 적재
loader = ESLoader()
result = loader.bulk_index("dataservice_cex_service_202512", [entity])
print(f"Indexed: {result['indexed']}, Errors: {result['errors']}")
```

### 배치 변환

```python
from core.transformer import ORGANIZATION_CONFIG

# Organization Transformer
org_transformer = EntityTransformer(parser, ORGANIZATION_CONFIG)

# 배치 변환
org_data_list = [
    {"name": "두나무", "businessNumber": "1234567890", "industry": "암호화폐"},
    {"name": "삼성전자", "businessNumber": "0987654321", "industry": "반도체"},
]

entities = [org_transformer.transform(data) for data in org_data_list]

# ES 적재
loader = ESLoader()
result = loader.bulk_index("dataservice_kyb_korea_organization_202601", entities)
print(f"Transformed and indexed: {len(entities)} entities")
```

### 사전 정의된 EntityConfig

현재 `transformer.py`에 정의된 Config 목록:

```python
# transformer.py 하단 참조
CEX_SERVICE_CONFIG      # 중앙화 거래소
ORGANIZATION_CONFIG     # 한국 기업
```

---

## 컴포넌트 구조

### 현재 구현

```
ontology-data/data-pipeline/core/
├── ttl_parser.py         # ✅ TTL 스키마 파싱
│   └── TTLParser: rdflib 기반 클래스/프로퍼티 추출
│
├── transformer.py        # ✅ EntityConfig 기반 변환
│   ├── EntityTransformer: Entity 변환 엔진
│   ├── EntityConfig: 변환 설정 dataclass
│   ├── CEX_SERVICE_CONFIG: 거래소 Config
│   └── ORGANIZATION_CONFIG: 기업 Config
│
├── es_loader.py          # ✅ ES 자동 적재
│   └── ESLoader: 자동 인덱스 생성 + Bulk indexing
│
└── validator.py          # ✅ 엔티티 검증
    └── EntityValidator: 필수 필드, predicates 구조 검증
```

### 향후 계획 (📋 중기)

```
ontology-data/data-pipeline/core/
├── config_loader.py      # JSON 설정 로드
├── auto_transformer.py   # Zero-Config 자동 변환
└── entity-transform-config.json  # Entity 변환 규칙
```

---

## 현재 제약사항

⚠️ **EntityConfig 하드코딩**

새 엔티티 추가 시 `transformer.py` 코드 수정 필요:

```python
# transformer.py 하단에 EntityConfig 추가
NEW_ENTITY_CONFIG = EntityConfig(
    class_name="NewEntity",
    entity_id_pattern="NewEntity/{id}",
    graph_uri="https://clairx.ai/graph/new",
    field_mappings={
        "field": "clair:predicate"
    },
    extra_predicates=[]
)
```

**영향**:
- 코드 수정 + 배포 필요
- Git 커밋/리뷰 과정 필요
- 빠른 실험 어려움

---

## 향후 계획 (중기)

### 📋 Phase 2: Config 외부화

**목표**: JSON 설정 기반 Zero-Config 변환

**계획**:
1. EntityConfig를 JSON으로 분리 (`entity-transform-config.json`)
2. Config Loader 구현
3. Auto Transformer 구현

**예상 구조**:
```json
// entity-transform-config.json
{
  "CexService": {
    "entityIdPattern": "CexService/{name}",
    "graphUriPattern": "https://clairx.ai/graph/service/exchange",
    "fieldMappings": {
      "name": "schema:name",
      "exchangeType": "clair:exchangeType"
    }
  }
}
```

**사용 예상**:
```python
# 향후 Zero-Config 방식
transformer = create_auto_transformer()
entity = transformer.transform("CexService", raw_data)  # JSON 설정 자동 로드
```

---

## 테스트

```bash
cd ~/clair/clair-service-api-v2/ontology-data

# 가상환경 활성화 (필요시)
# python -m venv .venv
# source .venv/bin/activate

# 개별 모듈 테스트
python -m data_pipeline.core.ttl_parser
python -m data_pipeline.core.transformer
python -m data_pipeline.core.es_loader
```

---

## Related Documentation

- [Entity Config Design](./entity-config-design.md) - **Entity Spec vs Transform 분리 설계** (개선 방향)
- [Pipeline Architecture](./pipeline-architecture.md) - 전체 아키텍처 및 구현 단계
- [AI Automation (장기 비전)](./ai-automation.md) - AI 자동화 파이프라인 비전
- [Data Pipeline Hub](./data-pipeline.md) - Hub 문서
- [Ontology Hub](../domain/ontology/ontology.md) - 온톨로지 개요
- [TTL Schema Management](../domain/ontology/ttl-schema-management.md) - TTL 스키마 관리

---

*마지막 업데이트: 2026-01-09*
