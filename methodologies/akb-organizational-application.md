---
title: AKB 조직 적용 - 조직 기억과 업무 연속성
akb_type: node
status: active
author: Seongsu Kang (Ethan)
tags:
  - type/methodology
  - domain/akb
  - topic/organizational-application
triggers:
  - "조직 기억"
  - "업무 연속성"
  - "인수인계"
  - "팔란티어"
  - "컨설팅"
  - "파스토"
related:
  - methodologies/agentic-knowledge-base.md
  - projects/clair/clair.md
  - projects/fassto/fassto.md
---

# AKB 조직 적용: 조직 기억과 업무 연속성

> AKB를 조직에 적용하여 "스테이트 휘발 문제"를 해결하고,
> 인수인계 비용을 줄이며, AI 기반 아이디에이션을 가능하게 하는 방법

---

## 서문

이 문서는 [agentic-knowledge-base.md](./agentic-knowledge-base.md)의 실전 적용 버전입니다.

- **AKB 원본**: 정의, 철학, 5대 원칙
- **이 문서**: 조직 기억, 업무 연속성, Palantir Ontology와의 관계, 컨설팅 적용

**주요 관점**:
- 인수인계 없이 업무 연속성을 유지하는 방법
- AI가 프롬프트 없이 맥락을 이해하게 만드는 구조
- 파스토(풀필먼트) 컨설팅 적용 사례
- AKB가 Palantir 심층 분석의 이전 단계인 이유

---

## 0. 출발 문제의식: "스테이트가 휘발되는 업무"

회사 일은 생각보다 연속성이 없다.

**문제의 본질**:
- 한 번 했던 일을 다음에 다시 할 때, 기억이 흐릿해서 재탐색부터 시작
- 결정의 이유와 배경은 사람 머릿속에만 존재
- 다른 사람이 이어받는 순간, 인수인계 자체가 또 하나의 큰 프로젝트가 됨
- 결과: 같은 일 반복, 결정/이유/배경 휘발, 속도 저하, 품질 편차, 리스크 증가

**핵심 질문**:
> "다라에게 인수인계하지 않아도 되게 만들 수 없을까?"
> "회사에서 일어나는 모든 일들이 연속성을 띠게 만들 수 없을까?"

### 전통적 해법의 함정

회의록, 서기, 문서화 - 이건 결국 "히스토리 관리"다.

**현실의 문제**:
- 어디 있는지 찾기 힘듦
- 찾으려 하지 않음 (검색 비용, 동기 부족)
- 문서가 업무 흐름 안에 자연스럽게 끼지 못함

즉, **문서가 존재해도 업무가 그 문서 위에서 굴러가지 않으면 연속성 문제는 그대로 남는다.**

---

## 1. AKB란 무엇인가

### 정의

**AKB (Agentic Knowledge Base)** = AI 자율 탐색을 위한 연결된 지식 베이스

```
┌─────────────────────────────────────────────────────┐
│  파일 = 지식 단위                                     │
│  링크/태그 = 연결성                                   │
│  Grep/Glob + 맥락 링크 = AI 탐색 경로                 │
│  Hub-Node 구조 = 탐색 가이드                         │
│  본문 맥락 = AI가 읽고 이해                           │
└─────────────────────────────────────────────────────┘
```

### 핵심 철학

> **"정형 온톨로지는 타입이 딱딱하고 비용이 크다.
> 문서 관리는 매일 빈번하게 일어나므로, 엄격한 온톨로지 운영은 유지비가 폭발한다.
> 그래서 업무 주기 속에서 필요한 만큼만 구조화한다."**

**AKB가 아닌 것**:
- 정형 온톨로지 X (Entity-Predicate-Object, 타입 계층, 추론 엔진)
- 단순 문서 저장소 X (Notion/Confluence)

**AKB는**:
- 연결된 문서들 (Linked Documents)
- AI가 탐색 가능한 구조 (Grep/Glob 최적화 + 맥락 링크)
- 필요한 곳만 국소 정형화 (Selective Formalization)

### 운영 방식: 링크 + 태그

**Obsidian 스타일**:
- 문서 내부에 링크를 촘촘히 넣어서 "궁금하면 타고 들어가게" 만듦
- 문서 각각은 엄밀한 그래프 노드라기보다는 "연결 가능한 지식 단위"
- 태그는 온톨로지 관점의 "엔티티 타입"처럼 운용하지만, 스키마를 강제하지 않음

**왜 이게 중요한가**:
- 사람은 "정형 입력"을 싫어함
- 링크 걸기/태그 달기는 업무 흐름을 크게 방해하지 않으면서도 연결성을 만듦
- → 조직 전체로 확장 가능한 확률이 올라감

---

## 2. AKB의 구조와 작동 원리

### 계층 구조: Root → Hub → Node

```
project/
├── CLAUDE.md                      # [Root] 최소 라우팅
│
└── projects/
    ├── clair/
    │   ├── clair.md               # [Hub] 사람용 TOC
    │   ├── investigation/
    │   │   ├── investigation.md   # [Hub]
    │   │   ├── autotrace/
    │   │   │   ├── autotrace.md   # [Sub-Hub]
    │   │   │   └── fifo-strategy.md  # [Node]
```

| 계층 | 역할 | AI 활용 |
|------|------|---------|
| **Root** (CLAUDE.md) | 작업별 라우팅 테이블 | 시스템 프롬프트로 자동 주입 |
| **Hub** ({폴더명}.md) | 사람용 TOC + 기존 도구/가이드 안내 | **작업 시작 전 필수 확인** |
| **Node** (*.md) | 실제 정보/지식 | Grep/Glob으로 직접 검색 |

### Hub 우선 확인 원칙

> ⛔ **직접 구현/테스트 전에 Hub 문서를 먼저 읽어라**

AI는 Hub를 건너뛰고 직접 검색하는 경향이 있지만,
**Hub에는 기존 도구/스크립트/가이드 정보**가 있어서 이를 놓치면 헛발질 발생.

**올바른 패턴**:
```
✅ Nexy 디버깅
   → nexy.md 읽기 → guides/debugging-infrastructure.md 확인
   → nexy_debug.py 사용

✅ AutoTrace 테스트
   → autotrace.md 읽기 → investigation-debug.py 사용

✅ ES 쿼리
   → elasticsearch.md 읽기 → es_http_client.py 사용
```

**금지 패턴**:
```
❌ Hub 미확인 → curl로 직접 API 테스트
❌ Hub 미확인 → 스크립트 직접 작성
❌ Hub 미확인 → 추측으로 작업 시작
```

### AI 탐색 방식 (관찰 기반 설계)

**관찰된 AI 행동**:
- Hub를 거치지 않고 Grep/Glob으로 Node 직접 검색
- Frontmatter 메타데이터(triggers, related)를 파싱하지 않음
- 본문에 맥락과 함께 있는 링크는 따라갈 가능성 있음

**설계 원칙**:
> **"AI 행동을 바꾸려 하지 말고, AI가 잘 찾을 수 있도록 문서를 최적화한다."**

**4가지 작성 원칙**:

1. **TL;DR 필수 + 키워드 최적화**
   - Grep 검색 대상이 되는 섹션
   - 핵심 키워드는 볼드 처리

2. **맥락 링크**
   - 본문에 "상황 A라면 → 파일A.md" 패턴으로 링크
   - 자연스러운 문맥 안에서 발견되게

3. **파일명 키워드 최적화**
   - `autotrace-fifo-strategy.md` (O)
   - `strategy.md` (X - 너무 모호)

4. **원자성**
   - 문서 하나 = 주제 하나
   - 200줄 이하 권장

---

## 3. 실제 사례: Clair 1년 반, 133개 문서

### 무엇을 쌓았나

**비즈니스 레벨 지식**:
- 왜 이 결정을 했는지 (의도)
- 어떤 방식으로 구현했는지 (접근)
- 어떤 클래스 다이어그램/구조를 썼는지 (개략)
- 계약/파트너(VV, LES 등) 조건과 그에 따른 작업 내용
- 서비스/기능 셋(Clair Investigation, Knowledge Graph, Nexy 등) 정리

**코드가 아니라 맥락**:
- 소스 코드는 별도 레포지토리 (`~/clair/clair-service-api-v2`)
- AKB에는 "왜/어떻게/무엇"의 기록
- 코드와 문서의 명확한 역할 분리

### 실제 구조

```
projects/clair/
├── clair.md                        # Hub 진입점
│
├── domain/ontology/                # 온톨로지 설계 (Foundation)
│   ├── ontology.md                 # Hub
│   ├── framl-schema-vocabulary.md  # 일부만 정형화 (RDFS 기반)
│   └── ontology-design-philosophy.md
│
├── investigation/                  # 응용 시스템
│   ├── investigation.md            # Hub
│   ├── autotrace/
│   │   ├── autotrace.md
│   │   └── fifo-strategy.md
│   ├── search/
│   │   └── performance-optimization.md
│   └── guides/
│       └── debugging-infrastructure.md
│
├── knowledge-graph/
│   ├── knowledge-graph.md          # Hub
│   └── architecture/
│       └── query-language.md       # SPARQL 문법
│
├── nexy/
│   └── nexy.md                     # Agentic RAG Hub
│
├── business/
│   ├── business.md                 # Hub
│   └── les-vv-partnership.md       # VV 파트너십 상세
│
└── storage/elasticsearch/
    ├── elasticsearch.md            # Hub
    └── es_http_client.py           # 쿼리 도구
```

### "국소 정형화" 전략

**대부분 영역**: 유연한 문서
- investigation/, business/, guides/ 등
- 자유로운 본문, 맥락 링크
- AI가 읽고 이해

**일부 영역만**: 정형 온톨로지
- `domain/ontology/framl-schema-vocabulary.md`
  - RDFS 기반
  - 15개 엔티티 타입 정의
  - rdf:type, rdfs:subClassOf 관계
- `data-pipeline/data-pipeline.md`
  - TTL → ES 파이프라인
  - 명확한 스키마

**이유**:
- 고빈도·고비용·고리스크 영역만 정형화
- 나머지는 유연함 유지
- 운영 비용 최소화

---

## 4. 효과 1: 인수인계 비용 감소

### 전통 방식

```
스테이트가 사람 머리에 존재
    ↓
인수인계 = 회의 + 문서 작성 + QA 반복
    ↓
시간 소모, 누락 발생, 맥락 손실
```

### AKB 방식

```
스테이트가 링크로 연결된 문서 맥락에 존재
    ↓
인수인계 = 문서 탐색
    ↓
CLAUDE.md → Hub → Node 경로로 맥락 복원
```

### 실제 사례: Fassto

```
fassto.md (Hub)
├── Phase 0: DW 구축 계획
│   → 문제 발견: 작업자 ID 부재, 공정 전환 추적 불가
├── 전환점: Worker App 필요 발견
│   → "데이터 분석 이전에 데이터 생성 인프라 필요"
├── Phase 1: 출고 Worker App
│   → 출고 프로세스 정의, PDA 기반 작업 추적
└── Phase 2: FMS 2.0 (진행 중)
    → 기술 부채 해결, 입고/재고 통합
```

**다라가 Fassto 인수받으면**:

**전통 방식** (문서 읽기):
```
1. fassto.md 읽기
2. phase2-fms2/development-process.md 읽기
3. 맥락 파악 후 작업 시작
```

**AKB 방식** (AI에게 바로 질문):
```
다라: "파스토 Phase 2 다음 뭐 해야 해?"
  ↓
AI가 AKB 자동 탐색:
  • fassto.md (전체 타임라인)
  • phase2-fms2/development-process.md (현재 상황)
  • phase1-outbound/ (이전 맥락)
  ↓
AI 응답:
  "Phase 2는 FMS 2.0 재개발입니다.

   배경:
   - Phase 1에서 출고 Worker App 완료
   - 기존 FMS의 기술 부채 해결 필요
   - 입고/재고 도메인 통합

   현재 상황:
   - 기획/구현 검토 단계
   - 2월 중순 API 정의 목표

   다음 할 일:
   1. Sur/Teo와 인터페이스 정의 리뷰
   2. 입고검수 API 우선순위 확정
   3. Phase 2 테스트 전략 수립

   막힌 부분 있으면 알려주세요."
```

**핵심**:
- 다라가 문서를 직접 읽을 필요 없음
- AI가 맥락을 설명하고 다음 할 일을 제안
- **프롬프트 없이 바로 작업 시작 가능**
- 인수인계가 별도 이벤트가 아니라 **AI와의 대화**로 대체됨

---

## 5. 효과 2: AI 아이디에이션

### Ideas Hub 구조

```
ideas/
├── ideas.md                     # Hub
└── nexy-rag-architecture/
    ├── README.md                # 주제 개요 + related: 연결
    └── 2024-12-29-*.md          # 날짜별 대화 기록
```

**라우팅 규칙**:
> 모든 ideation 문서는 관련 프로젝트가 있으면 반드시:
> 1. `related:` 필드에 프로젝트 Hub/Node 링크 포함
> 2. 양방향 탐색 가능하도록 프로젝트 문서에서도 ideation 참조

### 실제 예시: "VV에 무엇을 더 제안할까?"

**질문만 던지면**:
```
나: "VV에 뭘 더 제안할 수 있을까?"
```

**AI가 자동으로**:
```
AI가 AKB 탐색:
  • business/les-vv-partnership.md (현재 협업)
    → LES 계약: Investigation API, AI Report, Frontend
    → 1년 라이선스, 화이트라벨

  • investigation/investigation.md (제공 중인 기능)
    → AutoTrace, Graph, Search, Tag API
    → 지원 네트워크: Ethereum, Tron, Bitcoin, Polygon, Solana

  • business/business.md (Clair 전체 자산)
    → FrAML 온톨로지 (KYC-KYB 연결, UBO 추적)
    → Nexy (Agentic RAG)
    → Knowledge Graph (SPARQL)
  ↓
AI 제안:
  "VV에게 추가 제안 가능한 항목:

   1. FrAML 온톨로지 (현재 LES 미포함)
      - KYC-KYB 연결로 UBO 추적 강화
      - 규제 준수 리포팅 자동화
      - 예상 가치: 고위험군 분석 정확도 향상

   2. Nexy (Agentic RAG)
      - 자연어로 블록체인 조사
      - 조사관 업무 효율 3배 향상
      - 예상 가치: 조사 시간 단축

   3. 추가 체인 확장
      - Solana 외 지원 체인: Base, Arbitrum 등
      - 멀티체인 추적 강화

   어떤 방향으로 제안서 작성할까요?"
```

**핵심**:
- VV 계약 내용을 프롬프트로 설명 안 해도 됨
- Clair 기능 목록을 일일이 나열 안 해도 됨
- AI가 맥락 결합해서 **바로 실행 가능한 제안** 생성
- **서로 다른 도메인(business, investigation, ontology)을 자동 연결**

---

## 6. AKB와 Palantir Ontology의 관계

### AKB의 본질: 협업 히스토리 관리

**AKB가 해결하는 핵심 문제**:
> "프롬프트로 일일이 설명 안 해도 AI가 알고 있음"

**예 1: 인수인계**
```
다라: "파스토 Phase 2 다음 뭐 해야 해?"
  ↓
AI가 자동으로 맥락 설명 + 다음 할 일 제안
(프롬프트 없이 바로 작업 시작 가능)
```

**예 2: 비즈니스 아이디에이션**
```
나: "VV에 뭘 더 제안할 수 있을까?"
  ↓
AI가 자동 탐색:
  • les-vv-partnership.md (현재 협업)
  • clair.md (우리 자산)
  • investigation.md, nexy.md, framl-ontology-spec.md
  ↓
실행 가능한 제안 생성 (서로 다른 도메인 맥락 결합)
```

**핵심**:
- 서로 다른 회사/도메인의 업무를 AI가 쉽게 참조하며 일하게 만듦
- 문서를 직접 읽지 않고 **AI에게 바로 질문**해도 됨
- AI가 맥락 설명 + 다음 액션 제안

### Palantir Ontology: Digital Twin of Organization

Palantir Foundry/Gotham의 **3-Layer Ontology Architecture**:

**1. Semantic Layer** (의미적 계층)
- 도메인의 개념 모델 정의
- 어떤 엔티티가 존재하고, 어떻게 연결되는지
- 진짜 타입 시스템 + 추론 엔진

**2. Kinetic Layer** (동적 계층)
- 조직의 행동 정의 (actions, functions)
- 변경 가능하면서도 거버넌스 준수

**3. Dynamic Layer** (AI 계층)
- AI + 시뮬레이션 가능
- Knowledge Graph 기반 복잡한 관계 웹 모델링

> **Digital Twin**: 조직의 모든 데이터, 로직, 행동을 통합하는 시맨틱 레이어

### AKB는 Palantir "심층 분석 이전 단계"

```
┌─────────────────────────────────────────────────────┐
│  AKB (협업 히스토리 관리)                             │
│  = Semantic Layer의 초기 버전                        │
├─────────────────────────────────────────────────────┤
│  • 문서로 맥락 정의 (entities as documents)          │
│  • 링크/태그로 관계 연결 (relationships as links)    │
│  • AI가 탐색 가능한 구조                              │
│  • 프롬프트 없이 맥락 이해                            │
│                                                      │
│  목적: 협업 효율, 인수인계 비용 감소                  │
│  규모: 수백 문서                                      │
│  기술: 링크 + 태그 (온톨로지의 향기)                  │
└─────────────────────────────────────────────────────┘
                      ↓
           [심층 분석 이전 단계]
                      ↓
┌─────────────────────────────────────────────────────┐
│  Palantir Foundry/Gotham                             │
│  = 진짜 3-Layer Ontology                             │
├─────────────────────────────────────────────────────┤
│  • Semantic: 진짜 타입 시스템 + 추론                  │
│  • Kinetic: 조직 행동 + 거버넌스                     │
│  • Dynamic: AI + Simulation                          │
│  • Digital Twin of Organization                      │
│                                                      │
│  목적: 대규모 분석, 예측, 최적화                      │
│  규모: 수백만 레코드, 실시간 통합                     │
│  기술: Ontology + ML + 데이터 파이프라인              │
└─────────────────────────────────────────────────────┘
```

### 확장 경로 (현실적)

**1단계: AKB로 협업 히스토리 관리**
- 문서 기반 맥락 연결
- AI가 탐색 가능한 구조
- 인수인계 비용 감소

**2단계: 정량 데이터 메타 관리**
- 수년치 엑셀/DB가 어디 있고
- 무엇을 의미하고
- 어떤 문서/결정과 연결되는지

**3단계: 기초 지표 추적**
- 병목 진단 (재고 불일치, 배송 지연)
- 개선 효과 측정 (전/후 비교)
- 우선순위 설정 (비용 Top 3)

**[여기까지가 AKB 영역]**

---

**[이 아래는 완전히 다른 투자]**

**4단계: 진짜 온톨로지화 (Palantir 영역)**
- 3-Layer Ontology 구축
- 대규모 데이터 통합 (batch/streaming)
- AI + Simulation
- Digital Twin

### 비교 정리

| 항목 | AKB | Palantir |
|------|-----|----------|
| **목적** | 협업 히스토리 관리 | Digital Twin of Organization |
| **데이터** | 문서 (맥락) | 정량 데이터 (대규모) |
| **기술** | 링크 + 태그 | 3-Layer Ontology |
| **AI 활용** | 맥락 이해 + 탐색 | 추론 + 예측 + Simulation |
| **규모** | 수백 문서 | 수백만 레코드 |
| **도입** | 쉬움 (업무 루틴에 자연스럽게) | 어려움 (전사 투자 필요) |

**공통점**: 조직 지식을 연결하여 의사결정을 향상

**차이점**: 접근 방식과 규모가 완전히 다름

---

## 7. 조직 적용: 파스토(풀필먼트) 사례

### 파스토 정의

- 풀필먼트: 보관(창고) + 출고/포장/송장/배송
- 고객사는 API 연동해서 주문 발생 → 파스토로 주문 전달 → 파스토가 출고/배송 수행
- 고객사는 마케팅/전략/시장분석에 집중

### 가진 자산

| 자산 | AKB 매핑 |
|------|----------|
| Phase 0 분석 보고서 | `phase0-planning/` |
| 출고/입고/재고/주문 데이터 1년치 | (외부 엑셀/DB, AKB에 메타 정보) |
| WMS/LMS 설계 문서 | `phase1-outbound/`, `phase2-fms2/` |
| 전환점 기록 (DW → Worker App) | `fassto.md` 본문 |
| FMS 2.0 재개발 배경 | `fassto.md` 본문 |

### 컨설팅 플로우

**1단계: AKB로 '운영 맥락 지도' 만들기**

```
fassto/
├── fassto.md                          # Hub: Phase 0/1/2 타임라인
├── phase0-planning/
│   ├── phase0-planning.md             # Hub
│   ├── problem-analysis.md            # 인건비/물량 예측 문제
│   └── worker-app-pivot.md            # 전환점 기록
├── phase1-outbound/
│   ├── phase1-outbound.md             # Hub
│   └── outbound-processes.md          # 출고 프로세스 정의
└── phase2-fms2/
    ├── phase2-fms2.md                 # Hub
    └── development-process.md         # 현재 진행 상황
```

**프로세스 문서화**:
- 입고→보관→피킹→패킹→출고→배송/반품
- WMS/LMS 설계 문서와 실제 운영 데이터(엑셀/DB) 연결
- 결정/정책/예외처리를 링크로 묶기

**2단계: AI로 1차 진단**

AI에게 질문:
- "파스토 Phase 0에서 발견한 문제는?"
  → `phase0-planning/problem-analysis.md` 탐색
  → 작업자 ID 부재, 공정 전환 추적 불가, 재고 정합성 문제

- "왜 DW 대신 Worker App?"
  → `fassto.md` 탐색
  → "데이터 분석 이전에 데이터 생성 인프라 필요"

- "FMS 2.0 재개발 이유?"
  → `fassto.md` 탐색
  → 기술 부채, PDA 기본 전환 필요

**병목 후보 발견**:
- 피킹/패킹/송장/출고 컷오프/택배사 연동/반품 처리
- 재고 불일치, 품절, 배송 지연, CS 폭증, 특정 SKU 편향
- "왜 이렇게 설계했는지"와 "실제 데이터에서 벌어지는 일"의 갭

**3단계: 정량 데이터 지표화 (필요한 부분만)**

문서 맥락 위에 정량 데이터 얹기:

```
phase0-planning/
├── problem-analysis.md               # 문제 정의 (문서)
└── data/
    ├── order-volume-2024.csv         # 주문량 (정량)
    ├── labor-cost-analysis.xlsx      # 인건비 (정량)
    └── metadata.md                   # "이 데이터는 problem-analysis.md 4번 문제 근거"
```

**핵심 지표 정의** (가장 비용 큰 문제 Top 3만):
- 리드타임, 오차율, 재고정확도
- 품절/과재고, SLA
- 이벤트 정의: 주문/피킹/패킹/출고/배송/반품

**개선안 효과를 수치로 제시**:
- "말"이 아니라 "수치"로 증명

**4단계: 개선안 → AKB에 고정**

```
phase2-fms2/
├── improvements/
│   ├── inventory-accuracy.md         # 개선안
│   ├── experiment-results.md         # 실험 결과
│   └── rollout-checklist.md          # 체크리스트
```

**변경 이력/실험 결과를 다시 AKB에 귀속**:
- 다음 사람이 와도 "상태가 날아가지 않음"
- 인수인계 불필요 (문서 탐색으로 복원)

---

## 8. 결론

### AKB의 본질 (한 문장)

> **AKB는 서로 다른 회사/도메인의 업무를 AI가 프롬프트 없이 참조할 수 있게 만드는,
> 협업 히스토리 관리 시스템이다.**

### 핵심 구성 요소

1. **구조**: Root → Hub → Node (탐색 가이드)
2. **탐색**: Grep/Glob 검색 + 맥락 링크
3. **작성**: TL;DR, 키워드 최적화, 파일명, 원자성
4. **연결**: 링크 + 태그 (온톨로지의 향기, 하지만 엄격한 스키마 X)

### 효과

- **프롬프트 없는 AI 협업**: VV 협업/Clair 자산/기술 스택을 일일이 설명 안 해도 AI가 알고 있음
- **즉시 작업 가능**: 문서 읽지 않고 AI에게 바로 질문 → 맥락 설명 + 다음 할 일 제안
- **인수인계 비용 감소**: 스테이트 휘발 방지, 인수인계 = AI와의 대화
- **AI 아이디에이션**: 서로 다른 도메인 맥락 결합으로 실행 가능한 제안 생성

### 실전 적용

- **도입**: 가벼운 링크/태그, 업무 루틴에 자연스럽게 끼우기
- **확산**: Hub 우선 확인 원칙, 4가지 작성 원칙
- **확장**: 정량 데이터 메타 관리, 기초 지표 추적

### Palantir Ontology와의 관계

**방향성은 같지만, 접근과 규모가 다름**

공통점:
- 조직 지식을 연결 → 의사결정 향상

차이점:
- **AKB**: 문서 기반 맥락 관리 (Semantic Layer 초기 버전)
- **Palantir**: 3-Layer Ontology 기반 Digital Twin (Semantic + Kinetic + Dynamic)

**AKB의 위치**:
```
협업 히스토리 관리 (AKB)
    ↓
정량 데이터 메타 관리
    ↓
기초 지표 추적 (병목 진단, 효과 측정)
    ↓
[심층 분석 이전 단계까지 = AKB 영역]
──────────────────────────────────────
[이 아래는 완전히 다른 투자]
    ↓
진짜 Ontology (Palantir)
    ↓
Digital Twin + AI + Simulation
```

### 마지막 통찰

> "조직의 뇌를 개인에서 팀으로, 팀에서 전사로 확장하려면,
> 사람들이 매일 쓰는 업무 흐름 안에서 자연스럽게 기억을 남기게 만들어야 한다.
> AKB는 그 가장 현실적인 방법이다."
>
> 그리고 필요하다면, AKB는 Palantir 같은 심층 분석의 이전 단계가 될 수 있다.

---

## Related Documentation

### 📚 Prerequisites
- [agentic-knowledge-base.md](./agentic-knowledge-base.md) - AKB 원본 (정의, 철학, 5대 원칙)

### 🔗 Related
- [projects/clair/clair.md](../projects/clair/clair.md) - Clair 프로젝트 (133개 문서, 1년 반 운영)
- [projects/fassto/fassto.md](../projects/fassto/fassto.md) - Fassto 프로젝트 (컨설팅 적용 사례)
- [ideas/ideas.md](../ideas/ideas.md) - Ideas Hub (아이디에이션 사례)

### ➡️ Next Steps
- 발표 자료 준비 → [projects/clair/communications/presentations/](../projects/clair/communications/presentations/)
- LinkedIn 시리즈 → [profile/linkedin/drafts/](../profile/linkedin/drafts/)

---

## Sources

Palantir Ontology 및 3-Layer Architecture 관련 정보:

- [Palantir Foundry Ontology Overview](https://www.palantir.com/docs/foundry/ontology/overview)
- [Understanding Palantir's Ontology: Semantic, Kinetic, and Dynamic Layers Explained](https://pythonebasta.medium.com/understanding-palantirs-ontology-semantic-kinetic-and-dynamic-layers-explained-c1c25b39ea3c)
- [Palantir Foundry - Ontology](https://www.palantir.com/platforms/foundry/foundry-ontology/)
- [Data integration and analysis platforms as digital platforms: a conceptual proposal](https://www.tandfonline.com/doi/full/10.1080/1369118X.2024.2442394)
- [Foundational Ontologies in Palantir Foundry](https://dorians.medium.com/foundational-ontologies-in-palantir-foundry-a774dd996e3c)

---

*이 문서는 1년 반간 133개 문서를 운영한 실제 경험을 바탕으로 작성됨*

*작성일: 2026-01-18*
*최종 수정: 2026-01-18*
