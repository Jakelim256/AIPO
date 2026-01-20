---
title: FMS 2.0 Development Process
akb_type: node
status: active
tags:
  - type/process
  - project/fassto
  - ai/vibe-coding
triggers:
  - FMS 개발 프로세스
  - fassto vibe coding
  - FMS 2.0 개발
---

# FMS 2.0 Development Process

> AI-Driven Development 방법론 적용

## TL;DR

- **방법론**: [AI-Driven Development](../../../methodologies/ai-driven-development.md)
- **현재**: Phase 0 완료 → Phase 1 진행중
- **목표**: 2026 Q1 완료

---

## 프로세스 개요

```
Phase 0          Phase 1          Phase 2            Phase 3
맥락 구축    →   Spec 확정    →   구현/검증 반복  →   통합 검증
━━━━━━━━━━━     ━━━━━━━━━━━     ━━━━━━━━━━━━━━     ━━━━━━━━━━━
히스토리→AKB    기획→MD         기능별 반복         E2E
비즈니스 맥락   정책→AKB        시나리오→Vibe      현장 UAT
프로세스 정의   인터페이스      →검증→Edge

[✅ 완료]       [현재]          [2월~]             [Q1 말]
```

---

## Phase 0: 맥락 구축 ✅

> AI가 프로젝트를 이해할 수 있는 기반

### 완료된 작업

| 작업 | 산출물 | 상태 |
|------|--------|------|
| 프로젝트 히스토리 정리 | `fassto.md` | ✅ |
| Phase별 배경/전환점 | `phase0~2/` 문서들 | ✅ |
| 비즈니스 문제 정의 | 인건비 예측, 현장 이슈 | ✅ |
| 개발 프로세스 정의 | 이 문서 | ✅ |

### 검증: AI 브리핑 테스트

```
✅ 파스토가 뭐하는 회사인지 앎
✅ 왜 이 프로젝트 하는지 앎
✅ Phase 전환 이유 앎
✅ 현재 뭘 해야 하는지 앎
```

---

## Phase 1: Spec 확정 (현재)

> AI가 구현할 수 있는 명확한 스펙

### 타임라인

| 마일스톤 | 일정 | 상태 | 담당 |
|----------|------|------|------|
| 기획 범위 확정 | 2026.01.15 | 🔄 | 파스토 |
| 기획서 MD 변환 | 2026.01 말 | ⏳ | Ethan + AI |
| 인터페이스 정의 | 2026.02 중순 | ⏳ | Teo/Sur + AI |

### Step 1-1: 기획 범위 확정

**담당**: 파스토 (박가빈, 이혜경)

**체크리스트**:
- [ ] 전체 화면 목록 확정
- [ ] 제외 항목 명시 (Phase 3 이후)
- [ ] Figma 디자인 확정

### Step 1-2: 기획서 → MD 변환

**담당**: Ethan + AI

**산출물**:
```
projects/fassto/phase2-fms2/
├── specs/
│   ├── inbound/           # 입고 도메인
│   │   ├── inbound-list.md
│   │   ├── inbound-inspect.md
│   │   └── images/
│   ├── inventory/         # 재고 도메인
│   │   ├── inventory-list.md
│   │   └── images/
│   └── interfaces/
│       ├── inbound-api.yaml
│       └── inventory-api.yaml
```

### Step 1-3: 인터페이스 정의

**담당**: Teo/Sur + AI

**체크포인트** (사람 리뷰):
- [ ] 모든 화면 API 커버
- [ ] Request/Response 정의
- [ ] 에러 케이스 정의

---

## Phase 2: 구현/검증 반복

> 작게, 자주, 빠르게 검증

### 도메인 순서

| 순서 | 도메인 | 이유 |
|------|--------|------|
| 1 | **입고** | Phase 1 출고와 연결 |
| 2 | **재고** | 입고 후 자연스러운 흐름 |
| 3 | **기타** | 추가 확정 필요 |

### 기능별 반복 사이클

```
┌─────────────────────────────────────────┐
│  기능 1개 (예: 입고검수)                 │
│                                         │
│  ① Happy Path 시나리오 (AI)             │
│     "정상 입고검수 완료"                 │
│           ↓                             │
│  ② Vibe Coding (AI)                     │
│     Controller + Service + Test         │
│           ↓                             │
│  ③ Happy Path 검증 (사람, 5분)          │
│           ↓                             │
│  ④ 엣지케이스 추가 (사람 → AI)          │
│     "수량 불일치", "LP 중복"             │
│           ↓                             │
│  ⑤ 엣지케이스 구현 + 검증               │
│           ↓                             │
│  [완료] → 다음 기능                      │
└─────────────────────────────────────────┘
```

### 테스트 시나리오 위치

```
projects/fassto/phase2-fms2/
├── tests/
│   ├── scenarios/
│   │   ├── inbound.feature
│   │   └── inventory.feature
│   └── e2e/
│       └── inbound-to-inventory.feature
```

### 검증 체크리스트

**기능별 (5분)**:
- [ ] Happy Path 동작
- [ ] 주요 엣지케이스
- [ ] UI 기획 일치

**주간 (1시간)**:
- [ ] 도메인 내 전체 흐름
- [ ] API 연계

---

## Phase 3: 통합 검증

> 전체 흐름 + 현장 검증

### E2E 시나리오

```gherkin
Scenario: 입고 → 재고 전체 흐름
  Given 입고 예정 등록
  When 입고 도착 + 검수 완료
  Then 재고 증가 + 조회 가능
```

### 파스토 UAT

- [ ] 실제 데이터 동작
- [ ] 현장 작업자 테스트
- [ ] PDA 환경 테스트
- [ ] 성능

---

## 담당자

| 담당자 | Phase 0 | Phase 1 | Phase 2 | Phase 3 |
|--------|---------|---------|---------|---------|
| **Ethan** | 히스토리 | MD 변환 | 리뷰 | UAT 조율 |
| **Teo** | - | 인터페이스 | Vibe | 통합 |
| **Sur** | - | 인터페이스 | Vibe | 통합 |
| **박가빈** | - | 기획 확정 | 검증 | UAT |
| **이혜경** | - | Figma | UI 검증 | UAT |

---

## 다음 액션

### 즉시 (2026.01.15~)

1. **파스토**: 기획 범위 최종 확정
2. **Ethan**: Figma export + MD 변환 시작

### 2026.01 말

3. **Teo/Sur**: 인터페이스 정의 시작

### 2026.02 중순

4. **전체**: Phase 1 완료 → Phase 2 시작

---

## 관련 문서

- [AI-Driven Development](../../../methodologies/ai-driven-development.md)
- [Phase 2 개요](./phase2-fms2.md)
- [Fassto Hub](../fassto.md)
