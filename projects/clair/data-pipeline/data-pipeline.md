# Data Pipeline

> TTL 기반 온톨로지 데이터 파이프라인

---

## TL;DR

- **목적**: TTL 스키마를 기준으로 JSON 엔티티를 생성하고 Elasticsearch에 적재
- **원칙**: `clair-v1.ttl` = Source of Truth
- **흐름**: TTL Schema → JSON Entity → ES Index
- **매핑**: `entity-mapping-base.json` 하나로 모든 Entity 커버

---

## 🎯 이 Hub의 역할 (CRITICAL)

> **이 Hub는 "어떻게 처리할 것인가" (HOW)에 답합니다.**

### ✅ 이 Hub에서 찾을 수 있는 것

| 질문 | 답변 위치 |
|------|----------|
| 전체 파이프라인 아키텍처는? | [Pipeline Architecture](./pipeline-architecture.md) |
| TTL → JSON 변환 규칙은? | [TTL to JSON](./ttl-to-json.md) |
| ES 매핑은 어떻게 생성하는가? | [ES Mapping Generation](./es-mapping-generation.md) |
| AutoTransformer 사용법은? | ⭐ [Auto Pipeline Guide](./auto-pipeline.md) |
| AI 자동화 비전은? | [AI Automation](./ai-automation.md) |

### ❌ 이 Hub에서 다루지 않는 것 → Ontology Hub

| 질문 | 이동할 곳 |
|------|----------|
| Entity 타입은 어떤 것이 있나? | 📖 [Ontology Hub](../domain/ontology/ontology.md) |
| 속성(Predicate) 정의는? | 📖 [Ontology Reference](../domain/ontology/reference/ontology-reference.md) |
| Entity ID 체계는? | 📖 [Entity ID System](../domain/entity-id-system.md) |

### 🔗 Entity 적재 작업 시 (체크리스트)

> **새 Entity 적재 작업은 [Ontology Hub의 체크리스트](../domain/ontology/ontology.md#새-entity-적재-체크리스트-)에서 시작하세요.**

| Phase | 담당 | 핵심 작업 |
|-------|------|----------|
| Phase 1 | Ontology Hub | TTL 스키마 설계 |
| **Phase 2** | **이 Hub** | 변환 설정 (`entity-transform-config.json`) |
| **Phase 3** | **이 Hub** | ES 적재 |
| Phase 4 | Knowledge Graph Hub | API 검증 |
| Phase 5 | Ontology Hub | 문서화 |

---

## 핵심 개념

```
┌─────────────────┐      ┌─────────────────┐      ┌─────────────────┐
│   clair-v1.ttl  │  →   │  JSON Entity    │  →   │  Elasticsearch  │
│  (36개 클래스)   │      │  (predicates)   │      │  (Nested Index) │
└─────────────────┘      └─────────────────┘      └─────────────────┘
     Source of              Transformation           Storage
       Truth
```

| 단계 | 역할 | 담당 |
|------|------|------|
| **TTL 파싱** | 클래스/프로퍼티 정의 추출 | `ttl_parser.py` |
| **JSON 변환** | Entity ID + predicates 구조 생성 | `transformer.py` |
| **ES 적재** | 매핑 생성 + 인덱스 관리 | `es_loader.py` |
| **관계 적재** | Relationship Entity 별도 적재 | `relationships/loader.py` |

---

## 소스 코드 위치

### 자동화 파이프라인 (권장)

| 항목 | 경로 | 설명 |
|------|------|------|
| **Config Loader** | `ontology-data/data-pipeline/core/config_loader.py` | 설정 로드 |
| **Schema Extractor** | `ontology-data/data-pipeline/core/schema_extractor.py` | 스키마 추출 |
| **Auto Transformer** | `ontology-data/data-pipeline/core/auto_transformer.py` | **Zero-Config 변환** |
| **TTL Parser** | `ontology-data/data-pipeline/core/ttl_parser.py` | TTL 파싱 |
| **ES Loader** | `ontology-data/data-pipeline/core/es_loader.py` | ES 적재 |
| **Relationship Loader** | `ontology-data/relationships/loader.py` | **관계 별도 적재** ✨ |

### 설정 파일

| 항목 | 경로 | 프로젝트 |
|------|------|----------|
| **변환 규칙** | `ontology-data/config/entity-transform-config.json` | ontology-data |
| **타입 매핑** | `clair-ontology/entities/value-type-map.json` | clair-ontology |
| **클래스 설정** | `clair-ontology/entities/class-config.json` | clair-ontology |

### 스키마 파일

| 항목 | 경로 |
|------|------|
| **TTL 스키마** | `clair-ontology/ontology/clair/clair-v1.ttl` |
| **ES 매핑 (공통)** | `ontology-data/schemas/elasticsearch/entity-mapping-base.json` |
| **Entity 스키마** | `ontology-data/schemas/entities/` (계획) |

### 참조

| 항목 | 경로 |
|------|------|
| **ES 매핑 DTO** | `libs/blockchain/.../BlockchainEntity.kt` |

---

## 비전: AI 자동화 파이프라인

```
현재 (수동)                           미래 (AI 자동화)
─────────────                        ──────────────────

수동 크롤링                           AI Crawler
    │                                     │
    ▼                                     ▼
수동 분류 ──────────────────────▶    AI Classifier (TTL 기반)
    │                                     │
    ▼                                     ▼
수동 변환 ──────────────────────▶    AI Transformer (TTL 기반)
    │                                     │
    ▼                                     ▼
수동 검증                            SHACL Validator
    │                                     │
    ▼                                     ▼
ES 적재                               ES 적재
```

### 목표

| 단계 | 설명 | TTL 활용 |
|------|------|----------|
| **AI Crawler** | 웹/API에서 데이터 자동 수집 | `clair:dataSource` 힌트 |
| **AI Classifier** | 수집 데이터를 엔티티 타입으로 분류 | `rdfs:label`, `rdfs:comment` |
| **AI Transformer** | 원천 필드 → predicates 매핑 | `schema:domainIncludes`, `rangeIncludes` |
| **Validator** | 생성된 엔티티 검증 | SHACL Shapes |

> 📖 상세: [ai-automation.md](./ai-automation.md)

---

## 문서 라우팅

| 문서 | 내용 |
|------|------|
| ⭐ [auto-pipeline.md](./auto-pipeline.md) | **파이프라인 가이드** (현재 구현) |
| ⭐ [n8n-pipelines.md](./n8n-pipelines.md) | **n8n 운영 파이프라인** (워크플로우 상세) |
| ⭐ [entity-config-design.md](./entity-config-design.md) | **Entity Spec vs Transform 분리 설계** (개선 방향) |
| [pipeline-architecture.md](./pipeline-architecture.md) | 전체 아키텍처, 데이터 흐름, KYB 예시 |
| [ttl-to-json.md](./ttl-to-json.md) | TTL → JSON 변환 규칙, range→value_* 매핑 |
| [es-mapping-generation.md](./es-mapping-generation.md) | ES 매핑, ESLoader 사용법, 동적 매핑 문제 |
| ✅ [relationship-entity-migration.md](./relationship-entity-migration.md) | **관계 별도 적재 패턴** (구현 완료) |
| [ai-automation.md](./ai-automation.md) | AI 자동화 비전 (향후) |

---

## Related Documentation

- [온톨로지 개념](../domain/ontology/ontology.md) - TTL 스키마 개념 설명
- [Entity ID 체계](../domain/entity-id-system.md) - URI 기반 식별자
- [Elasticsearch 저장소](../storage/elasticsearch/elasticsearch.md) - ES 인덱스 구조

---

*마지막 업데이트: 2026-01-18*
