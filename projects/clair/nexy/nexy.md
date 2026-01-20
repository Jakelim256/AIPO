---
title: Nexy - Agentic RAG System
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/nexy"
  - "topic/agentic-rag"
  - "topic/graph-rag"
triggers:
  - "Nexy 시스템 확인할 때"
  - "Agentic RAG 아키텍처 볼 때"
  - "NEXY + KG AI 구조 이해할 때"
related:
  - "../knowledge-graph/ai-assistant/ai-assistant.md"
  - "../knowledge-graph/knowledge-graph.md"
  - "../business/business.md"
---
# Nexy - Agentic RAG System

> 블록체인 조사를 위한 Agentic RAG 시스템

---

## TL;DR

- **Nexy = Agentic RAG**: 여러 RAG 도구를 ReAct 패턴으로 오케스트레이션
- **KG AI Assistant = Graph RAG**: Knowledge Graph 기반 검색 + LLM 생성
- **계층 구조**: NEXY (상위 Agent) → KG AI (하위 Agent) → KG API (데이터)

---

## Agentic RAG란?

### 일반 RAG의 한계

일반적인 RAG는 **단일 검색-생성** 패턴:

```
질문 → 검색 → 결과로 프롬프트 → 응답
```

**문제점**:
- 복잡한 질문에 단일 검색으로 부족
- 검색 실패 시 복구 어려움
- 여러 소스 통합 불가

### Agentic RAG의 해결책

**Agent가 도구를 선택하고 반복적으로 검색**:

```
질문 → [Agent 판단] → 도구1 검색 → 결과 분석
                   → [충분한가?]
                   → 도구2 검색 → 결과 분석
                   → ...
                   → 최종 응답 생성
```

### Agentic RAG vs 일반 RAG

| 특성 | 일반 RAG | Agentic RAG (Nexy) |
|------|----------|-------------------|
| **검색 횟수** | 1회 | 필요한 만큼 반복 |
| **도구 선택** | 고정 | Agent가 동적 선택 |
| **에러 복구** | 없음 | ReAct로 자가 수정 |
| **다중 소스** | 단일 | 여러 도구 조합 |
| **복잡한 질문** | ❌ | ✅ 다단계 추론 |

### Nexy의 Agentic RAG 구현

| 도구 | 역할 | RAG 타입 |
|------|------|---------|
| `call_kg_ai` | 블록체인 KG 검색 | Graph RAG |
| `web_search` | 외부 정보 검색 | Vector/Web RAG |
| `synthesize` | 결과 종합 분석 | Generation |

**ReAct 패턴**으로 상황에 맞는 도구 선택:
```
💭 Thought: "100 ETH 이상 전송 조회 필요"
⚡ Action: call_kg_ai("100 ETH 이상 전송")
👁️ Observation: 50건 발견, 믹서 태그 3개
💭 Thought: "믹서 관련 추가 정보 필요"
⚡ Action: web_search("Tornado Cash 최신 제재")
...
```

---

## RAG 아키텍처 관점

```
┌─────────────────────────────────────────────────────────────────┐
│  🧠 NEXY (Agentic RAG)                                          │
│  ─────────────────────────────────────────────────────────────  │
│  R: call_kg_ai + web_search (여러 소스)                          │
│  A: 여러 결과 종합                                               │
│  G: 최종 분석 생성                                               │
└─────────────────────────────────────────────────────────────────┘
                              │
          ┌───────────────────┼───────────────────┐
          ▼                   ▼                   ▼
┌─────────────────┐  ┌─────────────────┐  ┌─────────────────┐
│ 🤖 KG AI        │  │ 🌐 Web Search   │  │ 📊 Synthesize   │
│ (Graph RAG)     │  │                 │  │                 │
│ ────────────────│  └─────────────────┘  └─────────────────┘
│ R: SPARQL 쿼리   │
│ A: 결과로 프롬프트│
│ G: 쿼리 결과 해석│
└─────────────────┘
          │
          ▼
┌─────────────────┐
│ 🔧 KG API       │
│ (Data Source)   │
└─────────────────┘
```

### 컴포넌트별 RAG 분류

| 컴포넌트 | RAG 타입 | 역할 |
|---------|---------|------|
| **NEXY** | Agentic RAG | 태스크 오케스트레이션 + 데이터 분석 |
| **KG AI Assistant** | Graph RAG | NL2SPARQL + 쿼리 실행 |
| **KG API** | Data Source | Knowledge Graph 저장소 |

---

## 소스 코드 경로

| 모듈 | 경로 |
|------|------|
| **Nexy** | `apps/nexy` |
| **KG AI Assistant** | `apps/knowledge-graph/kg-ai-assistant` |
| **KG API** | `apps/knowledge-graph/api` |
| **Investigation API** | `apps/investigation/api` |

> 📂 Clair 루트: `~/clair/clair-service-api-v2`

---

## 핵심 아키텍처

### 2단계 중첩 ReAct 구조

| 레벨 | Agent | ReAct 사이클 단위 |
|------|-------|------------------|
| **상위** | 🧠 NEXY | 태스크 단위 |
| **하위** | 🤖 KG AI | 쿼리 단위 |

상세 내용: [Nexy ReAct Architecture](./architecture/overview.md)

### Data Processing 영역

KG AI 결과를 **도메인별로 가공**하여 LLM에 전달하는 계층:

```
KG AI 응답 → DataProcessor → PatternDetector → LLM 프롬프트
```

| 도메인 | Processor | 특화 기능 |
|--------|-----------|----------|
| **generic** | GenericDataProcessor | 최소 변환, 범용 분석 |
| **framl** | FrAMLDataProcessor | 2-Track 분류, 고금액 샘플링 |

상세 내용: [Data Processing Architecture](./architecture/data-processing.md)

---

## 폴더 구조

```
nexy/
├── nexy.md                          # [Hub] 이 파일
├── architecture/                    # 시스템 설계
│   ├── overview.md                       # 핵심 아키텍처 (ReAct)
│   ├── data-processing.md                # Data Processing 영역
│   ├── kg-ai-integration/                # KG AI 연동
│   │   └── query-routing.md              # 쿼리 라우팅
│   └── error-handling.md                 # 에러 처리 및 재시도
├── domains/                         # 도메인별 온톨로지
│   ├── framl/                       # FrAML (블록체인 AML)
│   ├── marketing/                   # 마케팅 분석
│   └── cross-domain/                # 크로스 도메인 분석
└── guides/                          # 사용 가이드 (How-to)
    ├── streaming-guide.md                # SSE 스트리밍
    ├── dashboard-api-guide.md            # 대시보드 API
    └── debugging-infrastructure.md       # 디버깅
```

---

## 주요 문서

### 아키텍처

| 문서 | 설명 |
|------|------|
| [Nexy ReAct Architecture](./architecture/overview.md) | 2단계 ReAct 구조 |
| [Data Processing](./architecture/data-processing.md) | 도메인별 데이터 가공 |
| [KG AI Integration](./architecture/kg-ai-integration/query-routing.md) | KG AI 연동 |
| [Error Handling](./architecture/error-handling.md) | 에러 복구 전략 |

### 도메인 온톨로지

| 문서 | 설명 |
|------|------|
| [FrAML Ontology](./domains/framl/framl-ontology-spec.md) | 블록체인 AML 온톨로지 스펙 (Nexy용) |
| [FrAML Scenarios](./domains/framl/framl-scenarios.md) | FrAML 사용 시나리오 |
| [Marketing Analysis](./domains/marketing/marketing-analysis-guide.md) | 마케팅 분석 가이드 |
| [Cross-Domain Integration](./domains/cross-domain/data-integration-design.md) | 크로스 도메인 분석 |

> 📖 **Clair FrAML 온톨로지** (RDFS 기반 설계):
> - [framl-schema-vocabulary.md](../domain/ontology/framl-schema-vocabulary.md) - Schema/Vocabulary 정의
> - [ontology-design-philosophy.md](../domain/ontology/ontology-design-philosophy.md) - 설계 철학

### 가이드

| 문서 | 설명 |
|------|------|
| [Streaming Guide](./guides/streaming-guide.md) | SSE 스트리밍 |
| [Dashboard API Guide](./guides/dashboard-api-guide.md) | 대시보드 API |
| [Debugging Infrastructure](./guides/debugging-infrastructure.md) | 디버깅 가이드 |

---

## 관련 문서

### KG AI Assistant (Graph RAG)
- [AI Assistant Hub](../knowledge-graph/ai-assistant/ai-assistant.md)
- [NL2SPARQL Design](../knowledge-graph/ai-assistant/nl2sparql-design.md)

### Knowledge Graph
- [Knowledge Graph Hub](../knowledge-graph/knowledge-graph.md)
- [Query Language](../knowledge-graph/architecture/query-language.md)

### Ideation
- [Nexy RAG Architecture Review](../../../ideas/nexy-rag-architecture/)

---

## 다음 단계

- Nexy 아키텍처 작업 → [Nexy ReAct Architecture](./architecture/overview.md)
- KG AI 연동 작업 → [KG AI Integration](./architecture/kg-ai-integration/query-routing.md)
- Graph RAG 이해 → [AI Assistant Hub](../knowledge-graph/ai-assistant/ai-assistant.md)
- 상위 프로젝트 → [Clair Hub](../clair.md)

---

*마지막 업데이트: 2025-12-30*
