---
title: Hybrid Federation Architecture
akb_type: node
status: active
created: 2026-01-21
tags:
  - "type/architecture"
  - "domain/knowledge-graph"
  - "tech/virtuoso"
  - "tech/clickhouse"
  - "tech/ontop"
triggers:
  - "KG 아키텍처"
  - "하이브리드 연합"
  - "Virtuoso"
  - "ClickHouse"
  - "Ontop"
  - "100억 트리플"
  - "대규모 RDF"
related:
  - "./overview.md"
  - "./roadmap.md"
  - "../../nexy/nexy.md"
---

# Hybrid Federation Architecture

> 100억+ 트리플 블록체인 데이터를 처리하고, Palantir급 인텔리전스 플랫폼으로 발전시키기 위한 오픈소스 기반 하이브리드 아키텍처

## TL;DR

- **핵심 전략**: Polyglot Persistence - 성능 특화 엔진 조합
- **Hot Storage**: **Virtuoso** (메타데이터, 태그, 리스크 점수)
- **Cold Storage**: **ClickHouse** (100억+ 트랜잭션 원시 데이터)
- **Virtualization**: **Ontop** (ClickHouse → 가상 RDF 매핑)
- **Federation**: **RDF4J FedX** (Virtuoso + Ontop 통합 쿼리)
- **기존 엔진 아카이빙**: Go/Kotlin SPARQL 엔진 → 브랜치 보존

---

## 1. 아키텍처 결정 배경

### 문제점

- 100억 건 이상의 블록체인 데이터를 단일 RDF 스토어에 적재하는 것은 비효율적
- 블록체인 데이터 대부분은 불변(Immutable) 거래 로그
- 고비용 RDF 스토어에 모든 데이터 적재 시 성능/비용 문제

### 해결 전략

**"메타데이터는 RDF로, 원장 데이터는 고성능 컬럼 DB로"** 분리하고 가상화 기술로 통합. 단, [4-Layer 분류 체계](../../lambda-admin/4-layer-architecture.md) (Provider → Domain → Type → Data)는 저장소와 무관하게 유지된다.

---

## 2. Target Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        Query Layer                               │
│  ┌──────────────┐    ┌──────────────┐    ┌──────────────┐       │
│  │ KG Frontend  │    │ LLM/LangChain│    │   NEXY*      │       │
│  └──────┬───────┘    └──────┬───────┘    └──────┬───────┘       │
│         │                   │                   │                │
│         └───────────────────┼───────────────────┘                │
│                             ▼                                    │
│                    ┌────────────────┐                            │
│                    │   FedX         │  ← SPARQL Federation       │
│                    │  (RDF4J)       │                            │
│                    └────────┬───────┘                            │
│                             │                                    │
│              ┌──────────────┴──────────────┐                     │
│              ▼                             ▼                     │
│     ┌────────────────┐            ┌────────────────┐            │
│     │   Virtuoso     │            │     Ontop      │            │
│     │ (Materialized) │            │ (Virtual KG)   │            │
│     └────────┬───────┘            └────────┬───────┘            │
└──────────────┼─────────────────────────────┼────────────────────┘
               │                             │
┌──────────────┼─────────────────────────────┼────────────────────┐
│              ▼            Storage          ▼                     │
│     ┌────────────────┐            ┌────────────────┐            │
│     │   Virtuoso     │            │   ClickHouse   │            │
│     │   RDF Store    │            │   (Cluster)    │            │
│     │                │            │                │            │
│     │  • 주소 태그    │            │  • 블록 데이터  │            │
│     │  • 엔티티 관계  │            │  • 트랜잭션    │            │
│     │  • 리스크 점수  │            │  • 로그        │            │
│     │  • KYC/KYB     │            │  • 100억+ rows │            │
│     └────────────────┘            └────────────────┘            │
│         Hot Data                      Cold/Warm Data             │
└─────────────────────────────────────────────────────────────────┘
```

> *[NEXY](../../nexy/nexy.md): Agentic RAG 시스템. 향후 FedX 연동으로 자연어 → SPARQL 쿼리 지원 예정.

---

## 3. 컴포넌트별 역할

| 레이어 | 솔루션 | 역할 | 선정 근거 |
|--------|--------|------|-----------|
| **Hot Storage** | **Virtuoso OSS** | 주소 태그, 엔티티 관계, 리스크 점수, KYC/KYB | 단일 노드 수백억 트리플, 추론 및 SPARQL 성능 최우수 |
| **Cold Storage** | **ClickHouse** | 블록, 트랜잭션, 로그 (100억+ rows) | 압축률 우수, 수천억 행 밀리초 집계, Nansen 등 표준 스택 |
| **Virtualization** | **Ontop** | ClickHouse → 가상 RDF (R2RML 매핑) | 데이터 복제 없이 SPARQL 조회, 이동 비용 제거 |
| **Federation** | **RDF4J FedX** | Virtuoso + Ontop 통합 엔드포인트 | 쿼리 최적화(Join ordering), 소스 투명 결합 |

---

## 4. 데이터 분리 전략

### 4.1 시간 기반 Named Graph 분리 (Temporal Partitioning)

```
http://clairx.ai/graph/{YYYY-MM}
```

| 구분 | 저장소 | 기간 | 용도 |
|------|--------|------|------|
| **Hot** | Virtuoso | 최근 3~6개월 | 고속 추론 및 분석 |
| **Cold** | ClickHouse + Ontop | 6개월 이전 | 가상 그래프로 조회 |

### 4.2 도메인별 Named Graph 분리

| Graph URI | 저장소 | 데이터 |
|-----------|--------|--------|
| `graph:ethereum/core` | ClickHouse (가상) | 블록, 트랜잭션 |
| `graph:intelligence/tags` | Virtuoso (물리) | 해커 그룹, 거래소 태그 |
| `graph:inference/risk` | Virtuoso (물리) | 추론된 자금세탁 위험도 |
| `graph:compliance/kyc` | Virtuoso (물리) | KYC/KYB 데이터 ([Lambda Admin](../../lambda-admin/lambda-admin.md)에서 관리) |

---

## 5. 기존 시스템 아카이빙

### 5.1 아카이빙 브랜치

| Repo | Branch | 내용 |
|------|--------|------|
| **clair-ip** | `feature/kg-api-compatible-layer` | Go SPARQL Engine + KG API 호환 레이어 |
| **lambda-clair-fe** | `feature/kg-sparql-query-editor` | SPARQL Query Editor (Frontend 재활용 가능) |

### 5.2 아키텍처 전환 영향

| Before | After |
|--------|-------|
| Go SPARQL Engine | Virtuoso SPARQL Endpoint |
| Kotlin KG API | Virtuoso + FedX |
| Elasticsearch (대용량) | ClickHouse |
| ES → KYC/KYB 파이프라인 | Virtuoso → KYC/KYB 파이프라인 |

---

## 6. 구축 로드맵

### Phase 1: 기반 구축 (1~2개월)

- [ ] ClickHouse 구축 및 이더리움 과거 데이터 적재
- [ ] Virtuoso OSS 설치 및 튜닝 (RAM 64GB+ 권장)
- [ ] Ontop R2RML 매핑 작성 (ClickHouse → EthOn)
- [ ] FedX PoC: Virtuoso + Ontop 조인 쿼리 성능 테스트

### Phase 2: 인텔리전스 레이어 (3~4개월)

- [ ] LangChain Text-to-SPARQL 에이전트 개발
- [ ] Virtuoso 추론 규칙 등록 (자금세탁 패턴)
- [ ] GraphRAG 파이프라인: 위협 인텔리전스 + 벡터 검색

### Phase 3: 플랫폼화 (5~6개월)

- [ ] Graph Explorer UI (React + AntV G6)
- [ ] API Gateway (보안 및 쿼리 제어)
- [ ] Named Graph 단위 ACL 구현

### Phase 4: 고도화 (6개월+)

- [ ] 연도별 Virtuoso 샤딩
- [ ] Redis 캐싱 레이어
- [ ] ClickHouse 인덱스 최적화

---

## 7. 팀별 역할 분담 (2026-01-22 합의)

### 7.1 DS팀이 Ontop 운영

| 영역 | Data Service Team | Data Platform Team |
|------|-------------------|-------------------|
| **Hot Storage** | Virtuoso 관리 | - |
| **Cold Storage** | - | ClickHouse 관리 |
| **Virtualization** | **Ontop + R2RML 매핑** | - |
| **Federation** | FedX 운영 | - |
| **Frontend** | KG FE | - |
| **스키마 관리** | - | ClickHouse 스키마 |
| **온톨로지** | 스펙 정의 + 매핑 구현 | 접속 정보 제공 |

### 7.2 협업 인터페이스

**DP팀 → DS팀**:
- ClickHouse/Trino 접속 정보
- 스키마 변경 시 알림 (R2RML 수정 필요할 수 있음)

**DS팀 → DP팀**:
- (필요시) 스키마 요청사항

### 7.3 역할 분담 근거

**Ontop을 DS팀이 담당하는 이유**:
1. 온톨로지 스펙 정의 + R2RML 매핑을 같은 팀이 담당 → 소통 오버헤드 제거
2. 스펙 변경 시 바로 R2RML 수정 가능 → 빠른 iteration
3. DP팀 의존성 감소 → 자율적 일정 진행

### 7.4 PoC 환경 (Trino)

DP팀 ClickHouse 구축 전까지 Trino로 PoC 진행:

```
Host: clair-data-delivery-trino-0.dev.luniverse.com
Port: 80
User: admin
Password: (없음)

예시:
SELECT * FROM lake.clair_operation.ethereum_mainnet_blockchain_transfer_action
```

---

## 8. n8n 파이프라인 전환

### 8.1 현재 상태 (ES 기반)

| 워크플로우 | 대상 | 현재 적재처 |
|-----------|------|------------|
| Corporation_KYB_Load | 법인 KYB | ES `dataservice_kyb_*` |
| Person_KYC_Load | 개인 KYC | ES `dataservice_kyc_*` |
| ServiceUserRole_Load | 서비스 멤버십 | ES (계획) |

### 8.2 전환 방향 (Virtuoso)

| 항목 | ES (현재) | Virtuoso (변경) |
|------|-----------|-----------------|
| **적재 API** | `_bulk` API | Graph Store Protocol |
| **데이터 포맷** | JSON (predicates 배열) | RDF Turtle |
| **ID** | ES `_id` | RDF Subject URI |
| **그래프** | `graph` 필드 | Named Graph |

### 8.3 변환 예시

**현재 (ES JSON)**:
```json
{
  "entity_id": "https://clairx.ai/Corporation/.korea/1234567890",
  "predicates": [
    { "name": "rdf:type", "value_uri": "https://schema.org/Corporation" },
    { "name": "schema:name", "value_keyword": "삼성전자" }
  ]
}
```

**변경 (Virtuoso Turtle)**:
```turtle
@prefix schema: <https://schema.org/> .

<https://clairx.ai/Corporation/.korea/1234567890>
  a schema:Corporation ;
  schema:name "삼성전자" .
```

### 8.4 적재 방식

**Graph Store Protocol (권장)**:
```bash
curl -X POST \
  "http://virtuoso:8890/sparql-graph-crud?graph-uri=https://clairx.ai/graph/kyb/korea" \
  -H "Content-Type: text/turtle" \
  --data-binary @corporations.ttl
```

---

## 9. 즉시 실행 항목

### Phase 0: PoC 환경 구축 (진행 중)

```
Status: in_progress (2026-01-22~)
PoC 환경: Trino (ClickHouse 구축 전)
```

**Action Items:**
1. [x] ~~DP팀과 역할 분담 미팅~~ → DS팀이 Ontop 담당 (합의 완료)
2. [ ] Virtuoso 로컬 환경 구축
3. [ ] Ontop 설치 + Trino JDBC 연결
4. [ ] R2RML 매핑 PoC (`ethereum_mainnet_blockchain_transfer_action`)
5. [ ] FedX 연동 테스트

### 향후: n8n 파이프라인 전환

```
Before: ES 적재 파이프라인 개발 중
After:  Virtuoso 적재로 방향 전환
```

- [ ] KYC/KYB 온톨로지 스키마 정의
- [ ] n8n 파이프라인 Virtuoso 전환 (Corporation_KYB_Load, Person_KYC_Load)

📋 **구현 계획**: [tasks/active/hybrid-federation-implementation.md](/tasks/active/hybrid-federation-implementation.md)

---

*상위 Hub: [knowledge-graph.md](../knowledge-graph.md)* | *온톨로지 스펙: [ontology.md](../../domain/ontology/ontology.md)*

**Last Updated**: 2026-01-22 | **Decision Status**: Approved
