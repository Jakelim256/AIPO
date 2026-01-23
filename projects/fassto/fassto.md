---
title: Fassto Project Hub
akb_type: hub
status: active
tags:
  - type/hub
  - domain/logistics
  - domain/fulfillment
  - project/fassto
triggers:
  - fassto
  - 파스토
  - FLAP
  - FMS
  - 물류
  - fulfillment
  - worker app
---

# Fassto

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **프로젝트**: FLAP (Fassto Logistics Application Platform) / FMS 2.0
- **클라이언트**: 파스토 (풀필먼트 서비스, 7개 센터 운영)
- **목표**: FMS 1.0 기술 부채 해결 + WMS 현대화
- **현재 단계**: Phase 2 진행중 (입고/재고 + FMS 프론트 재개발)

---

## 비즈니스 배경

### 파스토 (Fassto)

풀필먼트 서비스 제공 업체. 7개 센터 운영 중. 기존 FMS 1.0 운영.

### 핵심 문제: 인건비와 물량 예측

> **변동원가의 대부분은 인건비(특히 외주인건비)가 차지하며, 이는 물량 예측 정확도에 크게 영향을 받는다.**

**예측 방식**: 센터/공정별 익일 유입 물량 예측 → 물량+물성 고려 인력 배치

| 문제 상황 | 영향 |
|----------|------|
| 과다 배치 | 비용 증가 |
| 과소 배치 | 미출고 원가 부담 (네이버 페널티 1건당 1,000원) |

**당시 문제점**:
1. 예측 정확성 부족
2. 예측 변수 미특정
3. 담당자 주관적 경험 의존 (4주 평균 + 별도 코멘트)
4. 수기 기반 회의 결정

---

## 프로젝트 전환점

### 0단계 → 1단계: DW 구축 → Worker App 우선

0단계 분석 과정에서 **근본적인 운영 이슈** 발견:

| 현장 이슈 | 영향 |
|----------|------|
| 작업자 ID 부재 | 생산성 측정 불가 |
| 공정 전환 중 이탈 시 위치 파악 불가 | 인력 관리 어려움 |
| 모든 메뉴가 다 보임 (임시직/정규직 구분 없음) | 교육 비용 증가, B2B 오류 위험 |
| 재고 이동 시 실시간 추적 불가 | 재고 정합성 문제 |

→ **결론**: 데이터 분석/예측 이전에 **Worker App** 필요

### 1단계 → 2단계: FMS 전면 재개발

1단계(출고 Worker App) 완료 후:
- 기존 FMS 1.0 **심각한 기술 부채**로 단순 확장 어려움
- 입고검수 프로세스 복잡성 (LP라벨, 물류량 관리)
- PC만 지원 → **PDA 기본 + PC 지원**으로 전환 필요

→ **결론**: 입고/재고 App + **FMS 프론트엔드 전면 재개발(FMS 2.0)**

---

## Phase 구조

| Phase | 기간 | 목표 | 상태 |
|-------|------|------|------|
| **Phase 0** | 2024.11 ~ 2025.02 | FLAP 사전 기획 | ✅ 완료 |
| **Phase 1** | 2025.04 ~ 2025.08 | 출고 도메인 Worker App | ✅ 완료 |
| **Phase 2** | 2025.10 ~ | 입고/재고 + FMS 2.0 재개발 | 🔄 진행중 |

---

## 문서 구조

| 폴더                 | 설명                     | Hub                                                        |
| ------------------ | ---------------------- | ---------------------------------------------------------- |
| `phase0-planning/` | FLAP 0단계 기획 (DW, 예측모델) | [phase0-planning.md](./phase0-planning/phase0-planning.md) |
| `phase1-outbound/` | 출고 도메인 Worker App      | [phase1-outbound.md](./phase1-outbound/phase1-outbound.md) |
| `phase2-fms2/`     | 입고/재고 + FMS 2.0        | [phase2-fms2.md](./phase2-fms2/phase2-fms2.md)             |

---

## 타임라인 상세

### Phase 0: 사전 기획 (2024.11 ~ 2025.02)

| 일정 | 내용 | 상태 |
|------|------|------|
| 2024.11 | FLAP 킥오프 사전 미팅 | ✅ |
| 2025.02.14 | FLAP 0단계 최종보고 | ✅ |

### Phase 1: 출고 도메인 (2025.04 ~ 2025.08)

| 마일스톤 | 일정 | 상태 |
|----------|------|------|
| 킥오프 | 2025.04 3주차 | ✅ |
| 설계 완료 | 2025.05 4주차 | ✅ |
| API 개발 | 2025.07 1주차 | ✅ |
| 마무리 | 2025.07 4주차 | ✅ |
| 파스토 도입 | 2025.08 1주차 | ✅ |

**산출물**:
- fassto-fms-worker-app
- fassto-fms-backend
- fassto-fms-worker-web

### Phase 2: 입고/재고 + FMS 2.0 (2025.10 ~ )

| 마일스톤 | 일정 | 상태 |
|----------|------|------|
| FMS 2.0 킥오프 | 2025.10.28 | ✅ |
| 2차 개발 기획 검토 | 2025.10.27 ~ 11.07 | ✅ |
| FE/BE 개발일정 수립 | 2025.11.13 | ✅ |
| 기획 리뷰 | 2026.01.08 | ✅ |
| 기획/구현 검토 | 2026.01.15 | 🔄 |
| API 인터페이스 정의 완료 | 2026.02 중순 (목표) | ⏳ |
| FE 개발 시작 | 2026.02 중순 (목표) | ⏳ |
| 2단계 완료 | 2026 Q1 (목표) | ⏳ |

---

## 담당자

### Lambda256 (데이터서비스팀)

| 담당자       | 역할             |
| --------- | -------------- |
| **Ethan** | FLAP PM, 전체 조율 |
| Teo       | FLAP 정담당, 백엔드  |
| Sur       | FLAP 정담당, 프론트  |

### 파스토

| 담당자 | 역할 |
|--------|------|
| 박가빈 | 2.0 Domain Product PRD |
| 이혜경 | FMS 2.0 출고관리 기획서, Figma |

---

## 소스 코드

### Repository

| 저장소 | 설명 | 경로 |
|--------|------|------|
| fassto-fms-backend | 백엔드 API | `~/fassto/fassto-fms-backend` |
| fassto-fms-worker-app | 작업자 모바일 App | (별도) |
| fassto-fms-worker-web | 작업자 웹 | (별도) |
| fassto-logistics-optimization | Phase 0 분석 | `~/fassto/fassto-logistics-optimization` |

---

## 참고 자료

| 문서 | 경로/링크 |
|------|----------|
| 중간보고 | `/Users/lambda256/Downloads/파스토 중간보고 1226.pptx.pdf` |
| 최종보고 | `/Users/lambda256/Downloads/파스토 최종보고 0127.pdf` |
| 2.0 Domain Product PRD | 박가빈님 문서 |
| FMS 2.0 출고관리 기획서 | 이혜경님 Figma |

---

## 다음 단계

- 상위 프로젝트 목록 → [projects.md](../projects.md)
- Nexy 연계 정보 → (향후 Nexy Logistics 비즈니스 연계 예정)
