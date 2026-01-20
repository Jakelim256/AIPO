---
title: AI-Driven Development
akb_type: node
status: active
author: Seongsu Kang (Ethan)
tags:
  - type/methodology
  - domain/development
  - ai/vibe-coding
triggers:
  - AI 개발
  - Vibe Coding
  - AI-driven
  - 바이브코딩
---

# AI-Driven Development

> Vibe Coding 시대의 현실적인 개발 방법론

## TL;DR

- **핵심**: AI는 코딩이 빠름 → 병목은 "정의"와 "검증"
- **원칙**: 작게, 자주, 빠르게 검증
- **4-Phase**: 맥락 구축 → Spec 확정 → 구현/검증 → 통합

---

## 병목 분석

### AI 시대의 개발 속도

```
[빠름]                                    [병목]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
기획 변환 → 인터페이스 → Vibe Coding → 테스트 정의 → 검증
   AI          AI           AI            ???        ???
```

| 영역 | 속도 | 이유 |
|------|------|------|
| MD 변환 | 빠름 | AI가 구조화 잘함 |
| 인터페이스 | 빠름 | AI가 패턴 잘 앎 |
| Vibe Coding | 빠름 | AI 핵심 역량 |
| **테스트 정의** | **병목** | 엣지케이스, 비즈니스 맥락 필요 |
| **검증** | **병목** | 통합 환경, 현장 확인 필요 |

> **코딩은 AI가 하지만, 정의와 검증은 사람의 영역**

---

## 4-Phase 구조

```
┌─────────────────────────────────────────────────────────────────────────┐
│                                                                         │
│  Phase 0         Phase 1         Phase 2              Phase 3          │
│  맥락 구축   →   Spec 확정   →   구현/검증 반복   →   통합 검증        │
│                                                                         │
│  ┌─────────┐    ┌─────────┐    ┌──────────────┐    ┌─────────┐        │
│  │히스토리  │    │기획→MD  │    │Happy Path    │    │E2E 검증 │        │
│  │AKB화    │ →  │정책→AKB │ →  │  ↓           │ →  │현장 UAT │        │
│  │프로세스  │    │인터페이스│    │Vibe Coding  │    │         │        │
│  │정의     │    │정의     │    │  ↓           │    │         │        │
│  └─────────┘    └─────────┘    │검증(5분)     │    └─────────┘        │
│                                │  ↓           │                        │
│  [AI 이해 기반]  [AI 작업 기반]  │Edge 추가    │    [최종 확인]         │
│                                │  ↓ (반복)    │                        │
│                                └──────────────┘                        │
│                                                                         │
│                                [기능별 반복]                            │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## Phase 0: 맥락 구축

> AI에게 일 시키기 전에, AI가 프로젝트를 이해하게 만들어라

### 왜 필요한가?

**문제**: 스테이트가 휘발되는 업무
- 결정/이유/배경이 사람 머릿속에만 존재
- 다음에 다시 할 때 기억 흐릿 → 재탐색
- AI도 마찬가지: 맥락 없으면 기계적 구현

**AI는 맥락 없이 기획서만 보면**:
- 왜 이 프로젝트를 하는지 모름
- 이전 Phase와의 연결을 모름
- 의사결정 이유를 모름
→ **기계적 구현, 맥락 없는 코드**

**해법**: AKB 구조로 맥락 구축
- Root → Hub → Node (탐색 가이드)
- 링크 + 태그 (연결성)
- TL;DR + 키워드 최적화 (AI가 잘 찾게)

**효과**:
- 인수인계 = 문서 탐색 (비용 감소)
- AI가 프로젝트 맥락 이해 → 품질 높은 산출물
- **프롬프트로 일일이 설명 안 해도 AI가 알고 있음**

📖 상세: [akb-organizational-application.md](./akb-organizational-application.md)

### 작업 내용

| Step | 작업 | 산출물 |
|------|------|--------|
| 0-1 | 프로젝트 히스토리 정리 (AKB 구조) | `{project}.md` Hub |
| 0-2 | 정책서/기획서 AKB화 | `specs/*.md` |
| 0-3 | 개발 프로세스 정의 | `development-process.md` |

### Step 0-1: 히스토리 정리 → AKB 구조로

**사람이 AI에게 제공**:
- 프로젝트 배경 (왜 시작?)
- 비즈니스 문제 (Pain Point)
- Phase 전환 이유 (왜 방향 변경?)
- 이해관계자

**AI가 AKB로 정리**:
```
projects/{project}/
├── {project}.md        # Hub
├── phase0-xxx/
├── phase1-xxx/
└── ...
```

**AKB 원칙 적용** ([상세](./akb-organizational-application.md)):
- **Root (CLAUDE.md)**: 작업별 라우팅 테이블
- **Hub ({project}.md)**: 사람용 TOC + 도구 안내
- **Node (*.md)**: 실제 지식

**4가지 작성 원칙**:
1. **TL;DR 필수** + 키워드 최적화
2. **맥락 링크** (본문에 자연스럽게)
3. **파일명 키워드 최적화** (`autotrace-fifo-strategy.md` O, `strategy.md` X)
4. **원자성** (문서 1개 = 주제 1개, 200줄 이하)

### Step 0-2: 정책서 AKB화

**입력**: PDF, PPT, Word, 회의록 등
**출력**: Markdown (이미지 링크 포함)

### Step 0-3: 개발 프로세스

프로젝트에 맞는 개발 방식 문서화

### 완료 조건

```
✅ AI가 "이 프로젝트 브리핑해봐"에 맥락 있는 답변
✅ 프로젝트 히스토리 AKB 정리됨
✅ 주요 정책서 MD 변환됨
✅ 개발 프로세스 문서화됨
```

---

## Phase 1: Spec 확정

> AI가 구현할 수 있는 명확한 스펙 만들기

### 작업 내용

| Step | 작업 | 담당 |
|------|------|------|
| 1-1 | 기획 범위 확정 | 사람 |
| 1-2 | 기획서 → MD 변환 | AI |
| 1-3 | 인터페이스 정의 | AI + 사람 리뷰 |

### Step 1-1: 기획 범위 확정

```
✅ 포함: 실제 구현할 화면/기능
❌ 제외: "나중에", "TBD", "Phase N+1"
```

### Step 1-2: 기획서 → MD

**포맷**:
```markdown
# [화면명]

## 화면 목적
...

## UI
![화면](./images/screen.png)

## 인터랙션
1. A 하면 → B 된다
2. C 하면 → D 된다

## 비즈니스 규칙
- 규칙 1
- 규칙 2
```

### Step 1-3: 인터페이스 정의

**포맷**:
```yaml
POST /api/v1/resource/{id}/action
  summary: 설명
  request:
    field1: type (required)
    field2: type (optional)
  response:
    200: { status: "SUCCESS" }
    400: { error: "ERROR_CODE" }
```

### 완료 조건 (체크포인트)

> **사람 리뷰**: 인터페이스가 기획 의도와 일치하는가?

```
✅ 모든 화면 API 커버됨
✅ Request/Response 필드 정의됨
✅ 에러 케이스 정의됨
```

---

## Phase 2: 구현/검증 반복

> 작게, 자주, 빠르게 검증

### 핵심 원칙

| 원칙 | 설명 |
|------|------|
| **Small Batch** | 기능 1개 단위로 완결 |
| **Happy Path First** | 정상 케이스 먼저 |
| **Human-in-the-Loop** | AI 산출물마다 5분 검증 |
| **Fail Fast** | 문제 즉시 수정 |

### 기능별 반복 사이클

```
┌───────────────────────────────────────┐
│  기능 1개 (예: 입고검수)               │
│                                       │
│  ① Happy Path 시나리오 작성 (AI)      │
│     "정상 입고검수 완료"               │
│           ↓                           │
│  ② Vibe Coding (AI)                   │
│     Controller + Service + Test       │
│           ↓                           │
│  ③ Happy Path 검증 (사람, 5분)        │
│     동작 확인                          │
│           ↓                           │
│  ④ 엣지케이스 추가 (사람 정의 → AI)   │
│     "수량 불일치", "중복 스캔"         │
│           ↓                           │
│  ⑤ 엣지케이스 구현 + 검증             │
│           ↓                           │
│  [완료] → 다음 기능                    │
└───────────────────────────────────────┘
```

### 테스트 시나리오 3-Level

| Level | 내용 | 담당 |
|-------|------|------|
| **L1: Happy Path** | 정상 흐름 | AI 자동 생성 |
| **L2: 비즈니스 엣지** | 도메인 예외 | 사람 정의 → AI 확장 |
| **L3: 시스템 엣지** | 기술 예외 | AI 자동 생성 |

**예시**:
```
L1: "정상 입고검수 완료"              ← AI
L2: "수량 불일치", "LP 중복 스캔"      ← 사람 + AI
L3: "네트워크 끊김", "동시 요청"       ← AI
```

### 시나리오 포맷 (Gherkin)

```gherkin
Feature: 입고검수

  Scenario: 정상 입고검수 (L1)
    Given 입고 예정 100개
    When LP 스캔 후 100개 입력
    Then 상태 "CONFIRMED"

  Scenario: 수량 불일치 (L2)
    Given 입고 예정 100개
    When 150개 입력
    Then 경고 + 사유 입력 요구
```

### 검증 단계

| 검증 | 시점 | 담당 | 소요 |
|------|------|------|------|
| 코드 리뷰 | 구현 직후 | AI → 사람 | 10분 |
| 단위 테스트 | 커밋 시 | 자동 | - |
| 시나리오 검증 | 기능 완료 | 사람 | 5분 |
| 통합 검증 | 주 1회 | 사람 | 1시간 |

---

## Phase 3: 통합 검증

> 전체 흐름 + 현장 검증

### E2E 시나리오

```gherkin
Scenario: 입고 → 재고 전체 흐름
  Given 입고 예정 등록
  When 입고 도착 확인
  And 입고검수 완료
  Then 재고 증가
  And 재고 현황 조회 가능
```

### 현장 UAT

```
✅ 실제 데이터 동작
✅ 현장 작업자 테스트
✅ 성능 (응답시간, 동시접속)
✅ 엣지케이스 현장 시나리오
```

---

## 산출물 구조

```
project/
├── {project}.md              # Hub (Phase 0)
│
├── specs/                    # Phase 1
│   ├── {domain}/
│   │   ├── {screen}.md
│   │   └── images/
│   └── interfaces/
│       └── {domain}-api.yaml
│
├── tests/                    # Phase 2
│   ├── scenarios/
│   │   └── {domain}.feature
│   └── e2e/                  # Phase 3
│       └── {flow}.feature
│
└── development-process.md    # 개발 프로세스
```

---

## Anti-Patterns

| Anti-Pattern | 문제 | 대안 |
|--------------|------|------|
| **Big Bang** | 전체 구현 후 검증 | Small Batch |
| **Happy Path Only** | 엣지 누락 | 3-Level 테스트 |
| **AI 맹신** | 검증 없이 배포 | Human-in-the-Loop |
| **맥락 없는 시작** | 기계적 구현 | Phase 0 먼저 |

---

## 요약

```
Phase 0: 맥락 구축     → AI가 프로젝트 이해
Phase 1: Spec 확정     → AI가 구현할 기반
Phase 2: 구현/검증     → 작게 반복 (핵심)
Phase 3: 통합 검증     → 최종 확인
```

**핵심 메시지**:
> Vibe Coding은 빠르다. 병목은 "무엇을 만들지"(Phase 0,1)와 "제대로 됐는지"(Phase 2,3).

---

## 

### Case 1: Upbit Solana 해킹 대응

**상황**: 2025-11-27 04:42, Upbit에서 445억 원 규모 Solana 해킹 발생

#### 일반적인 대응 (문서 없이)

```
혼란의 루프:
"해킹됐다" → 어디서? → 링크 클릭 → 작업 → 다시 링크 찾기 → ...

• 매번 링크 찾고, 클릭하고, 확인
• 혼자 머릿속으로 "다음에 뭐하지?" 고민
• 정보 파편화 → 전체 그림 안 보임
• 핵심 비즈니스가 아닌 정보 찾기에 시간 소모
```

#### AI-Driven 대응: 완전한 AKB 구조 구축

단순히 "문서 정리"가 아니라, **AI가 맥락을 이해하고 실행까지 할 수 있는 구조**:

```
upbit-solana/
├── upbit-solana.md           # Hub: 전체 맥락 + 대응 계획
├── incident-overview.md      # 사건 정의 (TL;DR, 경과, 시사점)
├── wallet-addresses.md       # 170개 해킹 주소 (AI가 참조/활용)
├── upbit-hot-wallets.md      # 핫월렛 역추적 결과
│
├── arkham_crawling_big/      # 실제 데이터 + 실행 가능한 스크립트
│   ├── all_arkham_tags.json       # 태그 데이터
│   ├── custom_tags.sql            # 바로 실행 가능한 SQL
│   ├── lambda_style_tags_dev.sql  # 적용용 SQL (167KB)
│   ├── vv_tags_dev.sql            # 적용용 SQL (20MB)
│   └── Team Data Service Result.json  # 결과 데이터 (5MB)
│
└── example/                  # 실제 처리 예시 + 스크립트
    ├── native-sol-vs-spl-token.md     # Solana 온톨로지 분석
    └── raw-processing-data-team/
        ├── convert_solana_to-es.py    # 변환 스크립트
        └── indexing_original_to_ontology.sql  # 온톨로지 매핑
```

**실제 파일 링크**: [upbit-solana/](../projects/clair/upbit-solana/)

**Hub ([upbit-solana.md](../projects/clair/upbit-solana/upbit-solana.md))의 구조**:

```markdown
## TL;DR
- 사건: 2025-11-27, 445억 원 피해, 170+ 주소 분산

## 핵심 인사이트
- 해킹 패턴: SOL 47개 주소 최대 분산, 추적 회피 전략
- 동결 성공: LAYER 23억 회수

## 데이터 대응 계획          ← AI가 다음 액션 파악
### 데이터팀
- Solana → EVM TransferAction 형태로 변환
- ⚠️ From 주소 역추적 필요

### FE/BE 대응
- Tag System: HACK, UPBIT_2025, FROZEN 태깅
- AutoTrace, Graph API 기존 방식 작동
```

**주요 파일 링크**:
- [incident-overview.md](../projects/clair/upbit-solana/incident-overview.md) - 사건 정의
- [wallet-addresses.md](../projects/clair/upbit-solana/wallet-addresses.md) - 170개 해킹 주소
- [arkham_crawling_big/](../projects/clair/upbit-solana/arkham_crawling_big/) - 실행 가능한 SQL/JSON

#### AI와 함께 연계하며 진행

```
┌─────────────────────────────────────────────────────────────┐
│  AI가 높은 뷰에서 전체를 보며 연계                           │
│                                                             │
│  "Solana 해킹 대응 뭐 해야 해?"                              │
│       ↓                                                     │
│  AI가 참조: upbit-solana/ + investigation/ AKB              │
│       ↓                                                     │
│  AI 산출물: 스펙, 우선순위, 작업 목록                        │
│       ↓                                                     │
│  ┌───────────────────────────────────────────────────────┐  │
│  │  👤 나의 판단 + 액션                                   │  │
│  │  • 우선순위 검토 → "FE/BE 먼저, 데이터팀은 내일"       │  │
│  │  • 팀원 지시 → "@Teo 태그 시스템 이거 봐줘"           │  │
│  │  • AI와 계속 → "해킹 주소로 API 테스트해줘"           │  │
│  └───────────────────────────────────────────────────────┘  │
│       ↓                                                     │
│  AI가 wallet-addresses.md 참조 → API 호출 → 검증            │
│       ↓                                                     │
│  👤 결과 확인 → "OK, 태그 SQL 적용해줘"                      │
│       ↓                                                     │
│  AI가 arkham_crawling_big/custom_tags.sql 실행              │
└─────────────────────────────────────────────────────────────┘
```

#### 핵심 차이

| 일반적 대응 | AI-Driven 대응 |
|------------|---------------|
| 링크 찾기 → 작업 → 또 링크 찾기 | AI가 전체 맥락 보고 연계 |
| 정보만 정리 | **실행 가능한 데이터/스크립트 포함** |
| 혼자 "다음 뭐하지?" 고민 | AI가 Hub의 대응 계획 보고 가이드 |
| 정보 찾기에 시간 소모 | **핵심 비즈니스 판단에 집중** |

**핵심 인사이트**:
> **AI가 읽기 쉬운 구조 + 실행 가능한 데이터 → AI가 연계하며 실행 → 핵심 비즈니스에 집중**
>
> - 문서만 만드는 게 아니라, **SQL, JSON, 주소 데이터**까지 AI가 활용 가능한 형태로 준비
> - Hub에 **대응 계획**을 명시 → AI가 "다음에 뭐 해야 하는지" 파악
> - 나는 비즈니스 판단만, AI가 정보 연계와 실행을 담당

---

### Case 2: Fassto FMS 2.0 (전체 4-Phase)

**프로젝트**: 파스토 풀필먼트 시스템 리뉴얼

**Phase 0: 맥락 구축** ✅
```
사람 → AI:
  "파스토는 풀필먼트 회사야. 7개 센터 운영.
   핵심 문제는 인건비 예측이야.
   Phase 0에서 DW 기획했는데, 현장 이슈 발견해서
   Phase 1에서 Worker App 먼저 만들었어.
   지금은 Phase 2로 입고/재고 + FMS 전면 재개발 중."

AI → AKB:
  projects/fassto/
  ├── fassto.md              # 전체 개요
  ├── phase0-planning/       # FLAP 기획
  ├── phase1-outbound/       # 출고 Worker App
  └── phase2-fms2/           # FMS 2.0 (현재)
      └── development-process.md
```

**실제 파일 링크**:
- [fassto.md](../projects/fassto/fassto.md) - 프로젝트 Hub
- [phase2-fms2/](../projects/fassto/phase2-fms2/) - 현재 Phase
- [development-process.md](../projects/fassto/phase2-fms2/development-process.md) - 개발 프로세스

**검증**: AI 브리핑 테스트
```
Q: "파스토 프로젝트 브리핑해봐"

A: "파스토는 풀필먼트 서비스 업체(7개 센터)입니다.
    핵심 문제는 인건비 예측 부정확 → 과다/과소 배치.

    Phase 0에서 DW/예측모델 기획했으나,
    현장 분석 결과 더 근본적인 문제 발견:
    - 작업자 ID 없음 → 생산성 측정 불가
    - 위치 추적 불가

    → Phase 1에서 출고 Worker App 먼저 구축 (완료)
    → Phase 2에서 입고/재고 + FMS 전면 재개발 (진행중)

    현재 기획/구현 검토 단계, 2월 중순 API 정의 목표."
```

**Phase 1: Spec 확정** (현재 진행중)
```
1-1. 기획 범위 확정 (파스토)
1-2. 기획서 → MD 변환 (Ethan + AI)
1-3. 인터페이스 정의 (Teo/Sur + AI)
```

**Phase 2: 구현/검증** (2월~)
```
기능별 반복:
  입고검수 → Happy Path → Vibe → 검증 → Edge → 완료
  재고이동 → Happy Path → Vibe → 검증 → Edge → 완료
  ...
```

**Phase 3: 통합 검증** (Q1 말)
```
E2E 시나리오 + 파스토 현장 UAT
```

**상세**: [Fassto FMS 2.0 Development Process](../projects/fassto/phase2-fms2/development-process.md)

---

### Case 비교

| 항목 | Upbit Solana | Fassto FMS 2.0 |
|------|--------------|----------------|
| **유형** | 긴급 대응 (Incident) | 계획된 개발 (Project) |
| **Phase 0 소요** | 수 시간 | 수 일 |
| **핵심 산출물** | incident-overview.md | fassto.md + development-process.md |
| **효과** | 혼란 속 정렬 | 체계적 개발 기반 |

**공통점**:
> Phase 0 (맥락 구축)을 먼저 하면, 이후 작업이 **맥락 있게** 진행됨

---

### Case 적용 요약

| Case 유형 | Phase 적용 | 효과 |
|------|-----------| ------|
| **긴급 대응 (Upbit Solana)** | 0→1→2 전체 (사건→스펙→테스트) | 혼란 속 침착한 빠른 대응 |
| **프로젝트 개발 (Fassto)** | 0→1→2→3 전체 | 체계적 개발 기반 |

**공통 원칙**:
> **"AI에게 일 시키기 전에, AI가 맥락을 이해하게 하라"**
>
> - 개발이든, 글쓰기든, 분석이든
> - Phase 0 (맥락 구축)이 있으면 산출물 품질이 다름

---

## Related Documentation

### 📚 Prerequisites
- [agentic-knowledge-base.md](./agentic-knowledge-base.md) - AKB 원본 (정의, 철학, 5대 원칙)
- [akb-organizational-application.md](./akb-organizational-application.md) - AKB 조직 적용 (Phase 0 이론적 배경)

### 🔗 Related
- [projects/clair/upbit-solana/upbit-solana.md](../projects/clair/upbit-solana/upbit-solana.md) - Upbit Solana 긴급 대응 사례
- [projects/fassto/phase2-fms2/development-process.md](../projects/fassto/phase2-fms2/development-process.md) - Fassto FMS 2.0 실제 적용 사례

### ➡️ Next Steps
- Phase 0 실행: 프로젝트 히스토리를 AKB 구조로 정리
- Phase 1-3 적용: 4-Phase 구조로 개발 진행

---

*작성일: 2025-12-29*
*최종 수정: 2026-01-18*
