---
title: Entity Config Design
akb_type: node
status: active
tags:
  - "domain/data-pipeline"
  - "type/design"
triggers:
  - "entity config"
  - "entity-configs.json"
  - "transform config"
  - "소스 분리"
related:
  - "./auto-pipeline.md"
  - "./pipeline-architecture.md"
  - "../domain/ontology/ontology.md"
---

# Entity Config Design

> Entity 설정과 Transform 설정의 관심사 분리

---

## TL;DR

- **핵심 원칙**: Entity Spec (온톨로지) ≠ Transform Config (소스별)
- **Entity Spec**: 어떤 필드/관계가 있는지 정의 (소스 무관)
- **Transform Config**: 소스 필드 → Entity 필드 변환 (소스별)

---

## 문제 인식

### 기존 구조의 문제

```json
// entity-configs.json (문제 있는 구조)
{
  "Corporation": {
    "entity_type": "https://schema.org/Corporation",
    "graph": "https://clairx.ai/graph/kyb/korea",

    // ❌ 문제: 소스 필드명이 직접 포함
    "field_mappings": {
      "corp_name": {"predicate": "schema:name"},      // DART 소스 필드
      "bizr_no": {"predicate": "schema:taxID"}        // DART 소스 필드
    },

    // ❌ 문제: 변환 로직이 포함
    "computed_fields": {
      "tickerSymbol": {
        "source_field": "stock_code",                 // DART 소스 필드
        "transform": "XKRX {value}"                   // 변환 로직
      }
    }
  }
}
```

**문제점**:

| 항목 | 문제 |
|------|------|
| **소스 종속성** | DART API 필드명(`corp_name`, `bizr_no`)에 종속 |
| **재사용 불가** | 다른 소스(CSV, 다른 API)에서 재사용 불가 |
| **관심사 혼재** | 온톨로지 정의와 변환 로직이 한 파일에 섞임 |

### 다른 소스면 어떻게?

```
소스 A (DART API):
{"corp_name": "삼성전자", "stock_code": "005930"}

소스 B (내부 DB):
{"company_name": "삼성전자", "ticker": "XKRX 005930"}

→ 같은 Corporation Entity인데 설정을 또 만들어야 함?
```

---

## 개선된 설계

### 관심사 분리 (Separation of Concerns)

```
┌─────────────────────────────────────────────────────────┐
│                    Entity Spec                          │
│              (소스 무관, 온톨로지 정의)                    │
│                                                         │
│  "Corporation Entity는 이런 필드/관계를 가진다"            │
│  - name (schema:name)                                   │
│  - taxID (schema:taxID)                                 │
│  - tickerSymbol (schema:tickerSymbol)                   │
│  - location → Place (relationship)                      │
└─────────────────────────────────────────────────────────┘
                            │
                            │ 참조
                            ▼
┌─────────────────────────────────────────────────────────┐
│              Source Transform Config                     │
│                  (소스별, 변환 로직)                       │
│                                                         │
│  DART Transform:                                        │
│    corp_name → name                                     │
│    bizr_no → taxID                                      │
│    stock_code → tickerSymbol (with "XKRX {value}")      │
│                                                         │
│  CSV Transform:                                         │
│    회사명 → name                                         │
│    사업자번호 → taxID                                     │
└─────────────────────────────────────────────────────────┘
```

---

## 새로운 파일 구조

### 1. Entity Spec (`entity-spec.json`)

> 소스 무관, 온톨로지 정의만

```json
{
  "$schema": "./entity-spec-schema.json",

  "Corporation": {
    "entity_type": "https://schema.org/Corporation",
    "graph": "https://clairx.ai/graph/kyb/korea",
    "entity_id_pattern": "Corporation/.korea/{taxID}",

    "fields": {
      "name": {
        "predicate": "schema:name",
        "type": "keyword",
        "required": true
      },
      "taxID": {
        "predicate": "schema:taxID",
        "type": "keyword",
        "required": true,
        "description": "사업자등록번호"
      },
      "tickerSymbol": {
        "predicate": "schema:tickerSymbol",
        "type": "keyword",
        "description": "종목코드 (예: XKRX 005930)"
      },
      "foundingDate": {
        "predicate": "schema:foundingDate",
        "type": "date"
      },
      "numberOfEmployees": {
        "predicate": "schema:numberOfEmployees",
        "type": "long"
      }
    },

    "relationships": {
      "location": {
        "predicate": "schema:location",
        "target": "Place",
        "description": "본사 소재지"
      },
      "hasExecutive": {
        "predicate": "clair:hasExecutive",
        "target": "ExecutiveRole",
        "description": "임원 정보 (Role Pattern)"
      }
    }
  },

  "Person": {
    "entity_type": "https://schema.org/Person",
    "graph": "https://clairx.ai/graph/kyc",
    "entity_id_pattern": "Person/{personId}",

    "fields": {
      "name": {"predicate": "schema:name", "type": "keyword", "required": true},
      "gender": {"predicate": "schema:gender", "type": "keyword"},
      "birthDate": {"predicate": "schema:birthDate", "type": "date"},
      "nationality": {"predicate": "schema:nationality", "type": "keyword"},
      "telephone": {"predicate": "schema:telephone", "type": "keyword"},
      "email": {"predicate": "schema:email", "type": "keyword"}
    },

    "relationships": {
      "homeLocation": {
        "predicate": "schema:homeLocation",
        "target": "Place"
      },
      "worksFor": {
        "predicate": "schema:worksFor",
        "target": "Organization"
      }
    }
  },

  "BlockchainAccount": {
    "entity_type": "https://clairx.ai/BlockchainAccount",
    "graph": "https://clairx.ai/graph/blockchain/account",
    "entity_id_pattern": "BlockchainAccount/{network}/{address}",

    "fields": {
      "address": {"predicate": "clair:accountAddress", "type": "keyword", "required": true},
      "alternativeAddress": {"predicate": "clair:alternativeAddress", "type": "keyword"},
      "accountType": {"predicate": "clair:accountType", "type": "keyword"}
    },

    "relationships": {
      "network": {
        "predicate": "clair:network",
        "target": "BlockchainNetwork"
      },
      "allocatedTo": {
        "predicate": "clair:allocatedTo",
        "target": "Person",
        "description": "Custodial: 서비스가 PK 보유"
      },
      "controlledBy": {
        "predicate": "clair:controlledBy",
        "target": "Person",
        "description": "Non-custodial: 사용자가 PK 보유"
      },
      "issuedBy": {
        "predicate": "clair:issuedBy",
        "target": "BlockchainService",
        "description": "계정 생성 서비스"
      },
      "registeredAt": {
        "predicate": "clair:registeredAt",
        "target": "BlockchainService",
        "description": "출금 등록 서비스"
      }
    }
  }
}
```

### 2. Source Transform (`transforms/dart-transform.json`)

> 소스별 변환 규칙

```json
{
  "$schema": "./transform-schema.json",
  "source": "dart",
  "description": "DART 전자공시 API 변환 규칙",

  "Corporation": {
    "field_mappings": {
      "corp_name": "name",
      "bizr_no": "taxID",
      "est_dt": "foundingDate",
      "emp_cnt": "numberOfEmployees"
    },

    "computed_mappings": {
      "tickerSymbol": {
        "source": "stock_code",
        "transform": "XKRX {value}"
      },
      "location": {
        "source": "adres",
        "transform": "place_uri"
      }
    }
  }
}
```

```json
// transforms/csv-transform.json
{
  "source": "internal-csv",
  "description": "내부 CSV 파일 변환 규칙",

  "Corporation": {
    "field_mappings": {
      "회사명": "name",
      "사업자번호": "taxID",
      "설립일": "foundingDate"
    },

    "computed_mappings": {
      "tickerSymbol": {
        "source": "종목코드",
        "transform": "passthrough"
      }
    }
  }
}
```

---

## 처리 흐름

```
┌─────────────────┐
│   Raw Data      │
│ (DART API 응답)  │
└────────┬────────┘
         │
         ▼
┌─────────────────┐     ┌─────────────────────┐
│ Source Transform │ ←── │ dart-transform.json │
│  (소스 → 정규화)  │     └─────────────────────┘
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│ Normalized Data │
│ (Entity 필드명)  │
│ {name, taxID}   │
└────────┬────────┘
         │
         ▼
┌─────────────────┐     ┌─────────────────────┐
│ Entity Builder  │ ←── │ entity-spec.json    │
│  (JSON Entity)  │     └─────────────────────┘
└────────┬────────┘
         │
         ▼
┌─────────────────┐
│  JSON Entity    │
│ (ES 적재 형식)   │
└─────────────────┘
```

### 코드 예시

```python
# transformer.py (개선된 버전)

class EntityBuilder:
    """Entity Spec 기반 JSON Entity 생성 (소스 무관)"""

    def __init__(self, entity_spec: dict):
        self.spec = entity_spec

    def build(self, normalized_data: dict) -> dict:
        """정규화된 데이터 → JSON Entity"""
        entity_type = self.spec["entity_type"]
        predicates = []

        for field_name, field_spec in self.spec["fields"].items():
            if field_name in normalized_data:
                predicates.append({
                    "name": field_spec["predicate"],
                    f"value_{field_spec['type']}": normalized_data[field_name]
                })

        return {
            "entity_id": self._build_entity_id(normalized_data),
            "entity_type": entity_type,
            "graph": self.spec["graph"],
            "predicates": predicates
        }


class SourceTransformer:
    """소스별 변환 (소스 종속)"""

    def __init__(self, transform_config: dict):
        self.config = transform_config

    def transform(self, raw_data: dict, entity_type: str) -> dict:
        """소스 데이터 → 정규화된 데이터"""
        entity_config = self.config[entity_type]
        normalized = {}

        # 직접 매핑
        for source_field, entity_field in entity_config["field_mappings"].items():
            if source_field in raw_data:
                normalized[entity_field] = raw_data[source_field]

        # 계산 매핑
        for entity_field, compute_spec in entity_config.get("computed_mappings", {}).items():
            source_value = raw_data.get(compute_spec["source"])
            if source_value:
                normalized[entity_field] = self._apply_transform(
                    source_value, compute_spec["transform"]
                )

        return normalized


# 사용 예시
dart_transformer = SourceTransformer(load_json("transforms/dart-transform.json"))
entity_builder = EntityBuilder(load_json("entity-spec.json")["Corporation"])

raw_data = {"corp_name": "삼성전자", "bizr_no": "1234567890", "stock_code": "005930"}
normalized = dart_transformer.transform(raw_data, "Corporation")
# → {"name": "삼성전자", "taxID": "1234567890", "tickerSymbol": "XKRX 005930"}

entity = entity_builder.build(normalized)
# → JSON Entity
```

---

## 파일 구조

```
ontology-data/configs/
├── entity-spec.json              # Entity 스펙 (소스 무관)
├── entity-spec-schema.json       # JSON Schema for validation
│
└── transforms/                   # 소스별 변환 설정
    ├── dart-transform.json       # DART API
    ├── csv-transform.json        # 내부 CSV
    └── n8n-transform.json        # n8n 워크플로우
```

---

## 이점

| 항목 | Before | After |
|------|--------|-------|
| **재사용성** | 소스별 설정 중복 | Entity Spec 공유 |
| **유지보수** | 변환 로직 산재 | Transform만 수정 |
| **테스트** | 통합 테스트만 | 레이어별 단위 테스트 |
| **문서화** | 설정이 곧 문서 | Spec = 온톨로지 문서 |

---

## 마이그레이션 계획

### Phase 1: 문서화 (현재)

- [x] 설계 문서 작성 (이 문서)
- [ ] 기존 문서 업데이트

### Phase 2: 구현

- [ ] `entity-spec.json` 작성
- [ ] `transforms/*.json` 작성
- [ ] `EntityBuilder`, `SourceTransformer` 구현

### Phase 3: 마이그레이션

- [ ] 기존 `entity-configs.json` → 새 구조로 변환
- [ ] 기존 코드 호환성 유지 (Adapter Pattern)

---

## Related Documentation

- [Pipeline Architecture](./pipeline-architecture.md) - 전체 아키텍처
- [Auto Pipeline Guide](./auto-pipeline.md) - 현재 구현 가이드
- [Ontology Hub](../domain/ontology/ontology.md) - 온톨로지 정의

---

*마지막 업데이트: 2026-01-20*
