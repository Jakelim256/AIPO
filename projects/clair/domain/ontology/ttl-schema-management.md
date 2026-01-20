---
title: Ontology TTL Schema Management
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
---
# Ontology TTL Schema Management

## TL;DR

Clair 온톨로지는 별도 리포지토리(`clair-ontology`)에서 TTL(Turtle) 형식으로 관리됩니다.
- **3계층 구조**: `schema.org.ttl` (표준 클래스) → `clair-v1.ttl` (확장) → `predefined_entities/` (인스턴스)
- **공식 스키마**: `clair-v1.ttl` (RDF/OWL 기반)
- **새 엔티티 추가**: TTL 스키마 수정 → ES mapping 생성 → 데이터 적재
- **schema.org 확장**: Blockchain 특화 속성만 `clair:` 네임스페이스로 정의
- **KYC/KYB**: schema.org 클래스 직접 사용 (확장 불필요)
- **Predefined Entities**: 고정 참조 데이터 (네트워크, 지역, 배송사 등)

⏱️ Reading time: ~15 minutes

## Overview

Clair는 **온톨로지 기반 블록체인 데이터 모델**을 사용합니다. 이 온톨로지는 RDF/OWL 표준을 따르며, Turtle(TTL) 형식으로 정의되어 별도 리포지토리에서 관리됩니다.

**Why TTL Schema?**
- ✅ **표준 준수**: W3C RDF/OWL 표준 활용
- ✅ **의미론적 검증**: SHACL로 데이터 무결성 검증 가능
- ✅ **확장성**: schema.org 어휘 재사용으로 빠른 확장
- ✅ **상호운용성**: 다른 온톨로지/지식 그래프와 연동 가능

## TTL 파일 3계층 구조 ⭐

온톨로지는 **Class(클래스) → Property(속성) → Instance(인스턴스)** 3계층으로 구성됩니다.

### 계층 구조

| 계층 | 파일 위치 | 역할 | 예시 |
|------|----------|------|------|
| **1. 표준 클래스** | `ontology/schemaorg/schema.org.ttl` | schema.org 표준 어휘 | `schema:Place a rdfs:Class` |
| **2. Clair 확장** | `ontology/clair/clair-v1.ttl` | 새 클래스 + 커스텀 속성 | `clair:Warehouse a rdfs:Class` |
| **3. 인스턴스** | `predefined_entities/*.ttl` | 고정 참조 데이터 | `Place/seoul a schema:Place` |

### 예시: Place 엔티티

```
[1] schema.org.ttl (표준 - 수정하지 않음)
────────────────────────────────────────
schema:Place a rdfs:Class ;
    rdfs:label "Place" ;
    rdfs:comment "Entities with a physical location." .

[2] clair-v1.ttl (Clair 확장 - 필요시 속성 추가)
────────────────────────────────────────
clair:placeLevel a rdf:Property ;
    schema:domainIncludes schema:Place ;
    schema:rangeIncludes xsd:keyword ;
    rdfs:comment "region | district" .

clair:placeCode a rdf:Property ;
    schema:domainIncludes schema:Place ;
    schema:rangeIncludes xsd:keyword .

[3] predefined_entities/place.ttl (인스턴스 - 실제 데이터)
────────────────────────────────────────
<https://clairx.ai/Place/seoul> a schema:Place ;
    schema:name "서울특별시" ;
    clair:placeCode "seoul" ;
    clair:placeLevel "region" .
```

### 핵심 원칙

| 작업 | 수정 대상 | 예시 |
|------|----------|------|
| schema.org에 없는 새 클래스 추가 | `clair-v1.ttl` | `clair:Warehouse`, `clair:Carrier` |
| 기존 클래스에 속성 추가 | `clair-v1.ttl` | `clair:placeLevel` for `schema:Place` |
| 고정 참조 데이터 추가 | `predefined_entities/` | `Place/seoul`, `Carrier/CJ` |
| 동적 데이터 (사용자, 주문) | **ES에 직접 적재** | `ServiceUser/*`, `Order/*` |

> ⚠️ **schema.org.ttl은 수정하지 않습니다** - 외부 표준이므로 읽기 전용

## Predefined Entities 규칙

### Predefined가 필요한 경우

| 조건 | 예시 | 파일 |
|------|------|------|
| **고정 참조 데이터** | 블록체인 네트워크, 지역, 배송사 | `blockchain_network.ttl`, `place.ttl` |
| **Enum 성격** | 태그 카테고리, 계정 타입 | `tag_category.ttl` |
| **외부 서비스** | DEX, 거래소 | `clair-predefined.ttl` |

### Predefined가 불필요한 경우

| 조건 | 예시 | 저장 위치 |
|------|------|----------|
| **동적 데이터** | 사용자, 주문, 트랜잭션 | ES 직접 적재 |
| **계속 변하는 데이터** | 토큰 가격, 잔액 | ES 직접 적재 |

### 현재 파일 구조

```
predefined_entities/
├── blockchain_network.ttl   # BlockchainNetwork, NativeToken (Cosmos 등)
├── clair-predefined.ttl     # UniswapService (v1, v2, v3)
├── place.ttl                # ⭐ 지역 (공용: KYC + KYB + Logistics)
└── logistics.ttl            # Carrier, Warehouse, Product (물류 전용)
```

### 향후 추가 고려

```
predefined_entities/
├── ...existing...
├── service.ttl              # DEX, CEX 서비스 (현재 clair-predefined.ttl)
└── tag_category.ttl         # EntityTag 카테고리 (Optional)
```

## Repository Structure

### clair-ontology Repository

**Location**: `~/clair/clair-ontology`

```bash
clair-ontology/
├── ontology/
│   ├── clair/
│   │   ├── clair-v1.ttl           # ⭐ 공식 Clair 온톨로지 (클래스 + 속성)
│   │   └── clair.shapes.ttl       # SHACL 제약조건
│   └── schemaorg/
│       ├── schema.org.ttl         # schema.org 전체 어휘 (읽기 전용)
│       └── schemaorg-all-https.ttl
├── predefined_entities/           # ⭐ 고정 인스턴스 데이터
│   ├── blockchain_network.ttl     # 블록체인 네트워크 (Cosmos 등)
│   ├── clair-predefined.ttl       # DEX 서비스 (Uniswap)
│   ├── place.ttl                  # 지역 (공용: KYC + KYB + Logistics)
│   └── logistics.ttl              # Carrier, Warehouse, Product
├── entities/
│   ├── index-mapping/             # ES mapping JSON files
│   │   ├── EntityTag.json
│   │   ├── BlockchainAccount.json
│   │   └── ...
│   └── entity-data/               # 샘플/생성 TTL 데이터
│       ├── generated-ttl/
│       └── predefined/
└── ttl/
    └── clair-poc.ttl              # POC 샘플
```

**Key Files**:
| 파일 | 역할 | 수정 빈도 |
|------|------|----------|
| `ontology/clair/clair-v1.ttl` | 클래스/속성 정의 | 새 도메인 추가 시 |
| `predefined_entities/*.ttl` | 고정 인스턴스 | 참조 데이터 추가 시 |
| `ontology/schemaorg/*.ttl` | schema.org 표준 | **수정하지 않음** |

## clair-v1 Ontology Structure

### Core Namespaces

```turtle
@prefix clair: <https://clairx.ai/> .
@prefix schema: <https://schema.org/> .
@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .
@prefix owl: <http://www.w3.org/2002/07/owl#> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .
```

### Entity Type Hierarchy

```mermaid
graph TB
    Thing[schema:Thing] --> Service[schema:Service]
    Service --> Product[clair:BlockchainProduct]
    Product --> Account[clair:BlockchainAccount]
    Product --> Token[clair:DigitalAsset]

    Thing --> Action[schema:Action]
    Action --> Movement[clair:DigitalAssetMovement]
    Movement --> Transfer[clair:BlockchainTransferAction]
    Movement --> Trade[clair:BlockchainTradeAction]
    Movement --> UTXOMove[clair:UTXOMoveAction]
    Movement --> Bridge[clair:BlockchainBridgeAction]

    Thing --> StructuredValue[schema:StructuredValue]
    StructuredValue --> EntityTag[clair:EntityTag]
    StructuredValue --> UTXORecord[clair:UTXORecord]
```

**Design Principle**:
- schema.org 클래스를 최대한 재사용
- 블록체인 특화 개념만 `clair:` 네임스페이스로 확장

### Blockchain-Specific Entities

**1. BlockchainAccount**
```turtle
clair:BlockchainAccount a rdfs:Class ;
    rdfs:label "Blockchain Account" ;
    rdfs:comment "An account or wallet that can hold digital assets and perform blockchain actions." ;
    rdfs:subClassOf clair:BlockchainProduct .

clair:accountAddress a rdf:Property, owl:FunctionalProperty ;
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes xsd:keyword ;
    rdfs:label "account address" .

clair:accountType a rdf:Property ;
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes clair:EOA, clair:CA ;
    rdfs:label "account type" .
```

**2. BlockchainTransferAction**
```turtle
clair:BlockchainTransferAction a rdfs:Class ;
    rdfs:label "Blockchain Transfer Action" ;
    rdfs:comment "An action representing a token transfer on a blockchain." ;
    rdfs:subClassOf clair:DigitalAssetMovement .

clair:sender a rdf:Property ;
    schema:domainIncludes clair:DigitalAssetMovement ;
    schema:rangeIncludes clair:BlockchainAccount ;
    rdfs:label "sender" .

clair:recipient a rdf:Property ;
    schema:domainIncludes clair:DigitalAssetMovement ;
    schema:rangeIncludes clair:BlockchainAccount ;
    rdfs:label "recipient" .
```

**3. UTXOMoveAction (Bitcoin)**
```turtle
clair:UTXOMoveAction a rdfs:Class ;
    rdfs:label "UTXO Move Action" ;
    rdfs:comment "An action representing a UTXO-based transaction that consumes inputs and creates outputs." ;
    rdfs:subClassOf clair:DigitalAssetMovement .

clair:UTXORecord a rdfs:Class ;
    rdfs:label "UTXO Record" ;
    rdfs:comment "Represents an unspent transaction output (UTXO) in UTXO-based blockchain systems." ;
    rdfs:subClassOf schema:StructuredValue .

clair:inputUTXORecord a rdf:Property ;
    schema:domainIncludes clair:UTXOMoveAction ;
    schema:rangeIncludes clair:UTXORecord ;
    rdfs:label "input UTXO record" .

clair:outputUTXORecord a rdf:Property ;
    schema:domainIncludes clair:UTXOMoveAction ;
    schema:rangeIncludes clair:UTXORecord ;
    rdfs:label "output UTXO record" .
```

**4. EntityTag**
```turtle
clair:EntityTag a rdfs:Class ;
    rdfs:label "Entity Tag" ;
    rdfs:comment "A structured tag that describes an entity, including its type, category, and risk score." ;
    rdfs:subClassOf schema:StructuredValue .

clair:tagType a rdf:Property ;
    schema:domainIncludes clair:EntityTag ;
    schema:rangeIncludes xsd:keyword ;
    rdfs:label "tag type" .

clair:tagCategory a rdf:Property ;
    schema:domainIncludes clair:EntityTag ;
    schema:rangeIncludes xsd:keyword ;
    rdfs:label "tag category" .

clair:riskScore a rdf:Property ;
    schema:domainIncludes clair:EntityTag ;
    schema:rangeIncludes xsd:keyword ;
    rdfs:label "risk score" .

schema:provider a rdf:Property ;
    schema:domainIncludes clair:EntityTag ;
    schema:rangeIncludes schema:Organization, schema:Person ;
    rdfs:label "provider" .
```

### schema.org Direct Usage (KYC/KYB)

**No TTL Extension Needed** - KYC/KYB uses schema.org classes directly:

```turtle
# NOT defined in clair-v1.ttl (uses schema.org as-is)
schema:Organization  # Used for KYB
schema:Person        # Used for shareholders/executives
schema:Place         # Used for location (KYC/KYB connection)

# Only custom predicates added
clair:hasBlockchainAccount a rdf:Property ;
    schema:domainIncludes schema:Person ;  # ServiceUser is schema:Person
    schema:rangeIncludes clair:BlockchainAccount ;
    rdfs:label "has blockchain account" .
```

**Why No Extension?**
- ✅ schema.org already defines Organization, Person, Place
- ✅ No blockchain-specific attributes needed for KYC/KYB
- ✅ Reusing standard vocabulary improves interoperability

## Schema Extension Workflow

### When to Extend TTL Schema

**Add to clair-v1.ttl if**:
- ✅ New blockchain-specific entity type (e.g., `clair:StakingAction`)
- ✅ New blockchain-specific property (e.g., `clair:gasUsed`)
- ✅ Complex structured value (e.g., `clair:BridgeMetadata`)

**Do NOT extend if**:
- ❌ schema.org already has it (e.g., Organization, Person, Place)
- ❌ Simple predicate without domain constraints (just add to ES mapping)
- ❌ Temporary/experimental field

### Extension Process

```mermaid
sequenceDiagram
    participant Dev as Developer
    participant TTL as clair-ontology/clair-v1.ttl
    participant Mapping as ES Mapping JSON
    participant ES as Elasticsearch
    participant API as Knowledge Graph API

    Dev->>TTL: 1. Define new entity/property in TTL
    Dev->>TTL: 2. Add rdfs:Class or rdf:Property
    Dev->>TTL: 3. Specify domain/range
    Dev->>Mapping: 4. Create ES mapping JSON
    Dev->>ES: 5. Create index with mapping
    Dev->>ES: 6. Bulk load transformed data
    API->>ES: 7. Query (auto-recognizes new predicates)
```

**Steps**:

**1. Define Entity/Property in TTL**
```turtle
# Add to clair-ontology/ontology/clair/clair-v1.ttl

clair:StakingAction a rdfs:Class ;
    schema:isPartOf <https://clairx.ai> ;
    rdfs:label "Staking Action" ;
    rdfs:comment "An action representing token staking on a PoS blockchain." ;
    rdfs:subClassOf clair:DigitalAssetMovement .

clair:stakedAmount a rdf:Property ;
    schema:domainIncludes clair:StakingAction ;
    schema:rangeIncludes clair:DigitalMonetaryAmount ;
    rdfs:label "staked amount" ;
    rdfs:comment "The amount of tokens staked." .

clair:stakingDuration a rdf:Property ;
    schema:domainIncludes clair:StakingAction ;
    schema:rangeIncludes xsd:duration ;
    rdfs:label "staking duration" ;
    rdfs:comment "The duration for which tokens are locked." .
```

**2. Create ES Mapping**
```json
// clair-ontology/entities/index-mapping/StakingAction.json
{
  "mappings": {
    "dynamic": "false",
    "properties": {
      "entity_id": {"type": "keyword"},
      "entity_type": {"type": "keyword"},
      "graph": {"type": "keyword"},
      "updated_at": {"type": "date"},
      "predicates": {
        "type": "nested",
        "properties": {
          "name": {"type": "keyword"},
          "value_keyword": {"type": "keyword"},
          "value_uri": {"type": "keyword"},
          "value_date": {"type": "date"},
          "value_double": {"type": "double"},
          "value_long": {"type": "long"},
          "value_bigint": {
            "properties": {
              "v": {"type": "keyword"},
              "v1": {"type": "long"},
              "v2": {"type": "long"}
            }
          }
        }
      }
    }
  }
}
```

**3. Transform & Load Data**
```python
# ontology-data/transformers/staking_transformer.py
def transform_staking_action(raw_data):
    return {
        "entity_id": f"https://clairx.ai/StakingAction/evm.1/{tx_hash}/{index}",
        "entity_type": "https://clairx.ai/StakingAction",
        "graph": "https://clairx.ai/graph/ethereum/mainnet",
        "predicates": [
            {"name": "transactionId", "value_keyword": tx_hash},
            {"name": "stakedAmount.value", "value_bigint": amount},
            {"name": "stakingDuration", "value_keyword": "P30D"},  # ISO 8601 duration
            {"name": "sender", "value_uri": f"https://clairx.ai/BlockchainAccount/..."}
        ]
    }
```

**4. No Code Change Needed**
- ✅ Knowledge Graph API auto-recognizes new predicates
- ✅ SPARQL queries work immediately
- ✅ Only optimization code needs manual update (optional)

## TTL vs ES Mapping

### Mapping Relationship

| TTL Schema | ES Mapping | Example |
|------------|-----------|---------|
| `rdfs:Class` | `entity_type` value | `clair:BlockchainAccount` |
| `rdf:Property` | `predicates.name` value | `accountAddress` |
| `schema:rangeIncludes xsd:keyword` | `value_keyword` | Address string |
| `schema:rangeIncludes xsd:integer` | `value_long` | Block number |
| `schema:rangeIncludes xsd:double` | `value_double` | Risk score |
| `schema:rangeIncludes xsd:dateTime` | `value_date` | Timestamp |
| `schema:rangeIncludes clair:*` | `value_uri` | Entity reference |

### Type Mapping

**TTL XSD Types → ES Predicate Value Types**:

```python
XSD_TO_ES_VALUE_TYPE = {
    "xsd:keyword": "value_keyword",     # Exact match strings
    "xsd:string": "value_string",       # Full-text search strings
    "xsd:integer": "value_long",        # Integers
    "xsd:double": "value_double",       # Floating point
    "xsd:boolean": "value_keyword",     # "true"/"false" as keyword
    "xsd:date": "value_date",           # ISO 8601 date
    "xsd:dateTime": "value_date",       # ISO 8601 datetime
    "xsd:duration": "value_keyword",    # ISO 8601 duration (P30D)
    # URI references → value_uri
    "clair:*": "value_uri",
    "schema:*": "value_uri",
}
```

### ES Mapping Best Practices

**1. Always Use Nested for Predicates**
```json
{
  "predicates": {
    "type": "nested",  // CRITICAL: Enables correct predicate queries
    "properties": { ... }
  }
}
```

**2. Index False for Non-searchable Fields**
```json
{
  "predicates": {
    "properties": {
      "image": {
        "type": "keyword",
        "index": false  // Large data, no search needed
      }
    }
  }
}
```

**3. Dynamic False for Strict Schema**
```json
{
  "dynamic": "false"  // Reject unknown fields at index time
}
```

## Current Schema Coverage

### Blockchain Entities (✅ Defined in clair-v1.ttl)

- ✅ `BlockchainAccount` - Wallet addresses
- ✅ `BlockchainTransferAction` - Token transfers
- ✅ `BlockchainTradeAction` - DEX swaps
- ✅ `BlockchainBridgeDepositAction` - Bridge deposits
- ✅ `BlockchainBridgeWithdrawAction` - Bridge withdrawals
- ✅ `UTXOMoveAction` - Bitcoin UTXO transactions
- ✅ `UTXORecord`, `SpentUTXORecord` - UTXO structures
- ✅ `FungibleToken`, `NativeToken` - Token metadata
- ✅ `EntityTag` - Tag ontology
- ✅ `BlockchainTransaction` - Transaction metadata

### KYC/KYB Entities (schema.org direct usage)

- ✅ `schema:Organization` - Used for KYB
- ✅ `schema:Person` - Used for ServiceUser, shareholders, executives
- ✅ `schema:Place` - Used for location (KYC/KYB connection)
- ⚠️ **Custom Predicate**: `clair:hasBlockchainAccount` (connects Person to BlockchainAccount)

### Predicate Name Standards

**Current Inconsistency** (⚠️ Known Issue):

| Entity | Predicate | Place ID Format | Status |
|--------|-----------|----------------|--------|
| KYC ServiceUser | `schema:homeLocation` | `Place/seoul_gangdong` (detailed) | ⚠️ Granularity mismatch |
| KYB Organization | `schema:location` | `Place/seoul` (broad) | ⚠️ Predicate name mismatch |

**Recommendation**: Standardize to `schema:location` with hierarchical Place IDs

## Design Decisions

### Decision 1: schema.org Reuse

**Context**: Need to model organizations, people, places for KYC/KYB

**Decision**: Use schema.org classes directly, no `clair:` extension

**Rationale**:
- ✅ schema.org is W3C standard vocabulary
- ✅ Reduces maintenance (schema.org evolves independently)
- ✅ Better interoperability with external systems
- ✅ No blockchain-specific attributes needed for KYC/KYB

**Alternatives Considered**:
- ❌ `clair:Organization`: Unnecessary duplication
- ❌ Mix schema.org + clair properties: Confusing ownership

### Decision 2: Separate clair-ontology Repository

**Context**: Where to manage TTL schema?

**Decision**: Separate `clair-ontology` repository

**Rationale**:
- ✅ Schema is shared across multiple services (Investigation, KG, Batch)
- ✅ Version control independent of service code
- ✅ Easier collaboration between data engineers and ontology experts
- ✅ Can be published as standalone artifact

**Trade-offs**:
- ⚠️ Two repositories to manage (but shared submodule in clair-service-api-v2)
- ⚠️ Sync between TTL and ES mapping (manual but rare)

### Decision 3: TTL Type vs ES Type Mismatch (riskScore)

**Context**: TTL defines `riskScore` as `xsd:keyword`, but ES uses `double`

**Decision**: Keep ES as `double`, ignore TTL type

**Rationale**:
- ✅ Risk score is numeric (0.0-1.0 range)
- ✅ ES `double` enables range queries (`riskScore > 0.7`)
- ✅ TTL type annotation is informational, not enforced
- ✅ SHACL validation can override XSD type

**Future**: Update TTL to `xsd:double` for consistency

## Known Issues & Limitations

### Issue 1: Predicate Standardization (KYC vs KYB)

**Impact**: Multi-hop queries across KYC/KYB broken

**Workaround**:
1. Query KYC and KYB separately
2. Join results in application layer

**Roadmap**: Q1 2025 - Standardize to `schema:location` with hierarchical Place IDs

### Issue 2: No SHACL Validation in Production

**Impact**: Invalid data can be indexed (e.g., missing required predicates)

**Workaround**: Schema validation in Python transformer scripts

**Roadmap**: Q2 2025 - Integrate SHACL validation in data pipeline

### Issue 3: ES Mapping Not Auto-generated from TTL

**Impact**: Manual sync required between TTL schema and ES mapping JSON

**Workaround**: Code review + documentation checks

**Roadmap**: TBD - TTL → ES mapping generator script

## Future Enhancements

### Planned Features
- [ ] SHACL validation integration (Q2 2025)
- [ ] TTL → ES mapping auto-generator (TBD)
- [ ] Hierarchical Place Entity structure (Q1 2025)
- [ ] OWL reasoning support for inference (Q3 2025)

### Under Consideration
- Versioned ontology (clair-v2.ttl) with breaking changes support
- GraphQL schema generation from TTL
- RDF triple store integration (Apache Jena)

## Related Documentation

### Prerequisites
- 📖 [Ontology Model Overview](../ontology-model.md) - Core concepts
- 📖 [Entity ID System](../entity-id-system.md) - URI format spec

### Related Systems
- 📖 [Ontology Schemas Hub](./schemas/schemas.md) - Entity details
- 📖 [Elasticsearch Data Model](../../storage/elasticsearch/data-model.md) - Index structure
- 📖 [EntityTag 온톨로지](./schemas/blockchain-entities/entity_tag.md) - 범용 라벨 시스템

### Source Code
- 📖 [clair-ontology Repository](file://~/clair/clair-ontology) - TTL schemas
- 📖 [ontology-data Transformers](file://~/clair/clair-service-api-v2/ontology-data/transformers/) - Data pipeline

## Glossary

| Term | Definition |
|------|------------|
| TTL (Turtle) | RDF serialization format, human-readable |
| RDF | Resource Description Framework (W3C standard for graph data) |
| OWL | Web Ontology Language (semantic reasoning) |
| SHACL | Shapes Constraint Language (schema validation) |
| schema.org | Collaborative vocabulary for structured data on the web |
| Predicate | Property that links subject to object (RDF triple) |
| Domain | Entity type that can have this property |
| Range | Value type that this property can hold |

## clair-ontology PR 체크리스트 ⭐

온톨로지 작업 후 PR을 올릴 때 확인해야 할 사항입니다.

### 작업 유형별 체크리스트

#### 1. 새 도메인/클래스 추가 시

```markdown
## PR Checklist: 새 도메인 추가

### 1. Schema 정의 (clair-v1.ttl)
- [ ] 새 클래스 정의 (`rdfs:Class`)
- [ ] 프로퍼티 정의 (`rdf:Property`)
- [ ] `schema:domainIncludes`, `schema:rangeIncludes` 지정
- [ ] `rdfs:label`, `rdfs:comment` 작성
- [ ] 기존 클래스 상속 확인 (`rdfs:subClassOf`)

### 2. Predefined Entities (필요시)
- [ ] 고정 참조 데이터인지 확인
- [ ] 적절한 파일에 인스턴스 추가
- [ ] Entity ID 형식 준수 (`https://clairx.ai/{Type}/{id}`)

### 3. 검증
- [ ] TTL 문법 검증 (파싱 테스트)
- [ ] 중복 정의 확인
- [ ] draft 파일 정리 (merge 후 삭제)

### 4. 문서화 (AKB)
- [ ] schemas/ 문서 추가/업데이트
- [ ] ontology-reference.md 업데이트
```

#### 2. 기존 클래스에 속성 추가 시

```markdown
## PR Checklist: 속성 추가

### 1. Schema 정의 (clair-v1.ttl)
- [ ] 프로퍼티 정의 (`rdf:Property`)
- [ ] 올바른 클래스에 `domainIncludes` 지정
- [ ] 타입 지정 (`rangeIncludes`: xsd:keyword, xsd:double 등)

### 2. 검증
- [ ] 기존 프로퍼티와 이름 충돌 확인
- [ ] TTL 문법 검증
```

#### 3. Predefined 인스턴스만 추가 시

```markdown
## PR Checklist: Predefined 추가

### 1. 인스턴스 추가 (predefined_entities/)
- [ ] 적절한 파일 선택 (또는 새 파일 생성)
- [ ] Entity ID 형식 준수
- [ ] 필수 프로퍼티 포함 (schema:identifier, schema:name)

### 2. 검증
- [ ] 중복 Entity ID 확인
- [ ] TTL 문법 검증
```

### PR 작성 가이드

**Branch 명명 규칙**:
```
feat/ontology-{domain}          # 새 도메인: feat/ontology-logistics
feat/predefined-{type}          # Predefined: feat/predefined-place
fix/ontology-{issue}            # 수정: fix/ontology-duplicate-property
```

**커밋 메시지**:
```
feat(ontology): add Logistics domain ontology
feat(predefined): add Place entities for KYC/KYB
fix(ontology): remove duplicate ServiceUser definition
chore(ontology): remove merged draft file
```

**PR 제목 형식**:
```
feat(ontology): add {Domain} domain ontology and predefined entities
```

### 자주 하는 실수

| 실수 | 해결 방법 |
|------|----------|
| draft 파일 남겨둠 | merge 후 draft 파일 삭제 |
| schema.org.ttl 수정 | 절대 수정하지 않음 (읽기 전용) |
| Entity ID 형식 불일치 | `https://clairx.ai/{Type}/{id}` 준수 |
| Predefined vs Dynamic 혼동 | 고정 데이터만 predefined에 추가 |
| 중복 클래스/속성 정의 | grep으로 기존 정의 확인 |

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.1 | 2026-01-05 | 3계층 구조, Predefined 규칙, PR 체크리스트 추가 |
| 1.0 | 2025-12-18 | Initial TTL schema management guide |
