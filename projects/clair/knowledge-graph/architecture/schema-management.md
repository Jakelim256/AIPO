---
akb_type: node
triggers:
  - schema
  - ontology
  - discovery api
  - single source of truth
related:
  - ../knowledge-graph.md
  - ../ai-assistant/nl2sparql-design.md
  - ../../nexy/nexy.md
  - ../../domain/ontology/ontology.md
---

# Schema Management Architecture

Knowledge Graph의 스키마 관리 아키텍처 - Single Source of Truth 원칙

## TL;DR

- **문제**: Discovery API, Ontology JSON, Planning Prompts에서 스키마 정보 중복/충돌
- **해결**: 역할 분리 + 직접 호출 아키텍처
  - **KG API (Kotlin, 8003)**: Discovery API - "무엇이 존재하는가" (ES 직접 조회)
  - **KG AI (Python, 8004)**: NL2SPARQL - AI가 쿼리 생성 (JSON은 프롬프트 컨텍스트용)
  - **NEXY**: KG API 직접 호출 (Wrapper 불필요)
- **핵심**: Ontology JSON은 **AI 프롬프트 전용** (API enrichment 아님)

---

## 아키텍처 개요

```
┌─────────────────────────────────────────────────────────────┐
│                    Single Source of Truth                    │
├─────────────────────────────────────────────────────────────┤
│  KG API (Kotlin, :8003)                                      │
│  ┌─────────────────────────────────────────────────────────┐│
│  │  Discovery API: "무엇이 존재하는가"                       ││
│  │  - /ontology/types         → Entity Types                ││
│  │  - /ontology/types/{t}/predicates → Predicates           ││
│  │  - /ontology/graphs        → Graph URIs                  ││
│  │  ※ ES 직접 조회 (실제 데이터 기준)                        ││
│  └─────────────────────────────────────────────────────────┘│
├─────────────────────────────────────────────────────────────┤
│                           ↑ 직접 호출                        │
│                           │                                  │
│  ┌────────────────────────┴────────────────────────────────┐│
│  │  NEXY (Python)              KG AI (Python, :8004)        ││
│  │  - Schema Discovery         - NL2SPARQL                  ││
│  │  - Planning 단계에서         - JSON은 내부 프롬프트용      ││
│  │    KG API 직접 호출          - LLM 컨텍스트 생성          ││
│  └─────────────────────────────────────────────────────────┘│
└─────────────────────────────────────────────────────────────┘
```

---

## 컴포넌트별 역할

### KG API (Kotlin, :8003) - Discovery API

**역할**: ES에 실제 존재하는 데이터 정보 (Single Source of Truth)

**엔드포인트**:

| Endpoint | 설명 |
|----------|------|
| `GET /api/v1/knowledge-graph/ontology/types` | Entity Types 목록 |
| `GET /api/v1/knowledge-graph/ontology/types/{type}/predicates` | 특정 Entity의 Predicates |
| `GET /api/v1/knowledge-graph/ontology/graphs` | Graph URIs 목록 |
| `GET /api/v1/knowledge-graph/ontology/stats` | 통계 정보 |

**특징**:
- ES 직접 조회 (실제 데이터 기준)
- 1시간 캐시 (TTL)
- 새 데이터 적재 시 자동 반영
- **NEXY, KG AI 모두 이 API 직접 호출**

### Ontology JSON (AI 프롬프트 전용)

**역할**: LLM이 쿼리 생성 시 참고하는 컨텍스트 정보

**위치**: `apps/knowledge-graph/ai-assistant/prompts/ontologies/*.json`

**용도**:
- Entity 설명 (korean_name, description)
- 쿼리 패턴 예시 (query_patterns)
- **NL2SPARQL 프롬프트 생성에만 사용**
- **API 응답 enrichment에는 사용 안 함**

**특징**:
- 정적 파일 (수동 업데이트)
- KG AI 내부 전용
- NEXY가 직접 접근하지 않음

### NEXY - Schema Discovery

**역할**: Planning 단계에서 조회 가능한 데이터 파악

**구현**: `thinking_ai.py`의 `_initialize_schema_context()`

**흐름**:

```
1. plan_next_query() 호출
2. _initialize_schema_context() 실행
   → KG API (8003) Discovery API 직접 호출
3. _format_schema_context_for_planning() 실행
   → 프롬프트용 텍스트 생성
4. system_prompt에 주입
5. AI가 실제 존재하는 데이터만 쿼리
```

**키워드 매핑** (`thinking_ai.py`):

```python
keyword_mappings = {
    # 물류 도메인
    "물류": ["Product", "Warehouse", "Order", "Shipment", "Carrier"],
    "배송": ["Shipment", "Carrier", "Order"],
    "재고": ["Product", "Warehouse"],
    # KYB/KYC 도메인
    "기업": ["Organization"],
    # 블록체인 도메인
    "거래": ["BlockchainTransferAction", "BlockchainTradeAction"],
    # ...
}
```

### KG AI - SchemaService (내부용)

**역할**: NL2SPARQL 쿼리 검증 시 predicate 유효성 확인

**위치**: `apps/knowledge-graph/ai-assistant/services/schema_service.py`

**용도**:
- LLM이 생성한 쿼리에서 사용한 predicate가 유효한지 검증
- **외부 API 노출 없음** (내부 서비스)
- Discovery API (KG API) 결과 캐싱

---

## 규칙 (CRITICAL)

### DO

- **Predicates는 KG API Discovery만 신뢰** (ES 실제 데이터)
- 새 Entity Type 추가 시 Discovery API 자동 반영
- JSON은 **AI 프롬프트 컨텍스트 용도로만** 사용
- 키워드 매핑 업데이트 시 `thinking_ai.py` 수정
- **NEXY → KG API (8003) 직접 호출** (Wrapper 불필요)

### DON'T

- JSON에 predicates 목록 하드코딩 (Discovery와 중복)
- Planning prompts에 Entity Types 하드코딩 (동적 주입 사용)
- **KG AI를 Schema Discovery Wrapper로 사용** (직접 KG API 호출)
- Discovery API 결과 무시하고 추측
- JSON 파일을 API 응답 enrichment에 사용

---

## 호출 관계 요약

```
┌─────────────────────────────────────────────────────────────┐
│                         호출 관계                            │
├─────────────────────────────────────────────────────────────┤
│                                                             │
│   NEXY                                                      │
│   ├── Schema Discovery ──────────→ KG API (:8003)           │
│   │   (discover_entities,          /ontology/types          │
│   │    discover_predicates)        /ontology/predicates     │
│   │                                                         │
│   └── Graph Query ───────────────→ KG AI (:8004)            │
│       (query_graph)                /ai/graph-query          │
│                                    └── NL2SPARQL            │
│                                        └── SchemaService    │
│                                            (내부 검증용)     │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

---

## Graceful Degradation

| 상황 | 동작 |
|------|------|
| KG API (8003) 실패 시 | 빈 결과 반환, 에러 로깅 |
| JSON 파일 누락 시 | Discovery 데이터만으로 동작 |
| 캐시 불일치 | TTL 후 자동 갱신 (1시간) |

---

## 관련 파일

| 파일 | 역할 |
|------|------|
| `nexy/backend/services/kg_ai_client.py` | NEXY → KG API 직접 호출 |
| `knowledge-graph/ai-assistant/services/schema_service.py` | KG AI 내부 predicate 검증 |
| `knowledge-graph/ai-assistant/prompts/ontologies/*.json` | AI 프롬프트 컨텍스트 (내부용) |
| `nexy/backend/agents/thinking_ai.py` | Dynamic Schema Injection |
| KG API (Kotlin) `/ontology/*` | Discovery API (Single Source of Truth) |

---

## Related Documentation

- [Knowledge Graph Hub](../knowledge-graph.md) - KG 전체 개요
- [NL2SPARQL Design](../ai-assistant/nl2sparql-design.md) - AI 쿼리 생성
- [NEXY Hub](../../nexy/nexy.md) - Agentic RAG 시스템
- [Ontology](../../domain/ontology/ontology.md) - 도메인 모델

---

*Last Updated: 2026-01-05*
