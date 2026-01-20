---
title: "Investigation API"
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/investigation"
  - "project/clair"
related:
  - "../business/business.md"
---

# Investigation API

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **용도**: Clair 블록체인 조사 서비스의 핵심 API
- **포함 문서**: 21개
- **핵심 키워드**: AutoTrace, Graph, Search, Tag, Session, FIFO, 패턴감지

---

## 하위 Hub

| Hub | 설명 | 문서 수 |
|-----|------|--------|
| [autotrace/](./autotrace/autotrace.md) | 자동 추적 시스템 (FIFO, 패턴감지, Stopping Points) | 9개 |
| [graph/](./graph/graph.md) | Graph API, 시각화, FundMovement 통합 | 4개 |
| [tag/](./tag/tag.md) | Tag 시스템, Enrichment 로직 | 3개 |

---

## 이 폴더의 문서들

### AutoTrace (`autotrace/`)

| 문서 | 설명 |
|------|------|
| [autotrace.md](./autotrace/autotrace.md) | **[Hub]** AutoTrace 전체 개요 |
| [api-usage.md](./autotrace/api-usage.md) | API 사용법 (curl 예시) |
| [fifo-strategy.md](./autotrace/fifo-strategy.md) | FIFO 전략 상세 |
| [execution-flow.md](./autotrace/execution-flow.md) | 실행 흐름, Queue 시스템 |
| [pattern-detection.md](./autotrace/pattern-detection.md) | 패턴 감지 (DEX, Bridge, Mixer) |
| [stopping-points.md](./autotrace/stopping-points.md) | 추적 중단 조건 |
| [bitcoin-paripassu-fiat-value.md](./autotrace/bitcoin-paripassu-fiat-value.md) | Bitcoin Pari Passu 계층 |
| [performance-optimization-plan.md](./autotrace/performance-optimization-plan.md) | 성능 최적화 계획 |
| [testing-guide.md](./autotrace/testing-guide.md) | 테스트 가이드 |

### Graph (`graph/`)

| 문서 | 설명 |
|------|------|
| [graph.md](./graph/graph.md) | **[Hub]** Graph API 개요 |
| [api-usage.md](./graph/api-usage.md) | API 사용법 |
| [pagination-and-optimization.md](./graph/pagination-and-optimization.md) | 페이지네이션, 최적화 |
| [fund-movement-integration-prd.md](./graph/fund-movement-integration-prd.md) | FundMovement 통합 PRD |

### Search (`search/`)

| 문서 | 설명 |
|------|------|
| [api-usage.md](./search/api-usage.md) | Search API 사용법 |
| [performance-optimization.md](./search/performance-optimization.md) | 성능 최적화 |

### Tag (`tag/`)

| 문서 | 설명 |
|------|------|
| [tag.md](./tag/tag.md) | **[Hub]** Tag 시스템 개요 |
| [architecture.md](./tag/architecture.md) | 아키텍처 |
| [enrichment-logic.md](./tag/enrichment-logic.md) | Enrichment 로직 |

### Session (`session/`)

| 문서 | 설명 |
|------|------|
| [api-usage.md](./session/api-usage.md) | Session API 사용법 |

### Enrichment (`enrichment/`)

| 문서 | 설명 |
|------|------|
| [enricher-class-diagram.md](./enrichment/enricher-class-diagram.md) | Enricher 클래스 다이어그램 |

### 공통

| 문서 | 설명 |
|------|------|
| [pattern-detection-refactoring.md](./pattern-detection-refactoring.md) | 패턴 감지 리팩토링 |

---

## Quick Start

### Use Case 1: AutoTrace 이해하기

1. [autotrace.md](./autotrace/autotrace.md) - 전체 개요
2. [fifo-strategy.md](./autotrace/fifo-strategy.md) - FIFO 전략
3. [pattern-detection.md](./autotrace/pattern-detection.md) - 패턴 감지

### Use Case 2: API 테스트하기

1. [autotrace/api-usage.md](./autotrace/api-usage.md) - AutoTrace API
2. [graph/api-usage.md](./graph/api-usage.md) - Graph API
3. [search/api-usage.md](./search/api-usage.md) - Search API
4. [session/api-usage.md](./session/api-usage.md) - Session API

### Use Case 3: 성능 최적화

1. [autotrace/performance-optimization-plan.md](./autotrace/performance-optimization-plan.md)
2. [search/performance-optimization.md](./search/performance-optimization.md)
3. [graph/pagination-and-optimization.md](./graph/pagination-and-optimization.md)

---

## 코드 위치

```
clair-service-api-v2/apps/investigation/
├── api/          # Investigation API 서버
└── ...

clair-service-api-v2/apps/batch/
└── src/main/kotlin/.../autotrace/   # AutoTrace 배치 처리
```

---

## 다음 단계

- Knowledge Graph를 보려면 → [knowledge-graph.md](../knowledge-graph/knowledge-graph.md)
- Elasticsearch 인덱스를 보려면 → [elasticsearch.md](../storage/elasticsearch/elasticsearch.md)
- Entity ID 체계를 보려면 → [entity-id-system.md](../domain/entity-id-system.md)
- Clair 전체 Hub로 가려면 → [clair.md](../clair.md)
