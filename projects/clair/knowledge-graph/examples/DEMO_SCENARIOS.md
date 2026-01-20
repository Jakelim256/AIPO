---
title: Knowledge Graph API Demo Scenarios
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/knowledge-graph"
---
# Knowledge Graph API 시연 시나리오 가이드

## TL;DR

블록체인 + KYC 데이터 통합 조회로 컴플라이언스 패턴 탐지 (Wash Trading, Insider Trading, Cross-chain Bridge).

- **5가지 시나리오**: Wash Trading, Insider Trading, Regional Patterns, Complex Patterns, Cross-chain Bridge
- **데이터**: 500명 ServiceUser + 1000개 BlockchainAccount + Bridge Actions
- **핵심**: URI 직접 매칭 (`sender.sameAs`) + Entity ID에서 네트워크 정보 추출

⏱️ Reading time: ~25 minutes

---

## 개요

Knowledge Graph API를 사용한 자전거래 및 내부자 거래 탐지 시나리오입니다.
실제 블록체인 TransferAction 데이터와 KYC ServiceUser 데이터를 연결하여 의심 패턴을 탐지합니다.

## 데이터 구조

### 1. 생성된 KYC 엔티티 (총 517개)

| 엔티티 타입 | 개수 | 설명 |
|-------------|------|------|
| **ServiceUser** | 500명 | Upbit 300명, Bithumb 200명 |
| **Place** | 10개 | 서울 주요 구 (강남, 강동, 마포 등) |
| **Organization** | 5개 | 테크코프, 금융그룹, 디자인스튜디오 등 |
| **Service** | 2개 | Upbit, Bithumb |

### 2. BlockchainAccount 연결

- Local ES의 `ethereum_mainnet_blockchain_account_sample`에서 1000개 추출
- 각 ServiceUser당 1~3개의 BlockchainAccount 랜덤 배정
- `clair:hasBlockchainAccount` predicate로 연결

### 3. 데이터 관계도

```
ServiceUser (김민수)
  ├─ schema:memberOf → Service (Upbit)
  ├─ schema:worksFor → Organization (테크코프)
  ├─ schema:homeLocation → Place (강남구)
  └─ clair:hasBlockchainAccount → BlockchainAccount (0x1234...)
       └─ 연결됨 → BlockchainTransferAction (실제 송금 내역)
```

---

## 시연 시나리오

### 시나리오 1: 자전거래 탐지 (Wash Trading)

**목적**: 동일 거래소 회원 간의 순환 거래 패턴 탐지

**패턴**: A → B → C → A 형태의 자금 흐름

**API 요청 예시**:

```json
{
  "select": [
    "?senderUser",      // ⭐ Entity ID for graph node
    "?senderName",      // Literal for display
    "?recipientUser",   // ⭐ Entity ID for graph node
    "?recipientName",   // Literal for display
    "?transfer"         // ⭐ Entity ID for graph connection
  ],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?senderUser",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/ServiceUser"
    },
    {
      "subject": "?senderUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?senderAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.sameAs",
      "object": "?senderAccount"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:memberOf",
      "object": "https://clairx.ai/Service/upbit"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:name",
      "object": "?senderName"
    },
    {
      "subject": "?recipientUser",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/ServiceUser"
    },
    {
      "subject": "?recipientUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?recipientAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.sameAs",
      "object": "?recipientAccount"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:memberOf",
      "object": "https://clairx.ai/Service/upbit"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:name",
      "object": "?recipientName"
    }
  ]
}
```

**⚠️ 중요**: Select clause에 Entity ID variables (`?senderUser`, `?recipientUser`, `?transfer`)를 반드시 포함해야 그래프가 제대로 연결됩니다. Literal values (`?senderName`, `?recipientName`)만 select하면 disconnected nodes만 표시됩니다.

📖 **상세 설명**: [Query Best Practices](./query-best-practices.md)

**예상 결과**:

```json
{
  "results": {
    "bindings": [
      {
        "senderName": "김민수",
        "recipientName": "이지영",
        "senderAddr": "0x1234567890abcdef...",
        "recipientAddr": "0xfedcba0987654321...",
        "transfer": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1"
      },
      {
        "senderName": "이지영",
        "recipientName": "박준영",
        "senderAddr": "0xfedcba0987654321...",
        "recipientAddr": "0x9876543210abcdef...",
        "transfer": "https://clairx.ai/BlockchainTransferAction/evm.1/0xdef0.../0/-1"
      }
    ],
    "count": 15
  },
  "graph": {
    "nodes": [
      {"id": "?senderUser", "type": "ServiceUser", "name": "김민수"},
      {"id": "?recipientUser", "type": "ServiceUser", "name": "이지영"},
      {"id": "?transfer", "type": "TransferAction"}
    ],
    "edges": [
      {"from": "?senderUser", "to": "?transfer", "label": "sent"},
      {"from": "?transfer", "to": "?recipientUser", "label": "received"}
    ]
  }
}
```

**탐지 의미**:

- 동일 거래소(Upbit) 회원끼리만 거래
- 가격 조작 또는 거래량 부풀리기 의심
- 순환 거래 패턴 분석 필요

---

### 시나리오 2: 내부자 거래 탐지 (Insider Trading)

**목적**: 같은 회사에 다니는 사람들 간의 송금 패턴 탐지

**패턴**: Organization을 통해 연결된 사용자 간 거래

**API 요청 예시**:

```json
{
  "select": [
    "?senderUser",
    "?senderName",
    "?recipientUser",
    "?recipientName",
    "?orgName",
    "?transfer"
  ],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?senderUser",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/ServiceUser"
    },
    {
      "subject": "?senderUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?senderAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.sameAs",
      "object": "?senderAccount"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:worksFor",
      "object": "?org"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:name",
      "object": "?senderName"
    },
    {
      "subject": "?recipientUser",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/ServiceUser"
    },
    {
      "subject": "?recipientUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?recipientAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.sameAs",
      "object": "?recipientAccount"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:worksFor",
      "object": "?org"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:name",
      "object": "?recipientName"
    },
    {
      "subject": "?org",
      "predicate": "schema:name",
      "object": "?orgName"
    }
  ]
}
```

**예상 결과**:

```json
{
  "results": {
    "bindings": [
      {
        "senderName": "김민수",
        "recipientName": "박준영",
        "orgName": "테크코프 주식회사",
        "senderAddr": "0x1234...",
        "recipientAddr": "0x5678...",
        "transfer": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1"
      },
      {
        "senderName": "이지영",
        "recipientName": "최동현",
        "orgName": "금융그룹 주식회사",
        "senderAddr": "0x9abc...",
        "recipientAddr": "0xdef0...",
        "transfer": "https://clairx.ai/BlockchainTransferAction/evm.1/0x1234.../0/-1"
      }
    ],
    "count": 8
  },
  "graph": {
    "nodes": [
      {"id": "?org", "type": "Organization", "name": "테크코프 주식회사"},
      {"id": "?senderUser", "type": "ServiceUser", "name": "김민수"},
      {"id": "?recipientUser", "type": "ServiceUser", "name": "박준영"}
    ],
    "edges": [
      {"from": "?senderUser", "to": "?org", "label": "worksFor"},
      {"from": "?recipientUser", "to": "?org", "label": "worksFor"},
      {"from": "?senderUser", "to": "?recipientUser", "label": "transferred"}
    ]
  }
}
```

**탐지 의미**:

- 같은 회사 동료 간 빈번한 송금
- 내부 정보 공유 가능성
- 이해 상충 위험 (Conflict of Interest)

---

### 시나리오 3: 지역 기반 의심 패턴 탐지

**목적**: 같은 지역에 사는 사람들 간의 송금 패턴 탐지

**패턴**: Place를 통해 연결된 사용자 간 거래

**API 요청 예시**:

```json
{
  "select": [
    "?senderUser",
    "?senderName",
    "?recipientUser",
    "?recipientName",
    "?locationName",
    "?transfer"
  ],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?senderUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?senderAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.sameAs",
      "object": "?senderAccount"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:homeLocation",
      "object": "?location"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:name",
      "object": "?senderName"
    },
    {
      "subject": "?recipientUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?recipientAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.sameAs",
      "object": "?recipientAccount"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:homeLocation",
      "object": "?location"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:name",
      "object": "?recipientName"
    },
    {
      "subject": "?location",
      "predicate": "schema:name",
      "object": "?locationName"
    }
  ]
}
```

**예상 결과**:

```json
{
  "results": {
    "bindings": [
      {
        "senderName": "김민수",
        "recipientName": "이지영",
        "locationName": "서울시 강남구",
        "transfer": "..."
      },
      {
        "senderName": "박준영",
        "recipientName": "최동현",
        "locationName": "서울시 강남구",
        "transfer": "..."
      }
    ],
    "count": 12
  }
}
```

**탐지 의미**:

- 지역 기반 자금 세탁 네트워크 의심
- 오프라인 연결 고리 가능성
- 지역 범죄 조직 연계 가능성

---

### 시나리오 4: 복합 패턴 - 같은 회사 + 같은 거래소

**목적**: 내부자 거래 + 자전거래 복합 패턴 탐지

**패턴**: 같은 회사에 다니면서 같은 거래소를 사용하는 사람들

**API 요청 예시**:

```json
{
  "select": [
    "?senderUser",
    "?senderName",
    "?recipientUser",
    "?recipientName",
    "?orgName",
    "?transfer"
  ],
  "where": [
    {
      "subject": "?transfer",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainTransferAction"
    },
    {
      "subject": "?senderUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?senderAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "sender.sameAs",
      "object": "?senderAccount"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:worksFor",
      "object": "?org"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:memberOf",
      "object": "https://clairx.ai/Service/upbit"
    },
    {
      "subject": "?senderUser",
      "predicate": "schema:name",
      "object": "?senderName"
    },
    {
      "subject": "?recipientUser",
      "predicate": "clair:hasBlockchainAccount",
      "object": "?recipientAccount"
    },
    {
      "subject": "?transfer",
      "predicate": "recipient.sameAs",
      "object": "?recipientAccount"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:worksFor",
      "object": "?org"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:memberOf",
      "object": "https://clairx.ai/Service/upbit"
    },
    {
      "subject": "?recipientUser",
      "predicate": "schema:name",
      "object": "?recipientName"
    },
    {
      "subject": "?org",
      "predicate": "schema:name",
      "object": "?orgName"
    }
  ]
}
```

**탐지 의미**:

- 고위험 복합 패턴
- 조직적 시장 조작 가능성
- 집중 모니터링 필요

---

### 시나리오 5: 크로스체인 브릿지 거래 탐지 (Ethereum ↔ Tron)

**목적**: 블록체인 간 자금 이동 패턴 추적

**패턴**: BlockchainBridgeDepositAction을 통한 크로스체인 전송

**API 요청 예시**:

```json
{
  "select": ["?bridge", "?sender", "?recipient", "?value", "?txId"],
  "where": [
    {
      "subject": "?bridge",
      "predicate": "rdf:type",
      "object": "https://clairx.ai/BlockchainBridgeDepositAction"
    },
    {
      "subject": "?bridge",
      "predicate": "sender.sameAs",
      "object": "?sender"
    },
    {
      "subject": "?bridge",
      "predicate": "recipient.sameAs",
      "object": "?recipient"
    },
    {
      "subject": "?bridge",
      "predicate": "sentAmount.value",
      "object": "?value"
    },
    {
      "subject": "?bridge",
      "predicate": "transactionId",
      "object": "?txId"
    }
  ],
  "filter": null,
  "limit": 100,
  "allVariables": ["?bridge", "?sender", "?recipient", "?value", "?txId"]
}
```

**예상 결과**:

```json
{
  "results": {
    "bindings": [
      {
        "bridge": "https://clairx.ai/BlockchainBridgeDepositAction/evm.728126428/4143db4421d5dd6c.../−1/0",
        "sender": "https://clairx.ai/BlockchainAccount/evm.728126428/TS5nGCRgEarDN552UrP7kKfJwB2PfWNWsd",
        "recipient": "https://clairx.ai/BlockchainAccount/evm.1/0x3e656b1095c0b76a64eab6767d9975e1f3f0e720",
        "value": "2590444885",
        "txId": "4143db4421d5dd6cf106588981e592452f23d04a1ddd6a48e14f1bca2711be37"
      }
    ]
  }
}
```

**네트워크 식별 방법**:

Entity ID에서 네트워크 정보 추출:
- Ethereum: `evm.1`
- Tron: `evm.728126428`
- Polygon: `evm.137`

**⚠️ 중요 노트**:
- 현재 샘플 데이터에는 `network` / `recipient.network` predicate가 없습니다
- 대신 Entity ID 문자열에서 네트워크 정보를 추출해야 합니다
- 클라이언트 측에서 필터링: `sender.value`와 `recipient.value`에서 네트워크 ID 파싱
- **필터 연산자 제한**: `contains` 연산자는 지원되지 않으므로 Entity ID 기반 필터링 불가능
  - ✅ 지원: `eq`, `ne`, `gte`, `lte` 연산자만 사용 가능
  - ❌ 불가: `contains`, `startsWith`, `regex` 등 패턴 매칭

**탐지 의미**:

- 자금 세탁 경로 추적
- 크로스체인 믹싱 탐지
- 관할권 회피 패턴 식별

---

## API 사용법

### 1. 서버 실행

```bash
# Knowledge Graph API 시작 (port 8003)
./gradlew :apps:knowledge-graph:api:bootRun --args='--spring.profiles.active=local-prd'
```

### 2. 쿼리 실행

```bash
curl -X POST http://localhost:8003/api/v1/knowledge-graph/ontology/query \
  -H "Content-Type: application/json" \
  -d @scenario1_wash_trading.json
```

### 3. 결과 분석

응답에는 두 가지 형태의 데이터가 포함됩니다:

1. **results.bindings**: 변수 바인딩 결과 (테이블 형태)
2. **graph**: 노드와 엣지로 표현된 그래프 (시각화용)

---

## 시연 준비사항

### 1. 데이터 생성

```bash
# KYC 샘플 데이터 생성 (517개 엔티티)
python scripts/es-data-copy/generate_kyc_data.py

# Elasticsearch alias 설정
curl -k -u elastic:elastic -X POST "https://localhost:9200/_aliases" \
  -H 'Content-Type: application/json' \
  -d '{
    "actions": [
      {"add": {"index": "kyc_identity_sample", "alias": "blockchain_documents"}}
    ]
  }'
```

### 2. 데이터 확인

```bash
# KYC 데이터 확인
ES_URL="https://localhost:9200" ES_USER="elastic" ES_PASS="elastic" \
  python scripts/es-query-tool/es_http_client.py count "kyc_identity_sample"

# Upbit 사용자 조회
ES_URL="https://localhost:9200" ES_USER="elastic" ES_PASS="elastic" \
  python scripts/es-query-tool/es_http_client.py search "kyc_identity_sample" -s 10
```

### 3. 환경 변수 설정

Knowledge Graph API가 Local ES를 사용하도록 설정이 필요합니다:

- **현재**: PRD ES (접속 정보는 팀 내부에서 공유) - KYC 데이터 없음
- **필요**: Local ES (localhost:9200) - KYC 데이터 있음

`application-local-local.yml` 생성 필요:

```yaml
app:
  clair:
    server:
      elasticsearch:
        url: "localhost:9200"
        username: elastic
        password: elastic
        https-enabled: true
```

---

## 확장 가능성

### 1. 추가 시나리오

- **Multi-hop 거래 추적**: A → B → C → D (3단계 이상)
- **시간 기반 패턴**: 특정 시간대 집중 거래
- **금액 기반 필터링**: 의심스러운 고액 거래
- **Cross-chain 패턴**: 여러 블록체인에 걸친 거래

### 2. 머신러닝 통합

- 그래프 임베딩 (Graph Embedding)
- 이상 탐지 (Anomaly Detection)
- 클러스터링 (Community Detection)
- 예측 모델 (Risk Scoring)

### 3. 실시간 모니터링

- 스트리밍 데이터 처리
- 실시간 알림 시스템
- 대시보드 시각화
- 자동 리포트 생성

---

## 시연 시 강조 포인트

### 1. **유연한 쿼리 언어**
- SPARQL-like 문법으로 복잡한 관계 표현
- 변수 바인딩으로 다양한 패턴 탐색
- 실시간 쿼리 조합 가능

### 2. **실제 데이터 연결**
- 블록체인 트랜잭션 + KYC 정보 통합
- 500명의 실제 사용자 프로필
- 1000개 이상의 BlockchainAccount 연결

### 3. **확장 가능한 아키텍처**
- Elasticsearch 기반 스케일러블 저장소
- Reactive Spring WebFlux 비동기 처리
- 캐싱으로 성능 최적화

### 4. **규제 준수**
- KYC (Know Your Customer) 데이터 통합
- AML (Anti-Money Laundering) 패턴 탐지
- CTF (Counter-Terrorist Financing) 모니터링

---

## 문제 해결 가이드

### Q1. 쿼리 결과가 0개 나옵니다

**원인**: KG API가 PRD ES를 보고 있어서 Local ES의 KYC 데이터를 못 찾음

**해결책**:
```bash
# application-local-local.yml 생성 후
./gradlew :apps:knowledge-graph:api:bootRun --args='--spring.profiles.active=local-local'
```

### Q2. Entity not found 에러

**원인**: 인덱스 alias 설정이 안 됨

**해결책**:
```bash
curl -k -u elastic:elastic -X POST "https://localhost:9200/_aliases" \
  -H 'Content-Type: application/json' \
  -d '{
    "actions": [
      {"add": {"index": "kyc_identity_sample", "alias": "blockchain_documents"}}
    ]
  }'
```

### Q3. 쿼리 실행 시간이 너무 깁니다

**원인**: 대량 데이터 조인

**해결책**:
- `limit` 파라미터 추가
- 더 구체적인 필터 조건 추가
- 인덱스 최적화 (Refresh interval 조정)

---

## 참고 자료

- [Knowledge Graph README](../knowledge-graph.md)
- [Query Best Practices](../guides/query-best-practices.md)
- [Data Environment Setup](../guides/data-environment-setup.md)
- [API Endpoints & Testing Guide](../guides/kg-api-endpoints-and-testing.md)
- [Clair Ontology 모델](../../domain/ontology-model.md)
- [Entity ID 시스템](../../domain/entity-id-system.md)
