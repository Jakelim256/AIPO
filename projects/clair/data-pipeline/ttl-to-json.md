---
title: TTL to JSON 변환
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/data-pipeline"
triggers:
  - "TTL JSON 변환"
  - "스키마 변환 규칙"
related:
  - "./data-pipeline.md"
  - "./pipeline-architecture.md"
  - "../domain/ontology/ttl-schema-management.md"
---

# TTL to JSON 변환

> TTL 스키마에서 JSON Entity로 변환하는 규칙

---

## TL;DR

- **TTL 구조**: `@prefix`, 클래스 정의 (`rdfs:Class`), 프로퍼티 정의 (`rdf:Property`)
- **JSON 구조**: `entity_id`, `entity_type`, `graph`, `predicates[]`
- **핵심 규칙**: TTL 프로퍼티 → JSON predicate, range 타입 → value 필드

---

## TTL 소스

> **TTL 스키마 상세 구조**: [TTL Schema Management](../domain/ontology/ttl-schema-management.md) 참조

파이프라인에서 로드하는 TTL 파일:

| 파일 | 용도 |
|------|------|
| `clair-v1.ttl` | **메인 스키마** - 클래스 및 프로퍼티 정의 |

```python
# data-pipeline/core/ttl_parser.py
parser = TTLParser()
parser.load("clair-v1.ttl")      # 메인 스키마
```

---

## TTL 스키마 구조

### Prefix 선언

```turtle
@prefix clair: <https://clairx.ai/> .
@prefix schema: <https://schema.org/> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .
@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .
@prefix rdfs: <http://www.w3.org/2000/01/rdf-schema#> .
```

### 클래스 정의

```turtle
clair:BlockchainAccount a rdfs:Class ;
    rdfs:label "Blockchain Account" ;
    rdfs:comment "An account or wallet that can hold digital assets..." ;
    rdfs:subClassOf clair:BlockchainProduct .
```

| 요소 | 설명 | JSON 매핑 |
|------|------|----------|
| `clair:BlockchainAccount` | 클래스 URI | `entity_type` |
| `rdfs:label` | 사람 읽기용 이름 | - |
| `rdfs:subClassOf` | 상위 클래스 | 클래스 계층 참조 |

### 프로퍼티 정의

```turtle
clair:accountAddress a rdf:Property, owl:FunctionalProperty ;
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes xsd:keyword ;
    rdfs:label "account address" .
```

| 요소 | 설명 | JSON 매핑 |
|------|------|----------|
| `clair:accountAddress` | 프로퍼티 URI | `predicate.name` |
| `schema:domainIncludes` | 적용 가능한 클래스 | 해당 클래스에서 사용 |
| `schema:rangeIncludes` | 값 타입 | `value_*` 필드 결정 |
| `owl:FunctionalProperty` | 1:1 관계 | 단일 값 |

---

## 변환 규칙

### 1. Entity ID 생성

| 패턴 | 예시 |
|------|------|
| 블록체인 계정 | `https://clairx.ai/BlockchainAccount/evm.1/{address}` |
| 트랜잭션 액션 | `https://clairx.ai/BlockchainTransferAction/{network}/{blockNumber}/{txIndex}/{logIndex}` |
| 조직 (KYB) | `https://clairx.ai/Organization/.korea/{businessNumber}` |
| 중앙화 거래소 | `https://clairx.ai/CexService/{serviceName}` |

### 2. Range 타입 → Value 필드 (CRITICAL)

**이 매핑이 일관성의 핵심입니다.** TTL의 `schema:rangeIncludes`가 ES 필드 타입을 결정합니다.

| TTL Range | JSON 필드 | ES 타입 | 용도 |
|-----------|----------|---------|------|
| `xsd:keyword` | `value_keyword` | keyword | 정확한 매칭, 집계 |
| `xsd:string` | `value_string` | text | 전문 검색 (analyzed) |
| `xsd:integer` | `value_long` | long | 정수 |
| `xsd:long` | `value_long` | long | 정수 |
| `xsd:double` | `value_double` | double | 실수 |
| `xsd:float` | `value_double` | double | 실수 |
| `xsd:boolean` | `value_boolean` | boolean | 참/거짓 |
| `xsd:date` | `value_date` | date | 날짜 |
| `xsd:dateTime` | `value_date` | date | 날짜+시간 |
| `xsd:biginteger` | `value_bigint` | object | 분할 저장 (v, v1, v2...) |
| `clair:*` (URI) | `value_uri` | keyword | 엔티티 참조 |
| `schema:*` (URI) | `value_uri` | keyword | 엔티티 참조 |

### 기본값 규칙

```python
# TTL에 rangeIncludes가 없는 경우
def get_default_value_field(value):
    if isinstance(value, bool):
        return "value_boolean"
    if isinstance(value, int):
        return "value_long"
    if isinstance(value, float):
        return "value_double"
    if value.startswith("https://"):
        return "value_uri"
    return "value_keyword"  # 기본값
```

> **주의**: `value_keyword`가 기본값이므로, 전문 검색이 필요한 필드는 TTL에 `xsd:string`을 명시해야 합니다.

### 3. 프로퍼티 → Predicate

```turtle
# TTL 정의
clair:accountAddress a rdf:Property ;
    schema:rangeIncludes xsd:keyword .
```

```json
// JSON predicate
{
  "name": "accountAddress",
  "value_keyword": "0x1234567890abcdef..."
}
```

---

## 변환 예시

### BlockchainAccount

**TTL 스키마:**
```turtle
clair:BlockchainAccount a rdfs:Class ;
    rdfs:subClassOf clair:BlockchainProduct .

clair:accountAddress a rdf:Property ;
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes xsd:keyword .

clair:network a rdf:Property ;
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes clair:BlockchainNetwork .
```

**JSON Entity:**
```json
{
  "entity_id": "https://clairx.ai/BlockchainAccount/evm.1/0x28c6c06298d514db089934071355e5743bf21d60",
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainAccount/evm.1/0x28c6c06298d514db089934071355e5743bf21d60"
    },
    {
      "name": "accountAddress",
      "value_keyword": "0x28c6c06298d514db089934071355e5743bf21d60"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/ethereum"
    }
  ]
}
```

### Organization (KYB)

**TTL 스키마:**
```turtle
# schema:Organization 사용 (clair 확장 없음)

clair:businessNumber a rdf:Property ;
    schema:domainIncludes schema:Organization ;
    schema:rangeIncludes xsd:keyword .

clair:operatesExchange a rdf:Property ;
    schema:domainIncludes schema:Organization ;
    schema:rangeIncludes clair:CexService .  # TTL 클래스 참조
```

**JSON Entity:**
```json
{
  "entity_id": "https://clairx.ai/Organization/.korea/1234567890",
  "entity_type": "https://clairx.ai/Organization",
  "graph": "https://clairx.ai/graph/kyb/korea",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/Organization/.korea/1234567890"
    },
    {
      "name": "schema:name",
      "value_keyword": "두나무",
      "value_string": "두나무"
    },
    {
      "name": "clair:businessNumber",
      "value_keyword": "1234567890"
    },
    {
      "name": "clair:operatesExchange",
      "value_uri": "https://clairx.ai/CexService/Upbit"
    }
  ]
}
```

---

## 특수 케이스

### BigInteger 처리

```turtle
# TTL
clair:sentAmount a rdf:Property ;
    schema:rangeIncludes clair:DigitalMonetaryAmount .

schema:value a rdf:Property ;
    schema:rangeIncludes xsd:biginteger .
```

```json
// JSON (분할 저장)
{
  "name": "sentAmount.value",
  "value_bigint": {
    "v": "1234567890123456789012345",
    "v1": 1234567890,
    "v2": 123456789012345
  }
}
```

### 다중 값 (Non-Functional Property)

> **예시 설명**: `entityTagName`은 **[LEGACY]** 필드입니다. 현재 Tag 데이터는 별도 ES 인덱스(`dataservice_account_tag_*`)에서 관리합니다.
> 아래 예시는 Multi-value property 패턴 설명 목적입니다.

```turtle
# TTL - owl:FunctionalProperty 없음 = 다중 값 가능
clair:entityTagName a rdf:Property ;       # [LEGACY]
    schema:domainIncludes clair:BlockchainAccount ;
    schema:rangeIncludes xsd:keyword .
```

```json
// JSON - 동일 name으로 여러 predicate [LEGACY 예시]
{
  "predicates": [
    {"name": "entityTagName", "value_keyword": "binance"},
    {"name": "entityTagName", "value_keyword": "exchange"},
    {"name": "entityTagName", "value_keyword": "hot_wallet"}
  ]
}
```

### 중첩 객체 (Nested Object)

```turtle
# TTL
clair:sentAmount a rdf:Property ;
    schema:rangeIncludes clair:DigitalMonetaryAmount .

clair:DigitalMonetaryAmount a rdfs:Class .
schema:value a rdf:Property ;
    schema:domainIncludes clair:DigitalMonetaryAmount .
clair:asset a rdf:Property ;
    schema:domainIncludes clair:DigitalMonetaryAmount .
```

```json
// JSON - 플랫하게 저장 (점 표기법)
{
  "predicates": [
    {"name": "sentAmount.value", "value_bigint": {"v": "1000000"}},
    {"name": "sentAmount.asset", "value_uri": "https://clairx.ai/FungibleToken/evm.1/0x..."}
  ]
}
```

---

## 검증 규칙

| 규칙 | 설명 |
|------|------|
| **필수 필드** | `entity_id`, `entity_type`, `graph` 반드시 포함 |
| **identifier** | predicates에 `identifier` = `entity_id` 포함 |
| **URI 형식** | `entity_id`는 `https://clairx.ai/` 시작 |
| **graph 형식** | `https://clairx.ai/graph/{domain}/{sub}` |

---

## Related Documentation

- [파이프라인 아키텍처](./pipeline-architecture.md)
- [ES 매핑 생성](./es-mapping-generation.md)
- [Entity ID 체계](../domain/entity-id-system.md)

---

*마지막 업데이트: 2025-12-31*
