---
title: Tasks Hub
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/tasks"
---

# Tasks Hub

Lambda256 팀별 작업 관리 중앙 허브

---

## TL;DR

- **목적**: 팀별 진행 중인 작업 및 블로킹 이슈 추적
- **구조**: 팀별 폴더 → active/blocked/archive
- **형식**: 마크다운 체크리스트

---

## 팀별 현황

| 팀 | 진행 중 | 블로킹 | 경로 |
|----|---------|--------|------|
| **Data Service Team** | 0 | 0 | [data-service-team/](./data-service-team/) |
| **Data Platform Team** | 0 | 0 | [data-platform-team/](./data-platform-team/) |

---

## Quick Navigation

### Data Service Team

| 카테고리 | 경로 | 설명 |
|---------|------|------|
| **진행 중** | [data-service-team/active/](./data-service-team/active/) | 현재 작업 중인 Task |
| **블로킹** | [data-service-team/blocked/](./data-service-team/blocked/) | 외부 의존성, 결정 대기 |
| **완료** | [data-service-team/archive/](./data-service-team/archive/) | 완료된 작업 (참고용) |

### Data Platform Team

| 카테고리 | 경로 | 설명 |
|---------|------|------|
| **진행 중** | [data-platform-team/active/](./data-platform-team/active/) | 현재 작업 중인 Task |
| **블로킹** | [data-platform-team/blocked/](./data-platform-team/blocked/) | 외부 의존성, 결정 대기 |
| **완료** | [data-platform-team/archive/](./data-platform-team/archive/) | 완료된 작업 (참고용) |

---

## 크로스팀 의존성

현재 크로스팀 의존성 없음

---

## 작업 추가 가이드

### 새 작업 추가

1. `.templates/task-template.md` 복사 (있다면)
2. 해당 팀의 `active/` 폴더에 작성
3. 이 Hub 파일에서 팀별 현황 업데이트

### 완료 처리

1. 체크리스트 모두 완료
2. `status: completed` 변경
3. `archive/` 폴더로 이동
4. 이 Hub에서 현황 업데이트

### 블로킹 발생 시

1. `blocked/` 폴더로 이동
2. 블로킹 사유 명시
3. 크로스팀 의존성이면 이 Hub에 기록

---

## 새 팀 추가

```bash
mkdir -p tasks/{team-name}/{active,blocked,archive}
```

그리고 이 Hub 파일에 팀 추가

---

*마지막 업데이트: 2026-01-20*
