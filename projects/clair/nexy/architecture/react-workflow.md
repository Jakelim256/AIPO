---
title: NEXY ReAct Workflow
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/nexy"
triggers:
  - "NEXY ReAct 상세 구조 확인할 때"
  - "LangGraph 워크플로우 볼 때"
  - "Tool Binding 확인할 때"
related:
  - "./overview.md"
  - "./error-handling.md"
  - "./data-processing.md"
---
# NEXY ReAct Workflow

> **목적**: NEXY와 KG AI의 ReAct 패턴 상세 구현 문서

---

## TL;DR

- **NEXY**: 태스크 단위 ReAct 사이클 (질문 분해 → KG AI 호출 → 결과 분석)
- **KG AI**: 쿼리 단위 ReAct 사이클 (스키마 조회 → SPARQL 생성 → 실행)
- **Tool Binding**: LangGraph 기반 워크플로우로 구현

---

## 1. NEXY ReAct (상위 - 태스크 단위)

```mermaid
flowchart LR
    subgraph NEXY ["NEXY ReAct Cycle"]
        T1["Thought 1<br/><i>'물류 현황이니까<br/>상품, 재고, 배송 조회 필요'</i>"]
        A1["Action 1<br/>Task: 상품 조회<br/>→ KG AI 호출"]
        O1["Observation 1<br/>상품 2건 조회됨"]

        T2["Thought 2 (분석)<br/><i>'상품 데이터 분석해보니<br/>서울 집중도 높음.<br/>재고도 확인하자'</i>"]
        A2["Action 2<br/>Task: 재고 조회<br/>→ KG AI 호출"]
        O2["Observation 2<br/>재고 정보 조회됨"]

        T3["Thought 3 (분석)<br/><i>'재고 트렌드 분석 결과<br/>감소 추세 발견.<br/>배송 현황도 필요'</i>"]
        A3["Action 3<br/>Task: 배송 조회<br/>→ KG AI 호출"]
        O3["Observation 3<br/>배송 데이터 없음"]

        T4["Thought 4 (최종 분석)<br/><i>'수집된 데이터로<br/>트렌드 & 인사이트 도출'</i>"]
        Final["Final Answer<br/>종합 분석 결과"]
    end

    T1 --> A1 --> O1 --> T2 --> A2 --> O2 --> T3 --> A3 --> O3 --> T4 --> Final

    style T2 fill:#f093fb,color:#fff
    style T3 fill:#f093fb,color:#fff
    style T4 fill:#f093fb,color:#fff
```

> **Thought 단계에서 데이터 분석 수행** (보라색 표시)
> - 수집된 데이터를 LLM이 직접 분석 (트렌드, 패턴, 이상치 탐지)
> - 분석 결과에 따라 추가 데이터 조회 여부 결정

---

## 2. KG AI ReAct (하위 - 쿼리 단위)

```mermaid
flowchart LR
    subgraph KGAI ["KG AI ReAct Cycle"]
        T1["Thought 1<br/><i>'상품 조회하려면<br/>스키마부터 확인'</i>"]
        A1["Action 1<br/>get_schema_entities"]
        O1["Observation 1<br/>[Product, Warehouse]"]

        T2["Thought 2<br/><i>'Product 있네,<br/>predicate 확인하자'</i>"]
        A2["Action 2<br/>get_schema_predicates"]
        O2["Observation 2<br/>[addressRegion, ...]"]

        T3["Thought 3<br/><i>'addressRegion으로<br/>서울 필터링 가능'</i>"]
        A3["Action 3<br/>generate_sparql"]
        O3["Observation 3<br/>SPARQL 생성됨"]

        T4["Thought 4<br/><i>'쿼리 검증하자'</i>"]
        A4["Action 4<br/>validate_query"]
        O4["Observation 4<br/>{valid: true}"]

        T5["Thought 5<br/><i>'검증 통과, 실행!'</i>"]
        A5["Action 5<br/>execute_sparql"]
        O5["Observation 5<br/>결과 2건"]

        Final["Return to NEXY"]
    end

    T1 --> A1 --> O1 --> T2 --> A2 --> O2 --> T3 --> A3 --> O3 --> T4 --> A4 --> O4 --> T5 --> A5 --> O5 --> Final
```

---

## 3. 중첩 구조 시각화

```mermaid
flowchart TB
    subgraph Outer ["NEXY ReAct (상위)"]
        direction TB
        NT1["Thought"] --> NA1["Action: call_kg_ai"]

        subgraph Inner ["KG AI ReAct (하위)"]
            direction LR
            KT["T"] --> KA["A"] --> KO["O"]
            KO -.->|"loop"| KT
        end

        NA1 --> Inner
        Inner --> NO1["Observation"]
        NO1 -.->|"next task"| NT1
    end

    style Outer fill:#1a1a2e,color:#fff
    style Inner fill:#16213e,color:#fff
```

---

## 4. Sequence Diagram

```mermaid
sequenceDiagram
    autonumber
    participant User as 사용자
    participant NEXY as NEXY
    participant KGAI as KG AI
    participant KGAPI as KG API
    participant ES as ES

    User->>NEXY: "서울 지역 물류 현황 분석해줘"

    rect rgb(50, 50, 100)
        Note over NEXY: Thought 1: 태스크 계획
        NEXY->>KGAI: Task: "서울 지역 상품 조회"
    end

    rect rgb(30, 60, 90)
        Note over KGAI: KG AI ReAct Cycle
        KGAI->>KGAPI: GET /schema/entities
        KGAPI-->>KGAI: ["Product", "Warehouse"]
        KGAI->>KGAPI: POST /query/sparql
        KGAPI->>ES: Query
        ES-->>KGAPI: Results
        KGAPI-->>KGAI: {results: [...], count: 2}
    end

    KGAI-->>NEXY: Task 결과: 상품 2건

    rect rgb(50, 50, 100)
        Note over NEXY: Thought 2: 데이터 분석 + 다음 태스크
        NEXY->>KGAI: Task: "서울 지역 재고 현황"
    end

    KGAI-->>NEXY: Task 결과: 재고 정보

    rect rgb(50, 50, 100)
        Note over NEXY: Thought 3: 종합 분석
        NEXY->>NEXY: 결과 종합 & 분석
    end

    NEXY-->>User: 종합 분석 결과
```

---

## 5. Tool 정의

### 5.1 NEXY Tools

| Tool | 설명 | 용도 |
|------|------|------|
| `call_kg_ai` | KG AI에게 태스크 전달 | KG 데이터 조회 |
| `web_search` | 외부 웹 검색 | KG에 없는 정보 |
| `synthesize` | 결과 종합 & 분석 | 최종 답변 생성 |

> **데이터 분석은 별도 Tool이 아닌 Thought 단계에서 수행**

### 5.2 KG AI Tools

| Tool | API | 용도 |
|------|-----|------|
| `get_schema_entities` | GET /schema/entities | 엔티티 타입 목록 |
| `get_schema_predicates` | GET /schema/predicates | predicate 목록 |
| `generate_sparql` | Query AI 호출 | SPARQL 생성 |
| `validate_query` | POST /query/validate | 쿼리 검증 |
| `execute_sparql` | POST /query/sparql | 쿼리 실행 |

---

## 6. Thought 기반 분석 흐름

```mermaid
flowchart TB
    subgraph ReAct ["NEXY ReAct Loop"]
        T1["Thought 1<br/>질문 분석 & 계획"]
        A1["Action 1<br/>call_kg_ai"]
        O1["Observation 1<br/>데이터 수신"]

        T2["Thought 2 (분석)<br/>━━━━━━━━━━━━<br/>- 데이터 크기 확인<br/>- 트렌드/패턴 분석<br/>- 추가 조회 필요?"]

        Decision{{"분석 결과"}}

        A2_more["Action 2<br/>추가 call_kg_ai<br/>(상세 데이터)"]
        A2_done["Action 2<br/>synthesize<br/>(최종 답변)"]
    end

    T1 --> A1 --> O1 --> T2 --> Decision
    Decision -->|"더 필요"| A2_more
    Decision -->|"충분함"| A2_done
    A2_more --> O1

    style T2 fill:#f093fb,color:#fff
```

---

## 7. 분석 프롬프트 가이드

NEXY Thought 단계에서 다음 관점으로 분석:

| 분석 유형 | 설명 | 예시 |
|----------|------|------|
| **트렌드** | 시간에 따른 변화 패턴 | "지난 주 대비 15% 증가" |
| **비교** | 카테고리/지역별 차이 | "부산이 서울보다 2배 지연" |
| **이상치** | 평균에서 벗어난 값 | "3/15 배송량이 평소의 3배" |
| **상관관계** | 지표 간 연관성 | "재고 감소 시 배송 지연 증가" |

---

## 8. 대용량 데이터 처리

대용량 데이터의 경우, **KG AI 단계에서 집계**를 요청:

```
사용자: "이번 달 전체 배송 트렌드 분석해줘"
         │
         ▼
┌─────────────────────────────────────────┐
│ Thought 1:                              │
│ "전체 데이터는 너무 클 수 있으니        │
│  일별 집계부터 요청하자"                │
│                                         │
│ Action: call_kg_ai                      │
│    "일별 배송 건수 집계 (GROUP BY)"     │
└─────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────┐
│ Observation: 30개 데이터포인트          │
│ (일별 집계 결과 - LLM 분석 가능 크기)   │
└─────────────────────────────────────────┘
         │
         ▼
┌─────────────────────────────────────────┐
│ Thought 2 (분석):                       │
│ "3/15에 급증이 보인다.                  │
│  해당 날짜 상세 데이터를 보자"          │
│                                         │
│ Action: call_kg_ai                      │
│    "3/15 배송 상세 데이터"              │
└─────────────────────────────────────────┘
         │
         ▼
      점진적 Drill-down으로 인사이트 도출
```

---

## 9. 구현 체크리스트

### NEXY
- [ ] ReAct 프롬프트 적용
- [ ] Tool 정의: `call_kg_ai`, `web_search`, `synthesize`
- [ ] Thought 단계 분석 로직 (데이터 분석, 트렌드 탐지)
- [ ] Thought 로깅
- [ ] 대용량 데이터 감지 시 집계 요청 로직

### KG AI
- [ ] ReAct 프롬프트 적용
- [ ] Tool 정의: `get_schema_*`, `validate`, `execute`
- [ ] Thought 로깅
- [ ] 집계 쿼리 지원 (GROUP BY, COUNT, AVG 등)

### KG API
- [ ] `GET /schema/entities` 구현
- [ ] `GET /schema/predicates` 구현
- [ ] `POST /query/validate` 구현
- [ ] 집계 쿼리 결과 형식 지원

---

## Related Documentation

- [Architecture Overview](./overview.md) - 전체 구조 개요
- [Error Handling](./error-handling.md) - 에러 전파 및 재시도
- [Data Processing](./data-processing.md) - 도메인별 데이터 가공

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 2.0 | 2025-12-30 | 문서 구조 리팩토링 - react-workflow 분리 |
| 1.0 | 2025-12-10 | 초기 작성 |
