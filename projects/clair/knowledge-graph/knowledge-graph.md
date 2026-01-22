---
title: Knowledge Graph Documentation
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/knowledge-graph"
related:
  - "../business/business.md"
---
# Knowledge Graph Documentation

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

Knowledge Graph API의 설계, 구현, 사용 방법을 문서화합니다.

## TL;DR

- **아키텍처 전환 중**: Hybrid Federation (Virtuoso + ClickHouse + Ontop)
- **Hot Storage**: **Virtuoso** (메타데이터, KYC/KYB, 리스크 점수)
- **Cold Storage**: **ClickHouse** (100억+ 트랜잭션)
- **Federation**: **RDF4J FedX** (통합 SPARQL 엔드포인트)
- **기존 엔진**: Go/Kotlin SPARQL 엔진 → 브랜치 아카이빙

> **Legacy (아카이빙)**: SPARQL-like 자체 엔진, Discovery API, Filter 시스템

---

## Documentation Structure

```
knowledge-graph/
├── knowledge-graph.md              # This file (Hub)
├── architecture/                   # System Design
│   ├── overview.md                 # 전체 아키텍처 개요 ⭐
│   ├── schema-management.md        # Single Source of Truth 스키마 관리 ⭐
│   ├── query-language.md           # SPARQL-like Spec
│   ├── query-engine.md             # Query Optimizer
│   ├── pagination.md               # Pagination & Performance
│   ├── query-history.md            # Query History System
│   └── roadmap.md                  # SPARQL Compatibility Roadmap
├── guides/                         # User Guides
│   ├── kg-api-endpoints-and-testing.md
│   ├── query-best-practices.md
│   ├── data-environment-setup.md
│   └── sparql-query-debugging-join-test.md
├── examples/                       # Use Cases & Examples
│   └── DEMO_SCENARIOS.md
├── ai-assistant/                   # AI Features (Graph RAG)
│   ├── ai-assistant.md             # KG AI Assistant (독립 서비스)
│   └── nl2sparql-design.md         # NL2SPARQL 설계
└── data/                           # Test Data
    ├── data.md
    └── local-data-setup.md
```

---

## Guides (사용자 가이드)

### [API Endpoints & Testing Guide](./guides/kg-api-endpoints-and-testing.md)
**목적**: REST API 사용법 및 테스트 방법

- Port 8003 서비스 시작/종료
- POST `/api/v1/knowledge-graph/ontology/query` - SPARQL-like 쿼리
- Discovery API: Types, Predicates, Graphs, Stats, Describe
- Filter API: SPARQL 표현식 지원 (`_expressions`)
- 4개 curl 예제 제공

**난이도**: Beginner | 20min

---

### [Query Best Practices](./guides/query-best-practices.md)
**목적**: SPARQL-like 쿼리 작성 원칙 및 Entity ID 활용법

- **Critical**: Select clause에 Entity IDs 필수
- Entity ID vs Literal Values 비교
- sameAs relationships로 그래프 연결
- Zero results 디버깅 체크리스트

**난이도**: Intermediate | 12min

---

### [Data Environment Setup](./guides/data-environment-setup.md)
**목적**: ES 인덱스 구조 및 환경 설정 가이드

- ES 인덱스 구조 다이어그램
- Profile 비교 (local-local vs local-prd)
- 데이터 검증 명령어
- Troubleshooting 시나리오

**난이도**: Intermediate | 10min

---

### [SPARQL Query Debugging](./guides/sparql-query-debugging-join-test.md)
**목적**: JOIN 쿼리 0개 결과 문제 해결 사례

- Cartesian Product 문제 해결
- SimpleQueryOptimizer 수정 사항
- Variable binding prioritization

**난이도**: Advanced | 8min

---

## Examples (예제 & 시나리오)

### [DEMO_SCENARIOS.md](./examples/DEMO_SCENARIOS.md)
**목적**: 실제 사용 시나리오 및 컴플라이언스 탐지 예제

- 4가지 탐지 시나리오: 자전거래, 내부자 거래, 지역 기반 패턴, 복합 패턴
- ServiceUser + BlockchainTransferAction 연결 예제
- 완전한 쿼리 with Entity IDs

**난이도**: Intermediate | 20min

---

## Architecture (시스템 설계)

### [Hybrid Federation Architecture](./architecture/hybrid-federation-architecture.md) ⭐ NEW
**목적**: 100억+ 트리플 처리를 위한 하이브리드 연합 아키텍처

- **Virtuoso**: Hot Storage (메타데이터, KYC/KYB)
- **ClickHouse**: Cold Storage (100억+ 트랜잭션)
- **Ontop**: ClickHouse → 가상 RDF 매핑
- **FedX**: 통합 SPARQL Federation
- 구축 로드맵 및 즉시 실행 항목

**난이도**: Advanced | 15min

---

### [Architecture Overview](./architecture/overview.md) (Legacy)
**목적**: KG 서비스 전체 아키텍처 개요 (아카이빙 대상)

- 서비스 정의 및 핵심 가치
- 시스템 구성도
- 핵심 컴포넌트 요약
- KG AI Assistant 개요

**난이도**: Beginner | 10min

---

### [Schema Management](./architecture/schema-management.md) ⭐ NEW
**목적**: Single Source of Truth 스키마 관리 아키텍처

- **Layer 1 (Discovery API)**: 무엇이 존재하는가 - Predicates
- **Layer 2 (Ontology JSON)**: 어떻게 사용하는가 - Description, Examples
- **Layer 3 (Planning Context)**: 언제 사용하는가 - Domain Keywords
- `UnifiedSchemaService`: Discovery + JSON 병합 서비스
- NEXY Dynamic Schema Injection 구현

**난이도**: Intermediate | 12min

---

### [Query Language Specification](./architecture/query-language.md)
**목적**: SPARQL-like 쿼리 언어 스펙 및 SPARQL과의 비교

- SPARQL-like 설계 철학 및 방향성
- SPARQL vs SPARQL-like 비교 (25% 호환성)
- 지원/미지원 기능 상세 분석
- SPARQL Translator 설계 방향

**난이도**: Intermediate | 15min

---

### [Query Engine](./architecture/query-engine.md)
**목적**: Query Optimizer 아키텍처

- SimpleQueryOptimizer 설계
- Selectivity 기반 재정렬
- Variable binding dependency

**난이도**: Advanced | 12min

---

### [Pagination](./architecture/pagination.md)
**목적**: 대용량 쿼리 성능 최적화

- Cursor 기반 페이지네이션 (search_after)
- 쿼리별 인덱스 캐싱 전략

**난이도**: Intermediate | 12min

---

### [Query History](./architecture/query-history.md)
**목적**: 쿼리 히스토리 저장 및 조회

- PostgreSQL 기반 히스토리 저장
- 쿼리 재실행 기능

**난이도**: Beginner | 8min

---

### [SPARQL Compatibility Roadmap](./architecture/roadmap.md)
**목적**: SPARQL 호환성 달성 로드맵

- 4개 Phase 개발 계획 (12개월)
- Phase별 기능 구현 계획
- 우선순위 결정 기준 및 마일스톤

**난이도**: Advanced | 10min

---

## AI Features

### [KG AI Assistant](./ai-assistant/ai-assistant.md)
**목적**: Graph RAG 기반 자연어 쿼리 시스템

- **독립 서비스**: KG 전문 Agent (NEXY 등 외부 시스템과 연동 가능)
- **NL2SPARQL**: 자연어 → SPARQL-like 쿼리 변환
- **ReAct 패턴**: 쿼리 검증 + 자체 수정 루프
- **Dynamic Schema Learning**: Discovery API에서 Entity Types, Predicates 자동 학습 (2026-01)
- **LLM**: Google Gemini 2.0 Flash
- **Port**: 8004

**난이도**: Intermediate | 15min

---

## Development Environment

### 로컬 서버 실행

```bash
cd ~/clair/clair-service-api-v2

# local-prd 프로파일 (PRD ES) - 기본 테스트용
SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-api.log 2>&1 &

# 서버 준비 확인
curl -s http://localhost:8003/actuator/health | grep -q "UP" && echo "KG API Ready"
```

### 서버 종료

```bash
lsof -ti:8003 | xargs kill 2>/dev/null
```

### 프론트엔드 빌드

```bash
cd ~/clair/lambda-clair-fe/apps/knowledge-graph
npm run build
```

---

## Additional Resources

- **Swagger UI**: `http://localhost:8003/webjars/swagger-ui/index.html`
- **프론트엔드**: `http://localhost:8003`
- **로그**: `/tmp/kg-api.log`
- **Health Check**: `http://localhost:8003/actuator/health`

---

## 다음 단계

- 온톨로지 구조를 이해하려면 → [Clair Ontology 모델](../domain/ontology-model.md)
- Entity ID 체계를 파악하려면 → [Entity ID System](../domain/entity-id-system.md)
- Storage 설계 이해가 필요하다면 → [Storage Architecture](../architecture/storage-architecture.md)
- ES 인덱스 전략을 알아보려면 → [Elasticsearch Index Strategy](../storage/elasticsearch/elasticsearch.md)
- ES 데이터 모델 변환을 확인하려면 → [Elasticsearch Data Model](../storage/elasticsearch/data-model.md)

---

**Last Updated**: 2026-01-21 | **Version**: 4.0
