---
title: Knowledge Graph Query Best Practices
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/knowledge-graph"
---
# Knowledge Graph Query Best Practices

## TL;DR

SPARQL-like 쿼리 작성 시 Entity ID variables를 select clause에 반드시 포함해야 그래프가 연결됩니다.

- **핵심 원칙**: Entity IDs (필수) + Literal values (선택)
- **주요 함정**: Literals만 select하면 disconnected nodes만 반환
- **연결 방법**: sameAs relationships로 Entity 간 연결

⏱️ Reading time: ~12 minutes

---

이 문서는 Knowledge Graph SPARQL-like 쿼리를 올바르게 작성하는 방법을 설명합니다.

## 핵심 개념: Entity ID vs Literal Values

Knowledge Graph의 그래프 구조는 **Entity ID**로 연결됩니다. Literal 값(문자열, 숫자)만 select하면 의미 없는 disconnected 노드들만 반환됩니다.

### ❌ 잘못된 예제: Literal Values만 Select

```json
{
  "select": ["?senderName", "?recipientName", "?senderAddress", "?recipientAddress"],
  "where": [
    {"subject": "?senderUser", "predicate": "schema:name", "object": "?senderName"},
    {"subject": "?recipientUser", "predicate": "schema:name", "object": "?recipientName"},
    {"subject": "?transfer", "predicate": "sender.accountAddress", "object": "?senderAddress"},
    {"subject": "?transfer", "predicate": "recipient.accountAddress", "object": "?recipientAddress"}
  ]
}
```

**결과 그래프**:
```
"최영자" (disconnected literal node)
"김태양" (disconnected literal node)
"0x68d3a973..." (disconnected literal node)
"0xaaee1a97..." (disconnected literal node)
```

**문제**: Entity 간 연결 정보가 없어 그래프 시각화가 불가능합니다.

### ✅ 올바른 예제: Entity IDs + Literal Values

```json
{
  "select": [
    "?senderName", "?recipientName",        // Literals for display
    "?senderUser", "?recipientUser",        // Entity IDs for graph nodes ⭐
    "?senderAccount", "?recipientAccount",  // Entity IDs for graph connections ⭐
    "?transfer"                             // Entity ID for action node ⭐
  ],
  "where": [
    {"subject": "?senderUser", "predicate": "schema:name", "object": "?senderName"},
    {"subject": "?recipientUser", "predicate": "schema:name", "object": "?recipientName"},
    {"subject": "?senderUser", "predicate": "clair:hasBlockchainAccount", "object": "?senderAccount"},
    {"subject": "?recipientUser", "predicate": "clair:hasBlockchainAccount", "object": "?recipientAccount"},
    {"subject": "?transfer", "predicate": "rdf:type", "object": "https://clairx.ai/BlockchainTransferAction"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?senderAccount"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?recipientAccount"}
  ]
}
```

**결과 그래프**:
```
ServiceUser/upbit_user_051 (최영자)
    ↓ [clair:hasBlockchainAccount]
BlockchainAccount/evm.1/0x68d3a973...
    ↑ [sender.sameAs]
BlockchainTransferAction/evm.1/0x0236aca...
    ↓ [recipient.sameAs]
BlockchainAccount/evm.1/0xaaee1a97...
    ↑ [clair:hasBlockchainAccount]
ServiceUser/upbit_user_052 (김태양)
```

**장점**:
- Entity IDs로 노드 생성
- sameAs relationships로 엣지 생성
- Literal values는 노드의 속성으로 표시

## Select Clause 설계 원칙

### 1. Entity ID는 필수, Literal은 선택

**Rule of Thumb**:
- **항상 포함**: Entity ID variables (예: `?user`, `?account`, `?transfer`)
- **선택 포함**: Literal values (예: `?name`, `?address`, `?timestamp`)

**이유**:
- Entity IDs → Graph nodes & edges
- Literals → Display information only

### 2. sameAs Relationships의 이해

**sameAs predicates**는 서로 다른 Entity Type을 연결하는 핵심입니다.

**주요 sameAs predicates**:
- `sender.sameAs`: TransferAction → BlockchainAccount (송신자)
- `recipient.sameAs`: TransferAction → BlockchainAccount (수신자)
- `clair:hasBlockchainAccount`: ServiceUser → BlockchainAccount

**예제: ServiceUser → BlockchainAccount → TransferAction 연결**

```json
{
  "where": [
    // ServiceUser → BlockchainAccount
    {"subject": "?user", "predicate": "clair:hasBlockchainAccount", "object": "?account"},

    // BlockchainTransferAction → BlockchainAccount (via sameAs)
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account"}
  ]
}
```

이렇게 하면 `?user` → `?account` → `?transfer` 경로가 생성됩니다.

### 3. 단계별 Query 구성

**Step 1: Entity Types 정의**
```json
{
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?transfer", "predicate": "rdf:type", "object": "https://clairx.ai/BlockchainTransferAction"}
  ]
}
```

**Step 2: Entity IDs 연결**
```json
{
  "where": [
    {"subject": "?user", "predicate": "clair:hasBlockchainAccount", "object": "?account"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account"}
  ]
}
```

**Step 3: Literal Values 추가**
```json
{
  "where": [
    {"subject": "?user", "predicate": "schema:name", "object": "?userName"},
    {"subject": "?transfer", "predicate": "transactionId", "object": "?txHash"}
  ]
}
```

**Step 4: Select에 Entity IDs 포함**
```json
{
  "select": [
    "?user", "?account", "?transfer",  // Entity IDs ⭐
    "?userName", "?txHash"              // Literals
  ]
}
```

## 일반적인 Query Patterns

### Pattern 1: User-to-User Transactions (Wash Trading Detection)

**목적**: 같은 서비스(거래소) 회원 간 거래 탐지

```json
{
  "select": [
    "?senderUser", "?recipientUser",           // Entity IDs
    "?senderAccount", "?recipientAccount",     // Entity IDs
    "?transfer",                               // Entity ID
    "?senderName", "?recipientName",           // Literals
    "?transactionId", "?blockTimestamp"        // Literals
  ],
  "where": [
    // Sender User
    {"subject": "?senderUser", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?senderUser", "predicate": "schema:name", "object": "?senderName"},
    {"subject": "?senderUser", "predicate": "clair:hasBlockchainAccount", "object": "?senderAccount"},

    // Recipient User
    {"subject": "?recipientUser", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?recipientUser", "predicate": "schema:name", "object": "?recipientName"},
    {"subject": "?recipientUser", "predicate": "clair:hasBlockchainAccount", "object": "?recipientAccount"},

    // Transfer connecting both accounts
    {"subject": "?transfer", "predicate": "rdf:type", "object": "https://clairx.ai/BlockchainTransferAction"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?senderAccount"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?recipientAccount"},
    {"subject": "?transfer", "predicate": "transactionId", "object": "?transactionId"},
    {"subject": "?transfer", "predicate": "blockTimestamp", "object": "?blockTimestamp"}
  ],
  "limit": 20
}
```

**실제 사용 예시** (Upbit users):
```json
{
  "select": ["?senderName", "?recipientName", "?transfer", "?senderAccount", "?recipientAccount", "?transactionId"],
  "where": [
    {"subject": "https://clairx.ai/ServiceUser/upbit/upbit_user_051", "predicate": "clair:hasBlockchainAccount", "object": "?senderAccount"},
    {"subject": "https://clairx.ai/ServiceUser/upbit/upbit_user_051", "predicate": "schema:name", "object": "?senderName"},
    {"subject": "https://clairx.ai/ServiceUser/upbit/upbit_user_052", "predicate": "clair:hasBlockchainAccount", "object": "?recipientAccount"},
    {"subject": "https://clairx.ai/ServiceUser/upbit/upbit_user_052", "predicate": "schema:name", "object": "?recipientName"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?senderAccount"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?recipientAccount"},
    {"subject": "?transfer", "predicate": "transactionId", "object": "?transactionId"}
  ],
  "limit": 20
}
```

### Pattern 2: Multi-Hop Tracing

**목적**: A → B → C 경로 추적

```json
{
  "select": [
    "?account1", "?account2", "?account3",     // Entity IDs
    "?transfer1", "?transfer2"                 // Entity IDs
  ],
  "where": [
    // First hop: account1 → account2
    {"subject": "?transfer1", "predicate": "sender.sameAs", "object": "?account1"},
    {"subject": "?transfer1", "predicate": "recipient.sameAs", "object": "?account2"},

    // Second hop: account2 → account3
    {"subject": "?transfer2", "predicate": "sender.sameAs", "object": "?account2"},
    {"subject": "?transfer2", "predicate": "recipient.sameAs", "object": "?account3"}
  ]
}
```

### Pattern 3: Regional/Organizational Connections

**목적**: 같은 지역 또는 조직의 사용자들 간 거래

```json
{
  "select": [
    "?place", "?user1", "?user2",              // Entity IDs
    "?account1", "?account2", "?transfer"      // Entity IDs
  ],
  "where": [
    // Both users from same place
    {"subject": "?place", "predicate": "rdf:type", "object": "https://clairx.ai/Place"},
    {"subject": "?user1", "predicate": "schema:homeLocation", "object": "?place"},
    {"subject": "?user2", "predicate": "schema:homeLocation", "object": "?place"},

    // Their blockchain accounts
    {"subject": "?user1", "predicate": "clair:hasBlockchainAccount", "object": "?account1"},
    {"subject": "?user2", "predicate": "clair:hasBlockchainAccount", "object": "?account2"},

    // Transfer between them
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account1"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?account2"}
  ]
}
```

## Debugging Zero Results

### Checklist

Query가 0개 결과를 반환하면 다음 순서로 확인하세요:

**1. Entity ID Variables가 Select에 포함되어 있나?**
```json
// ❌ Bad
{"select": ["?name", "?address"]}

// ✅ Good
{"select": ["?user", "?account", "?name", "?address"]}
```

**2. sameAs Relationships가 올바른가?**
```json
// ✅ Correct
{"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account"}

// ❌ Wrong (literal address instead of Entity ID)
{"subject": "?transfer", "predicate": "sender.accountAddress", "object": "?account"}
```

**3. Filter Syntax가 정확한가?**

현재 KG API의 filter 메커니즘은 복잡한 쿼리에서 예상대로 동작하지 않을 수 있습니다.

**Workaround**: Hardcoded Entity IDs 사용
```json
// Instead of filter
{"subject": "https://clairx.ai/ServiceUser/upbit/upbit_user_051", "predicate": "...", "object": "..."}
```

**4. 단계별 테스트**

**Step 1: Basic Query**
```json
{
  "select": ["?user", "?name"],
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "?name"}
  ],
  "limit": 5
}
```

**Step 2: Add Blockchain Account**
```json
{
  "select": ["?user", "?account", "?name"],
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "?name"},
    {"subject": "?user", "predicate": "clair:hasBlockchainAccount", "object": "?account"}
  ],
  "limit": 5
}
```

**Step 3: Add Transfer**
```json
{
  "select": ["?user", "?account", "?transfer", "?name"],
  "where": [
    {"subject": "?user", "predicate": "rdf:type", "object": "https://clairx.ai/ServiceUser"},
    {"subject": "?user", "predicate": "schema:name", "object": "?name"},
    {"subject": "?user", "predicate": "clair:hasBlockchainAccount", "object": "?account"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account"}
  ],
  "limit": 5
}
```

**5. ES 환경 확인**

KG API가 올바른 Elasticsearch 환경을 사용하고 있는지 확인:

```bash
# KG API 로그 확인
tail -100 /tmp/kg-api.log | grep -i "elasticsearch"

# 현재 프로파일 확인
curl -s http://localhost:8003/actuator/health | jq '.components.elasticsearch'
```

📖 **Environment Setup**: [data-environment-setup.md](./data-environment-setup.md)

## Entity ID 형식

Knowledge Graph의 Entity ID는 URI 형식을 따릅니다:

### ServiceUser
```
https://clairx.ai/ServiceUser/{service}/{userId}
```
**예시**: `https://clairx.ai/ServiceUser/upbit/upbit_user_051`

### BlockchainAccount
```
https://clairx.ai/BlockchainAccount/{network}.{chainId}/{address}
```
**예시**: `https://clairx.ai/BlockchainAccount/evm.1/0x68d3a973e7272eb388022a5c6518d9b2a2e66fbf`

### BlockchainTransferAction
```
https://clairx.ai/BlockchainTransferAction/{network}.{chainId}/{txHash}/{traceIndex}/{logIndex}
```
**예시**: `https://clairx.ai/BlockchainTransferAction/evm.1/0x0236aca05024b238dd4be63b7aba122ad3d8ce24bc3797f8e554a3996680ba38/-1/0`

### Place
```
https://clairx.ai/Place/{placeId}
```
**예시**: `https://clairx.ai/Place/seoul_gangnam`

### Organization
```
https://clairx.ai/Organization/{organizationId}
```
**예시**: `https://clairx.ai/Organization/lambda256`

## 주요 Predicates

### Identity & Relationships
- `rdf:type` - Entity type
- `schema:name` - 이름
- `schema:memberOf` - 소속 서비스
- `schema:homeLocation` - 거주 지역
- `schema:worksFor` - 소속 회사
- `clair:hasBlockchainAccount` - 소유 블록체인 계정

### Transaction Predicates
- `sender.sameAs` - 송신자 계정 (Entity ID)
- `recipient.sameAs` - 수신자 계정 (Entity ID)
- `sender.accountAddress` - 송신자 주소 (Literal)
- `recipient.accountAddress` - 수신자 주소 (Literal)
- `transactionId` - 트랜잭션 해시
- `blockNumber` - 블록 번호
- `blockTimestamp` - 블록 타임스탬프

### Asset Predicates
- `sentAmount.value` - 송신 금액
- `sentAmount.asset.symbol` - 토큰 심볼
- `receivedAmount.value` - 수신 금액
- `receivedAmount.asset.symbol` - 수신 토큰 심볼

## 관련 문서

- 📖 [API Endpoints & Testing Guide](./kg-api-endpoints-and-testing.md) - 실제 curl 예제 및 API 사용법
- 📖 [Data Environment Setup](./data-environment-setup.md) - ES 인덱스 구조 및 환경 설정
- 📖 [Query Engine](../architecture/query-engine.md) - Query Optimizer 동작 방식
- 📖 [DEMO Scenarios](../examples/DEMO_SCENARIOS.md) - 사전 정의된 쿼리 시나리오

---

**Last Updated**: 2025-11-30
