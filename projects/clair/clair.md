---
title: Clair Project
akb_type: hub
status: active
tags:
  - type/hub
  - domain/investigation
  - domain/blockchain
---

# Clair

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

> Lambda256 Clair Investigation Service 프로젝트에서 축적한 기술 지식

## TL;DR

- **Clair**: Lambda256의 블록체인 분석 플랫폼 (**Investigation** + **FRAML**)
- **133개** 기술 문서: 온톨로지 설계, Elasticsearch, AI 시스템
- **구조**: 온톨로지 설계 (Entity 정의) → 응용 시스템 (Nexy, KG 등)

---

## Clair 제품 구조

| 제품 | 설명 | 비고 |
|------|------|------|
| **Investigation** | 블록체인 조사 서비스 (AutoTrace, Graph, Tag, AI Report) | LES로 VV에 제공 |
| **FRAML** | Rule 기반 AML/Fraud 탐지 시스템 | Clair Only |

### 핵심 기술 (Clair Only)

| 기술 | 설명 |
|------|------|
| **Nexy** | Agentic RAG - 자연어 기반 블록체인 분석 |
| **Knowledge Graph** | SPARQL 쿼리 엔진 |
| **FrAML 온톨로지** | RDFS 기반 Entity/Relationship 설계 |

> 📖 비즈니스/파트너십 상세: [business.md](./business/business.md)

---

## 🎯 Clair 시스템 구조

```
┌──────────────────────────────────────────────────┐
│ 온톨로지 설계 (Foundation)                        │
│ - Entity, Predicate, Taxonomy 정의               │
│ - RDF Triple, SPARQL 스키마                      │
│ → domain/ontology/ Hub                          │
└──────────────────────────────────────────────────┘
                    ↓ (사용)
┌──────────────────────────────────────────────────┐
│ 응용 시스템 (Applications)                        │
│ - Nexy: Agentic RAG (온톨로지 기반 구현 예정)     │
│ - Knowledge Graph: SPARQL 쿼리 엔진              │
│ - Investigation: 조사 서비스                     │
└──────────────────────────────────────────────────┘
```

---

## 하위 Hub

### 🏗️ Foundation (온톨로지 설계)

| 폴더 | 설명 | Hub 문서 |
|------|------|----------|
| [**domain/ontology/**](./domain/ontology/ontology.md) | **온톨로지 설계** (Entity, Predicate, Taxonomy 정의) | [ontology.md](./domain/ontology/ontology.md) |
| [domain/](./domain/) | Entity ID 체계, Naming Convention | [entity-id-system.md](./domain/entity-id-system.md) |
| [data-pipeline/](./data-pipeline/data-pipeline.md) | 온톨로지 데이터 파이프라인 (TTL 기반) | [data-pipeline.md](./data-pipeline/data-pipeline.md) |

### 🚀 Applications (응용 시스템)

| 폴더 | 설명 | Hub 문서 |
|------|------|----------|
| [**nexy/**](./nexy/nexy.md) | **Agentic RAG** (온톨로지 기반, 향후 적용) | [nexy.md](./nexy/nexy.md) |
| [knowledge-graph/](./knowledge-graph/knowledge-graph.md) | SPARQL 엔진, NL2SPARQL, Graph RAG | [knowledge-graph.md](./knowledge-graph/knowledge-graph.md) |
| [investigation/](./investigation/investigation.md) | AutoTrace, Graph, Search, Tag API | [investigation.md](./investigation/investigation.md) |
| [**framl/**](./framl/framl.md) | **FRAML (FDS & AML)** - Rule/Detection 관리 시스템 | [framl.md](./framl/framl.md) |
| [ai-report-generator/](./ai-report-generator/ai-report-generator.md) | AI 리포트 시스템 | [ai-report-generator.md](./ai-report-generator/ai-report-generator.md) |

### 🛠️ Infrastructure

| 폴더 | 설명 | Hub 문서 |
|------|------|----------|
| [storage/elasticsearch/](./storage/elasticsearch/elasticsearch.md) | ES 인덱스 전략, 쿼리 최적화 | [elasticsearch.md](./storage/elasticsearch/elasticsearch.md) |
| [blockchain/](./blockchain/) | 토큰 식별, 브리지 패턴 | [token-identification.md](./blockchain/token-identification.md) |
| [frontend/](./frontend/frontend.md) | Frontend 시스템 | [frontend.md](./frontend/frontend.md) |
| [**lambda-admin/**](./lambda-admin/lambda-admin.md) | **Super Admin 백오피스** (4-Layer, Label Sync) | [lambda-admin.md](./lambda-admin/lambda-admin.md) |

### 📢 Communications

| 폴더 | 설명 | Hub 문서 |
|------|------|----------|
| [communications/](./communications/communications.md) | 대외 뉴스레터, 발표 자료, 블로그 | [communications.md](./communications/communications.md) |

### 💼 Business

| 폴더 | 설명 | Hub 문서 |
|------|------|----------|
| [business/](./business/business.md) | 파트너십, 라이선스 계약 (LES/VV) | [business.md](./business/business.md) |

---

## Quick Start

### AutoTrace 시스템 이해

1. [autotrace.md](./investigation/autotrace/autotrace.md) - 개요
2. [fifo-strategy.md](./investigation/autotrace/fifo-strategy.md) - FIFO 전략
3. [execution-flow.md](./investigation/autotrace/execution-flow.md) - 실행 플로우

### Knowledge Graph / SPARQL

1. [knowledge-graph.md](./knowledge-graph/knowledge-graph.md) - 개요
2. [query-language.md](./knowledge-graph/architecture/query-language.md) - 쿼리 문법
3. [nl2sparql-design.md](./knowledge-graph/ai-assistant/nl2sparql-design.md) - NL2SPARQL

### 온톨로지 설계 (Foundation)

1. **[ontology.md](./domain/ontology/ontology.md)** - 온톨로지 Hub (Entity, Predicate, Taxonomy)
2. **[framl-schema-vocabulary.md](./domain/ontology/framl-schema-vocabulary.md)** - FrAML 온톨로지 (RDFS 기반)
3. **[ontology-design-philosophy.md](./domain/ontology/ontology-design-philosophy.md)** - 온톨로지 설계 철학
4. [entity-id-system.md](./domain/entity-id-system.md) - Entity ID 체계
5. [ontology-model.md](./domain/ontology/ontology-model.md) - RDF Triple 구조

### Elasticsearch

1. [elasticsearch.md](./storage/elasticsearch/elasticsearch.md) - 인덱스 전략
2. [data-model.md](./storage/elasticsearch/data-model.md) - 데이터 모델
3. [optimization.md](./storage/elasticsearch/optimization.md) - 최적화

### 블록체인 기초

1. [token-identification.md](./blockchain/token-identification.md) - Native vs ERC-20
2. [bridge-patterns.md](./blockchain/bridge-patterns.md) - 브리지 패턴
3. [bitcoin-clustering.md](./blockchain/bitcoin-clustering.md) - Co-spend

---

## 주요 문서 목록

### Investigation API

| 문서 | 설명 |
|------|------|
| [autotrace.md](./investigation/autotrace/autotrace.md) | AutoTrace 개요 |
| [fifo-strategy.md](./investigation/autotrace/fifo-strategy.md) | FIFO 전략 상세 |
| [graph.md](./investigation/graph/graph.md) | Graph API |
| [tag.md](./investigation/tag/tag.md) | Tag 시스템 |
| [performance-optimization.md](./investigation/search/performance-optimization.md) | Search 최적화 |

### Knowledge Graph

| 문서 | 설명 |
|------|------|
| [query-language.md](./knowledge-graph/architecture/query-language.md) | SPARQL-like 쿼리 문법 |
| [query-engine.md](./knowledge-graph/architecture/query-engine.md) | 쿼리 엔진 아키텍처 |
| [nl2sparql-design.md](./knowledge-graph/ai-assistant/nl2sparql-design.md) | 자연어→SPARQL 변환 |
| [query-best-practices.md](./knowledge-graph/guides/query-best-practices.md) | 쿼리 작성 가이드 |

### Domain / Ontology (온톨로지 설계)

| 문서 | 설명 |
|------|------|
| **[ontology.md](./domain/ontology/ontology.md)** | **온톨로지 Hub** (Entity, Predicate, Taxonomy 정의) |
| **[framl-schema-vocabulary.md](./domain/ontology/framl-schema-vocabulary.md)** | **FrAML 온톨로지** (RDFS 기반, 15개 타입) |
| **[ontology-design-philosophy.md](./domain/ontology/ontology-design-philosophy.md)** | **온톨로지 설계 철학** (RDFS, Schema.org 재사용) |
| [entity-id-system.md](./domain/entity-id-system.md) | Entity ID 체계 |
| [naming-convention.md](./domain/naming-convention.md) | 도메인 용어 |
| [schemas/](./domain/ontology/schemas/) | 엔티티 스키마 (KYC, KYB, Place 등) |
| [data-pipeline.md](./data-pipeline/data-pipeline.md) | 데이터 파이프라인 (TTL→ES) |

### Nexy (Agentic RAG - 응용 시스템)

> **Nexy = 온톨로지를 사용하는 Agentic RAG 프로젝트** (향후 온톨로지 기반 구현)

| 문서 | 설명 |
|------|------|
| [nexy.md](./nexy/nexy.md) | Nexy Hub - Agentic RAG 시스템 |
| [Nexy KGAI Architecture](./nexy/architecture/Nexy%20KGAI%20QueryAI%20Architecture.md) | 2단계 ReAct 아키텍처 |
| [KG AI Integration](./nexy/architecture/kg-ai-assistant-integration.md) | KG AI 연동 가이드 |
| [FrAML Ontology Spec](./nexy/domains/framl/framl-ontology-spec.md) | FrAML 온톨로지 스펙 (Nexy용) |

### FRAML (FDS & AML 시스템)

> **FRAML = Rule 기반 이상 탐지 시스템** (Investigation API와 별도 서비스)

| 문서 | 설명 |
|------|------|
| [framl.md](./framl/framl.md) | FRAML Hub - 개요 및 아키텍처 |
| [backend-design.md](./framl/backend-design.md) | Backend 설계 - DB 스키마, API, DP 연동 |
| [template-schema-design.md](./framl/template-schema-design.md) | Template Schema - Frontend 제공 방식 |

### Lambda Admin (Clair Data Layer)

> **Lambda Admin = Clair Data Layer** (외부 데이터 수집 → 원본 보존 → 분석/마트화 → 서비스 공급)

| 문서 | 설명 |
|------|------|
| [lambda-admin.md](./lambda-admin/lambda-admin.md) | **Clair Data Layer Hub** - 4-Layer 분류, Tag Mart, 3-Phase 흐름 |
| [4-layer-architecture.md](./lambda-admin/4-layer-architecture.md) | Provider → Domain → Type → Data 철학 (저장소/데이터형태 무관) |
| [data-proxy-architecture.md](./lambda-admin/data-proxy-architecture.md) | Data Proxy Layer 3-Phase 흐름 (외부 API → 원본 보존 → 마트화) |
| [architecture.md](./lambda-admin/label-sync/architecture.md) | Label Sync 2-Phase Batch Processing |

---

## 다음 단계

- AutoTrace 작업이라면 → [autotrace.md](./investigation/autotrace/autotrace.md)
- Knowledge Graph/SPARQL 작업이라면 → [knowledge-graph.md](./knowledge-graph/knowledge-graph.md)
- Entity ID/온톨로지 작업이라면 → [entity-id-system.md](./domain/entity-id-system.md)
- Elasticsearch 작업이라면 → [elasticsearch.md](./storage/elasticsearch/elasticsearch.md)
- 블록체인 토큰/브리지 작업이라면 → [token-identification.md](./blockchain/token-identification.md)
- AI 리포트 작업이라면 → [ai-report-generator.md](./ai-report-generator/ai-report-generator.md)
- **FRAML Rule/Detection 작업이라면** → [framl.md](./framl/framl.md)
- **Lambda Admin/권한 관리 작업이라면** → [lambda-admin.md](./lambda-admin/lambda-admin.md)
- 상위 프로젝트 목록으로 → [projects.md](../projects.md)
