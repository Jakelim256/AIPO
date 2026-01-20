---
title: KG AI Query Routing
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/nexy"
triggers:
  - "NEXY Query 실행 경로 확인할 때"
  - "KG AI Client 연동 볼 때"
  - "query_ai.py 사용 여부 확인할 때"
related:
  - "./predicate-system.md"
  - "./ontology-schema.md"
  - "../overview.md"
---
# KG AI Query Routing

## TL;DR

NEXY는 KG AI Assistant를 통해 SPARQL 쿼리를 실행합니다.

- **실행 경로**: NEXY ThinkingAI → KG AI Client → KG AI Assistant (port 8004) → ThinkingQueryAI
- **사용 안 됨**: `apps/nexy/backend/agents/query_ai.py` (mock data only)
- **Predicates 위치**: `apps/knowledge-graph/ai-assistant/agents/thinking_query_ai.py:260-335`

---

## 1. Query 실행 흐름

```mermaid
sequenceDiagram
    participant User as 사용자 (Frontend)
    participant Thinking as NEXY ThinkingAI
    participant KGClient as KG AI Client
    participant KGAssist as KG AI Assistant
    participant ES as Elasticsearch

    User->>Thinking: "서울 강남 광고 성과가 왜 떨어졌어?"

    Thinking->>Thinking: 1. Planning (쿼리 계획)
    Note over Thinking: 5개 쿼리 계획<br/>- Campaign<br/>- AdSpend<br/>- Order<br/>- Product<br/>- Shipment

    loop 각 쿼리
        Thinking->>KGClient: graph_query(question, entity_types)
        KGClient->>KGAssist: POST /api/v1/graph/query
        KGAssist->>KGAssist: ThinkingQueryAI.query()
        Note over KGAssist: 1. NL → SPARQL 변환<br/>2. _pre_check_query()<br/>3. 쿼리 실행
        KGAssist->>ES: SPARQL → ES Query
        ES-->>KGAssist: Results

        alt 쿼리 성공
            KGAssist-->>KGClient: QueryResults (confidence: 0.95)
        else 쿼리 실패
            KGAssist->>KGAssist: 자가 수정 (max 3회)
            KGAssist-->>KGClient: QueryResults (confidence: 0.35)
        end

        KGClient-->>Thinking: 쿼리 결과
        Thinking->>User: SSE Event (query_result)
    end

    Thinking->>Thinking: 2. Thinking (인사이트 생성)
    Thinking->>User: SSE Event (insight)
```

---

## 2. query_ai.py 사용 안 됨

```python
# apps/nexy/backend/agents/query_ai.py
# TODO: Implement actual SPARQL execution against Elasticsearch
# For now, return mock data based on task type
return QueryResult(
    task_id=task.task_id,
    status="success",
    sparql_query=sparql,
    raw_data=mock_data,  # Always returns mock!
)
```

**실제 사용되는 파일**:

| 파일 | 역할 |
|------|------|
| `apps/knowledge-graph/ai-assistant/agents/thinking_query_ai.py` | 실제 SPARQL 생성 |
| `apps/knowledge-graph/ai-assistant/services/thinking_query_service.py` | 쿼리 서비스 |
| `apps/knowledge-graph/ai-assistant/api/graph_query_router.py` | API 라우터 |

---

## 3. RAG Entity Extraction

### 배경: 주소 추상화 문제

**문제 상황**:
- NEXY ThinkingAI가 쿼리 계획 시 goal을 추상화
- LLM이 구체적인 주소를 "주어진 지갑 주소"로 변환
- KG AI가 주소를 찾지 못해 0 results 반환

**예시**:
```
사용자: "0x28c6c06298d514db089934071355e5743bf21d60 이 주소가 뭐야?"
    ↓ NEXY ThinkingAI (LLM 호출)
goal: "주어진 지갑 주소의 기본 정보를 조회합니다"  ← 주소 제거됨!
    ↓ KG AI
"어떤 주소를 조회해야 하지?" → 0 results
```

### 해결: RAG Pre-processing

**원리**: LLM 호출 전에 엔티티를 추출하여 별도 보존

```mermaid
sequenceDiagram
    participant User as 사용자
    participant Extract as Entity Extractor
    participant LLM as NEXY LLM
    participant KGAI as KG AI
    participant ES as Elasticsearch

    User->>Extract: "0x28c6c06... 주소가 뭐야?"
    Extract->>Extract: Regex 추출
    Note over Extract: extracted_entities:<br/>["0x28c6c06..."]

    Extract->>LLM: 질문 전달
    LLM->>LLM: Goal 추상화
    Note over LLM: goal: "주어진 지갑<br/>주소의 기본 정보"

    LLM->>KGAI: GraphQueryRequest<br/>+ extracted_entities
    KGAI->>KGAI: PreDiscovery
    Note over KGAI: extracted_entities<br/>우선 사용!

    KGAI->>ES: Entity 존재 확인
    ES-->>KGAI: Found!
    KGAI->>ES: SPARQL 쿼리 실행
    ES-->>KGAI: 86 nodes, 100 edges
    KGAI-->>User: 결과 반환
```

### 구현 파일

**NEXY 측**:

| 파일 | 변경 내용 |
|------|----------|
| `apps/nexy/backend/utils/entity_extractor.py` | 신규 - Regex 기반 엔티티 추출 |
| `apps/nexy/backend/agents/thinking_ai.py` | LLM 호출 전 엔티티 추출 로직 추가 |
| `apps/nexy/backend/schemas/agent_state.py` | `QueryTask.extracted_entities` 필드 추가 |
| `apps/nexy/backend/services/kg_ai_client.py` | `extracted_entities` 파라미터 전달 |

**KG AI 측**:

| 파일 | 변경 내용 |
|------|----------|
| `apps/knowledge-graph/ai-assistant/schemas/graph_query.py` | `extracted_entities` 필드 추가 |
| `apps/knowledge-graph/ai-assistant/agents/kg_react_agent.py` | PreDiscovery에서 `extracted_entities` 우선 사용 |

### 지원하는 엔티티 타입

| 타입 | 패턴 | 예시 |
|------|------|------|
| EVM 주소 | `0x[a-fA-F0-9]{40}` | `0x28c6c0629...` |
| Tron 주소 | `T[A-Za-z1-9]{33}` | `TDNaLds1A1...` |
| Bitcoin 주소 | `bc1\|[13][a-zA-Z0-9]{25,39}` | `bc1qxy...` |
| Tx Hash (EVM) | `0x[a-fA-F0-9]{64}` | `0xabc123...` |
| Tx Hash (Tron) | `[a-fA-F0-9]{64}` (0x 없음) | `abc123...` |

### 로그 확인

RAG 동작 여부 확인 (KG AI 로그):
```
[RAG] Received extracted_entities from NEXY: ['0x28c6c06...']
[PreDiscovery] Using extracted_entities: ['0x28c6c06...']
[PreDiscovery] Entity found: BlockchainAccount
```

---

## 4. 트러블슈팅

### 문제 1: 쿼리가 계속 실패 (35% confidence)

**증상**:
```
Query 1 (campaigns): FAILED after 3 attempts, confidence: 35%
Query 2 (orders): FAILED after 3 attempts, confidence: 35%
```

**원인**:
- `known_predicates`에 NEXY domain predicates가 없음
- ThinkingQueryAI가 `clair:spend`, `clair:conversions` 등을 unknown으로 판단

**해결**:
1. `thinking_query_ai.py:260-335`에 predicates 추가
2. KG AI Assistant 재시작

```bash
lsof -ti:8004 | xargs kill 2>/dev/null
cd apps/knowledge-graph/ai-assistant
python3 main.py > /tmp/kg-ai-assistant.log 2>&1 &
```

### 문제 2: query_ai.py 수정해도 반영 안 됨

**원인**:
- `query_ai.py`는 사용되지 않음 (mock data only)
- 실제로는 KG AI Assistant의 `thinking_query_ai.py` 사용

**해결**:
- KG AI Assistant 코드를 수정해야 함
- 포트 8004에서 실행 중인 서비스 확인

---

## Related Documentation

- [Predicate System](./predicate-system.md) - Predicates 관리
- [Ontology Schema](./ontology-schema.md) - 온톨로지 스키마
- [Overview](../overview.md) - 전체 구조

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 2.0 | 2025-12-30 | 문서 구조 리팩토링 - query-routing 분리 |
| 1.0 | 2025-12-10 | 초기 작성 |
