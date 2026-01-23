# lambda-add (Lambda AI-Driven Development)

Lambda256 전사 지식 베이스 | Alias: **`lakb`** | 통칭: **AKB**

> 📖 **AKB 원칙**: `methodologies/agentic-knowledge-base.md` (by Seongsu Kang)
>
> 📂 **원본 AKB**: `~/agentic-knowledge-base-by-seongsu` (alias: `akb`)

---

## TL;DR

- **목적**: Lambda256 전사 지식/방법론 관리, 제품별 기술 문서화
- **구조**: AKB 스타일 (Root → Hub → Node)
- **철학**: AI가 스스로 탐색하는 연결된 지식 시스템

---

## AKB 핵심 개념

> **AKB** = AI가 **검색(Grep/Glob)**으로 찾고, **맥락 링크**로 탐색하는 파일 기반 지식 시스템

| 계층 | 역할 | AI 활용 |
|------|------|---------|
| **Root** (CLAUDE.md) | 최소 라우팅 | 시스템 프롬프트로 자동 주입 |
| **Hub** ({폴더명}.md) | 사람용 TOC + 도구/가이드 안내 | **작업 시작 전 확인** |
| **Node** (*.md) | 실제 정보 | Grep/Glob으로 직접 검색 |

> 📖 상세: `methodologies/agentic-knowledge-base.md`

---

## AI 작업 규칙 (CRITICAL)

### Hub 우선 확인 원칙

> ⛔ **직접 구현/테스트 전에 Hub 문서를 먼저 읽어라**

AKB 관찰에 따르면 AI는 Hub를 건너뛰고 직접 검색하는 경향이 있지만,
**Hub에는 기존 도구/스크립트/가이드 정보**가 있어서 이를 놓치면 헛발질이 발생합니다.

### 필수 확인 상황

| 상황 | 먼저 읽기 | 찾을 정보 |
|------|----------|----------|
| 디버깅/테스트 | Hub → guides/ | 기존 디버깅 도구 |
| API 호출 | Hub → 관련 Node | 문서화된 방법 |
| 새 기능 구현 | Hub | 유사 기능 존재 여부 |

### 올바른 패턴

```
✅ Nexy 디버깅
   → nexy.md 읽기 → guides/debugging-infrastructure.md 확인
   → nexy_debug.py 사용

✅ AutoTrace 테스트
   → autotrace.md 읽기 → investigation-debug.py 사용

✅ ES 쿼리
   → elasticsearch.md 읽기 → es_http_client.py 사용
```

### 금지 패턴

```
❌ Hub 미확인 → curl로 직접 API 테스트
❌ Hub 미확인 → 스크립트 직접 작성
❌ Hub 미확인 → 추측으로 작업 시작
```

### 탐색 깊이 원칙

> ⛔ **전략/아이디어/연계 질문은 Hub만으로 부족하다. 상세 문서까지 탐색하라.**

AKB 관찰에 따르면 AI는 Hub 몇 개만 읽고 "충분하다"고 판단하는 경향이 있지만,
**전략적 질문에는 문제의 구체적 맥락**이 필요해서 얕은 탐색은 피상적인 답변으로 이어집니다.

#### 질문 유형별 탐색 깊이

| 질문 유형 | 최소 탐색 | 추가 탐색 |
|----------|----------|----------|
| 구현/수정 | Hub | 관련 Node |
| 디버깅/테스트 | Hub → guides/ | 기존 도구 확인 |
| **전략/아이디어** | Hub | **Phase 문서, 설계 철학, 핵심 문제 상세** |
| **A와 B 연계** | **양쪽 Hub** | **양쪽 핵심 문서 (Phase, 설계, 비즈니스)** |

#### 깊은 탐색이 필요한 상황

```
✅ "Clair와 Nodit 연계 방안?"
   → clair.md + nodit.md (양쪽 Hub)
   → ontology-design-philosophy.md (Clair 설계 철학)
   → business.md (비즈니스 맥락)

✅ "리스크 분석 개선 아이디어?"
   → clair.md (Hub)
   → investigation/ (문제 상세, 현재 방법론)
   → nexy/ (AI 기반 접근법)

✅ "온톨로지를 다른 도메인에 적용하려면?"
   → ontology.md (Hub)
   → ontology-design-philosophy.md (도메인 독립적 설계 원칙)
```

#### 얕은 탐색의 위험

```
❌ Hub 4개만 읽고 "충분하다" 판단 → 피상적 아이디어
❌ 기술 기능만 나열 → 실제 문제와 연결 안 됨
❌ 한쪽 프로젝트만 깊이 파악 → 억지 끼워맞춤
```

> **도메인 ≠ 핵심 문제**
> "블록체인 서비스다"는 알았지만 "핵심 문제가 뭔지"는 몰랐음 → 기술 밀어넣기 발생.
> AKB는 Hub가 핵심 문제를 명시해서 "문제 중심 연계"가 가능함.

---

## 작업별 라우팅

### 제품별 작업

| 제품 | Hub | 설명 |
|------|-----|------|
| **Nodit** | `projects/nodit/nodit.md` | Web3 인프라 플랫폼 |
| **Scope** | `projects/scope/scope.md` | 스테이블코인 금융스택 |
| **Clair** | `projects/clair/clair.md` | 블록체인 리스크 엔진 |
| **Fassto** | `projects/fassto/fassto.md` | 풀필먼트 물류 최적화 |

### Clair 프로젝트 작업

#### 온톨로지 설계 (Entity, Predicate, Taxonomy 정의)

| 작업 | ⚠️ 먼저 읽기 | 진입점 |
|------|-------------|--------|
| **온톨로지 설계 전체** | **Hub 문서** | `projects/clair/domain/ontology/ontology.md` |
| **온톨로지 설계 철학** | **필독** | `projects/clair/domain/ontology/ontology-design-philosophy.md` |
| Entity ID 체계 | - | `projects/clair/domain/entity-id-system.md` |

#### 응용 시스템

| 작업                      | ⚠️ 먼저 읽기   | 진입점                                                     |
| ----------------------- | ---------- | ------------------------------------------------------- |
| Clair 전체 지식             | -          | `projects/clair/clair.md`                               |
| **Nexy (Agentic RAG)**  | **Hub 문서** | `projects/clair/nexy/nexy.md`                           |
| Knowledge Graph/SPARQL  | **Hub 문서** | `projects/clair/knowledge-graph/knowledge-graph.md`     |
| AutoTrace/Investigation | **Hub 문서** | `projects/clair/investigation/investigation.md`         |
| Elasticsearch           | **Hub 문서** | `projects/clair/storage/elasticsearch/elasticsearch.md` |
| **비즈니스/파트너십**           | **Hub 문서** | `projects/clair/business/business.md`                   |

### Fassto 프로젝트 작업

| 작업 | ⚠️ 먼저 읽기 | 진입점 |
|------|-------------|--------|
| Fassto 전체 지식 | - | `projects/fassto/fassto.md` |
| **Phase 0 (FLAP 기획)** | **Hub 문서** | `projects/fassto/phase0-planning/phase0-planning.md` |
| **Phase 1 (출고 Worker App)** | **Hub 문서** | `projects/fassto/phase1-outbound/phase1-outbound.md` |
| **Phase 2 (FMS 2.0)** | **Hub 문서** | `projects/fassto/phase2-fms2/phase2-fms2.md` |

#### FMS 2.0 PRD (화면별 명세)

| 작업 | ⚠️ 먼저 읽기 | 진입점 |
|------|-------------|--------|
| **FMS 2.0 도메인 전체** | **Hub 문서** | `projects/fassto/fms2-prd/fms2-prd.md` |
| WMS 화면 명세 | Hub 문서 | `projects/fassto/fms2-prd/wms/wms.md` |
| IPO 화면 명세 | Hub 문서 | `projects/fassto/fms2-prd/ipo/ipo.md` |
| WMS PDA 화면 명세 | Hub 문서 | `projects/fassto/fms2-prd/wms-pda/wms-pda.md` |
| 공통 규칙 (포맷/검증/UX) | - | `projects/fassto/fms2-prd/common/common.md` |

### 공통 작업

| 작업 | 진입점 |
|------|--------|
| AKB 방법론 확인 | `methodologies/agentic-knowledge-base.md` |
| AI 개발 / Vibe Coding | `methodologies/ai-driven-development.md` |
| 새 문서 작성 | `.templates/templates.md` |
| **작업 추적/TODO 확인** | `tasks/tasks.md` |

### 팀별 작업 추적

| 팀 | 진입점 |
|----|--------|
| **Data Service Team** | `tasks/data-service-team/` |
| **Data Platform Team** | `tasks/data-platform-team/` |

---

## Hub 진입점

| Hub | 설명 | 진입점 |
|-----|------|--------|
| **methodologies/** | 방법론, 프레임워크 | `methodologies/methodologies.md` |
| **projects/** | 제품별 기술 지식 | `projects/projects.md` |
| **learnings/** | 공통 기술 지식 (범용) | `learnings/learnings.md` |
| **ideas/** | 아이디어, 기술 검토 | `ideas/ideas.md` |
| **tasks/** | 팀별 작업 추적 | `tasks/tasks.md` |
| **.templates/** | 문서 템플릿 | `.templates/templates.md` |

### 제품 목록

| 제품 | 설명 | Hub |
|------|------|-----|
| **Nodit** | Web3 인프라 플랫폼 (20+ 메인넷, 노드 서비스, 데이터 API) | `projects/nodit/nodit.md` |
| **Scope** | 스테이블코인 금융스택 (발행, 커스터디, 결제, 정산) | `projects/scope/scope.md` |
| **Clair** | 블록체인 리스크 엔진 (온톨로지, AI 분석, FDS/AML) | `projects/clair/clair.md` |
| **Fassto** | 풀필먼트 물류 최적화 (WMS/IPO/PDA, FMS 2.0) | `projects/fassto/fassto.md` |

---

## 폴더 구조

```
lambda256-akb/
│
├── CLAUDE.md                    # [Root] AI 진입점
├── README.md                    # GitHub 소개
│
├── .templates/                  # 문서 템플릿
│   ├── templates.md
│   ├── hub-template.md
│   └── node-template.md
│
├── methodologies/               # [Hub] 방법론
│   ├── methodologies.md
│   ├── agentic-knowledge-base.md
│   └── ai-driven-development.md
│
├── projects/                    # [Hub] 제품별 지식
│   ├── projects.md
│   ├── nodit/                   # Nodit - Web3 인프라
│   ├── scope/                   # Scope - 스테이블코인
│   ├── clair/                   # Clair - 리스크 엔진
│   └── fassto/                  # Fassto - 풀필먼트 물류
│
├── learnings/                   # [Hub] 공통 기술 지식
│   ├── learnings.md
│   ├── blockchain/
│   ├── infrastructure/
│   └── security/
│
├── ideas/                       # [Hub] 아이디어
│   └── ideas.md
│
└── tasks/                       # [Hub] 팀별 작업 추적
    ├── tasks.md
    ├── data-service-team/
    │   ├── active/
    │   ├── blocked/
    │   └── archive/
    └── data-platform-team/
        ├── active/
        ├── blocked/
        └── archive/
```

---

## 워크플로우

### 새 문서 작성

> ⚠️ **먼저 읽기**: `.templates/templates.md`

```
1. 적절한 Hub 폴더 선택 (또는 생성)
2. 템플릿 복사 (Hub: hub-template.md, Node: node-template.md)
3. Frontmatter 작성 (akb_type, triggers, related 필수)
4. TL;DR 섹션 작성
5. Related Documentation 섹션 추가
6. Hub {폴더명}.md 및 CLAUDE.md 업데이트
```

### 작업 추가 (팀별)

```
1. 해당 팀 폴더 선택 (예: tasks/data-service-team/)
2. active/ 폴더에 작업 파일 생성
3. tasks/tasks.md Hub 업데이트
4. 완료 시 archive/로 이동
```

---

## Learning Paths

### Path 1: AKB 이해하기

1. `methodologies/agentic-knowledge-base.md` - AKB 원칙 이해
2. `.templates/templates.md` - 템플릿 사용법

### Path 2: Clair 프로젝트 이해하기

1. `projects/clair/clair.md` - 전체 개요
2. `projects/clair/investigation/investigation.md` - Investigation API Hub
3. `projects/clair/knowledge-graph/knowledge-graph.md` - Knowledge Graph

### Path 3: 새 문서 작성하기

1. `.templates/templates.md` - 템플릿 종류 확인
2. Hub 또는 Node 템플릿 복사
3. Frontmatter + TL;DR + Related 작성

---

*마지막 업데이트: 2026-01-22*
