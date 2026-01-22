---
title: Ontology-based Data Model
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
  - "domain/storage"
---
# Ontology-based Data Model

Clair는 온톨로지 기반 데이터 모델을 사용하여 블록체인 데이터를 표현합니다.

## TL;DR

- **⚠️ entity_id가 핵심**: 모든 연결의 기준점, ES `_id` = `entity_id` (항상 동일, URL 형식)
- **RDF Triple 기반**: Subject-Predicate-Object 구조로 모든 블록체인 엔티티 표현
- **Elasticsearch 저장**: Nested predicates 구조로 유연한 쿼리 지원
- **BigInt 처리**: 5개의 long 값으로 분할 저장 (256-bit 정수 지원)
- **성능 최적화**: Denormalization + Network별 인덱스 분리 + Alias 통합

⏱️ Reading time: ~7 minutes

---

## 핵심 원칙

### ⚠️ 가장 중요: entity_id는 모든 연결의 기준점

**`entity_id`는 온톨로지 시스템의 핵심입니다.**

```
entity_id = URI 형식의 고유 식별자
         = Elasticsearch _id (항상 동일)
         = 다른 엔티티가 참조하는 값 (value_uri)
```

**원칙:**
1. **모든 엔티티는 `entity_id`로 식별** - URI 형식 필수
2. **ES `_id` = `entity_id`** - 항상 동일해야 함
3. **관계 연결은 `entity_id` 기준** - `value_uri`는 다른 엔티티의 `entity_id`를 참조

**예시 (Organization → Place 관계):**
```json
// Organization 엔티티
{
  "_id": "https://clairx.ai/Organization/.korea/6708702507",
  "entity_id": "https://clairx.ai/Organization/.korea/6708702507",
  "predicates": [
    {"name": "schema:location", "value_uri": "https://clairx.ai/Place/seoul"}
  ]
}

// Place 엔티티 (위에서 참조됨)
{
  "_id": "https://clairx.ai/Place/seoul",
  "entity_id": "https://clairx.ai/Place/seoul"
}
```

**📖 관련 문서**: [Entity ID System](../entity-id-system.md) - 체인별 Entity ID 형식

---

### 1. RDF/TTL 기반 표현
- 모든 블록체인 엔티티는 RDF Triple로 표현
- Subject-Predicate-Object 구조
- URI 기반 엔티티 식별

### 2. Elasticsearch 저장 구조
Elasticsearch에는 **nested predicates 구조**로 저장됩니다:

```json
{
  "id": "https://clairx.ai/BlockchainTransferAction/evm.1/{txHash}/0/-1",
  "type": "BlockchainTransferAction",
  "predicates": [
    {
      "name": "sender",
      "value": "https://clairx.ai/BlockchainAccount/evm.1/0xabcd...",
      "value_keyword": "0xabcd..."
    },
    {
      "name": "recipient",
      "value": "https://clairx.ai/BlockchainAccount/evm.1/0xefgh...",
      "value_keyword": "0xefgh..."
    },
    {
      "name": "sentAmount",
      "value": {
        "type": "BigInt",
        "value": [100, 0, 0, 0, 0]
      }
    }
  ]
}
```

### 3. Entity Relationships
- URI references를 통한 엔티티 관계 유지
- `sameAs` 필드로 동일 엔티티 연결
- Denormalization을 통한 성능 최적화 (JOIN 회피)

### 4. BigInt 처리
- BigInt 값은 **5개의 long 값**으로 분할 저장
- Elasticsearch aggregation 성능 최적화
- `ElasticsearchEntityMapper`가 비즈니스 로직용 단순 값으로 변환

**Elasticsearch 저장:**
```json
{
  "sentAmount": {
    "value": [100, 0, 0, 0, 0]
  }
}
```

**비즈니스 로직:**
```kotlin
transferAction.sentAmount.amount  // BigDecimal
```

## 데이터 흐름

```
Blockchain Raw Data
    ↓
Ontology Parser (RDF/TTL 변환)
    ↓
Elasticsearch (Nested Predicates)
    ↓
ElasticsearchEntityMapper (Domain Object 변환 + Predicate Name Aliasing)
    ↓
Business Logic (Service Layer)
```

### ElasticsearchEntityMapper의 Predicate Name Aliasing

ElasticsearchEntityMapper는 일부 predicate 이름을 변환하여 Entity properties에 저장합니다. **원본 이름과 별칭 모두 저장**하여 KG API 쿼리와 기존 코드 호환성을 모두 보장합니다:

| 원본 Predicate 이름 | 추가 별칭 | 이유 |
|---------------------|----------|------|
| `accountAddress` | `address` | 기존 코드 호환성 |
| `sentAmount.value` | `sentAmount.amount` | BigInt 타입 변환 |
| `receivedAmount.value` | `receivedAmount.amount` | BigInt 타입 변환 |
| `entityTag.name` | `tags` | Tag 배열 구조 변환 |

**예시:**
```kotlin
// ElasticsearchEntityMapper 처리 후 Entity properties:
properties["accountAddress"] = "0xabcd..."  // 원본 이름 (KG API 쿼리용)
properties["address"] = "0xabcd..."         // 별칭 (기존 코드용)

properties["sentAmount.value"] = "100"      // 원본 이름 (KG API 쿼리용)
properties["sentAmount.amount"] = "100"     // 별칭 (기존 코드용)
```

**KG API 쿼리:**
```json
{
  "where": [
    {
      "subject": "?movement",
      "predicate": "accountAddress",
      "object": "0xabcd..."
    }
  ]
}
```
→ `properties["accountAddress"]`로 검색 가능 ✅

**기존 비즈니스 로직:**
```kotlin
entity.properties["address"]  // 기존 코드 호환성 유지 ✅
```

## 성능 최적화 전략

### 1. Denormalization
- JOIN 연산을 피하기 위해 필요한 데이터를 복제
- 예: TransferAction에 token 정보 포함 (별도 조회 불필요)

### 2. Network별 인덱스 분리 + Alias 통합
- **실제 인덱스**: 네트워크별 단일 인덱스
  - `ethereum_mainnet_blockchain_transfer_action*`
  - `tron_mainnet_blockchain_transfer_action*`
  - `bitcoin_mainnet_utxo_move_action*`
  - `kyc_identity_sample` (ServiceUser, Place, Organization, Service)
  - `*_blockchain_account_sample` (BlockchainAccount 엔티티)
- **Alias**: `blockchain_documents` - 모든 인덱스를 포함하는 통합 alias
  - Multi-index 검색 지원 (KYC + Blockchain 데이터 통합 조회)

### 3. BigInt 분할 저장
- Aggregation 쿼리 성능 향상
- 5개의 long 값으로 분할

## 참고 문서
- [Naming Convention](../naming-convention.md) - 도메인 모델 정의
- [Entity ID System](../entity-id-system.md) - Entity ID 체계
- [Elasticsearch Index Strategy](../../storage/elasticsearch/index-strategy.md) - 인덱스 전략
- `knowledge/Clair 온톨로지 기반 블록체인 데이터 인덱스 전체 구조.md` - 온톨로지 전체 구조
