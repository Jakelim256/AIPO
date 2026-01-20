---
title: Knowledge Graph API Endpoints & Testing Guide
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/knowledge-graph"
---
# Knowledge Graph API Endpoints & Testing Guide

## TL;DR

Knowledge Graph REST API 사용 가이드.

- **Port**: 8003
- **Main API**: `POST /api/v1/knowledge-graph/ontology/query` - SPARQL-like 쿼리
- **Discovery API**: 온톨로지 탐색 (Types, Predicates, Graphs, Stats, Describe)
- **KG AI 연동**: Discovery API 기반 Dynamic Schema Learning (2026-01)
- **Filter 지원**: SPARQL 표현식 (`?amount > 1000`, `CONTAINS(?tag, 'CEX')`)
- **프론트엔드**: http://localhost:8003

⏱️ Reading time: ~20 minutes

---

## 서비스 개요

Knowledge Graph API는 SPARQL-like 쿼리 언어를 사용하여 블록체인 데이터와 KYC 데이터를 통합 조회할 수 있는 REST API입니다.

**Port**: 8003
**Base URL**: `http://localhost:8003`

## 서비스 시작/종료

### 시작

```bash
# Working directory 이동
cd ~/clair/clair-service-api-v2

# local-prd 프로파일로 시작 (PRD ES 사용) - 기본 테스트용
SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &

# 서버 준비 확인
curl -s http://localhost:8003/management/health | grep -q "UP" && echo "✅ KG API Ready"
```

### 종료

```bash
# Port 8003 프로세스 종료
lsof -ti:8003 | xargs kill 2>/dev/null

# 또는 프로세스명으로 종료
pkill -f "knowledge-graph:api:bootRun"
```

## API 엔드포인트

### 1. Ontology Query API (메인)

**Endpoint**: `POST /api/v1/knowledge-graph/ontology/query`

SPARQL-like 트리플 패턴 쿼리를 실행합니다.

#### Request Body

```json
{
  "select": ["?variable1", "?variable2"],
  "where": [
    {
      "subject": "?subject",
      "predicate": "predicateName",
      "object": "?object or literal"
    }
  ],
  "limit": 100,
  "offset": 0
}
```

#### Response

```json
{
  "results": {
    "bindings": [
      {
        "?variable1": "value1",
        "?variable2": "value2"
      }
    ],
    "count": 10
  },
  "graph": {
    "nodes": [...],
    "edges": [...]
  },
  "executionTime": "87ms",
  "metadata": {
    "limit": 100,
    "returnedCount": 10,
    "hasMore": false
  }
}
```

### 2. Query History API

#### 최근 쿼리 조회

```bash
GET /api/v1/knowledge-graph/query-history?limit=10
```

**Response**:
```json
{
  "data": [
    {
      "id": 1,
      "queryJson": "{...}",
      "status": "SUCCESS",
      "executionTimeMs": 87,
      "createdAt": "2025-10-28T11:09:14.537+09:00"
    }
  ]
}
```

### 3. Health Check

```bash
GET /management/health
```

### 4. Discovery API (온톨로지 탐색)

온톨로지 구조를 탐색하고 메타데이터를 조회하는 API입니다.

#### 4.1 Entity Types 조회

```bash
GET /api/v1/knowledge-graph/ontology/types?limit=100
```

**Response**:
```json
{
  "data": [
    {"type": "BlockchainAccount", "uri": "https://clairx.ai/BlockchainAccount"},
    {"type": "BlockchainTransferAction", "uri": "https://clairx.ai/BlockchainTransferAction"},
    {"type": "Organization", "uri": "https://clairx.ai/Organization"}
  ],
  "count": 3
}
```

#### 4.2 Type별 Predicates 조회

```bash
GET /api/v1/knowledge-graph/ontology/types/{type}/predicates?sampleSize=100
```

**예시**:
```bash
curl -s "http://localhost:8003/api/v1/knowledge-graph/ontology/types/BlockchainAccount/predicates?sampleSize=50"
```

**Response**:
```json
{
  "entityType": "BlockchainAccount",
  "predicates": ["accountAddress", "address", "accountType", "network", "graph", "identifier"],
  "count": 6
}
```

#### 4.3 Graph (Index) 목록 조회

```bash
GET /api/v1/knowledge-graph/ontology/graphs
```

**Response**:
```json
{
  "data": [
    {"name": "blockchain_documents", "type": "default"},
    {"name": "dataservice_account_tag_v2_202512", "type": "additional"},
    {"name": "dataservice_kyc_identity_202512", "type": "additional"}
  ],
  "count": 3
}
```

#### 4.4 온톨로지 통계

```bash
GET /api/v1/knowledge-graph/ontology/stats?limit=100
```

**Response**:
```json
{
  "totalDocuments": 27044231480,
  "totalTypes": 5,
  "totalGraphs": 5,
  "typeStats": [
    {"type": "BlockchainAccount", "count": 1240934569},
    {"type": "BlockchainTransferAction", "count": 25803296911}
  ],
  "graphs": ["blockchain_documents", "dataservice_account_tag_v2_202512"]
}
```

#### 4.5 Entity DESCRIBE

특정 Entity의 전체 구조(모든 predicate와 값)를 조회합니다.

```bash
GET /api/v1/knowledge-graph/ontology/describe/{entityId}
```

**예시** (URL 인코딩 필요):
```bash
curl -s "http://localhost:8003/api/v1/knowledge-graph/ontology/describe/https%3A%2F%2Fclairx.ai%2FBlockchainAccount%2Fevm.1%2F0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad"
```

**Response**:
```json
{
  "entityId": "https://clairx.ai/BlockchainAccount/evm.1/0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad",
  "type": "BlockchainAccount",
  "predicateCount": 6,
  "predicates": [
    {"predicate": "accountAddress", "value": "0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad", "valueType": "String"},
    {"predicate": "network", "value": "https://clairx.ai/BlockchainNetwork/evm.1", "valueType": "String"}
  ]
}
```

#### 4.6 역방향 조회 (find-by-value)

특정 값을 참조하는 모든 Entity를 조회합니다.

```bash
GET /api/v1/knowledge-graph/ontology/entity/find-by-value?value={value}&limit=50
```

**예시**:
```bash
curl -s "http://localhost:8003/api/v1/knowledge-graph/ontology/entity/find-by-value?value=0x3fc91a3afd70395cd496c647d5a6cc9d4b2b7fad&limit=10"
```

**Response**:
```json
{
  "graph": {
    "nodes": [...],
    "edges": [...]
  },
  "count": 2
}
```

#### 4.7 KG AI Assistant 연동 (Dynamic Schema Learning)

**2026-01 추가**: KG AI Assistant가 Discovery API를 사용하여 스키마를 자동 학습합니다.

**연동 흐름**:
```
KG AI Assistant (Port: 8004)
      │
      │ 서버 시작 시 (lifespan)
      ▼
KG API Discovery Endpoints (Port: 8003)
      │
      ├─ GET /types          → 22개 Entity Types
      ├─ GET /types/{type}/predicates  → Type별 Predicates
      ├─ GET /graphs         → Graph 목록
      └─ GET /stats          → 온톨로지 통계
      │
      ▼
SchemaService 캐시 (TTL: 1시간)
      │
      ▼
NL2SPARQL 동적 Predicate 검증
```

**KG AI 상태 확인**:
```bash
# KG AI Assistant Discovery 상태
curl -s http://localhost:8004/schema/discovery

# Response:
{
  "discovery_loaded": true,
  "entity_types_count": 22,
  "predicates_count": 734,
  "last_refresh": "2026-01-05T14:00:00Z"
}
```

**수동 리프레시**:
```bash
curl -X POST http://localhost:8004/schema/discovery/refresh
```

📖 **상세 문서**: [KG AI Assistant](../ai-assistant/ai-assistant.md)

### 5. Filter API (SPARQL 호환)

쿼리에 SPARQL 스타일 필터를 적용할 수 있습니다.

#### 5.1 Legacy 필터 (변수 기반)

```json
{
  "select": ["?account", "?amount"],
  "where": [...],
  "filter": {
    "?amount": {"gte": "1000000"},
    "?tags": {"contains": "CEX"}
  }
}
```

**지원 연산자**: `eq`, `ne`, `gt`, `gte`, `lt`, `lte`, `contains`, `startsWith`, `endsWith`

#### 5.2 SPARQL 표현식 필터 (신규)

```json
{
  "select": ["?account", "?amount"],
  "where": [...],
  "filter": {
    "_expressions": [
      "?amount > 1000000",
      "CONTAINS(?tag, 'CEX')",
      "BOUND(?label)",
      "!(?type = 'MIXER')"
    ]
  }
}
```

**지원 표현식**:
- **비교**: `?a > 100`, `?a != ?b`, `?a = 'value'`
- **함수**: `CONTAINS(?x, 'str')`, `BOUND(?x)`, `REGEX(?x, 'pattern')`
- **논리**: `A && B`, `A || B`, `!A`
- **괄호**: `(A && B) || C`

#### 5.3 Hybrid 모드

Legacy + Expression 혼합 사용 가능:

```json
{
  "filter": {
    "?type": {"eq": "CEX"},
    "_expressions": ["?amount > 1000000", "BOUND(?label)"]
  }
}
```

📖 **상세 문서**: [Query Language - Filter](../architecture/query-language.md#filter-시스템)

## 쿼리 예시

### 예시 1: Service Member Transfers

**목적**: 특정 서비스(거래소) 회원들의 블록체인 거래 조회

```bash
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?service", "?user", "?account", "?transfer"],
    "where": [
      {
        "subject": "?service",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/Service"
      },
      {
        "subject": "?user",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/ServiceUser"
      },
      {
        "subject": "?user",
        "predicate": "schema:memberOf",
        "object": "?service"
      },
      {
        "subject": "?user",
        "predicate": "clair:hasBlockchainAccount",
        "object": "?account"
      },
      {
        "subject": "?transfer",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/BlockchainTransferAction"
      },
      {
        "subject": "?transfer",
        "predicate": "sender.sameAs",
        "object": "?account"
      }
    ],
    "limit": 10
  }' | python3 -m json.tool
```

### 예시 2: Regional User Transfers

**목적**: 특정 지역 거주 사용자들의 거래 패턴 분석

```bash
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?place", "?user", "?userName", "?account", "?transfer"],
    "where": [
      {
        "subject": "?place",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/Place"
      },
      {
        "subject": "?user",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/ServiceUser"
      },
      {
        "subject": "?user",
        "predicate": "schema:name",
        "object": "?userName"
      },
      {
        "subject": "?user",
        "predicate": "schema:homeLocation",
        "object": "?place"
      },
      {
        "subject": "?user",
        "predicate": "clair:hasBlockchainAccount",
        "object": "?account"
      },
      {
        "subject": "?transfer",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/BlockchainTransferAction"
      },
      {
        "subject": "?transfer",
        "predicate": "sender.sameAs",
        "object": "?account"
      }
    ],
    "limit": 10
  }' | python3 -m json.tool
```

### 예시 3: Wash Trading Detection

**목적**: 자전거래 탐지 (동일 사용자 소유 계정 간 순환 거래)

```bash
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?user", "?userName", "?account1", "?account2", "?transfer1", "?transfer2"],
    "where": [
      {
        "subject": "?user",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/ServiceUser"
      },
      {
        "subject": "?user",
        "predicate": "schema:name",
        "object": "?userName"
      },
      {
        "subject": "?user",
        "predicate": "clair:hasBlockchainAccount",
        "object": "?account1"
      },
      {
        "subject": "?user",
        "predicate": "clair:hasBlockchainAccount",
        "object": "?account2"
      },
      {
        "subject": "?transfer1",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/BlockchainTransferAction"
      },
      {
        "subject": "?transfer1",
        "predicate": "sender.sameAs",
        "object": "?account1"
      },
      {
        "subject": "?transfer1",
        "predicate": "recipient.sameAs",
        "object": "?account2"
      },
      {
        "subject": "?transfer2",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/BlockchainTransferAction"
      },
      {
        "subject": "?transfer2",
        "predicate": "sender.sameAs",
        "object": "?account2"
      },
      {
        "subject": "?transfer2",
        "predicate": "recipient.sameAs",
        "object": "?account1"
      }
    ],
    "filter": {
      "?account1": { "ne": "?account2" },
      "?transfer1": { "ne": "?transfer2" }
    },
    "limit": 50
  }' | python3 -m json.tool
```

### 예시 4: Simple User Query

**목적**: 기본 ServiceUser 조회

```bash
curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d '{
    "select": ["?user", "?name"],
    "where": [
      {
        "subject": "?user",
        "predicate": "rdf:type",
        "object": "https://clairx.ai/ServiceUser"
      },
      {
        "subject": "?user",
        "predicate": "schema:name",
        "object": "?name"
      }
    ],
    "limit": 100
  }' | python3 -m json.tool
```

## Query Design Guidelines

### ⚠️ Critical: Include Entity IDs in Select

**문제점**: Select clause에 literal values만 포함하면 그래프가 disconnected nodes만 표시됩니다.

**잘못된 예제** (❌):
```json
{
  "select": ["?senderName", "?recipientName", "?transactionId"],
  "where": [
    {"subject": "?senderUser", "predicate": "schema:name", "object": "?senderName"},
    {"subject": "?recipientUser", "predicate": "schema:name", "object": "?recipientName"},
    {"subject": "?transfer", "predicate": "transactionId", "object": "?transactionId"}
  ]
}
```

**결과**: Disconnected literal nodes (그래프 연결 불가)
```
- "최영자" (disconnected)
- "김태양" (disconnected)
- "0x0236aca..." (disconnected)
```

**올바른 예제** (✅):
```json
{
  "select": [
    "?senderName", "?recipientName", "?transactionId",  // Literals for display
    "?senderUser", "?recipientUser", "?transfer",        // Entity IDs ⭐
    "?senderAccount", "?recipientAccount"                // Entity IDs for connections ⭐
  ],
  "where": [
    {"subject": "?senderUser", "predicate": "schema:name", "object": "?senderName"},
    {"subject": "?recipientUser", "predicate": "schema:name", "object": "?recipientName"},
    {"subject": "?transfer", "predicate": "transactionId", "object": "?transactionId"},
    {"subject": "?senderUser", "predicate": "clair:hasBlockchainAccount", "object": "?senderAccount"},
    {"subject": "?recipientUser", "predicate": "clair:hasBlockchainAccount", "object": "?recipientAccount"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?senderAccount"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?recipientAccount"}
  ]
}
```

**결과**: Connected Entity graph
```
ServiceUser (최영자) --[hasBlockchainAccount]--> BlockchainAccount
                                                      ↑
                                                 [sender.sameAs]
                                                      |
                                              TransferAction
                                                      |
                                               [recipient.sameAs]
                                                      ↓
BlockchainAccount <--[hasBlockchainAccount]-- ServiceUser (김태양)
```

**핵심 원칙**:
- **항상 포함**: Entity ID variables (예: `?user`, `?account`, `?transfer`)
- **선택 포함**: Literal values (예: names, addresses, timestamps) - 표시용
- **연결 방법**: Entity IDs + sameAs relationships

📖 **상세 가이드**: [Query Best Practices](./query-best-practices.md)

## 쿼리 최적화

### Query Optimizer 동작 방식

Knowledge Graph API는 **SimpleQueryOptimizer**를 사용하여 쿼리를 최적화합니다.

**최적화 전략**:
1. 변수가 처음 등장하는 순서 유지 (의존성 보장)
2. 이미 바인딩된 변수를 사용하는 JOIN 패턴 우선 실행
3. Selectivity 기반 재정렬

**Selectivity 순위** (낮을수록 먼저 실행):
- `-2`: 양방향 바인딩 (Subject와 Object 모두 이미 바인딩)
- `-1`: Subject 바인딩 JOIN (이미 바인딩된 Subject 좁히기)
- `0`: HIGH_SELECTIVITY + Object 바인딩 (sender.sameAs 등)
- `1`: rdf:type + 고정값 object
- `3`: HIGH_SELECTIVITY predicates
- `10`: Cartesian Product (둘 다 새로운 변수)

**로그 확인**:
```bash
tail -100 /tmp/kg-api.log | grep -E "(선택된 패턴|쿼리 최적화)"
```

## 데이터 모델

### Entity Types (rdf:type)

- `https://clairx.ai/Service` - 거래소/서비스
- `https://clairx.ai/ServiceUser` - 서비스 회원
- `https://clairx.ai/Place` - 지역/장소
- `https://clairx.ai/Organization` - 조직/회사
- `https://clairx.ai/BlockchainAccount` - 블록체인 계정
- `https://clairx.ai/BlockchainTransferAction` - 전송 트랜잭션
- `https://clairx.ai/BlockchainTradeAction` - DEX 스왑
- `https://clairx.ai/BlockchainBridgeDepositAction` - 브리지 입금

### Common Predicates

**Identity & Relationships**:
- `schema:name` - 이름
- `schema:memberOf` - 소속 서비스
- `schema:homeLocation` - 거주 지역
- `schema:worksFor` - 소속 회사
- `clair:hasBlockchainAccount` - 소유 블록체인 계정

**Transaction Predicates**:
- `sender.sameAs` - 송신자 계정 (URI)
- `recipient.sameAs` - 수신자 계정 (URI)
- `sender.accountAddress` - 송신자 주소 (String)
- `recipient.accountAddress` - 수신자 주소 (String)
- `transactionId` - 트랜잭션 해시
- `blockNumber` - 블록 번호
- `blockTimestamp` - 블록 타임스탬프

**Asset Predicates**:
- `sentAmount.value` - 송신 금액
- `sentAmount.asset.symbol` - 토큰 심볼 (ETH, USDT 등)
- `receivedAmount.value` - 수신 금액
- `receivedAmount.asset.symbol` - 수신 토큰 심볼

## 프론트엔드 (Query Builder UI)

### 접속

```
http://localhost:8003
```

### 주요 기능

1. **Compliance Scenarios** (사전 정의된 쿼리):
   - 🏦 Service Member Transfers
   - 📍 Regional User Transfers
   - 🔄 Wash Trading
   - 📊 Insider Trading

2. **KYC & Identity**:
   - 👥 Service Members
   - 🔗 + Blockchain Accounts

3. **Transfer Analysis**:
   - 💸 Transfer Details
   - 🪙 USDT Token Transfers

4. **Advanced Patterns**:
   - 📊 Account Activity
   - 🌉 Cross-Chain Bridges
   - 🔄 DEX Swaps

5. **Query History**: 최근 실행한 쿼리 자동 저장 및 재사용

## 트러블슈팅

### 1. 쿼리가 0개 결과 반환

**증상**: JOIN 쿼리 실행 시 빈 결과 반환

**원인**: Query Optimizer가 rdf:type 패턴을 먼저 실행하여 독립적인 첫 N개 조회

**해결**: SimpleQueryOptimizer.kt 수정 완료 (2025-10-28)
- 이미 바인딩된 변수를 사용하는 JOIN 패턴 우선 실행
- Selectivity 점수: `-2`, `-1` 추가

**확인**:
```bash
# 로그에서 최적화 순서 확인
tail -100 /tmp/kg-api.log | grep "선택된 패턴"
```

### 2. Elasticsearch 연결 실패

**증상**: 서버 시작 실패 또는 쿼리 타임아웃

**확인**:
```bash
# ES 연결 확인
curl -k -u elastic:elastic https://localhost:9200/_cluster/health

# KG API 서버 상태 확인
curl -s http://localhost:8003/management/health

# KG API 로그 확인
tail -50 /tmp/kg-api.log | grep -i "elasticsearch"
```

**해결**: `application-local-local.yml`에서 ES 연결 정보 확인

### 3. 데이터가 조회되지 않음

**증상**: ServiceUser나 Service 엔티티가 조회되지 않음

**원인**: Elasticsearch 인덱스 또는 alias 미설정

**확인**:
```bash
# blockchain_documents alias 확인
curl -k -u elastic:elastic https://localhost:9200/_cat/aliases/blockchain_documents
```

**해결**: alias 설정 스크립트 실행
```bash
python scripts/elasticsearch/setup_local_es_aliases.py
```

## 관련 문서

- [SPARQL Query Debugging](./sparql-query-debugging-join-test.md) - JOIN 쿼리 문제 해결
- [Local ES Data Setup Guide](../../storage/elasticsearch/local-es-data-setup-guide.md) - 로컬 ES 데이터 설정
- [Ontology Model](../../domain/ontology/ontology-model.md) - 데이터 모델 상세
- [Index Strategy](../../storage/elasticsearch/elasticsearch.md) - ES 인덱스 전략

## 자동화 테스트 프레임워크

SPARQL-like 쿼리 엔진 검증을 위한 자동화 테스트 프레임워크입니다.

📖 **상세 문서**: [scripts/kg-sparql-tests/README.md](../../../scripts/kg-sparql-tests/kg-sparql-tests.md)

### 빠른 시작

```bash
cd scripts/kg-sparql-tests

# 전체 테스트
python3 run_tests.py --verbose

# 카테고리별 테스트
python3 run_tests.py --category 01_basic      # 기본 쿼리
python3 run_tests.py --category 02_filter     # 필터 연산자
python3 run_tests.py --category 03_join_hop   # JOIN/Multi-hop
python3 run_tests.py --category 06_discovery_api  # Discovery API
```

### 테스트 카테고리

| 카테고리 | 설명 | 예시 |
|----------|------|------|
| `01_basic` | 기본 엔티티 쿼리 | BlockchainAccount, TransferAction |
| `02_filter` | 필터 연산자 | eq, contains, startsWith |
| `03_join_hop` | JOIN/Multi-hop | Tag→Account, 3-hop, 5-hop |
| `04_performance` | 성능 벤치마크 | 대용량 결과, 복잡 필터 |
| `05_edge_cases` | 엣지 케이스 | 빈 결과, 특수문자 |
| `06_discovery_api` | Discovery API | Types, Predicates, Stats |

### 테스트 케이스 추가

`test_cases/{category}/` 폴더에 JSON 파일 추가:

```json
{
  "name": "테스트 이름",
  "description": "설명",
  "query": {
    "select": ["?var1"],
    "where": [{"subject": "?e", "predicate": "rdf:type", "object": "EntityType"}],
    "limit": 10
  },
  "expected": {
    "min_bindings": 1,
    "max_duration_ms": 5000
  }
}
```

### 리포트 생성

```bash
# JSON 리포트
python3 run_tests.py --report json

# HTML 리포트
python3 run_tests.py --report html
```

---

## 개발자 참고

### 쿼리 로그 레벨

```yaml
# application-local-local.yml
logging:
  level:
    io.lambda256.clair.knowledgegraph.api.api.ontology.service: DEBUG
```

### 로그 확인 명령어

```bash
# 전체 로그
tail -f /tmp/kg-api.log

# 쿼리 최적화 로그만
tail -f /tmp/kg-api.log | grep "SimpleQueryOptimizer"

# 실행 시간 로그
tail -f /tmp/kg-api.log | grep "executionTime"

# 에러 로그만
tail -f /tmp/kg-api.log | grep -i "error\|exception"
```

### 성능 모니터링

```bash
# Health check with timing
time curl -s http://localhost:8003/actuator/health

# Query execution with timing
time curl -X POST 'http://localhost:8003/api/v1/knowledge-graph/ontology/query' \
  -H 'Content-Type: application/json' \
  -d @query.json
```
