---
title: "Data Proxy Layer Architecture"
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/lambda-admin"
  - "topic/data-layer"
triggers:
  - "Data Proxy"
  - "Provider Storage"
  - "Tag Mart"
  - "3-Phase"
  - "외부 API 연동"
---

# Data Proxy Layer Architecture

## TL;DR

- **목적**: 외부 Provider API 연동 → 원본 보존 → 분석/마트화 → 서비스 공급
- **3-Phase 흐름**:
  - Phase 1: Service Cache MISS → Data Proxy → External API → Provider Storage + Return
  - Phase 2: Provider Storage → 분석 → Tag Mart → Pipeline → Service Tag DB (비동기)
  - Phase 3: Service Cache MISS → Service Tag DB (외부 API 호출 불필요)
- **핵심 원칙**: 원본 보존, 서비스 독립성, 비용 최적화

---

## 아키텍처 개요

Lambda Admin의 Data Proxy Layer는 외부 Provider API를 중앙에서 관리하고, 데이터를 축적하여 서비스에 공급합니다.

```
┌──────────────────────────────────────────────────────────────────────────┐
│                         Consumer Services                                │
├──────────────────────────────────────────────────────────────────────────┤
│  ┌─ CLAIR ──────────────────┐     ┌─ LES ───────────────────┐            │
│  │  ┌──────────────────┐    │     │  ┌──────────────────┐   │            │
│  │  │  Caffeine Cache  │    │     │  │  Caffeine Cache  │   │            │
│  │  └────────┬─────────┘    │     │  └────────┬─────────┘   │            │
│  │           │ MISS         │     │           │ MISS        │            │
│  │           ▼              │     │           ▼             │            │
│  │  ┌──────────────────┐    │     │  ┌──────────────────┐   │            │
│  │  │  CLAIR Tag DB    │◀───│──┬──│──│   LES Tag DB     │   │            │
│  │  │  (Internalized)  │    │  │  │  │  (Internalized)  │   │            │
│  │  └──────────────────┘    │  │  │  └──────────────────┘   │            │
│  └──────────┬───────────────┘  │  └──────────┬──────────────┘            │
│             │ Phase 1          │ Phase 2     │ Phase 1                   │
└─────────────│──────────────────│─────────────│───────────────────────────┘
              │                  │             │
              └─────────┬────────│─────────────┘
                        │        │
                        ▼        │
┌───────────────────────────────────────────────────────────────────────────┐
│                   Lambda Admin (Data Proxy Layer)                         │
├───────────────────────────────────────────────────────────────────────────┤
│  ┌─ Data Proxy ────────────────────────────────────────────────────┐      │
│  │  • External API 호출 → Provider Storage 저장 → 원본 반환        │      │
│  │  • 캐싱 없음 (캐싱은 Service 책임)                               │      │
│  └─────────────────────────────────┬───────────────────────────────┘      │
│                                    │                                      │
│                                    ▼                                      │
│  ┌─ Provider Storage (Raw Data) ───────────────────────────────────┐      │
│  │  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐     │      │
│  │  │ CertiK Storage │  │ Chainalysis    │  │ Other Provider │     │      │
│  │  │ (Raw format)   │  │ Storage        │  │ Storage        │     │      │
│  │  └───────┬────────┘  └───────┬────────┘  └───────┬────────┘     │      │
│  └──────────│───────────────────│───────────────────│──────────────┘      │
│             │                   │                   │                     │
│             └───────────────────┼───────────────────┘                     │
│                                 │ Async Batch                             │
│                                 ▼                                         │
│  ┌─ Async Batch Layer ─────────────────────────────────────────────┐      │
│  │  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐     │      │
│  │  │ Analysis     │ ──▶ │  Tag Mart    │ ──▶ │   Pipeline   │─────│──┐   │
│  │  │ (Normalize)  │     │  (Unified)   │     │              │     │  │   │
│  │  └──────────────┘     └──────────────┘     └──────────────┘     │  │   │
│  └─────────────────────────────────────────────────────────────────┘  │   │
└───────────────────────────────────────────────────────────────────────│───┘
                                                                        │
                                              To Service Tag DB ────────┘

┌───────────────────────────────────────────────────────────────────────────┐
│                           External APIs                                   │
├───────────────────────────────────────────────────────────────────────────┤
│   CertiK API        │   Chainalysis API   │   기타 Provider API           │
└───────────────────────────────────────────────────────────────────────────┘
```

---

## 3-Phase 데이터 흐름

### Phase 1: 실시간 조회 (내재화 전)

```
Service Cache MISS → Data Proxy → External API → Provider Storage 저장 + 원본 반환
```

1. Service에서 캐시 확인 → MISS
2. Data Proxy에 요청
3. External API 호출 (CertiK, Chainalysis 등)
4. Provider Storage에 원본 저장 + 호출 서비스 기록
5. 원본 응답 그대로 반환
6. Service에서 캐시 저장 + 자체 포맷 변환

### Phase 2: 비동기 배치 (내재화)

```
Provider Storage → 분석/정제 → Tag Mart → Pipeline → Service Tag DB 업데이트
```

- 축적된 원본 데이터를 배치로 분석
- 정규화/매핑 후 Tag Mart에 저장
- Pipeline을 통해 각 서비스 Tag DB 업데이트

### Phase 3: 내재화 후 조회

```
Service Cache MISS → Service Tag DB → 반환 (외부 API 호출 불필요!)
```

- 내재화된 데이터는 서비스 자체 DB에서 조회
- 외부 API 의존도 감소 → 비용 절감

---

## 저장소 역할

| 저장소 | 역할 | 위치 |
|--------|------|------|
| **Service Cache** | 실시간 조회 캐싱 (Caffeine) | 각 서비스 (CLAIR, LES) |
| **Provider Storage** | 외부 API 원본 저장 | Lambda Admin |
| **Tag Mart** | 분석 후 통합 데이터 마트 | Lambda Admin |
| **Service Tag DB** | 내재화된 태그 (Pipeline 업데이트) | 각 서비스 (CLAIR, LES) |

---

## 설계 원칙

### 원본 보존

Provider Storage에 원본 형태 그대로 저장:
- 재분석/재처리 가능
- Provider별 응답 형식 유지
- 감사 추적 가능

### 서비스 독립성

각 서비스는 자체 Tag DB 사용:
- Provider 장애 영향 최소화
- 서비스별 커스텀 스키마 가능
- 독립적 캐시 정책

### 비용 최적화

Phase 3 이후 외부 API 호출 불필요:
- 자주 조회되는 주소 = 중요한 주소 = 자연스럽게 내재화
- 크롤링 없이 핵심 데이터 축적

---

## Provider Storage 예시

```json
{
  "id": "certik_123",
  "provider": "certik",
  "chain": "eth",
  "address": "0x...",
  "raw_response": {
    "entity_id": "Binance",
    "labels": [
      { "category": "CeFi", "sub_category": "CEX", "label": "Binance Hot Wallet" }
    ],
    "risk_score": 0,
    "risk_level": "None"
  },
  "called_by": ["CLAIR", "LES"],
  "created_at": "2025-01-16T...",
  "mart_synced": false
}
```

---

## Tag Mart 예시 (마트화 후)

```json
{
  "provider": "certik",
  "scope": "entity_label",
  "category": "CeFi",
  "sub_category": "CEX",
  "tag_name": "Binance Hot Wallet",
  "target_id": "0x...",
  "source_id": "certik_123",
  "created_at": "2025-01-16T..."
}
```

---

## 확장성

새 Provider 추가 시:
1. Provider Storage 테이블 추가
2. API Client 구현
3. 분석/매핑 로직 추가
4. Pipeline 연결

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  CertiK         │     │  Chainalysis    │     │  TRM Labs       │
│  Storage        │     │  Storage        │     │  Storage        │
└────────┬────────┘     └────────┬────────┘     └────────┬────────┘
         │                       │                       │
         └───────────────────────┼───────────────────────┘
                                 │
                                 ▼
                          ┌─────────────┐
                          │  Tag Mart   │
                          │  (Unified)  │
                          └─────────────┘
```

---

## 다음 단계

- 상위 Hub → [lambda-admin.md](./lambda-admin.md)
- 4-Layer 분류 체계 → [4-layer-architecture.md](./4-layer-architecture.md)
- CertiK API 상세 분석 → [CertiK SkyInsights 분석](../business/certik-skyinsights-analysis.md)

---

> **구현 상세** (API Client, Repository, Pipeline): `clair-service-api-v2` repo 참조
