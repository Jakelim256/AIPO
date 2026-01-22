---
title: Knowledge Graph Data Environment Setup
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/knowledge-graph"
---
# Knowledge Graph Data Environment Setup

## TL;DR

ES 인덱스 구조 및 환경 설정 가이드 (local-local vs local-prd).

- **Local ES**: localhost:9200 (KYC + minimal blockchain)
- **PRD ES**: 접속 정보는 팀 내부에서 공유 (production blockchain only)
- **Key Index**: blockchain_documents (alias to kyc_identity_sample)
- **Troubleshooting**: 4가지 일반적 문제 해결법

⏱️ Reading time: ~10 minutes

---

이 문서는 Knowledge Graph API의 Elasticsearch 인덱스 구조 및 환경 설정을 설명합니다.

## Elasticsearch Index Structure

### Local ES (localhost:9200)

```
Local Elasticsearch (https://localhost:9200)
├── blockchain_documents  (alias)
│   ├── kyc_identity_sample  (ServiceUser, Place, Organization, Service)
│   └── ethereum_mainnet_blockchain_account_sample  (BlockchainAccount)
│
├── ethereum_mainnet_blockchain_transfer_action_sample  (TransferAction)
├── tron_mainnet_blockchain_transfer_action_sample      (TransferAction)
├── bitcoin_mainnet_utxo_move_action_sample             (UTXO Transfers)
└── ...
```

**⚠️ Important**: `blockchain_documents` alias는 KYC/Identity 데이터를 위한 통합 접근점입니다.
- ServiceUser 엔티티 → `kyc_identity_sample` 인덱스
- BlockchainAccount 엔티티 → `ethereum_mainnet_blockchain_account_sample` 등
- BlockchainTransferAction → 네트워크별 인덱스 (`ethereum_mainnet_blockchain_transfer_action_sample`)

### Index Types by Entity

| Entity Type | Index/Alias | Example |
|-------------|-------------|---------|
| ServiceUser | blockchain_documents → kyc_identity_sample | 거래소 회원 정보 |
| Place | blockchain_documents → kyc_identity_sample | 지역 정보 |
| Organization | blockchain_documents → kyc_identity_sample | 조직/회사 정보 |
| Service | blockchain_documents → kyc_identity_sample | 거래소/서비스 정보 |
| BlockchainAccount | {network}_mainnet_blockchain_account_sample | 블록체인 계정 |
| BlockchainTransferAction | {network}_mainnet_blockchain_transfer_action* | 전송 트랜잭션 |
| BlockchainTradeAction | {network}_mainnet_blockchain_trade_action* | DEX 스왑 |
| BlockchainBridgeDepositAction | {network}_mainnet_blockchain_bridge_deposit_action* | 브리지 입금 |

## Spring Profile Configuration

Knowledge Graph API는 두 가지 주요 프로파일을 사용합니다:

### Profile Comparison

| Profile | ES URL | Data | Use Case |
|---------|--------|------|----------|
| **local-local** | localhost:9200 | Sample KYC + minimal blockchain | ✅ Testing with ServiceUser entities |
| **local-prd** | 접속 정보는 팀 내부에서 공유 | Production blockchain data | Testing with real blockchain data |

### local-local Profile

**사용 시기**: ServiceUser, Place, Organization 등 KYC 데이터와 함께 테스트할 때

**특징**:
- Local Elasticsearch (https://localhost:9200)
- Sample KYC data (100명의 가상 Upbit 회원)
- Minimal blockchain data (테스트용)
- 빠른 쿼리 응답

**시작 방법**:
```bash
cd ~/clair/clair-service-api-v2
SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &
```

**확인**:
```bash
# Health check
curl -s http://localhost:8003/management/health

# ES 연결 확인
tail -100 /tmp/kg-api.log | grep -i "elasticsearch"
# Expected: POST https://localhost:9200/blockchain_documents/_search
```

### local-prd Profile

**사용 시기**: Production 블록체인 데이터로 테스트할 때

**특징**:
- Production ES (접속 정보는 팀 내부에서 공유)
- Real blockchain data
- No KYC data (ServiceUser 조회 불가)
- 실제 트랜잭션 데이터 조회 가능

**시작 방법**:
```bash
cd ~/clair/clair-service-api-v2
SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &
```

**주의사항**:
- ServiceUser 쿼리는 0개 결과 반환 (KYC 데이터 없음)
- BlockchainTransferAction 쿼리는 정상 작동

## Data Verification Commands

### 1. Check Index Existence

**Local ES** (local-local profile):
```bash
# blockchain_documents alias 확인
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases/blockchain_documents

# 모든 인덱스 목록
curl -k -u elastic:elastic https://localhost:9200/_cat/indices?v
```

**Python ES Tool** (권장):
```bash
# 환경변수 설정
export ES_URL="https://localhost:9200"
export ES_USER="elastic"
export ES_PASS="elastic"

# 인덱스 조회
python scripts/es-query-tool/es_http_client.py indices "blockchain*"
python scripts/es-query-tool/es_http_client.py indices "kyc*"
```

### 2. Count Documents

**ServiceUser 개수**:
```bash
curl -k -u elastic:elastic https://localhost:9200/kyc_identity_sample/_count
```

**BlockchainTransferAction 개수**:
```bash
curl -k -u elastic:elastic https://localhost:9200/ethereum_mainnet_blockchain_transfer_action_sample/_count
```

**Python ES Tool**:
```bash
python scripts/es-query-tool/es_http_client.py count "kyc_identity_sample"
python scripts/es-query-tool/es_http_client.py count "ethereum_mainnet_blockchain_transfer_action_sample"
```

### 3. Sample Data Query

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

**BlockchainTransferAction 샘플**:
```bash
python scripts/es-query-tool/es_http_client.py search "ethereum_mainnet_blockchain_transfer_action_sample" -s 5
```

### 4. KG API Health Check

```bash
# 서버 상태 확인
curl -s http://localhost:8003/management/health | jq .

# Elasticsearch 연결 상태
curl -s http://localhost:8003/actuator/health | jq '.components.elasticsearch'
```

## Troubleshooting

### Issue 1: Zero Results from ServiceUser Query

**증상**:
```bash
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?user", "?name"],
    "where": [
      {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
      {"subject": "?user", "predicate": "schema:name", "object": "?name"}
    ]
  }'

# Result: {"results": {"bindings": [], "count": 0}}
```

**원인 1: Wrong ES Environment**
- local-prd 프로파일 사용 중 (KYC 데이터 없음)

**해결**:
```bash
# 서버 종료
lsof -ti:8003 | xargs kill 2>/dev/null

# local-local 프로파일로 재시작
SPRING_PROFILES_ACTIVE=local-local ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &
```

**원인 2: Index Alias Not Set**

**확인**:
```bash
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases/blockchain_documents
```

**해결** (alias 설정 스크립트 실행):
```bash
python scripts/elasticsearch/setup_local_es_aliases.py
```

### Issue 2: Connection Refused

**증상**:
```
Connection refused to https://localhost:9200
```

**원인**: Elasticsearch 미실행

**확인**:
```bash
curl -k -u elastic:elastic https://localhost:9200/_cluster/health
```

**해결**:
```bash
# Elasticsearch 시작 (Docker)
docker start elasticsearch

# 또는 직접 실행
# (환경에 따라 다름)
```

### Issue 3: Graph Not Connected

**증상**: Query 결과는 있지만 그래프가 disconnected nodes만 표시

**원인**: Select clause에 Entity ID variables 누락

**예시 (잘못된 query)**:
```json
{
  "select": ["?name", "?address"],  // ❌ Only literals
  "where": [...]
}
```

**해결**:
```json
{
  "select": [
    "?user", "?account", "?transfer",  // ✅ Entity IDs for graph
    "?name", "?address"                // Literals for display
  ],
  "where": [...]
}
```

📖 **상세 가이드**: [Query Best Practices](./query-best-practices.md)

### Issue 4: Slow Query Performance

**증상**: 쿼리 응답 시간이 5초 이상

**원인 1: Cartesian Product**

**확인**:
```bash
tail -100 /tmp/kg-api.log | grep "Cartesian Product"
```

**해결**: 이미 바인딩된 변수를 사용하는 패턴 우선 배치
- SimpleQueryOptimizer가 자동으로 최적화하지만, 수동으로 순서 조정 가능

**원인 2: Large Result Set**

**해결**: limit 파라미터 추가
```json
{
  "select": [...],
  "where": [...],
  "limit": 100  // ✅ Add limit
}
```

## ES Query Tool

Python 기반 경량 ES HTTP 클라이언트를 제공합니다:

```bash
cd ~/clair/clair-service-api-v2

# 환경변수 설정
export ES_URL="https://localhost:9200"
export ES_USER="elastic"
export ES_PASS="elastic"

# CLI 사용
python scripts/es-query-tool/es_http_client.py indices "ethereum*"
python scripts/es-query-tool/es_http_client.py search "kyc_identity_sample" -s 10
python scripts/es-query-tool/es_http_client.py count "blockchain_documents"
```

📖 **상세 가이드**: [scripts/es-query-tool/README.md](../../scripts/es-query-tool/es-query-tool.md)

## Environment Variables

### Required for Local ES

```bash
# .env 파일 또는 환경변수
ES_URL="https://localhost:9200"
ES_USER="elastic"
ES_PASS="elastic"
```

### KG API Configuration

**application-local-local.yml**:
```yaml
elasticsearch:
  host: localhost
  port: 9200
  protocol: https
  username: elastic
  password: elastic
```

**application-local-prd.yml**:
```yaml
elasticsearch:
  host: YOUR_PRD_ES_HOST      # 접속 정보는 팀 내부에서 공유
  port: YOUR_PRD_ES_PORT
  protocol: http
  username: YOUR_USERNAME
  password: YOUR_PASSWORD
```

## Data Setup (For New Local Environment)

### 1. Start Elasticsearch

```bash
# Docker (권장)
docker start elasticsearch

# Verify
curl -k -u elastic:elastic https://localhost:9200/_cluster/health
```

### 2. Create Indexes

```bash
# KYC Identity Sample
python scripts/elasticsearch/create_kyc_identity_sample.py

# Blockchain Account Sample
python scripts/elasticsearch/create_blockchain_account_sample.py

# Transfer Action Sample
python scripts/elasticsearch/create_transfer_action_sample.py
```

### 3. Set Up Aliases

```bash
python scripts/elasticsearch/setup_local_es_aliases.py
```

### 4. Verify

```bash
# Index count
curl -k -u elastic:elastic https://localhost:9200/_cat/indices?v

# Alias mapping
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases?v

# Document count
curl -k -u elastic:elastic https://localhost:9200/kyc_identity_sample/_count
```

## Query Logging

### Enable Debug Logging

**application-local-local.yml**:
```yaml
logging:
  level:
    io.lambda256.clair.knowledgegraph.api.api.ontology.service: DEBUG
```

### View Logs

```bash
# 전체 로그
tail -f /tmp/kg-api.log

# ES 쿼리만
tail -f /tmp/kg-api.log | grep "POST https://localhost:9200"

# Query Optimizer
tail -f /tmp/kg-api.log | grep "SimpleQueryOptimizer"

# Execution time
tail -f /tmp/kg-api.log | grep "executionTime"
```

## Related Documentation

- 📖 [Query Best Practices](./query-best-practices.md) - Entity ID vs Literal, select clause design
- 📖 [API Endpoints & Testing Guide](./kg-api-endpoints-and-testing.md) - Complete API usage guide
- 📖 [Query Engine](../architecture/query-engine.md) - Optimizer architecture
- 📖 [Index Strategy](../storage/elasticsearch/index-strategy.md) - ES index architecture (if exists)

---

**Last Updated**: 2025-11-30
