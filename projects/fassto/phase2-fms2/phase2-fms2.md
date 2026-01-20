---
title: Phase 2 - FMS 2.0
akb_type: hub
status: active
tags:
  - type/hub
  - project/fassto
  - phase/development
  - domain/inbound
  - domain/inventory
triggers:
  - FMS 2.0
  - 입고
  - 재고
  - inbound
  - inventory
  - fassto 2단계
---

# Phase 2: 입고/재고 + FMS 2.0 재개발

> FMS 프론트엔드 전면 재개발 + 입고/재고 도메인 App

## TL;DR

- **기간**: 2025.10 ~ (진행중)
- **목표**: 입고/재고 도메인 App + FMS 프론트엔드 전면 재개발
- **현재**: 기획/구현 검토 단계 (2026.01.15)
- **목표 완료**: 2026 Q1

---

## 배경

### Phase 1 → Phase 2 전환 이유

1. 기존 FMS 1.0 **심각한 기술 부채**로 단순 기능 확장 어려움
2. 입고검수 프로세스 복잡성 (LP라벨, 물류량 관리, 실시간 운영)
3. PC만 지원 → **PDA 기본 + PC 지원** 형태로 전환 필요

---

## 주요 범위

### 1. 입고/재고 도메인 App

- 입고 프로세스 (입고검수, LP라벨)
- 재고 관리 (재고 이동, 재고 조정)
- 작업자 모바일 App 기능 확장

### 2. FMS 프론트엔드 재개발

- UI/UX 전면 개선
- PDA 기본 + PC 지원
- 도메인 기능 통합 (출고, 입고, 재고)

---

## 타임라인

| 마일스톤 | 일정 | 상태 |
|----------|------|------|
| FMS 2.0 킥오프 (Lambda256 + Fassto) | 2025.10.28 | ✅ |
| 2차 개발 기획 검토 | 2025.10.27 ~ 11.07 | ✅ |
| FE/BE 개발일정 수립 | 2025.11.13 | ✅ |
| 기획 리뷰 | 2026.01.08 | ✅ |
| 기획/구현 검토 | 2026.01.15 | 🔄 진행중 |
| API 인터페이스 정의 완료 | 2026.02 중순 (목표) | ⏳ |
| FE 개발 시작 | 2026.02 중순 (목표) | ⏳ |
| 2단계 완료 | 2026 Q1 (목표) | ⏳ |

---

## 담당자

### Lambda256

| 담당자 | 역할 |
|--------|------|
| **Ethan** | PM, 전체 조율 |
| Teo | 백엔드 |
| Sur | 백엔드 |

### 파스토

| 담당자 | 역할 |
|--------|------|
| 박가빈 | 2.0 Domain Product PRD |
| 이혜경 | FMS 2.0 출고관리 기획서, Figma |

---

## 관련 문서

| 문서 | 담당 |
|------|------|
| 2.0 Domain Product PRD | 박가빈 |
| FMS 2.0 출고관리 기획서 | 이혜경 (Figma) |

---

## 이슈 및 의사결정

> 향후 주요 이슈 및 의사결정 사항 기록 예정

---

## 미팅 기록

> 향후 미팅 기록 추가 예정

---

## 관련 링크

- **개발 프로세스** → [development-process.md](./development-process.md)
- Phase 0 기획 → [phase0-planning.md](../phase0-planning/phase0-planning.md)
- Phase 1 출고 → [phase1-outbound.md](../phase1-outbound/phase1-outbound.md)
- 상위 Hub → [fassto.md](../fassto.md)
- AI-Driven Development 방법론 → [ai-driven-development.md](../../../methodologies/ai-driven-development.md)
