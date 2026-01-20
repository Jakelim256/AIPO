---
title: Local Data Setup Guide
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/knowledge-graph"
---
# Local Data Setup Guide

Knowledge Graph API 로컬 테스트를 위한 데이터 세팅 가이드입니다.

## TL;DR

로컬 ES에 KYC 샘플 데이터 + 블록체인 샘플 데이터를 세팅하는 3단계 프로세스:

1. **Elasticsearch 시작** (Docker)
2. **샘플 데이터 생성** (Python scripts)
3. **KG API 시작 및 검증** (local-local profile)

⏱️ Reading time: ~8 minutes

---

## Prerequisites

### 1. Docker & Elasticsearch

**Required**:
- Docker Desktop 설치
- Elasticsearch container 실행 중

**확인**:
```bash
# Docker 실행 확인
docker ps | grep elasticsearch

# ES Health Check
curl -k -u elastic:elastic https://localhost:9200/_cluster/health
```

**Expected Response**:
```json
{
  "cluster_name": "docker-cluster",
  "status": "green",
  "number_of_nodes": 1
}
```

### 2. Python Environment

**Required**:
- Python 3.8+
- requests library

**설치**:
```bash
pip install requests
```

---

## Quick Start (5 Steps)

### Step 1: Elasticsearch 시작

```bash
# Docker로 ES 시작
docker start elasticsearch

# 또는 Docker Compose (if applicable)
docker-compose up -d elasticsearch

# Health check (30초 대기)
for i in {1..30}; do
  if curl -k -s -u elastic:elastic https://localhost:9200/_cluster/health | grep -q "green\|yellow"; then
    echo "✅ Elasticsearch is ready!"
    break
  fi
  echo "Waiting for Elasticsearch... ($i/30)"
  sleep 1
done
```

### Step 2: KYC Identity 샘플 생성

```bash
cd ~/clair/clair-service-api-v2

# 100명의 ServiceUser + Place + Organization 생성
python scripts/elasticsearch/generate_kyc_data.py

# 확인
curl -k -u elastic:elastic https://localhost:9200/kyc_identity_sample/_count
# Expected: {"count": 120, ...}
```

**생성되는 데이터**:
- 100 ServiceUser (Upbit 회원)
- 10 Place (국가/지역)
- 5 Organization (거래소)
- 5 Service (서비스)

### Step 3: Blockchain Account 샘플 생성

```bash
# ServiceUser와 연결할 BlockchainAccount 생성
python scripts/elasticsearch/extract_blockchain_accounts.py

# 확인
curl -k -u elastic:elastic https://localhost:9200/ethereum_mainnet_blockchain_account_sample/_count
# Expected: {"count": ~200, ...}
```

### Step 4: Alias 설정

```bash
# blockchain_documents alias 생성
python scripts/elasticsearch/setup_local_es_aliases.py

# 확인
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases/blockchain_documents
# Expected: blockchain_documents kyc_identity_sample
```

### Step 5: KG API 시작 및 검증

```bash
# KG API 시작 (local-local profile)
bash -c "SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &"

# Health check
for i in {1..30}; do
  if curl -s http://localhost:8003/management/health | grep -q "UP"; then
    echo "✅ KG API is ready!"
    exit 0
  fi
  echo "Waiting for KG API... ($i/30)"
  sleep 2
done
```

**API 테스트**:
```bash
# ServiceUser 조회
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?user", "?name"],
    "where": [
      {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
      {"subject": "?user", "predicate": "schema:name", "object": "?name"}
    ],
    "limit": 5
  }' | python3 -m json.tool
```

**Expected**:
```json
{
  "results": {
    "bindings": [
      {
        "?user": "https://clairx.ai/ServiceUser/user001",
        "?name": "김철수"
      },
      ...
    ],
    "count": 5
  }
}
```

---

## Detailed Setup Process

### 1. Elasticsearch Configuration

**Docker Compose** (권장):
```yaml
version: '3.8'
services:
  elasticsearch:
    image: docker.elastic.co/elasticsearch/elasticsearch:8.5.0
    environment:
      - discovery.type=single-node
      - xpack.security.enabled=true
      - ELASTIC_PASSWORD=elastic
    ports:
      - "9200:9200"
    volumes:
      - es_data:/usr/share/elasticsearch/data
    ulimits:
      memlock:
        soft: -1
        hard: -1

volumes:
  es_data:
```

**시작**:
```bash
docker-compose up -d
```

### 2. Data Generation Scripts

#### 2.1 generate_kyc_data.py

**Purpose**: KYC Identity 샘플 데이터 생성

**Source**: `scripts/elasticsearch/generate_kyc_data.py`

**Output**:
- Index: `kyc_identity_sample`
- Entities: ServiceUser (100), Place (10), Organization (5), Service (5)

**Options**:
```bash
# 기본 실행 (100명)
python scripts/elasticsearch/generate_kyc_data.py

# 사용자 수 변경
python scripts/elasticsearch/generate_kyc_data.py --users 50

# ES URL 지정
python scripts/elasticsearch/generate_kyc_data.py --es-url https://localhost:9200
```

#### 2.2 extract_blockchain_accounts.py

**Purpose**: ServiceUser와 연결할 BlockchainAccount 생성

**Source**: `scripts/elasticsearch/extract_blockchain_accounts.py`

**Output**:
- Index: `ethereum_mainnet_blockchain_account_sample`
- Entities: BlockchainAccount (~200)

**Features**:
- ServiceUser당 1-3개 계정 생성
- `schema:hasAccount` predicate로 연결
- 실제 Ethereum 주소 형식 사용

#### 2.3 setup_local_es_aliases.py

**Purpose**: blockchain_documents alias 설정

**Source**: `scripts/elasticsearch/setup_local_es_aliases.py`

**Aliases Created**:
```
blockchain_documents → kyc_identity_sample
```

**Why Alias?**:
- KG API가 blockchain_documents를 통해 KYC 데이터 조회
- 인덱스 변경 시 코드 수정 불필요

---

## Data Verification

### 1. Index Check

```bash
# 모든 인덱스 확인
curl -k -u elastic:elastic https://localhost:9200/_cat/indices?v

# Expected output:
# health status index                                         pri rep docs.count
# yellow open   kyc_identity_sample                           1   1   120
# yellow open   ethereum_mainnet_blockchain_account_sample    1   1   200
```

### 2. Document Count

```bash
# KYC Identity
curl -k -u elastic:elastic https://localhost:9200/kyc_identity_sample/_count
# Expected: {"count": 120, ...}

# Blockchain Account
curl -k -u elastic:elastic https://localhost:9200/ethereum_mainnet_blockchain_account_sample/_count
# Expected: {"count": ~200, ...}
```

### 3. Alias Check

```bash
# Alias 매핑 확인
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases?v

# Expected:
# alias                 index
# blockchain_documents  kyc_identity_sample
```

### 4. Sample Data Query

**ServiceUser 샘플**:
```bash
curl -k -u elastic:elastic -X POST https://localhost:9200/kyc_identity_sample/_search \
  -H 'Content-Type: application/json' \
  -d '{
    "query": {
      "nested": {
        "path": "predicates",
        "query": {
          "bool": {
            "must": [
              {"term": {"predicates.name": "rdf:type"}},
              {"term": {"predicates.value_uri": "https://clairx.ai/ServiceUser"}}
            ]
          }
        }
      }
    },
    "size": 5
  }' | python3 -m json.tool
```

**Expected**:
```json
{
  "hits": {
    "total": {"value": 100},
    "hits": [
      {
        "_source": {
          "entity_id": "https://clairx.ai/ServiceUser/user001",
          "entity_type": "https://clairx.ai/ServiceUser",
          "predicates": [
            {"name": "schema:name", "value_keyword": "김철수"},
            {"name": "schema:email", "value_keyword": "user001@example.com"},
            ...
          ]
        }
      }
    ]
  }
}
```

---

## Troubleshooting

### Issue 1: Elasticsearch Connection Refused

**증상**:
```
Connection refused to https://localhost:9200
```

**원인**: Elasticsearch 미실행

**해결**:
```bash
# Docker로 ES 시작
docker start elasticsearch

# Health check
curl -k -u elastic:elastic https://localhost:9200/_cluster/health
```

### Issue 2: KYC Data Not Found (0 Results)

**증상**: KG API 쿼리 시 0개 결과

**원인 1: Wrong Profile**
- local-prd 프로파일 사용 중 (KYC 데이터 없음)

**해결**:
```bash
# 서버 종료
lsof -ti:8003 | xargs kill 2>/dev/null

# local-local 프로파일로 재시작
bash -c "SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &"
```

**원인 2: Data Not Generated**

**확인**:
```bash
curl -k -u elastic:elastic https://localhost:9200/kyc_identity_sample/_count
# If count = 0, re-generate data
```

**해결**:
```bash
python scripts/elasticsearch/generate_kyc_data.py
```

**원인 3: Alias Not Set**

**확인**:
```bash
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases/blockchain_documents
# If empty, set alias
```

**해결**:
```bash
python scripts/elasticsearch/setup_local_es_aliases.py
```

### Issue 3: Script Execution Error

**증상**:
```
ModuleNotFoundError: No module named 'requests'
```

**해결**:
```bash
pip install requests
```

**증상**:
```
Connection error: [SSL: CERTIFICATE_VERIFY_FAILED]
```

**해결**: Script에서 `verify=False` 사용 (이미 적용됨)

### Issue 4: Port 9200 Already in Use

**증상**:
```
Error starting Elasticsearch: port 9200 is already allocated
```

**확인**:
```bash
lsof -i:9200
```

**해결**:
```bash
# 기존 프로세스 종료
lsof -ti:9200 | xargs kill

# 또는 Docker container 재시작
docker restart elasticsearch
```

---

## Data Reset

로컬 데이터를 초기화하려면:

```bash
# 1. KG API 종료
lsof -ti:8003 | xargs kill 2>/dev/null

# 2. 인덱스 삭제
curl -k -u elastic:elastic -X DELETE https://localhost:9200/kyc_identity_sample
curl -k -u elastic:elastic -X DELETE https://localhost:9200/ethereum_mainnet_blockchain_account_sample

# 3. 데이터 재생성
python scripts/elasticsearch/generate_kyc_data.py
python scripts/elasticsearch/extract_blockchain_accounts.py
python scripts/elasticsearch/setup_local_es_aliases.py

# 4. KG API 재시작
bash -c "SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &"
```

---

## Environment Comparison

| Environment | ES URL | Data | KYC Data | Use Case |
|-------------|--------|------|----------|----------|
| **local-local** | localhost:9200 | Sample KYC + minimal blockchain | ✅ Yes | KG API testing with ServiceUser |
| **local-prd** | 접속 정보는 팀 내부에서 공유 | Production blockchain only | ❌ No | KG API testing with real blockchain data |
| **dev** | DEV ES | DEV data | ❌ No | Integration testing |
| **prd** | PRD ES | Production data | ❌ No | Production |

**⚠️ Important**:
- KYC 데이터는 **local-local에만 존재**
- local-prd, dev, prd 환경에서는 ServiceUser 조회 불가

---

## Advanced: Custom Data Generation

### Modify Sample Size

**generate_kyc_data.py 수정**:
```python
# Line ~20
NUM_USERS = 500  # Default: 100
NUM_PLACES = 20  # Default: 10
NUM_ORGS = 10    # Default: 5
```

### Add Custom Predicates

**Example**: Add phone number to ServiceUser

```python
# In generate_kyc_data.py
def generate_service_user(user_id: int):
    return {
        "entity_id": f"https://clairx.ai/ServiceUser/user{user_id:03d}",
        "entity_type": "https://clairx.ai/ServiceUser",
        "predicates": [
            {"name": "schema:name", "value_keyword": f"김철수{user_id}"},
            {"name": "schema:email", "value_keyword": f"user{user_id:03d}@example.com"},
            # ✅ Add custom predicate
            {"name": "schema:telephone", "value_keyword": f"010-1234-{user_id:04d}"},
            ...
        ]
    }
```

**재생성**:
```bash
# 기존 인덱스 삭제
curl -k -u elastic:elastic -X DELETE https://localhost:9200/kyc_identity_sample

# 수정된 스크립트 실행
python scripts/elasticsearch/generate_kyc_data.py
```

---

## Related Documentation

**Setup Guides**:
- 📖 [Data Environment Setup](../guides/data-environment-setup.md) - ES 환경 설정 상세
- 📖 [ES Data Copy Scripts](../../../scripts/es-data-copy/es-data-copy.md) - PRD 데이터 복사 (고급)

**Ontology**:
- 📖 [KYC Ontology](./kyc-ontology.md) - ServiceUser, Place 상세 스키마
- 📖 [Blockchain Ontology](../../domain/ontology/ontology.md) - 블록체인 온톨로지

**API Usage**:
- 📖 [Query Best Practices](../guides/query-best-practices.md) - SPARQL-like 쿼리 작성법
- 📖 [API Endpoints & Testing](../guides/kg-api-endpoints-and-testing.md) - KG API 사용법

---

**Last Updated**: 2025-11-30 | **Version**: 1.0
