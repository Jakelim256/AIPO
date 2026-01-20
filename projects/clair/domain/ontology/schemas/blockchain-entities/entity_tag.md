---
title: EntityTag - 범용 라벨 시스템
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
related:
  - "../../../investigation/tag/architecture.md"
---
# EntityTag - 범용 라벨 시스템

## TL;DR

**EntityTag**는 `entity_id`가 있는 **모든 엔티티에 라벨을 부여**할 수 있는 범용 태그 정의 시스템입니다.

| 항목 | 설명 |
|------|------|
| **목적** | 태그 **정의** (메타데이터) - "CEX란 무엇인가?" |
| **적용 대상** | entity_id가 있는 모든 엔티티 (BlockchainAccount, Organization, Person 등) |
| **인덱스** | `entity_tag` |
| **TTL 정의** | `clair-v1.ttl` (`clair:EntityTag rdfs:subClassOf schema:DefinedTerm`) |

---

## 1. EntityTag의 역할

```
┌─────────────────────────────────────────────────────────────┐
│  EntityTag (태그 정의) - 범용 라벨 시스템                    │
│                                                              │
│  목적: entity_id가 있는 모든 엔티티에 라벨 부여 가능        │
│                                                              │
│  적용 예시:                                                  │
│  - EntityTag/CLAIR/CEX → BlockchainAccount에 적용           │
│  - EntityTag/CLAIR/DEX → BlockchainAccount에 적용           │
│  - EntityTag/CLAIR/FRAUD → BlockchainAccount에 적용         │
│  - EntityTag/CLAIR/HIGH_RISK_ORG → Organization에 적용      │
│  - EntityTag/CLAIR/SANCTIONED → Person에 적용               │
└─────────────────────────────────────────────────────────────┘
```

EntityTag는 **태그의 정의**(이름, 설명, 카테고리, 위험도)를 저장합니다.
실제 엔티티에 태그를 **적용**하는 것은 별도 매핑 시스템을 통해 이루어집니다.

---

## 2. Entity ID 형식

```
https://clairx.ai/EntityTag/{provider}/{tagName}
```

**예시**:
- `https://clairx.ai/EntityTag/CLAIR/CEX` - 중앙화 거래소
- `https://clairx.ai/EntityTag/CLAIR/DEX` - 탈중앙화 거래소
- `https://clairx.ai/EntityTag/CLAIR/MIXER` - 믹서 서비스
- `https://clairx.ai/EntityTag/CLAIR/BRIDGE` - 브릿지 서비스

---

## 3. Predicates

| predicate name | 값 타입 | 의미 | 예시 |
|----------------|---------|------|------|
| `identifier` | keyword | 태그의 고유 IRI | `https://clairx.ai/EntityTag/CLAIR/CEX` |
| `name` | string | 태그 이름 | `CEX`, `DEX`, `MIXER` |
| `description` | string | 태그 설명 | `Centralized Exchange` |
| `tagType` | keyword | 태그 유형 | `categorytag`, `others` |
| `tagCategory` | keyword | 태그 카테고리 | `function`, `attribute` |
| `provider.name` | string | 태그 제공자 | `CLAIR`, `chainabuse` |
| `riskScore` | double | 위험도 점수 (0.0 ~ 1.0) | `0.0`, `0.8` |

---

## 4. 태그 유형별 설명

### tagType

| 값 | 설명 | 예시 |
|----|------|------|
| `categorytag` | 핵심 분류 태그 | CEX, DEX, MIXER, BRIDGE |
| `others` | 기타 세부 정보 | 토큰 페어 (TXC-TRX, MANA-USDC) |

### tagCategory

| 값 | 설명 |
|----|------|
| `function` | 엔티티의 기능 정보 (거래소, 믹서 등) |
| `attribute` | 엔티티의 속성 정보 (토큰 페어 등) |

---

## 5. 데이터 예시

### CEX 태그 정의

```json
{
  "entity_id": "https://clairx.ai/EntityTag/CLAIR/CEX",
  "entity_type": "https://clairx.ai/EntityTag",
  "graph": "https://clairx.ai/graph/common",
  "predicates": [
    { "name": "identifier", "value_keyword": "https://clairx.ai/EntityTag/CLAIR/CEX" },
    { "name": "name", "value_string": "CEX" },
    { "name": "description", "value_string": "Centralized Exchange" },
    { "name": "tagType", "value_keyword": "categorytag" },
    { "name": "tagCategory", "value_keyword": "function" },
    { "name": "provider.name", "value_string": "CLAIR" },
    { "name": "riskScore", "value_double": 0.0 }
  ]
}
```

### DEX 토큰 페어 태그 정의

```json
{
  "entity_id": "https://clairx.ai/EntityTag/CLAIR/TXC-TRX",
  "entity_type": "https://clairx.ai/EntityTag",
  "graph": "https://clairx.ai/graph/common",
  "predicates": [
    { "name": "identifier", "value_keyword": "https://clairx.ai/EntityTag/CLAIR/TXC-TRX" },
    { "name": "name", "value_string": "TXC-TRX" },
    { "name": "description", "value_string": "Decentralized Exchange" },
    { "name": "tagType", "value_keyword": "others" },
    { "name": "tagCategory", "value_keyword": "attribute" },
    { "name": "provider.name", "value_string": "CLAIR" },
    { "name": "riskScore", "value_double": 0.0 }
  ]
}
```

---

## 6. 인덱스 정보

- **인덱스**: `entity_tag`
- **Graph**: `https://clairx.ai/graph/common` (네트워크 독립적)
- **데이터 양**: ~100개 (태그 정의 종류)

---

## 7. 레거시 참조

### BlockchainAccount.entityTagName (DEPRECATED)

> **폐기 예정**: 일부 데이터에 남아있으나 더 이상 사용하지 않습니다.

과거에는 BlockchainAccount 엔티티 내에 `entityTag.name` predicate로 태그를 직접 임베딩했습니다.

```json
// LEGACY - 더 이상 사용 안 함
{
  "entity_id": "https://clairx.ai/BlockchainAccount/evm.1/0x...",
  "predicates": [
    { "name": "entityTag.name", "value_keyword": ["CEX", "Safe"] }
  ]
}
```

**문제점**:
- 동일 계정이 네트워크별 인덱스에 중복 저장
- 태그 업데이트 시 모든 인덱스 갱신 필요
- JOIN 쿼리 불가

📖 **현재 태그 데이터**: 별도 `dataservice_account_tag_*` 인덱스에서 관리

---

## 8. SPARQL 쿼리 예시

```sparql
# 모든 CEX 관련 태그 조회
SELECT ?tag ?name ?description WHERE {
  ?tag rdf:type :EntityTag .
  ?tag :name ?name .
  ?tag :description ?description .
  ?tag :tagCategory "function" .
}
LIMIT 10
```

---

## Related Documentation

- [Tag System Architecture](../../../investigation/tag/architecture.md) - UnifiedTagEnrichmentService
- [BlockchainAccount Schema](./blockchain_account.md) - entityTag.name 레거시 필드

---

*마지막 업데이트: 2026-01-11*
