---
title: SPARQL Query Debugging - JOIN Test Case
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/knowledge-graph"
---
# SPARQL Query Debugging: JOIN Test (User → Account → Transfer)

## TL;DR

JOIN 쿼리 0개 결과 문제 해결 사례: rdf:type 패턴을 먼저 실행하면 연결되지 않은 독립적인 N개 조회.

- **원인**: Cartesian Product (독립적인 first-N 쿼리)
- **해결**: SimpleQueryOptimizer 수정 (variable binding prioritization)
- **핵심**: 이미 바인딩된 변수를 사용하는 패턴 우선 실행

⏱️ Reading time: ~8 minutes

---

## 문제 상황

Knowledge Graph API에서 User → Account → Transfer JOIN 쿼리가 0개 결과를 반환함.

## 원인 분석

### 1. 데이터 검증

```bash
# ServiceUser가 가진 주소 수
✅ 572개

# TransferAction sender 주소 수
✅ 521개

# 겹치는 주소 수
✅ 363개
```

**결론**: 데이터는 정상. JOIN이 가능한 주소가 363개 존재함.

### 2. ES 쿼리 테스트

#### ❌ 실패한 쿼리 (`.keyword` 서픽스 사용)

```json
{
  "query": {
    "bool": {
      "must": [
        {"wildcard": {"entity_type": "*TransferAction*"}},
        {
          "nested": {
            "path": "predicates",
            "query": {
              "bool": {
                "must": [
                  {"term": {"predicates.name.keyword": "sender.sameAs"}},
                  {"term": {"predicates.value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x..."}}
                ]
              }
            }
          }
        }
      ]
    }
  }
}
```

**결과**: 0개

#### ✅ 성공한 쿼리 (`.keyword` 제거)

```json
{
  "query": {
    "bool": {
      "must": [
        {"wildcard": {"entity_type": "*TransferAction*"}},
        {
          "nested": {
            "path": "predicates",
            "query": {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "sender.sameAs"}},
                  {"term": {"predicates.value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x..."}}
                ]
              }
            }
          }
        }
      ]
    }
  }
}
```

**결과**: 719개

### 3. 근본 원인

**Elasticsearch Mapping 확인**:

```json
{
  "predicates": {
    "type": "nested",
    "properties": {
      "name": {
        "type": "keyword"  ← 이미 keyword 타입!
      },
      "value_uri": {
        "type": "keyword"
      },
      "value_keyword": {
        "type": "keyword"
      }
    }
  }
}
```

**결론**: `predicates.name` 필드는 **이미 `keyword` 타입**이므로 `.keyword` 서픽스가 필요 없음!

## 해결 방법

### Knowledge Graph API 수정 필요

`BlockchainEntityRepository` 또는 `OntologyRepository`에서 nested query 생성 시:

```kotlin
// ❌ 잘못된 쿼리
EsQuery.of { t ->
    t.term { term ->
        term.field("predicates.name.keyword")  // 잘못됨!
            .value(predicateName)
    }
}

// ✅ 올바른 쿼리
EsQuery.of { t ->
    t.term { term ->
        term.field("predicates.name")  // .keyword 제거!
            .value(predicateName)
    }
}
```

## JOIN 쿼리 완전 테스트

### 최종 검증 쿼리

```bash
# 1. ServiceUser 조회
GET /blockchain_documents/_search
{
  "query": {"wildcard": {"entity_type": "*ServiceUser*"}},
  "size": 1
}

# 2. ServiceUser의 BlockchainAccount 추출
# predicates에서 clair:hasBlockchainAccount의 value_uri

# 3. TransferAction 조회 (sender.sameAs = BlockchainAccount)
GET /blockchain_documents/_search
{
  "query": {
    "bool": {
      "must": [
        {"wildcard": {"entity_type": "*TransferAction*"}},
        {
          "nested": {
            "path": "predicates",
            "query": {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "sender.sameAs"}},
                  {"term": {"predicates.value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x..."}}
                ]
              }
            }
          }
        }
      ]
    }
  }
}
```

### 예상 결과

- **ServiceUser**: 500명
- **BlockchainAccount**: 572개 (평균 1~3개/user)
- **TransferAction with matching sender**: 363개 주소 × 평균 N개 = 수만 개

## 추가 이슈: `entity_type` vs `type`

### KYC 데이터의 특수성

KYC 데이터(`kyc_identity_sample` 인덱스)는 `entity_type` 필드를 사용:

```json
{
  "entity_type": "https://clairx.ai/ServiceUser",  ← entity_type 사용
  "predicates": [...]
}
```

일반 블록체인 데이터는 `type` 필드 사용:

```json
{
  "type": "https://clairx.ai/BlockchainTransferAction",  ← type 사용
  "predicates": [...]
}
```

**해결**: Knowledge Graph API는 두 필드를 모두 지원해야 함.

## 새로운 문제: Query Optimizer의 Cartesian Product 이슈

### 문제 상황 (2025-10-28)

Service → User → Account → Transfer 체인 쿼리 실행 시 0개 결과 반환.

### 서버 로그 분석

```
쿼리 실행 시작: WHERE 절 6개, LIMIT 10

# 쿼리 최적화 - 모든 rdf:type 패턴을 먼저 실행
선택된 패턴: subject=?service, predicate=rdf:type, object=https://clairx.ai/Service, selectivity=1
선택된 패턴: subject=?user, predicate=rdf:type, object=https://clairx.ai/ServiceUser, selectivity=1
선택된 패턴: subject=?transfer, predicate=rdf:type, object=https://clairx.ai/BlockchainTransferAction, selectivity=1
선택된 패턴: subject=?transfer, predicate=sender.sameAs, object=?account, selectivity=3
선택된 패턴: subject=?user, predicate=schema:memberOf, object=?service, selectivity=10
선택된 패턴: subject=?user, predicate=clair:hasBlockchainAccount, object=?account, selectivity=10

# 실제 실행
1. Service (rdf:type) ✅ → 2개 조회됨
2. ServiceUser (rdf:type) ✅ → Cartesian Product: 1 × 500 = 500조합, 11개 추가 (limit 때문)
3. TransferAction (rdf:type) ✅ → Cartesian Product: 1 × 10000 = 10000조합, 11개 추가 (limit 때문)
4. ❌ Triple 패턴 매칭 결과 없음 - 쿼리 실행 중단
```

### 근본 원인

**Cartesian Product 문제**:
- Query Optimizer가 rdf:type 패턴을 먼저 실행 (selectivity=1)
- 각 타입별로 **독립적으로** 첫 11개씩 조회 (limit+1 때문)
- ServiceUser 첫 11명과 TransferAction 첫 11개가 **서로 연결되지 않음**
- 즉, 첫 11명의 User가 가진 Account가 첫 11개 Transfer의 sender와 겹치지 않음

**데이터는 정상**:
- 전체 500명의 ServiceUser 중 363명이 Transfer를 가지고 있음
- 하지만 **첫 11명**에는 Transfer를 가진 User가 없을 수 있음

### 올바른 쿼리 실행 순서

JOIN 쿼리는 **연결 고리가 있는 패턴부터** 실행해야 함:

```
✅ 올바른 순서:
1. Service (rdf:type) → 2개 조회
2. ServiceUser (schema:memberOf ?service) → Service와 연결된 User만 조회
3. Account (clair:hasBlockchainAccount) → User가 가진 Account만 조회
4. Transfer (sender.sameAs ?account) → Account를 sender로 가진 Transfer만 조회

❌ 현재 순서:
1. Service (rdf:type) → 2개 조회
2. ServiceUser (rdf:type) → 모든 User 중 첫 11개 (연결 무관)
3. TransferAction (rdf:type) → 모든 Transfer 중 첫 11개 (연결 무관)
4. JOIN 시도 → 실패 (첫 11개끼리는 연결 안 됨)
```

### 해결 방안

**SimpleQueryOptimizer 수정 필요**:

현재 selectivity 기반 정렬은 단순 타입 필터를 우선하지만, JOIN 쿼리에서는 **연결성**을 고려해야 함:

```kotlin
// 현재: selectivity만 고려
patterns.sortedBy { it.selectivity }

// 개선: 변수 바인딩 의존성 고려
// 1. 이미 바인딩된 변수를 사용하는 패턴 우선
// 2. 같은 selectivity면 JOIN 패턴 우선
```

### 최종 해결 (2025-10-28)

**SimpleQueryOptimizer.kt 수정**:

```kotlin
// 추가된 우선 순위 로직
return when {
    // 최최최우선: 양방향 바인딩 검증 (Subject와 Object 모두 이미 바인딩)
    triple.isSubjectVariable() && triple.isObjectVariable() &&
        triple.subject in boundVars && triple.`object` in boundVars -> -2

    // 최최우선: Subject 바인딩 JOIN (이미 바인딩된 Subject를 좁히는 패턴)
    triple.isSubjectVariable() && triple.subject in boundVars -> -1

    // 기존: rdf:type 등
    triple.predicate == "rdf:type" && !triple.isObjectVariable() -> 1
    // ...
}
```

**테스트 결과**:

✅ Service → User → Account → Transfer 쿼리 **성공!**

```
쿼리 실행 시작: WHERE 절 6개, LIMIT 10

# 최적화된 실행 순서:
1. ?service rdf:type Service (selectivity=1)
2. ?user rdf:type ServiceUser (selectivity=1)
3. ?user schema:memberOf ?service (selectivity=-2) ⭐ 양방향 바인딩!
4. ?user clair:hasBlockchainAccount ?account (selectivity=-1) ⭐ Subject JOIN!
5. ?transfer sender.sameAs ?account (selectivity=0)
6. ?transfer rdf:type TransferAction (selectivity=-1) ⭐ Subject JOIN!

# 결과: 10개의 바인딩 성공 반환
```

**핵심 개선**:
- ❌ 이전: rdf:type들을 먼저 실행 → 독립적인 첫 N개 조회 → JOIN 실패
- ✅ 현재: 이미 바인딩된 변수를 사용하는 JOIN 패턴을 rdf:type보다 먼저 실행
- 결과: **연결성 기반 필터링**으로 정확한 JOIN 구현

## 참고 문서

- [KYC Entity Type Issue](./kyc-entity-type-field-issue.md)
- [Elasticsearch Index Strategy](../../storage/elasticsearch/elasticsearch.md)
- [Local ES Data Setup Guide](../../storage/elasticsearch/local-es-data-setup-guide.md)
