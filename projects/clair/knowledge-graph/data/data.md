---
title: Knowledge Graph Data Documentation
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/knowledge-graph"
---
# Knowledge Graph Data

Knowledge Graph API 전용 테스트 데이터 및 KYC 온톨로지 문서입니다.

## TL;DR

- **용도**: KG API POC 및 로컬 테스트 전용 (프로덕션 아님)
- **데이터**: 100명의 가상 Upbit 회원 + 연관 블록체인 계정
- **엔티티**: ServiceUser, Place, Organization, Service
- **저장소**: Local Elasticsearch (localhost:9200)
- **환경**: local-local profile only

⏱️ Reading time: ~3 minutes

---

## 📁 Documentation Structure

```
knowledge-graph/data/
├── data.md              # This file
├── kyc-ontology.md        # KYC 온톨로지 상세 (ServiceUser, Place 등)
└── local-data-setup.md    # 로컬 환경 데이터 세팅 가이드
```

**Related**:
- 📖 [Blockchain Ontology](../../domain/ontology/ontology.md) - 프로덕션 블록체인 온톨로지 (시스템 전체 공통)
- 📖 [Data Environment Setup](../guides/data-environment-setup.md) - ES 환경 설정

---

## 🎯 Purpose

### KG API POC Test Data

Knowledge Graph API는 **블록체인 온톨로지**를 기반으로 하지만, POC 단계에서 다음 엔티티를 추가로 지원합니다:

- **ServiceUser** - 거래소 회원 정보
- **Place** - 지역 정보 (국가, 도시)
- **Organization** - 조직/회사 정보
- **Service** - 거래소/서비스 정보

이 데이터는 **로컬 테스트 전용**이며, 프로덕션에는 존재하지 않습니다.

### Blockchain Ontology vs KYC Ontology

| Aspect | Blockchain Ontology | KYC Ontology |
|--------|---------------------|--------------|
| **Scope** | System-wide (Investigation + KG) | KG POC only |
| **Environment** | local-prd, dev, stg, prd | local-local only |
| **Entities** | Account, TransferAction, Token | ServiceUser, Place, Organization |
| **Data Source** | Production ES (real data) | Local ES (mock data) |
| **Documentation** | [domain/ontology/](../../domain/ontology/) | [knowledge-graph/data/](.) |

---

## 📘 KYC Ontology Overview

### Entities

**1. ServiceUser** (거래소 회원)
- **Properties**: schema:name, schema:email, schema:memberOf, schema:hasAccount
- **Relationships**: Member of Organization, Has BlockchainAccount
- **Example**: 100명의 가상 Upbit 회원

**2. Place** (지역)
- **Properties**: schema:name, schema:addressCountry
- **Relationships**: Country for ServiceUser
- **Example**: South Korea, United States

**3. Organization** (조직/회사)
- **Properties**: schema:name, schema:url
- **Relationships**: Has ServiceUser members
- **Example**: Upbit (가상 거래소)

**4. Service** (서비스)
- **Properties**: schema:name, schema:url
- **Relationships**: Provided by Organization
- **Example**: Upbit Exchange Service

### Index Structure

**`blockchain_documents` Alias**:

모든 도메인 데이터 인덱스가 `blockchain_documents` alias로 묶여 있어 Cross-Index JOIN이 가능합니다.

```
Local Elasticsearch (localhost:9200)
└── blockchain_documents (alias)
    │
    ├── 🏭 Logistics (물류)
    │   ├── korea_logistics_product        # Product entities
    │   ├── korea_logistics_order_*        # Order entities
    │   ├── korea_logistics_warehouse      # Warehouse entities
    │   ├── korea_logistics_carrier        # Carrier entities
    │   ├── korea_logistics_shipment_*     # Shipment entities
    │   ├── korea_logistics_place          # Place entities (지역)
    │   └── korea_logistics_delivery_location  # DeliveryLocation entities
    │
    ├── 📢 Advertising (광고)
    │   ├── korea_advertising_campaign     # Campaign entities
    │   └── korea_advertising_adspend      # AdSpend entities
    │
    ├── 👤 KYC/KYB
    │   ├── kyc_identity_sample            # ServiceUser, Place, Organization
    │   └── kyb_korea_organization_*       # Organization (KYB) entities
    │
    └── ⛓️ Blockchain
        ├── ethereum_mainnet_blockchain_*  # Ethereum entities
        ├── tron_mainnet_blockchain_*      # Tron entities
        ├── bitcoin_mainnet_*              # Bitcoin entities
        └── ..._sample                     # Sample data indices
```

**Cross-Index JOIN 지원**:
- `blockchain_documents` alias를 통해 모든 인덱스에 대한 통합 쿼리 가능
- 예: Campaign → Product JOIN (광고 → 물류 도메인 간 조인)
- Spring Data ES의 `@Document(indexName = "blockchain_documents")` 활용

📖 **상세 스키마**: [KYC Ontology](./kyc-ontology.md)

---

## 🚀 Quick Start

### 1. Local ES 환경 확인

```bash
# ES 연결 확인
curl -k -u elastic:elastic https://localhost:9200/_cluster/health

# blockchain_documents alias 확인
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases/blockchain_documents
```

### 2. KG API 시작 (local-local profile)

```bash
cd ~/clair/clair-service-api-v2
bash -c "SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &"

# Health check
curl -s http://localhost:8003/management/health
```

### 3. ServiceUser 쿼리 테스트

```bash
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?user", "?name"],
    "where": [
      {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
      {"subject": "?user", "predicate": "schema:name", "object": "?name"}
    ],
    "limit": 10
  }'
```

**Expected**: 10개의 ServiceUser 결과 반환 (name 포함)

---

## 📊 Sample Data Statistics

### Entity Counts

| Entity Type | Count | Description |
|-------------|-------|-------------|
| ServiceUser | 100 | 가상 Upbit 회원 |
| Place | 10 | 국가/지역 |
| Organization | 5 | 거래소/조직 |
| Service | 5 | 서비스 |
| BlockchainAccount | ~200 | ServiceUser 연결용 |

### Relationships

```
ServiceUser
    ├── schema:memberOf → Organization (Upbit)
    ├── schema:hasAccount → BlockchainAccount
    └── schema:addressCountry → Place (South Korea)
```

---

## ⚙️ Data Generation

### Scripts

KYC 샘플 데이터는 다음 스크립트로 생성됩니다:

```bash
# KYC Identity 샘플 생성
python scripts/elasticsearch/generate_kyc_data.py

# Blockchain Account 샘플 생성 (ServiceUser 연결용)
python scripts/elasticsearch/extract_blockchain_accounts.py

# Alias 설정
python scripts/elasticsearch/setup_local_es_aliases.py
```

### Data Flow

```
generate_kyc_data.py
    ↓
kyc_identity_sample index (ServiceUser, Place, Organization)
    ↓
extract_blockchain_accounts.py
    ↓
ethereum_mainnet_blockchain_account_sample (BlockchainAccount)
    ↓
setup_local_es_aliases.py
    ↓
blockchain_documents alias → kyc_identity_sample
```

📖 **상세 가이드**: [Local Data Setup](./local-data-setup.md)

---

## 🔍 Querying KYC Data

### SPARQL-like Query Examples

**1. Find all ServiceUsers**:
```json
{
  "select": ["?user", "?name"],
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "?name"}
  ],
  "limit": 10
}
```

**2. ServiceUser with BlockchainAccount**:
```json
{
  "select": ["?user", "?name", "?account", "?address"],
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "?name"},
    {"subject": "?user", "predicate": "schema:hasAccount", "object": "?account"},
    {"subject": "?account", "predicate": "accountAddress", "object": "?address"}
  ],
  "limit": 10
}
```

**3. ServiceUser by Organization**:
```json
{
  "select": ["?user", "?name", "?org"],
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "?name"},
    {"subject": "?user", "predicate": "schema:memberOf", "object": "?org"}
  ],
  "limit": 10
}
```

---

## ⚠️ Important Notes

### Local-only Data

**KYC 데이터는 local-local 환경에만 존재**:
- ✅ local-local profile: ServiceUser 조회 가능
- ❌ local-prd profile: ServiceUser 조회 불가 (0개 결과)

### Not for Production

이 데이터는 **프로덕션 사용 불가**:
- POC 및 로컬 테스트 전용
- 100% 가상 데이터 (실제 회원 정보 아님)
- GDPR/개인정보보호법 적용 대상 아님

### Testing Purpose Only

```bash
# ✅ Good: Testing KG API with KYC data
SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun

# ❌ Bad: Using KYC data for production features
# KYC data should NOT be used in Investigation API or production environments
```

---

## 🔗 Related Documentation

**Ontology**:
- 📖 [Blockchain Ontology](../../domain/ontology/ontology.md) - 시스템 전체 온톨로지
- 📖 [KYC Ontology Details](./kyc-ontology.md) - ServiceUser, Place 상세

**Setup**:
- 📖 [Local Data Setup](./local-data-setup.md) - 로컬 환경 데이터 세팅
- 📖 [Data Environment Setup](../guides/data-environment-setup.md) - ES 환경 설정

**API Usage**:
- 📖 [Query Best Practices](../guides/query-best-practices.md) - 쿼리 작성법
- 📖 [API Endpoints & Testing](../guides/kg-api-endpoints-and-testing.md) - API 사용법

---

**Last Updated**: 2025-11-30 | **Version**: 1.0
