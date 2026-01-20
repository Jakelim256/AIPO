---
title: Knowledge Graph Architecture Overview
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/knowledge-graph"
---
# Knowledge Graph Architecture Overview

Knowledge Graph 서비스의 전체 아키텍처 개요

---

## TL;DR

- **서비스 정의**: Ontology 기반 Relation Graph 조회 서비스
- **쿼리 언어**: SPARQL-like (현재 25% 호환, 목표 90%)
- **핵심 기능**: Multi-hop JOIN, Variable Binding, Schema Independence
- **AI Agent**: KG AI Assistant (Graph RAG 기반 자연어 쿼리)

---

## 1. 서비스 개요

### Knowledge Graph vs Investigation

| 구분 | Investigation Service | Knowledge Graph Service |
|------|----------------------|------------------------|
| **핵심 목적** | 블록체인 자금 추적 | 온톨로지 데이터 조회 및 관계 분석 |
| **도메인 특화** | AutoTrace, FIFO, Stopping Point | Relation Graph, Multi-hop JOIN |
| **쿼리 방식** | RESTful 엔드포인트 | SPARQL-like Triple 패턴 |
| **타겟 사용자** | Investigator | Compliance Officer, Data Analyst |
| **데이터 범위** | 블록체인 온체인 데이터 | 블록체인 + KYC + Label + ... |

### 핵심 가치

- **모든 온톨로지 데이터 조회**: 블록체인, KYC, Label 등 RDF 기반 데이터 통합 조회
- **Schema Independence**: 새 Entity/Predicate 추가 시 ES 적재만으로 즉시 쿼리 가능
- **Variable Binding**: `?user`, `?account` 등 동적 변수 바인딩
- **Multi-hop JOIN**: A→B→C→D 관계 탐색 (4-hop 이상)

---

## 2. 시스템 구성

```
┌─────────────────────────────────────────────────────────────────┐
│                    Knowledge Graph Service                       │
├─────────────────────────────────────────────────────────────────┤
│                                                                   │
│  ┌─────────────┐    ┌──────────────┐    ┌─────────────────────┐ │
│  │   Frontend  │───▶│   KG API     │───▶│   Elasticsearch     │ │
│  │  (port 8003)│    │  (port 8003) │    │   (blockchain_docs) │ │
│  └─────────────┘    └──────────────┘    └─────────────────────┘ │
│                            │                                      │
│                            ▼                                      │
│  ┌─────────────────────────────────────────────────────────────┐ │
│  │              SPARQL-like Query Engine                        │ │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────────┐   │ │
│  │  │    Parser    │─▶│  Optimizer   │─▶│    Executor      │   │ │
│  │  │              │  │ (Selectivity)│  │ (ES Multi-Query) │   │ │
│  │  └──────────────┘  └──────────────┘  └──────────────────┘   │ │
│  └─────────────────────────────────────────────────────────────┘ │
│                                                                   │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    KG AI Assistant (선택)                        │
│  ─────────────────────────────────────────────────────────────  │
│  Graph RAG 기반 자연어 쿼리 → SPARQL-like 변환                    │
│  - 독립 서비스로 동작 가능                                        │
│  - NEXY, 기타 프로젝트에서 연동 가능                              │
└─────────────────────────────────────────────────────────────────┘
```

---

## 3. 핵심 컴포넌트

### 3.1 SPARQL-like Query Engine

**핵심 특징**:
- Triple 패턴 기반 쿼리 (`subject`, `predicate`, `object`)
- Variable Binding (`?user`, `?account`)
- Selectivity 기반 최적화 (Cartesian Product 회피)

**성능**:
- 복잡한 JOIN 쿼리: < 500ms 응답
- 4-hop 이상 Multi-hop 지원

**상세 문서**: [Query Engine](./query-engine.md)

### 3.2 Query Language

**현재 상태**: SPARQL-like (~25% 호환)

**지원 기능**:
- SELECT, WHERE, FILTER, ORDER BY, LIMIT
- DISTINCT, CONTAINS, REGEX, BOUND
- 논리 연산자 (`&&`, `||`, `!`)
- `_expressions` 필드로 SPARQL FILTER 표현식

**상세 문서**: [Query Language](./query-language.md)

### 3.3 KG AI Assistant

**역할**: Graph RAG 기반 자연어 쿼리 시스템

**특징**:
- **독립 서비스**: KG 서비스의 전문 Agent
- **연동 가능**: NEXY, 기타 프로젝트에서 사용 가능
- **NL2SPARQL**: 자연어 → SPARQL-like 쿼리 변환
- **Dynamic Schema Learning**: Discovery API에서 스키마 자동 학습 (2026-01)

**Dynamic Schema Learning 흐름**:
```
KG AI Assistant (시작 시)
      │
      ▼
Discovery API (KG API)
      │
      ├─ GET /types → 22개 Entity Types
      └─ GET /types/{type}/predicates → 734개 Predicates
      │
      ▼
SchemaService 캐시 (1시간 TTL)
      │
      ▼
NL2SPARQL 동적 Predicate 검증
```

**상세 문서**: [AI Assistant](../ai-assistant/ai-assistant.md)

---

## 4. Discovery API

온톨로지 탐색을 위한 API:

| API | 용도 |
|-----|------|
| **Types** | 사용 가능한 Entity 타입 목록 |
| **Predicates** | 특정 타입의 Predicate 목록 |
| **Graphs** | 그래프 목록 |
| **Stats** | 통계 정보 |
| **Describe** | 특정 Entity 상세 정보 |

**상세 문서**: [API Endpoints](../guides/kg-api-endpoints-and-testing.md)

---

## 5. 사용 시나리오

### 5.1 자전거래 (Wash Trading) 탐지

동일 사용자의 계정 간 순환 거래 탐지

```
?user → hasAccount → ?account1
?user → hasAccount → ?account2
?account1 → sender → ?tx
?tx → recipient → ?account2
```

### 5.2 내부자 거래 탐지

같은 회사 직원 간 거래 패턴

```
?user1 → memberOf → ?org
?user2 → memberOf → ?org
?user1 → hasAccount → ?account1
?user2 → hasAccount → ?account2
```

**상세 문서**: [Demo Scenarios](../examples/DEMO_SCENARIOS.md)

---

## 6. 관련 문서

### Architecture
- [Query Language](./query-language.md) - SPARQL-like 스펙
- [Query Engine](./query-engine.md) - 쿼리 엔진 아키텍처
- [Storage Architecture](../../architecture/storage-architecture.md) - ES vs Triple Store 선택 이유
- [Pagination](./pagination.md) - 페이지네이션 및 성능
- [Query History](./query-history.md) - 쿼리 히스토리 시스템
- [Roadmap](./roadmap.md) - SPARQL 호환성 로드맵

### AI Assistant
- [AI Assistant](../ai-assistant/ai-assistant.md) - Graph RAG 개요
- [NL2SPARQL Design](../ai-assistant/nl2sparql-design.md) - 변환 설계

### Guides
- [API Endpoints](../guides/kg-api-endpoints-and-testing.md) - API 사용법
- [Query Best Practices](../guides/query-best-practices.md) - 쿼리 작성 원칙

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.1 | 2026-01-05 | Dynamic Schema Learning 추가 |
| 1.0 | 2025-12-30 | 초기 작성 - Architecture Overview 신규 생성 |
