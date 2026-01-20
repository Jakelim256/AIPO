---
title: LES/VV Partnership
akb_type: node
status: active
tags:
  - type/reference
  - domain/business
  - project/clair
  - partner/vv
triggers:
  - "VV 계약"
  - "LES 파트너십"
  - "라이선스 계약"
  - "SLA"
related:
  - "business.md"
  - "../clair.md"
  - "../investigation/investigation.md"
---

# LES/VV Partnership

VV와의 LES 라이선스 계약 상세

## TL;DR

- **계약 구조**: Clair를 VV 이름(LES)으로 제공, 1년 단위 라이선스
- **기능 범위**: Investigation 전체 (FrAML 제외)
- **SLA**: 99.5% 가용성 (월 216분 다운타임 허용)
- **지식재산권**: LES 범위 명확화 → 코드 분리 진행 중

---

## 1. 계약 구조

### 당사자

| 역할 | 회사 | 설명 |
|------|------|------|
| **제공자** | Lambda256 | Clair 개발사 |
| **수요자** | VV | LES 브랜드로 고객에게 제공 |

### 계약 형태

- **라이선스 타입**: 화이트라벨 (VV 이름으로 서비스)
- **계약 기간**: 1년 단위
- **비용 구조**: 연간 라이선스 비용

### 지식재산권

> CTO 지시: "계약상 LES에 대한 지식재산권을 VV에 줘야 할 것 같은데, 그러면 그건 소스가 우리게 아니게 되어요. 그래서 분리를 해야 하는 것이고..."

**분리 전략**:
1. LES 범위 명확히 정의
2. FE 코드부터 시작해서 분리
3. FrAML 신규 개발은 Clair repo에만

---

## 2. 기능 범위

### LES 포함 (VV 제공)

#### Backend

| # | Feature | 설명 |
|---|---------|------|
| 1-1 | AutoTrace (FIFO) | 시간/수량 기반 자금 추적 |
| 1-2 | DEX Swap 패턴 감지 | Uniswap 등 토큰 교환 추적 |
| 1-3 | Bridge 패턴 감지 | 크로스체인 브릿지 추적 |
| 1-4 | Mixer 패턴 감지 | Tornado Cash 등 믹서 탐지 |
| 1-5 | WETH Wrap/Unwrap | ETH↔WETH 토큰 변환 |
| 1-6 | Stopping Points | CEX/MIXER/HIGH_FREQUENCY 자동 중단 |
| 1-7 | Bitcoin UTXO (Pari Passu) | N-to-M 트랜잭션 비례배분 |
| 1-8 | Bitcoin Clustering | Co-spend Heuristic |
| 2-1 | Account Search | 주소 검색 + 라벨 반환 |
| 2-2 | Transaction Search | 트랜잭션 내역 조회 |
| 2-3 | Transaction Graph | 트랜잭션 송금 그래프 |
| 2-4 | Account Graph | 주소 관계 그래프 |
| 3-1 | EntityTag | CEX, DEX, MIXER, BRIDGE 태그 |
| 3-2 | Risk Tag (Chainabuse) | Scam, Phishing, Hack 태그 |
| 3-3 | Custom Tag | 사용자 정의 태그 |
| 4-1 | Session API | 조사 세션 관리 |
| 4-2 | Case Management | 케이스 저장/공유 |
| 5-1 | AI Report (Full) | 전체 결과 → HTML 보고서 |
| 5-2 | AI Report (Targeted) | 특정 거래소 타겟 보고서 |
| 6-1 | Address Monitoring | 주소 변동 모니터링 |
| 6-2 | Transaction Monitoring | 트랜잭션 상태 모니터링 |

#### Frontend

| # | Feature | 설명 |
|---|---------|------|
| F-1 | web app | 조사 UI (Search, Cases, Traces, Monitoring) |
| F-2 | customer-admin | 고객사 프로젝트/멤버 관리 |

#### 지원 네트워크

- Ethereum, Tron, Bitcoin, Polygon, Solana

### Clair Only (VV 미제공)

| # | Feature | 설명 |
|---|---------|------|
| 9-1 | KYC-KYB 연결 | 온체인 주소 → 오프체인 실명 |
| 9-2 | UBO 추적 | 최종 수익자 식별 |
| 9-3 | N-hop 위험도 전파 | 제재 대상 거리 기반 위험도 |
| 9-4 | Nexy (Agentic RAG) | 블록체인 조사 AI 어시스턴트 |
| 9-5 | Knowledge Graph (SPARQL) | 온톨로지 기반 그래프 쿼리 |
| 9-6 | lambda-admin | Lambda256 내부 운영 관리 |

### 공통 인프라 (LES 범위 밖)

| Component | 설명 | 비고 |
|-----------|------|------|
| Elasticsearch | 블록체인 데이터 저장 | LES가 "사용"하지만 소유권 밖 |
| PostgreSQL | 메타데이터 저장 | |
| Redis | 세션 캐시 | |
| clair-ui | UI 컴포넌트 | FE 공통 |
| clair-utils | API SDK | FE 공통 |

---

## 3. SLA (Service Level Agreement)

### 가용성 목표

| 항목 | 값 |
|------|-----|
| **목표** | 99.5% |
| **월간 허용 다운타임** | 216분 (3.6시간) |

### 다운타임 정의

```
"Downtime" means an interruption of eight (8) minutes or more
during which Users are unable to access the LES.
```

- **8분 미만** 중단: 다운타임 아님
- **월간 합산**: 각 중단 시간 합계로 계산

### 제외 조항

| 항목 | 조건 |
|------|------|
| **Scheduled Maintenance** | 24시간 사전 서면 공지 시 제외 |
| **불가항력** | (권장) 클라우드 제공자 장애 등 제외 조항 추가 |

### 측정 방식

- (협의 필요) Lambda 모니터링 기준 vs VV 기준 vs 제3자

---

## 4. 인프라 현황

### Kubernetes 환경

| 컴포넌트 | Pods | 비고 |
|----------|------|------|
| investigation-api | 5 | 로드밸런싱 |
| batch | 5 | AutoTrace 처리 |
| ai-reporter | 1 | AI Report 생성 |

### HA 구성

| 컴포넌트 | HA |
|----------|-----|
| PostgreSQL | ✅ |
| Elasticsearch | ✅ |
| Redis | ✅ |

### 배포 방식

- **Rolling Update**: 무중단 배포
- **Auto-scaling**: 트래픽에 따라 확장/축소
- **Self-healing**: Pod 장애 시 자동 복구

---

## 5. 분리 작업 현황

### 현재 상태

- 모든 기능이 LES/Clair **둘 다** 지원 (권한으로 분리)
- FE도 동일 코드베이스

### 진행 중

- FrAML 신규 개발 화면 → Clair repo에만
- 점진적 코드 분리

### 향후 계획

1. LES 범위 기능 → 별도 브랜치/태그 관리
2. FrAML 관련 코드 → Clair only
3. 배포 파이프라인 분리

---

## Related Documentation

- [Clair Business Hub](./business.md)
- [Clair 전체 개요](../clair.md)
- [Investigation API](../investigation/investigation.md)
- [FrAML 온톨로지](../domain/ontology/framl-schema-vocabulary.md)
- [AutoTrace 시스템](../investigation/autotrace/autotrace.md)
- [Tag 시스템](../investigation/tag/tag.md)
- [AI Report Generator](../ai-report-generator/ai-report-generator.md)
- [Frontend 시스템](../frontend/frontend.md)

---

*마지막 업데이트: 2025-01-15*
