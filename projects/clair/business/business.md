---
title: Clair Business
akb_type: hub
status: active
tags:
  - type/hub
  - domain/business
  - project/clair
triggers:
  - "Clair 비즈니스"
  - "파트너십"
  - "LES 계약"
  - "VV"
related:
  - "../clair.md"
  - "les-vv-partnership.md"
---

# Clair Business

> 이 Hub는 Clair 프로젝트의 비즈니스 관계와 파트너십을 정리합니다.

## TL;DR

- **Clair**: Lambda256의 블록체인 조사 서비스 (자체 브랜드)
- **LES**: Clair를 VV에게 VV 이름으로 제공하는 라이선스 계약
- **분리 전략**: 지식재산권 보호를 위해 LES/Clair 기능 범위 명확화

---

## 파트너십 목록

| 파트너 | 계약 형태 | 상태 | 문서 |
|--------|----------|------|------|
| **VV** | LES 라이선스 (1년) | 계약 진행 중 | [les-vv-partnership.md](./les-vv-partnership.md) |
| **CertiK** | 라벨 데이터 API 연동 | 검토 중 | [certik-skyinsights-analysis.md](./certik-skyinsights-analysis.md) |

---

## 비즈니스 모델

### Clair (자체 브랜드)

Lambda256이 직접 운영하는 블록체인 조사 서비스

**대상 고객**: 수사기관, 금융기관, 거래소

**핵심 가치**:
- 자금 추적 (AutoTrace)
- 위험 평가 (Tag System)
- AI 리포트 (수사기관용)

### LES (라이선스)

Clair 기술을 파트너사에게 화이트라벨로 제공

**계약 구조**:
- 파트너사 이름으로 서비스 제공
- 1년 단위 라이선스 비용
- 지식재산권 분리 필요

---

## 지식재산권 분리 원칙

### LES 범위 (파트너 제공)

- Investigation API (Search, Graph, AutoTrace, Tag)
- AI Report Generator
- Frontend (web, customer-admin)
- 지원 네트워크 (Ethereum, Tron, Bitcoin, Polygon, Solana)

### Clair Only (자체 보유)

- FrAML 온톨로지 (KYC-KYB 연결, UBO 추적)
- Nexy (Agentic RAG)
- Knowledge Graph (SPARQL)
- lambda-admin (내부 운영)

### Data Platform (공통 인프라)

- Elasticsearch, PostgreSQL, Redis
- LES가 "사용"하지만 LES 범위에 포함되지 않음
- 지식재산권 분리 대상 아님

---

## 다음 단계

- VV/LES 계약 상세 → [les-vv-partnership.md](./les-vv-partnership.md)
- Clair 전체 개요 → [clair.md](../clair.md)
- Investigation 기능 목록 → [investigation.md](../investigation/investigation.md)
- FrAML 온톨로지 → [framl-schema-vocabulary.md](../domain/ontology/framl-schema-vocabulary.md)

---

*마지막 업데이트: 2025-01-15*
