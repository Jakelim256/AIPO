---
title: Ideas Hub
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/ideas"
---

# Ideas Hub

Lambda256 아이디어 및 기술 검토 중앙 허브

---

## TL;DR

- **목적**: 제품/기술 관련 아이디어, 아키텍처 검토, 기술 탐색
- **규칙**: 프로젝트 연관 ideation은 반드시 `related:`로 프로젝트 연결
- **상태**: `exploring` → `evaluating` → `decided` → `archived`

---

## Active Ideations

| 주제 | 관련 프로젝트 | 상태 | 시작일 |
|------|-------------|------|--------|
| (아직 없음) | - | - | - |

---

## Ideation Lifecycle

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  exploring  │ ──► │  evaluating │ ──► │   decided   │ ──► │  archived   │
│  (탐색 중)   │     │  (평가 중)   │     │  (결정됨)    │     │  (완료)      │
└─────────────┘     └─────────────┘     └─────────────┘     └─────────────┘
```

### 상태 정의

| 상태 | 설명 |
|------|------|
| `exploring` | 아이디어 탐색 및 초기 리서치 단계 |
| `evaluating` | 구체적 평가 및 PoC 진행 중 |
| `decided` | 결정 완료, 실행 대기 또는 진행 중 |
| `archived` | 완료되었거나 폐기된 ideation |

---

## 새 Ideation 시작하기

1. `ideas/{topic-name}/` 폴더 생성
2. `README.md` 작성 (주제 개요, 관련 프로젝트, 현재 상태)
3. 날짜별 기록 추가 (`YYYY-MM-DD-description.md`)
4. 이 파일의 Active Ideations 테이블 업데이트

---

## 다음 단계

- AKB 방법론을 확인하려면 → [agentic-knowledge-base.md](../methodologies/agentic-knowledge-base.md)
- 제품 지식을 보려면 → [projects.md](../projects/projects.md)

---

*마지막 업데이트: 2026-01-20*
