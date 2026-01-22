---
title: "Lambda Admin"
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/lambda-admin"
  - "platform/backend"
---

# Lambda Admin

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **용도**: **Clair Data Layer** (데이터 통합 관리 플랫폼)
- **핵심 역할**: 외부 데이터 수집 → 원본 보존 → 분석/마트화 → 서비스 공급
- **핵심 철학**: 온톨로지든 라벨이든, 저장소가 뭐든 **4-Layer로 하나의 시야**로 관리
- **4-Layer**: Provider → Domain → Type → Data (분류/권한 체계)
- **데이터 형태**: 온톨로지 (구조화 RDF) + 라벨 (entityId→tag)
- **Tag Mart**: 라벨 파이프라인 → Investigation (custom_tag), LES 등에 공급

---

## 데이터 관리 철학

### 4-Layer = 메타 분류 체계

Lambda Admin의 핵심은 **[4-Layer 분류 체계](./4-layer-architecture.md)**입니다. 이 체계는:

- **데이터 형태와 무관**: 온톨로지든 라벨이든 동일하게 분류
- **저장소와 무관**: ES든, PostgreSQL이든, Virtuoso든 동일하게 관리
- **하나의 시야**: Provider/Domain/Type 관점으로 모든 데이터 조회 가능

```
4-Layer 분류 체계
Provider → Domain → Type → Data
                          │
                 ┌────────┴────────┐
                 │                 │
              온톨로지            라벨
           (구조화 RDF)     (entityId→tag)
                 │                 │
                 ↓                 ↓
        ES → Virtuoso/CH      PostgreSQL
           (진화 중)            (현재)
```

### 데이터 형태: 온톨로지 vs 라벨

| 구분 | 온톨로지 | 라벨 |
|------|---------|------|
| **구조** | Subject-Predicate-Object (RDF) | entityId → tag (단순 태그) |
| **예시** | `<0x1234> hasTag <Tag/Mixer> ; riskScore 95` | `0x1234 → "Mixer"` |
| **저장소** | ES (현재) → [Virtuoso/ClickHouse](../knowledge-graph/architecture/hybrid-federation-architecture.md) (미래) | PostgreSQL |
| **전환** | 라벨 → 온톨로지화 (흔함) | 온톨로지 → 라벨화 (드묾) |

### 서비스 연결: Tag Mart

Tag Mart는 라벨 데이터를 각 서비스에 공급하는 파이프라인입니다. 동기화 상세는 [Label Sync 아키텍처](./label-sync/architecture.md)를 참고:

```
Tag Mart (Lambda Admin)
     │
     ├──→ Investigation (custom_tag) ← 현재 버전
     ├──→ LES
     └──→ 기타 서비스
```

---

## Data Layer 아키텍처

Lambda Admin은 단순 백오피스가 아니라 **Clair의 Data Layer**입니다. 외부 데이터를 수집하고, 원본을 보존하며, 분석/마트화하여 각 서비스에 공급합니다. 상세 설계는 [Data Proxy Layer Architecture](./data-proxy-architecture.md)를 참고.

### 전체 구조

```
Lambda Admin (Clair Data Layer)
│
├── 4-Layer 분류 체계
│   └── 온톨로지 + 라벨 통합 관리
│
├── Data Proxy Layer
│   ├── CertiK API → Provider Storage
│   ├── Chainalysis API → Provider Storage
│   └── 기타 Provider
│
├── Provider Storage (원본 보존)
│
├── Tag Mart (분석/마트화)
│
└── Pipeline → 서비스 공급
    ├── Investigation (custom_tag)
    ├── LES
    └── 기타 서비스
```

### 데이터 흐름 (3-Phase)

| Phase | 트리거 | 처리 방식 | 결과 |
|-------|--------|----------|------|
| **Phase 1** | Service Cache MISS | 동기 (즉시) | Data Proxy → External API → Provider Storage + Return |
| **Phase 2** | 배치 스케줄러 | 비동기 (주기적) | Provider Storage → 분석 → Tag Mart → Service Tag DB |
| **Phase 3** | Service Cache MISS | 동기 (즉시) | Service Tag DB에서 조회 (외부 API 호출 없음) |

### 장점

- **원본 보존**: Provider Storage에 원본 데이터 유지 → 재분석 가능
- **서비스 독립성**: 각 서비스는 자체 Tag DB 사용 → Provider 장애 영향 최소화
- **비용 최적화**: Phase 3 이후 외부 API 호출 불필요 → 비용 절감
- **품질 관리**: Tag Mart에서 데이터 정제/검증 → 일관된 품질

---

## 이 폴더의 문서들

| 문서 | 설명 |
|------|------|
| [4-layer-architecture.md](./4-layer-architecture.md) | Provider → Domain → Type → Data 계층 구조 철학 |
| [data-proxy-architecture.md](./data-proxy-architecture.md) | Data Proxy Layer 3-Phase 흐름 (외부 API → 원본 보존 → 마트화) |
| [label-sync/architecture.md](./label-sync/architecture.md) | Label 동기화 아키텍처 (2-Phase Batch Processing) |

> **구현 상세** (API 도메인, Scheduler, DB 스키마 등): `clair-service-api-v2` repo 참조

---

*상위 Hub: [clair.md](../clair.md)*
