---
title: NEXY Architecture Overview
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/nexy"
triggers:
  - "NEXY 전체 구조 확인할 때"
  - "중첩 ReAct 개념 이해할 때"
  - "NEXY 시스템 개요 볼 때"
related:
  - "./react-workflow.md"
  - "./data-processing.md"
  - "./error-handling.md"
  - "./kg-ai-integration/query-routing.md"
---
# NEXY Architecture Overview

> **작성일**: 2025-12-10
> **목적**: NEXY 시스템의 전체 구조와 핵심 개념 정리

---

## TL;DR

NEXY는 **2단계 중첩 ReAct 구조**로 동작하는 Agentic RAG 시스템입니다.

| 레벨 | Agent | ReAct 사이클 단위 | 역할 |
|------|-------|------------------|------|
| **상위** | NEXY | 태스크 단위 | 질문 분해, 데이터 분석, 결과 종합 |
| **하위** | KG AI | 쿼리 단위 | 스키마 탐색, SPARQL 생성, 쿼리 실행 |

---

## 1. 시스템 구성

```mermaid
flowchart TB
    subgraph User ["사용자"]
        Q["질문: 서울 지역 물류 현황 분석해줘"]
    end

    subgraph NEXY_ReAct ["NEXY ReAct (상위 사이클)"]
        NT["Thought<br/>질문 분석 & 계획"]
        NA["Action<br/>태스크 선택 & 실행"]
        NO["Observation<br/>KG AI 결과 수신"]
    end

    subgraph KGAI_ReAct ["KG AI ReAct (하위 사이클)"]
        KT["Thought<br/>스키마 분석 & 쿼리 계획"]
        KA["Action<br/>Tool 선택"]
        KO["Observation<br/>API 결과 수신"]
    end

    subgraph Tools ["KG API Tools"]
        T1["스키마 조회"]
        T2["쿼리 검증"]
        T3["쿼리 실행"]
    end

    Q --> NT
    NT --> NA
    NA -->|"태스크 전달"| KT

    KT --> KA
    KA --> T1 & T2 & T3
    T1 & T2 & T3 --> KO
    KO -->|"추가 작업"| KT
    KO -->|"완료"| NO

    NO -->|"추가 태스크"| NT
    NO -->|"모든 태스크 완료"| Final["최종 결과"]

    style NEXY_ReAct fill:#1a1a2e,color:#fff
    style KGAI_ReAct fill:#16213e,color:#fff
    style Tools fill:#0f3460,color:#fff
```

---

## 2. 핵심 컴포넌트

### 2.1 NEXY (상위 Agent)

**역할**: 질문 분석, 태스크 오케스트레이션, 데이터 분석, 결과 종합

**Tools**:
- `call_kg_ai`: KG AI에게 태스크 전달
- `web_search`: 웹 검색 (KG에 없는 정보)
- `synthesize`: 결과 종합 & 최종 분석

**핵심 특징**:
- Thought 단계에서 LLM이 직접 데이터 분석 (트렌드, 패턴, 이상치)
- 별도 `call_analysis_ai` 불필요 → 루프 내 자연스러운 분석

### 2.2 KG AI (하위 Agent)

**역할**: 스키마 탐색, SPARQL 생성, 쿼리 검증/실행

**Tools**:
- `get_schema_entities`: 엔티티 타입 조회
- `get_schema_predicates`: Predicate 조회
- `generate_sparql`: Query AI로 SPARQL 생성
- `validate_query`: 쿼리 검증
- `execute_sparql`: 쿼리 실행

### 2.3 Query AI

**역할**: KG AI의 Tool 중 하나로, 자연어 → SPARQL 변환

> Query AI는 독립적인 ReAct Agent가 아니라, KG AI의 Tool (`generate_sparql`) 입니다.

---

## 3. 역할 정리표

| 레벨 | Agent | Thought | Action (Tools) | Observation |
|------|-------|---------|----------------|-------------|
| **상위** | NEXY | 질문 분석, 태스크 계획, **데이터 분석**, 결과 해석 | `call_kg_ai`, `web_search`, `synthesize` | KG AI 결과, 웹 검색 결과 |
| **하위** | KG AI | 스키마 분석, 쿼리 계획, 에러 분석 | `get_schema_*`, `generate_sparql`, `validate`, `execute` | 스키마 정보, 쿼리 결과 |
| - | Query AI | - | - | - |

---

## 4. 데이터 크기별 분석 전략

| 크기 | 범위 | 분석 전략 |
|------|------|----------|
| Small | ~50 nodes, ~10KB | LLM 직접 분석 가능 |
| Medium | ~500 nodes, ~100KB | LLM 직접 분석 가능 |
| Large | ~5000 nodes, ~1MB | KG AI에서 집계 요청 후 분석 |
| Very Large | 10000+ nodes, 10MB+ | 통계 쿼리만 사용 |

> NEXY 마케팅 대시보드는 대부분 Small~Medium 범위 → **LLM 직접 분석 가능**

---

## 5. 관련 문서

### Architecture 상세
- [ReAct Workflow 상세](./react-workflow.md) - LangGraph 워크플로우, Tool Binding
- [Data Processing](./data-processing.md) - 도메인별 데이터 가공
- [Error Handling](./error-handling.md) - 에러 전파, 재시도, 자가복구

### KG AI Integration
- [Query Routing](./kg-ai-integration/query-routing.md) - Query 실행 경로
- [Predicate System](./kg-ai-integration/predicate-system.md) - Predicates 관리
- [Ontology Schema](./kg-ai-integration/ontology-schema.md) - 온톨로지 스키마

### Guides
- [Streaming Guide](../guides/streaming-guide.md) - SSE 스트리밍
- [Dashboard API Guide](../guides/dashboard-api-guide.md) - API 사용 가이드

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 2.0 | 2025-12-30 | 문서 구조 리팩토링 - overview 분리 |
| 1.0 | 2025-12-10 | 초기 작성 |
