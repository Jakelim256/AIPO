---
title: Ontology Schemas Hub
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/ontology"
---
# Ontology Schemas Hub

> 이 Hub는 사람을 위한 TOC입니다.

Clair 온톨로지 스키마 정의의 **중앙 허브**입니다.

## TL;DR

**FrAML Domain (핵심)**:
- **Blockchain Entity**: 블록체인 엔티티 온톨로지 요약 (**BlockchainAccount** 중심)
- **Blockchain Action**: 블록체인 액션 온톨로지 요약 (**TransferAction**, **TradeAction**, **BridgeAction**)
- **Risk Intelligence**: 위험도 태그 (**EntityTag**, Risk Category, Severity)
- **KYB Schema**: 기업 정보 (**Organization**, **Person**, **Ownership**)
- **KYC Schema**: 고객 정보 (**schema:Person**, **BlockchainAccount** 연결)
- **Place Schema**: 위치 엔티티 (5-Level 계층: Country → State → City → Town → Street)

**Other Domains**:
- **Advertising Schema**: 광고 캠페인 (**Campaign**, **AdGroup**, **AdSpend**, **AdCreative**)
- **Logistics Schema**: 물류/배송 (**Order**, **Shipment**, **Product**, **Carrier**)

**Implementation Detail**:
- **Blockchain (ES)**: ES 구현 상세 + 11개 엔티티 스키마 문서

---

## Overview

Ontology schema defines the **structure of entities** stored in Elasticsearch and queried via Knowledge Graph API.

**Key Principles**:
- **Triple Structure**: Subject-Predicate-Object format
- **Nested Predicates**: Typed values (keyword, string, uri, date, double, long)
- **Entity ID System**: Canonical URI-based identifiers
- **Schema Independence**: Code auto-adapts to new predicates (no code changes needed)

---

## Quick Navigation

### FrAML Domain (핵심)

| Schema Type | Primary Entities | Document | Use Case |
|-------------|-----------------|----------|----------|
| **Blockchain Entity** | BlockchainAccount | [blockchain-entity.md](./blockchain-entity.md) | 블록체인 엔티티 온톨로지 요약 |
| **Blockchain Action** | TransferAction, TradeAction, BridgeAction | [blockchain-action.md](./blockchain-action.md) | 블록체인 액션 온톨로지 요약 |
| **Risk Intelligence** | EntityTag, RiskCategory | [risk-intelligence.md](./risk-intelligence.md) | 위험도 태그 (FrAML) |
| **KYB** | Organization, Person, Ownership | [kyb.md](./kyb.md) | 기업 정보 조회 |
| **KYC** | schema:Person, BlockchainAccount | [kyc.md](./kyc.md) | 고객-블록체인 연결 |
| **Place** | Place (5-Level 계층) | [place.md](./place.md) | 위치 기반 통합 검색 |

### Other Domains

| Schema Type | Primary Entities | Document | Use Case |
|-------------|-----------------|----------|----------|
| **Advertising** | Campaign, AdGroup, AdSpend, AdCreative | [advertising.md](./advertising.md) | 광고 캠페인 분석 |
| **Logistics** | Order, Shipment, Product, Carrier | [logistics.md](./logistics.md) | 물류/배송 분석 |

### Implementation Detail

| Schema Type | Primary Entities | Document | Use Case |
|-------------|-----------------|----------|----------|
| **Blockchain (ES)** | Account, TransferAction, TradeAction, BridgeAction | [blockchain.md](./blockchain.md) | ES 구현 상세 + 11개 엔티티 |

---

## Blockchain Schema

### Overview

블록체인 트랜잭션, 계정, 토큰 정보를 온톨로지 형식으로 표현합니다.

**Primary Entities**:
```
BlockchainAccount         # 지갑 주소
BlockchainTransferAction  # 토큰 전송
BlockchainTradeAction     # DEX 스왑
BlockchainBridgeAction    # 크로스체인 브리지
BlockchainTransaction     # 트랜잭션 메타데이터
FungibleToken             # ERC-20, TRC-20 토큰
```

**Full Spec**: [blockchain.md](./blockchain.md)

### Blockchain Entities (상세 스키마)

11개 상세 엔티티 스키마 문서가 `blockchain-entities/` 디렉토리에 있습니다.

**Core Entities**:
- [BlockchainAccount](./blockchain-entities/blockchain_account.md) - 지갑 주소 엔티티
- [BlockchainTransferAction](./blockchain-entities/blockchain_transfer_action.md) - 토큰 전송 액션
- [BlockchainTradeAction](./blockchain-entities/blockchain_trade_action.md) - DEX 스왑 액션

**Bridge Actions**:
- [BlockchainBridgeDepositAction](./blockchain-entities/blockchain_bridge_deposit_action.md) - 브리지 입금
- [BlockchainBridgeWithdrawAction](./blockchain-entities/blockchain_bridge_withdraw_action.md) - 브리지 출금
- [BridgeProtocol](./blockchain-entities/bridge_protocol.md) - 브리지 프로토콜 정보

**Token & Protocol**:
- [FungibleToken](./blockchain-entities/fungible_token.md) - ERC-20/TRC-20 토큰
- [NativeToken](./blockchain-entities/native_token.md) - 네이티브 토큰 (ETH, BTC, TRX)
- [BlockchainProtocolDeployment](./blockchain-entities/blockchain_protocol_deployment.md) - 컨트랙트 배포

**Metadata**:
- [EntityTag](./blockchain-entities/entity_tag.md) - 태그 온톨로지 (CEX, DEX, MIXER 등)
- [FIFO](./blockchain-entities/fifo.md) - FIFO 추적 메타데이터

**Key Features**:
- Network-agnostic predicates (supports EVM, Bitcoin, Tron, Solana)
- SubIndex for token type distinction (native vs token, in same transaction)
- Entity ID format: `https://clairx.ai/{EntityType}/{network}/{identifier}/{subIndex}`

---

## KYB Korea Schema

### Overview

한국 상장기업 정보를 온톨로지 형식으로 표현합니다 (DART 기반).

**Primary Entities**:
```
Organization  # 기업 정보 (3,922개)
Person        # 주주/임원 (60,049명)
Ownership     # 지분 관계
Place         # 지역 (17개 시/도)
```

**Full Spec**: [kyb.md](./kyb.md)

**Key Features**:
- DART API 기반 자동 수집 (3-4시간 소요)
- 주주 25,138명, 임원 34,911명
- Place Entity ID로 위치 기반 검색 지원
- ES 인덱스: `kyb_korea_organization_202512`

**Data Coverage (2025-12-06)**:
- KOSPI + KOSDAQ + KONEX 전체
- Place Entity ID: 3,884개 (98.9%)
- 주요 지역: Seoul (43.2%), Gyeonggi (26.7%)

---

## KYC Schema

### Overview

Clair 서비스 고객 정보와 블록체인 계정 연결을 온톨로지 형식으로 표현합니다.

**Primary Entities**:
```
schema:Person       # Clair 서비스 고객 (KYC 대상)
BlockchainAccount   # 블록체인 계정 (지갑 주소)
```

**Relationship**:
```
schema:Person --[clair:ownsAccount]--> BlockchainAccount
```

**Full Spec**: [kyc.md](./kyc.md)

**Key Features**:
- `schema:Person` 사용 (Schema.org 표준 준수)
- Place Entity ID 기반 위치 저장
- KYB와 Place로 연결 가능 (위치 기반 통합 검색)
- 블록체인 주소 다중 연결 지원

**Use Case**:
```
"서울 거주 고객 중 삼성전자(KYB)와 동일 블록체인 주소 거래한 건"
→ schema:Person (Place: seoul) + Organization (Place: seoul) + BlockchainAccount
```

---

## Place Schema

### Overview

위치 엔티티로 **KYC와 KYB를 연결하는 핵심 고리**입니다.

**Entity Type**:
```
schema:Place  # 5-Level 계층 구조
```

**5-Level Hierarchy**:
```
Country → State → City → Town → Street

Examples:
- Level 1 (Country): Korea, USA, Japan
- Level 2 (State): Seoul, California, Tokyo
- Level 3 (City): Gangnam-gu, Los Angeles, Shibuya
- Level 4 (Town): Yeoksam-dong, Downtown LA
- Level 5 (Street): Teheran-ro
```

**Full Spec**: [place.md](./place.md)

**Entity ID Format**:
```
https://clairx.ai/Place/{country}/{state}/{city}/{town}/{street}

Examples:
- https://clairx.ai/Place/korea
- https://clairx.ai/Place/korea/seoul
- https://clairx.ai/Place/korea/seoul/gangnam
- https://clairx.ai/Place/usa/california/los-angeles
```

**Integration Pattern**:
```
schema:Person.location → Place/korea/seoul ← Organization.schema:location
                                ↓
                        BlockchainAccount queries
```

**Hierarchy Relationships**:
```
Place/korea --[schema:containsPlace]--> Place/korea/seoul
Place/korea/seoul --[schema:containedInPlace]--> Place/korea
```

---

## Common Predicate Types

All schemas use the same predicate structure:

```json
{
  "predicates": [
    {
      "name": "schema:name",
      "value_keyword": "삼성전자"
    },
    {
      "name": "schema:location",
      "value_uri": "https://clairx.ai/Place/gyeonggi"
    },
    {
      "name": "clair:totalAssets",
      "value_double": 1234567890.0
    },
    {
      "name": "schema:foundingDate",
      "value_date": "1969-01-13"
    }
  ]
}
```

**Value Types**:
- `value_keyword`: Exact match strings (IDs, addresses, tags)
- `value_string`: Full-text searchable strings (Korean analyzer)
- `value_uri`: Entity references (URI format)
- `value_date`: ISO 8601 dates
- `value_double`: Floating point numbers
- `value_long`: Integer numbers

---

## Schema Independence

**Key Principle**: New predicates are **immediately usable** without code changes.

**What's Automatic**:
- Elasticsearch storage (nested predicates)
- Knowledge Graph API queries (variable binding)
- SPARQL support (predicate filtering)

**What Needs Manual Registration**:
- Performance optimization (`SimpleQueryOptimizer`)
- Search API filters (network-specific)
- Tag deduplication logic

**Example - Adding New Predicate**:
```json
// Just add to ES data - no code change needed
{
  "entity_id": "https://clairx.ai/Organization/.korea/1234",
  "predicates": [
    {"name": "schema:newField", "value_string": "new value"}
  ]
}
// → Knowledge Graph API auto-recognizes it
```

---

## Elasticsearch Index Strategy

**Network-specific Indexes**:
```
ethereum_mainnet_blockchain_transfer_action*
tron_mainnet_blockchain_transfer_action*
bitcoin_mainnet_utxo_move_action*
polygon_mainnet_blockchain_transfer_action*
```

**Ontology Indexes**:
```
kyb_korea_organization_202512
kyc_identity_*
dataservice_kg_251217  # KG aggregated data
```

---

## Adding New Schema

**IMPORTANT**: For new blockchain-specific entities, update the **official TTL schema first**.

**Process**:
1. **Update TTL Schema** (if blockchain-specific):
   - Edit `clair-ontology/ontology/clair/clair-v1.ttl`
   - Define `rdfs:Class` and `rdf:Property`
   - Specify domain/range constraints
2. **Create ES Mapping** (if custom fields needed):
   - Generate `clair-ontology/entities/index-mapping/{EntityType}.json`
3. **Create Entity Pipeline**:
   - Implement in `ontology-data/data-pipeline/entities/`
   - Use `core/transformer.py`와 `core/es_loader.py` 활용
4. Bulk load to Elasticsearch (with validation)
5. (Optional) Add to `SimpleQueryOptimizer` for performance

**Template**:
```python
# ontology-data/data-pipeline/entities/my_entity.py
from core.transformer import EntityTransformer
from core.es_loader import ESLoader

transformer = EntityTransformer(entity_type="MyEntity", graph="...")
loader = ESLoader()

entity = transformer.transform(raw_data)  # identifier 자동 추가
loader.bulk_index("my_entity_202501", [entity])  # 검증 후 적재
```

---

## 다음 단계

- 온톨로지 전체 구조를 이해하려면 → [Ontology Overview](../ontology.md)
- Entity ID 생성 규칙을 확인하려면 → [Entity ID System](../../entity-id-system.md)
- 온톨로지 핵심 원칙을 보려면 → [Ontology Model](../../ontology-model.md)
- TTL 스키마 관리 방법은 → [TTL Schema Management](../ttl-schema-management.md)
- 파이프라인 아키텍처는 → [Pipeline Architecture](../../../data-pipeline/pipeline-architecture.md)
- TTL→JSON 변환은 → [TTL to JSON](../../../data-pipeline/ttl-to-json.md)
- ES 매핑/검증은 → [ES Mapping](../../../data-pipeline/es-mapping-generation.md)
- ES 인덱스 구조를 보려면 → [Elasticsearch Data Model](../../storage/elasticsearch/data-model.md)
- 네트워크별 인덱스 전략은 → [Index Strategy](../../storage/elasticsearch/elasticsearch.md)

---

**Last Updated**: 2025-12-18 | **Version**: 1.0
