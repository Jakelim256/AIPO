---
title: ES Mapping Generation
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/data-pipeline"
  - "domain/elasticsearch"
triggers:
  - "ES 매핑 생성"
  - "Elasticsearch 매핑 규칙"
related:
  - "./data-pipeline.md"
  - "./pipeline-architecture.md"
  - "../storage/elasticsearch/elasticsearch.md"
---

# ES Mapping Generation

> TTL 스키마에서 Elasticsearch 매핑 생성 규칙

---

## TL;DR

- **매핑 파일**: `entity-mapping-base.json` 하나로 모든 Entity 커버
- **필수 필드**: `entity_id`, `entity_type`, `graph` (top-level, **keyword 타입**)
- **Nested 구조**: `predicates[]` 배열로 프로퍼티 저장
- **동적 매핑 금지**: 반드시 매핑 파일로 인덱스 생성 (text 타입 방지)

---

## 스키마 구조

### 디렉토리 구조

```
ontology-data/schemas/
│
├── entity-schema.json               # 메타 스키마 (Entity 스펙의 규칙 정의)
│
├── elasticsearch/
│   └── entity-mapping-base.json     # ES 매핑 (공통, 모든 Entity용)
│
└── entities/                         # 실제 Entity 스펙
    ├── CexService.json
    ├── Organization.json
    └── ...
```

### 설계 원칙

#### 1. ES 매핑은 하나로 통일

```
모든 Entity가 동일한 predicates 구조 사용:
- name: keyword
- value_keyword: keyword
- value_string: text
- value_uri: keyword
- ...

→ entity-mapping-base.json 하나로 충분
```

#### 2. Entity별 차이는 "어떤 predicates를 가지는지"

```
CexService:
  - schema:name (keyword)
  - clair:exchangeType (keyword)

Organization:
  - schema:name (keyword)
  - clair:businessNumber (keyword)
  - clair:operatesExchange (uri)

→ ES 타입은 같고, predicate 이름만 다름
→ entities/*.json에서 문서화
```

#### 3. 메타 스키마로 일관성 유지

```
entity-schema.json:
  - Entity 스펙의 필수 필드 정의
  - valueType enum: keyword, string, uri, date, ...
  - 검증 규칙

entities/*.json:
  - $schema: "../entity-schema.json" 참조
  - 메타 스키마 규칙 따름
```

### 역할 분리

| 파일 | 용도 | 레벨 |
|------|------|------|
| `entity-schema.json` | Entity 스펙 규칙 정의 | **메타 레벨** |
| `entity-mapping-base.json` | ES 인덱스 매핑 | **ES 레벨** |
| `entities/*.json` | Entity별 predicates 정의 | **스펙 레벨** |

### 파일 경로

| 파일 | 경로 |
|------|------|
| 메타 스키마 | `ontology-data/schemas/entity-schema.json` |
| ES 매핑 | `ontology-data/schemas/elasticsearch/entity-mapping-base.json` |
| Entity 스펙 | `ontology-data/schemas/entities/*.json` |

> **ES 매핑 원본**: `clair-ontology/entities/index-mapping-nested.json`에서 복사

---

## 동적 매핑 문제 (CRITICAL)

### 문제 상황

ES에 매핑 없이 문서 적재 시 **동적 매핑**으로 타입 결정됨:

```json
// 동적 매핑 결과 (잘못됨)
"entity_type": {
  "type": "text",           // ❌ term 쿼리 안됨
  "fields": {
    "keyword": {"type": "keyword"}
  }
}

// 올바른 매핑
"entity_type": {
  "type": "keyword"         // ✅ term 쿼리 가능
}
```

### 증상

- KG API SPARQL 쿼리에서 `rdf:type` 조회 실패
- `findByType()` 결과 0건
- ES 데이터는 존재하지만 검색 안됨

### 해결

**반드시 매핑 파일로 인덱스 생성 후 적재**:

```python
# es_loader.py
loader.ensure_index("dataservice_cex_service_202512")  # 매핑과 함께 생성
loader.bulk_index("dataservice_cex_service_202512", docs)
```

---

## ES 매핑 구조

### 기본 매핑 (entity-mapping-base.json)

```json
{
  "mappings": {
    "dynamic": "false",
    "properties": {
      "entity_id": {"type": "keyword"},
      "entity_type": {"type": "keyword"},
      "graph": {"type": "keyword"},
      "sort_order": {"type": "keyword"},
      "updated_at": {"type": "date"},
      "predicates": {
        "type": "nested",
        "properties": {
          "name": {"type": "keyword"},
          "value_keyword": {"type": "keyword"},
          "value_string": {"type": "text"},
          "value_long": {"type": "long"},
          "value_double": {"type": "double"},
          "value_date": {"type": "date"},
          "value_uri": {"type": "keyword"},
          "value_bigint": {
            "properties": {
              "v": {"type": "keyword"},
              "v1": {"type": "long"},
              "v2": {"type": "long"}
            }
          },
          "value_boolean": {"type": "boolean"},
          "graph": {"type": "keyword"},
          "language": {"type": "keyword"}
        }
      }
    }
  }
}
```

---

## 필수 필드

### Top-Level 필드 (CRITICAL)

| 필드 | 타입 | 필수 | 설명 |
|------|------|------|------|
| `entity_id` | keyword | **YES** | 엔티티 고유 식별자 (URI) |
| `entity_type` | keyword | **YES** | 클래스 URI |
| `graph` | keyword | **YES** | Named Graph URI |
| `sort_order` | keyword | NO | 정렬용 타임스탬프 |
| `updated_at` | date | NO | 최종 수정 시간 |

### graph 필드 누락 문제 (실제 사례)

```python
# ❌ 잘못된 예: graph가 predicates 안에만 있음
doc = {
    "entity_id": "https://clairx.ai/Service/Upbit",
    "entity_type": "https://clairx.ai/Service",
    # graph 필드 없음!
    "predicates": [
        {"name": "graph", "value_keyword": "https://clairx.ai/graph/service/exchange"}
    ]
}

# ✅ 올바른 예: top-level graph 필드 포함
doc = {
    "entity_id": "https://clairx.ai/Service/Upbit",
    "entity_type": "https://clairx.ai/Service",
    "graph": "https://clairx.ai/graph/service/exchange",  # 필수!
    "predicates": [
        {"name": "graph", "value_keyword": "https://clairx.ai/graph/service/exchange"}
    ]
}
```

> **Note**: `graph` 필드 누락 시 `BlockchainDocument` 매핑에서 NPE 발생
> (BlockchainEntity.kt:28 - `val graph: String` non-null)

---

## 타입 매핑 규칙

### TTL Range → ES Type

| TTL Range | ES Type | 설명 |
|-----------|---------|------|
| `xsd:keyword` | `keyword` | 정확한 매칭, 집계용 |
| `xsd:string` | `text` | 전문 검색용 (분석됨) |
| `xsd:integer` | `long` | 정수 |
| `xsd:double` | `double` | 실수 |
| `xsd:boolean` | `boolean` | 참/거짓 |
| `xsd:date` | `date` | 날짜 |
| `xsd:dateTime` | `date` | 날짜+시간 |
| `xsd:biginteger` | `object` | 분할 저장 (v, v1, v2...) |
| `clair:*` (URI 참조) | `keyword` (value_uri) | 엔티티 참조 |

### BigInteger 분할 저장

```json
{
  "value_bigint": {
    "v": "123456789012345678901234567890",
    "v1": 1234567890,
    "v2": 1234567890123456,
    "v3": 7890123456789012,
    "v4": null,
    "v5": null
  }
}
```

---

## 인덱스 명명 규칙

### 패턴

```
{도메인}_{네트워크}_{엔티티타입}_{날짜파티션}
```

### 예시

| 인덱스 | 설명 |
|--------|------|
| `ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101` | 이더리움 송금 (2024.01.01~15) |
| `bitcoin_mainnet_utxo_move_action_202501` | 비트코인 UTXO (2025.01) |
| `dataservice_kyb_korea_organization_202512` | 한국 기업 (2025.12) |
| `dataservice_account_tag_202512` | 계정 태그 (2025.12) |
| `dataservice_service_202512` | 서비스 (2025.12) |

### 날짜 파티션 전략

| 데이터 유형 | 파티션 단위 | 이유 |
|-------------|------------|------|
| 블록체인 액션 | 2주 (from~to) | 대용량, 시계열 쿼리 |
| KYB/KYC | 월별 (YYYYMM) | 중간 용량 |
| 태그/서비스 | 월별 (YYYYMM) | 소용량 |

---

## Nested Query 패턴

### 기본 쿼리

```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "accountAddress"}},
            {"term": {"predicates.value_keyword": "0x..."}}
          ]
        }
      }
    }
  }
}
```

### 다중 조건

```json
{
  "query": {
    "bool": {
      "must": [
        {"term": {"entity_type": "https://clairx.ai/BlockchainAccount"}},
        {
          "nested": {
            "path": "predicates",
            "query": {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "network"}},
                  {"term": {"predicates.value_uri": "https://clairx.ai/BlockchainNetwork/ethereum"}}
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

---

## ESLoader 사용법

### 기본 사용

```python
from core.es_loader import ESLoader

loader = ESLoader()

# 인덱스 자동 생성 + 적재 (권장)
result = loader.bulk_index("dataservice_cex_service_202512", entities)

# 또는 명시적으로
loader.ensure_index("dataservice_cex_service_202512")
loader.bulk_index("dataservice_cex_service_202512", entities)
```

### ESLoader 주요 메서드

| 메서드 | 설명 |
|--------|------|
| `ensure_index(index)` | 인덱스 없으면 `entity-mapping-base.json`으로 생성 |
| `delete_index(index)` | 인덱스 삭제 |
| `bulk_index(index, docs)` | 적재 (내부적으로 ensure_index 호출) |
| `search(index, query)` | 검색 |
| `count(index)` | 문서 수 조회 |

### 환경 변수

```bash
# .env 파일 또는 환경변수
ES_URL="https://61.111.3.102:9015"
ES_USER="dara"
ES_PASS="..."
```

---

## 매핑 생성 전략

### 현재 구현 (권장)

| 구성 요소 | 역할 |
|-----------|------|
| `entity-mapping-base.json` | 공통 ES 매핑 (모든 Entity용) |
| `ESLoader.ensure_index()` | 인덱스 생성 시 매핑 자동 적용 |
| `schemas/entities/*.json` | Entity별 predicates 문서화 (계획) |

### 왜 공통 매핑이 충분한가?

```
predicates 구조:
- name: keyword (모든 Entity 동일)
- value_keyword: keyword (모든 Entity 동일)
- value_string: text (모든 Entity 동일)
- ...

Entity별로 다른 것:
- "어떤 name 값들이 들어가는지" → ES 매핑이 아닌 데이터 레벨
```

---

## 해결된 문제

| 문제 | 원인 | 해결 |
|------|------|------|
| `entity_type` term 쿼리 실패 | 동적 매핑 (text 타입) | `entity-mapping-base.json` 도입 |
| `graph` 필드 NPE | 적재 스크립트에서 누락 | top-level 필드 필수 검증 |
| 인덱스별 매핑 불일치 | 수동 관리 | 공통 매핑 파일 사용 |
| KG API rdf:type 조회 0건 | keyword 타입 아님 | 인덱스 재생성 |

---

## Related Documentation

- [파이프라인 아키텍처](./pipeline-architecture.md)
- [TTL → JSON 변환](./ttl-to-json.md)
- [Elasticsearch 저장소](../storage/elasticsearch/elasticsearch.md)

---

*마지막 업데이트: 2025-12-31*
