---
title: Phase 1 - Outbound Worker App
akb_type: hub
status: completed
tags:
  - type/hub
  - project/fassto
  - phase/development
  - domain/outbound
triggers:
  - worker app
  - 출고
  - outbound
  - fassto 1단계
---

# Phase 1: 출고 도메인 Worker App

> 작업자 App 구축 (출고 도메인)

## TL;DR

- **기간**: 2025.04 ~ 2025.08
- **목표**: 출고 도메인 작업자 트래킹 시스템 구축
- **상태**: ✅ 완료 (2025.08 파스토 도입)
- **산출물**: fassto-fms-worker-app, fassto-fms-backend, fassto-fms-worker-web

---

## 배경

Phase 0에서 발견된 현장 이슈 해결:
- 작업자 ID 기반 트래킹
- 공정별 작업자 위치 파악
- 권한별 메뉴 노출 제어
- 재고 이동 실시간 추적

---

## 타임라인

| 마일스톤 | 일정 | 상태 |
|----------|------|------|
| 킥오프 | 2025.04 3주차 | ✅ |
| 설계 완료 | 2025.05 4주차 | ✅ |
| API 개발 | 2025.07 1주차 | ✅ |
| 마무리 | 2025.07 4주차 | ✅ |
| 파스토 도입 | 2025.08 1주차 | ✅ |

---

## 산출물

### Repository

| 저장소 | 설명 |
|--------|------|
| fassto-fms-worker-app | 작업자 모바일 App |
| fassto-fms-backend | 백엔드 API (`~/fassto/fassto-fms-backend`) |
| fassto-fms-worker-web | 작업자 웹 |

### 주요 기능

- 작업자 로그인/인증
- 출고 프로세스 작업 관리
- 작업자 위치/상태 트래킹
- 권한별 메뉴 제어

---

## 기술 스택

(TODO: 코드베이스 분석 후 상세화)

---

## 다음 단계 (Phase 2)

Phase 1 완료 후 확장 필요성 대두:
- 기존 FMS 1.0 기술 부채로 단순 확장 어려움
- 입고검수 프로세스 복잡성
- PC → PDA 기본 전환 필요

→ **입고/재고 App + FMS 프론트엔드 전면 재개발**

---

## 관련 문서

- Phase 0 기획 → [phase0-planning.md](../phase0-planning/phase0-planning.md)
- Phase 2 FMS 2.0 → [phase2-fms2.md](../phase2-fms2/phase2-fms2.md)
- 상위 Hub → [fassto.md](../fassto.md)
