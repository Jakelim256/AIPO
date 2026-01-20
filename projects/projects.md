---
title: Projects Hub
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/projects"
---

# Projects Hub

Lambda256 제품별 기술 지식 중앙 허브

---

## TL;DR

- **목적**: 제품별 기술 문서 관리
- **제품**: Nodit (Web3 인프라), Scope (스테이블코인), Clair (리스크 엔진), Fassto (풀필먼트)
- **구조**: 제품별 독립적인 Hub → Node 체계

---

## 제품 목록

| 제품 | 설명 | Hub | 상태 |
|------|------|-----|------|
| **Nodit** | Web3 인프라 플랫폼 (20+ 메인넷, 노드 서비스, 데이터 API) | [nodit/nodit.md](./nodit/nodit.md) | 문서화 예정 |
| **Scope** | 스테이블코인 금융스택 (발행, 커스터디, 결제, 정산, 컴플라이언스) | [scope/scope.md](./scope/scope.md) | 문서화 예정 |
| **Clair** | 블록체인 리스크 엔진 (온톨로지, AI 분석, FDS/AML) | [clair/clair.md](./clair/clair.md) | ✅ 활성 |
| **Fassto** | 풀필먼트 물류 최적화 (FLAP 기획, Worker App, FMS 2.0) | [fassto/fassto.md](./fassto/fassto.md) | ✅ 활성 |

---

## 제품 아키텍처 개요

```
┌─────────────────────────────────────────────────────────────────┐
│                        Lambda256 제품군                          │
├─────────────────┬─────────────────┬─────────────────────────────┤
│      NODIT      │      SCOPE      │           CLAIR             │
│ (Web3 인프라)    │ (스테이블코인)   │      (리스크 엔진)           │
├─────────────────┼─────────────────┼─────────────────────────────┤
│ • 20+ 메인넷     │ • 스테이블코인   │ • 온톨로지 기반 데이터 구조화  │
│ • 노드 서비스    │   금융스택       │ • AI 분석 (패턴/리스크 탐지)  │
│ • 데이터 API    │ • 발행/커스터디   │ • FDS/AML 리스크 관리        │
│ • 엔터프라이즈급 │ • 결제/정산      │ • 자동 리포팅                │
│                 │ • 컴플라이언스   │                             │
└─────────────────┴─────────────────┴─────────────────────────────┘
```

---

## Quick Navigation

### Nodit - Web3 인프라

| 작업 | 진입점 |
|------|--------|
| 아키텍처 이해 | `nodit/architecture/` |
| 지원 네트워크 | `nodit/networks/` |
| 운영/SLA | `nodit/operations/` |
| 비즈니스/파트너십 | `nodit/business/` |

### Scope - 스테이블코인

| 작업 | 진입점 |
|------|--------|
| 아키텍처 이해 | `scope/architecture/` |
| 컴플라이언스 | `scope/compliance/` |
| 비즈니스/파트너십 | `scope/business/` |

### Clair - 리스크 엔진

| 작업 | 진입점 |
|------|--------|
| 전체 개요 | [clair/clair.md](./clair/clair.md) |
| Investigation API | `clair/investigation/` |
| Knowledge Graph | `clair/knowledge-graph/` |
| 온톨로지 설계 | `clair/domain/ontology/` |
| Nexy (Agentic RAG) | `clair/nexy/` |
| 비즈니스/파트너십 | `clair/business/` |

### Fassto - 풀필먼트

| 작업 | 진입점 |
|------|--------|
| 전체 개요 | [fassto/fassto.md](./fassto/fassto.md) |
| Phase 0 (FLAP 기획) | `fassto/phase0-planning/` |
| Phase 1 (출고 Worker App) | `fassto/phase1-outbound/` |
| Phase 2 (FMS 2.0) | `fassto/phase2-fms2/` |

---

## 다음 단계

- AKB 방법론을 확인하려면 → [agentic-knowledge-base.md](../methodologies/agentic-knowledge-base.md)
- 공통 기술 지식을 보려면 → [learnings.md](../learnings/learnings.md)
- 문서 템플릿이 필요하다면 → [templates.md](../.templates/templates.md)

---

*마지막 업데이트: 2026-01-20*
