---
title: NEXY Error Handling & Retry Architecture
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/nexy"
triggers:
  - "NEXY 에러 처리 확인할 때"
  - "재시도 로직 볼 때"
  - "Self-healing 쿼리 개선 확인할 때"
  - "KG AI suggestions 활용 패턴 볼 때"
related:
  - "./overview.md"
  - "./react-workflow.md"
  - "./data-processing.md"
---
# NEXY Error Handling & Retry Architecture

## TL;DR

NEXY의 에러 처리 및 자가 복구 시스템 문서입니다.

- **에러 전파**: 하위(KG AI) 실패 → 상위(NEXY)가 Observation으로 받아서 대안 Action
- **재시도**: KG AI 내부 3회 + NEXY 도메인 3회 = 최대 9회 기회
- **자가 복구**: Suggestions Accumulation → Gemini Query Refinement → Re-execution

---

## 1. 에러 전파 및 복구

```mermaid
flowchart TD
    subgraph NEXY ["NEXY"]
        NT["Thought: 배송 조회하자"]
        NA["Action: call_kg_ai"]
        NO["Observation: 실패"]
        NT2["Thought: 대안 찾자"]
        NA2["Action: web_search"]
    end

    subgraph KGAI ["KG AI"]
        KT["Thought: 스키마 확인"]
        KA["Action: get_schema"]
        KO["Observation:<br/>Shipment 없음"]
        KT2["Thought: 엔티티 없음,<br/>실패 반환"]
    end

    NT --> NA
    NA --> KT
    KT --> KA
    KA --> KO
    KO --> KT2
    KT2 -->|"실패 + 이유"| NO
    NO --> NT2
    NT2 --> NA2

    style KO fill:#ff6b6b,color:#fff
    style NO fill:#ff6b6b,color:#fff
    style NT2 fill:#4ecdc4,color:#000
```

**핵심**: 하위(KG AI)에서 실패해도 상위(NEXY)가 **Observation으로 받아서 대안 Action** 수행

---

## 2. 3-Level Retry Architecture

```mermaid
graph TB
    subgraph Level1["Level 1: KG AI Internal (3회)"]
        QG[Query Generation]
        QV[Query Validation]
        QC[Query Correction]
        QE[Query Execution]

        QG --> QV
        QV -->|invalid| QC
        QC --> QG
        QV -->|valid| QE
    end

    subgraph Level2["Level 2: NEXY Domain (3회)"]
        VR[Verify Results]
        RF[Reflect & Fix]
        SR[Should Retry?]

        VR --> SR
        SR -->|retry| RF
        RF -->|refined| Execute
    end

    subgraph Level3["Level 3: Final Synthesis"]
        SY[Synthesize Insights]
        EM[Error Message]

        SR -->|no retry| SY
        SY -->|success| Response
        SY -->|failure| EM
    end

    Execute --> Level1
    Level1 --> VR
```

### 개선 사항

| 항목 | Before (v1) | After (v2) |
|------|-------------|------------|
| NEXY 재시도 횟수 | 1회 | **3회** |
| `empty_results` 재시도 | 불가능 | **가능** |
| KG AI suggestions 활용 | 무시됨 | **자동 쿼리 개선에 활용** |
| 최종 에러 메시지 | 정적 텍스트 | **AI suggestions 동적 표시** |

---

## 3. Workflow State Diagram

```mermaid
stateDiagram-v2
    [*] --> plan_queries
    plan_queries --> execute_queries
    execute_queries --> verify_results

    verify_results --> synthesize: is_valid=true
    verify_results --> synthesize: retry_count >= 3
    verify_results --> reflect_and_fix: can retry

    reflect_and_fix --> execute_queries: refined queries

    synthesize --> [*]
```

---

## 4. Core Components

### 4.1 AgentState Schema

**새로 추가된 필드** (`schemas/agent_state.py`):

```python
class AgentState(TypedDict):
    # Phase 1: Verification
    verification: Optional[VerificationResult]  # 검증 결과
    reflection_count: int                       # 반성 횟수

    # Phase 2: NEXY-level Retry with Suggestions
    nexy_retry_count: int                       # 현재 NEXY 재시도 횟수
    max_nexy_retries: int                       # 최대 NEXY 재시도 (기본 3)
    accumulated_suggestions: List[str]          # KG AI suggestions 누적
    retry_context: Optional[str]                # 재시도 컨텍스트
```

### 4.2 Workflow Routing

**파일**: `agents/workflow.py`

```python
def should_retry(state: AgentState) -> str:
    """
    Conditional routing after verification.

    Returns:
        - "reflect_and_fix": 재시도 가능
        - "synthesize": 재시도 불가 또는 완료
    """
    verification = state.get("verification")
    nexy_retry_count = state.get("nexy_retry_count", 0)
    max_nexy_retries = state.get("max_nexy_retries", 3)

    # Case 1: 검증 통과 → synthesize
    if verification and verification.get("is_valid"):
        return "synthesize"

    # Case 2: 최대 재시도 도달 → synthesize
    if nexy_retry_count >= max_nexy_retries:
        return "synthesize"

    # Case 3: 재시도 가능한 issue_type
    issue_type = verification.get("issue_type") if verification else None
    if issue_type in ["unknown_predicate", "domain_mismatch", "empty_results"]:
        return "reflect_and_fix"

    # Case 4: 그 외 → synthesize
    return "synthesize"
```

### 4.3 Issue Type별 처리

| Issue Type | 처리 방법 | 재시도 |
|------------|----------|--------|
| `unknown_predicate` | Gemini로 올바른 predicate 제안 | O |
| `domain_mismatch` | 도메인 용어 매핑 | O |
| `empty_results` | suggestions 기반 쿼리 재구성 | O |
| `execution_error` | 로깅 후 에러 반환 | X |

---

## 5. Reflector (Self-Healing)

**파일**: `agents/reflector.py`

### 5.1 Suggestions 기반 쿼리 개선

```python
async def _refine_queries_with_suggestions(
    self,
    required_queries: List,
    suggestions: List[str],
    user_question: str,
    retry_count: int
) -> List:
    """
    KG AI suggestions를 분석하여 쿼리를 개선합니다.

    개선 전략:
    1. 필터 완화 (지역, 날짜 제한 제거)
    2. entity_type 변경 (Product → Inventory)
    3. 필드 변경 (존재 가능성 높은 필드로)
    4. 질문 재해석
    """
```

### 5.2 Gemini Prompt 구조

```
당신은 Knowledge Graph 쿼리 최적화 전문가입니다.

**원본 사용자 질문**: {user_question}
**AI 권장 사항**: {suggestions_text}
**현재 쿼리 목록**: {queries_json}
**재시도 횟수**: {retry_count}회

**개선 전략**:
1. 필터 완화
2. entity_type 변경
3. 필드 변경
4. 질문 재해석

**출력 형식 (JSON)**: { queries: [...], changes_made: "...", confidence: 0.7 }
```

### 5.3 reflect_and_fix 메서드

```python
async def reflect_and_fix(self, state: AgentState) -> Dict[str, Any]:
    issue_type = verification.get("issue_type")

    if issue_type == "unknown_predicate":
        required_queries = await self._fix_unknown_predicates(...)

    elif issue_type == "empty_results":
        required_queries = await self._refine_queries_with_suggestions(
            required_queries,
            state.get("accumulated_suggestions", []),
            state.get("user_question", ""),
            nexy_retry_count
        )

    return {
        **state,
        "required_queries": required_queries,
        "query_results": [],  # 결과 초기화
        "nexy_retry_count": nexy_retry_count + 1,
        "verification": None,  # 검증 초기화
    }
```

---

## 6. Suggestions Accumulation

**파일**: `agents/thinking_ai.py`

### 6.1 Suggestions 누적 로직

```python
# execute_via_thinking_query_ai() 내부
for result in results:
    suggestions = result.get("suggestions", [])
    if suggestions:
        accumulated = state.get("accumulated_suggestions", [])
        for suggestion in suggestions:
            if suggestion and suggestion not in accumulated:
                accumulated.append(suggestion)
        state["accumulated_suggestions"] = accumulated
        logger.info(f"Accumulated {len(suggestions)} suggestions (total: {len(accumulated)})")
```

### 6.2 동적 에러 메시지 생성

```python
def _format_empty_results_message(
    self,
    failed_tasks: List[str],
    details: Dict[str, Any],
    suggestions: List[str] = None
) -> str:
    msg_parts = ["데이터 조회 결과가 없습니다."]

    # AI suggestions 동적 표시
    if suggestions:
        msg_parts.append("**AI 권장 사항**:")
        for i, suggestion in enumerate(suggestions, 1):
            msg_parts.append(f"{i}. {suggestion}")
    else:
        msg_parts.append("**권장 사항**:")
        msg_parts.append("1. 검색 조건을 넓혀서 다시 시도해보세요")

    return "\n".join(msg_parts)
```

---

## 7. Data Flow

### 재시도 흐름

```mermaid
sequenceDiagram
    participant User
    participant NEXY as NEXY (Thinking AI)
    participant R as Reflector
    participant G as Gemini
    participant KG as KG AI
    participant ES as Elasticsearch

    User->>NEXY: "전국 재고 현황"
    NEXY->>NEXY: plan_queries()

    loop 최대 3회 재시도
        NEXY->>KG: execute_via_thinking_query_ai()
        KG->>ES: Query
        ES-->>KG: Empty Results
        KG-->>NEXY: [] + suggestions
        NEXY->>NEXY: accumulate suggestions
        NEXY->>R: verify_results() ✗
        R->>R: issue_type = "empty_results"

        alt retry_count < 3
            R->>G: _refine_queries_with_suggestions()
            G-->>R: Refined queries
            R->>NEXY: Updated state
        else retry_count >= 3
            R->>NEXY: Proceed to synthesize
        end
    end

    NEXY->>NEXY: synthesize_insights()
    NEXY-->>User: 결과 또는 AI 권장사항
```

---

## 8. 최종 실패 시 사용자 메시지

```
데이터 조회 결과가 없습니다.

**가능한 원인**:
- Task: get_inventory
  - 신뢰도: 0.45 (낮음)
  - 이유: Low confidence with empty results

**AI 권장 사항**:
1. 특정 지역(서울, 부산 등)을 지정해서 검색해 보세요
2. 재고가 아닌 주문 데이터를 먼저 확인해 보세요
3. 날짜 범위를 최근 30일로 설정해 보세요

더 구체적인 도움이 필요하시면 질문을 바꿔서 다시 시도해주세요.
```

---

## 9. 테스트 결과

### 시나리오: "전국 재고 현황 알려줘"

**Before (v1)**:
- 결과: 빈 응답
- 재시도: 0회
- 메시지: "데이터가 없습니다"

**After (v2)**:
- 결과: 4개 인사이트 생성
- 재시도: 1-2회 (자동 쿼리 개선)
- 메시지: "대구와 부산 창고의 특정 제품 재고 부족이 예상됩니다"

---

## 10. Design Decisions (ADRs)

### Decision 1: Suggestions Accumulation Pattern

**Context**: KG AI가 반환하는 suggestions가 여러 번의 요청에 걸쳐 다양하게 생성됨

**Decision**: List에 중복 없이 누적하여 저장

**Rationale**:
- 여러 번의 시도에서 얻은 인사이트를 종합 활용
- 중복 제거로 불필요한 반복 방지
- 최종 에러 메시지에서 풍부한 권장사항 제공

### Decision 2: 3회 재시도 제한

**Context**: 무한 재시도 방지 필요

**Decision**: NEXY 레벨에서 최대 3회로 제한 (`max_nexy_retries=3`)

**Rationale**:
- KG AI 내부 3회 × NEXY 3회 = 최대 9회 기회
- 응답 시간 제한 (3회 × ~5초 = ~15초 이내)

### Decision 3: Gemini를 통한 Query Refinement

**Context**: 실패한 쿼리를 어떻게 개선할지 결정 필요

**Decision**: Gemini LLM에 suggestions와 원본 쿼리를 제공하여 개선안 생성

**Rationale**:
- 규칙 기반보다 유연한 쿼리 개선
- 자연어 suggestions를 이해하고 쿼리에 반영

---

## 11. 구현 파일

| 파일 | 변경 내용 | 라인 |
|------|----------|------|
| `schemas/agent_state.py` | 4개 필드 추가 | 72-76 |
| `agents/workflow.py` | `should_retry()` 로직 확장 | 27-66 |
| `agents/workflow.py` | `create_initial_state()` 수정 | 119-142 |
| `agents/thinking_ai.py` | suggestions 누적 로직 | 113+ |
| `agents/thinking_ai.py` | 동적 에러 메시지 | 436-486 |
| `agents/reflector.py` | `empty_results` 처리 | 168-220 |
| `agents/reflector.py` | `_refine_queries_with_suggestions()` 신규 | 337-452 |

---

## Related Documentation

- [Overview](./overview.md) - 전체 구조 개요
- [ReAct Workflow](./react-workflow.md) - ReAct 패턴 상세
- [Data Processing](./data-processing.md) - 도메인별 데이터 가공

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 2.0 | 2025-12-30 | 문서 구조 리팩토링 - 에러 전파 + 재시도 통합 |
| 1.0 | 2024-12-09 | 초기 재시도 아키텍처 문서 작성 |
