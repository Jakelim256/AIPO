---
title: Clair Ontology Roadmap
akb_type: node
status: active
tags:
  - "type/roadmap"
  - "domain/ontology"
  - "planning/architecture"
triggers:
  - "온톨로지 로드맵"
  - "Ontology Roadmap"
  - "KYB 확장 계획"
  - "스키마 우선순위"
related:
  - "framl-schema-vocabulary.md"
  - "schemas/kyb.md"
  - "schemas/kyc.md"
  - "schemas/financial.md"
  - "ontology-design-philosophy.md"
---

# Clair Ontology Roadmap

FrAML 온톨로지 확장 계획 및 우선순위 정의

## TL;DR

- **Phase 1 (Core)**: KYC/KYB 핵심 - 신원 확인, UBO 추적 ✅ 완료
- **Phase 2 (Enhanced)**: 재무 정보 - 건전성 평가 ⏳ 진행중
- **Phase 3 (Extended)**: 배당, 감사, 직원 현황 - 투자 분석 📋 계획
- **설계 원칙**: "필요할 때 확장" - 과도한 사전 설계 지양

⏱️ 읽기 시간: ~5분

---

## 1. 우선순위 프레임워크

### 1.1 핵심 질문

| Phase | 핵심 질문 | 목적 |
|-------|----------|------|
| **Phase 1** | "누가 소유/운영하는가?" | 신원 확인, UBO 추적 |
| **Phase 2** | "재무적으로 건전한가?" | 위험 평가 보조 |
| **Phase 3** | "투자 매력도는?" | 상세 분석 |

### 1.2 우선순위 매트릭스

```
                    FrAML 핵심 목적과의 연관성
                    높음 ◄──────────────────► 낮음

필   ┌─────────────────────────────────────────────────┐
수   │ Corporation        │                            │
도   │ Shareholder        │ Financial (핵심 5개)       │
     │ Executive          │ Outside Directors         │
높   │ Place              │ Major Stock Report        │
음   ├─────────────────────────────────────────────────┤
     │                    │ Dividend                  │
낮   │                    │ Employee Status           │
음   │                    │ Audit Report              │
     │                    │ Minority Shareholders     │
     └─────────────────────────────────────────────────┘
         Phase 1 (Core)        Phase 2 & 3 (Extended)
```

---

## 2. Phase 1: Core KYB/KYC ✅ 완료

### 2.1 목적

> **"이 블록체인 주소의 실제 소유자/지배자는 누구인가?"**

### 2.2 포함 스키마

| 스키마 | Entity | 상태 |
|--------|--------|------|
| [KYC](schemas/kyc.md) | Person, ServiceUserRole, IPAddress | ✅ 완료 |
| [KYB](schemas/kyb.md) | Corporation, Shareholder, Executive | ✅ 완료 |
| [Place](schemas/place.md) | Country, State, City, PostalAddress | ✅ 완료 |
| [Blockchain Entity](schemas/blockchain-entity.md) | BlockchainAccount, Network, Asset | ✅ 완료 |
| [Risk Intelligence](schemas/risk-intelligence.md) | EntityTag | ✅ 완료 |

### 2.3 FrAML 쿼리 지원

```sparql
# "이 주소 소유자가 일하는 회사의 최대주주는 제재 대상인가?"
?account clair:allocatedTo ?person .
?person schema:worksFor ?corp .
?corp clair:hasShareholder ?shareholder .
?shareholder clair:ownershipPercentage ?pct .
FILTER (?pct > 5.0)
?shareholder clair:entityTag ?tag .
?tag clair:tagName "Sanctioned" .
```

### 2.4 데이터 현황

| 데이터 소스 | 수집 현황 | Entity 수 |
|-------------|----------|-----------|
| DART (한국) | ✅ 완료 | 3,944 상장기업 |
| DART (한국) | ⏳ 진행중 | ~19,000/111,094 비상장기업 |
| SEC (미국) | 📋 계획 | - |

---

## 3. Phase 2: Enhanced KYB ⏳ 진행중

### 3.1 목적

> **"이 기업이 재무적으로 건전한가?"**

### 3.2 포함 스키마

| 스키마 | Entity | 상태 |
|--------|--------|------|
| [Financial](schemas/financial.md) | FinancialReport, FinancialStatement | ⏳ Draft |

### 3.3 핵심 재무 항목 (최소)

```
Assets          # 자산총계
Liabilities     # 부채총계
StockholdersEquity  # 자본총계
Revenues        # 매출액
NetIncome       # 당기순이익
```

### 3.4 필요한 작업

- [ ] `financial.md` 스키마 확정
- [ ] `clair-v1.ttl`에 타입/속성 추가
- [ ] DART → TTL 변환기 구현
- [ ] SEC → TTL 변환기 구현 (미국 확장 시)

### 3.5 데이터 현황

| 데이터 | 수집 현황 | 비고 |
|--------|----------|------|
| financial_statements | ✅ 2,757개 | DART 상장기업 |
| dividend | ⏳ 일부 | DART |
| outside_directors | ✅ 2,901개 | EmployeeRole로 표현 가능 |
| major_stock_report | ✅ 2,548개 | Shareholder로 표현 가능 |

---

## 4. Phase 3: Extended KYB 📋 계획

### 4.1 목적

> **"상세 투자 분석 및 기업 평가"**

### 4.2 포함 예정 데이터

| 데이터 | 우선순위 | 용도 |
|--------|----------|------|
| Dividend (배당) | 낮음 | 투자 분석, 배당 정책 |
| Employee Status (직원현황) | 낮음 | 기업 규모, 평균 급여 |
| Audit Report (회계감사) | 낮음 | 재무 신뢰도 |
| Minority Shareholders (소액주주) | 낮음 | 주주 분포 |
| 상세 재무 항목 | 낮음 | 현금흐름, 자본변동 등 |

### 4.3 스키마 확장 시점

> **"필요할 때 확장"** - 실제 사용 사례가 생길 때 추가

---

## 5. 국제화 로드맵

### 5.1 현재 지원

| 국가 | 데이터 소스 | KYB Core | Financial |
|------|-------------|----------|-----------|
| 한국 | DART | ✅ | ⏳ |

### 5.2 확장 계획

| 국가 | 데이터 소스 | 우선순위 | 비고 |
|------|-------------|----------|------|
| 미국 | SEC EDGAR | 높음 | XBRL API 무료 |
| 일본 | EDINET | 중간 | XBRL 지원 |
| 영국 | Companies House | 중간 | API 제공 |
| EU | ESEF | 낮음 | XBRL 기반 |

### 5.3 국제 호환 설계 원칙

1. **XBRL 계정 체계 기반**: US-GAAP/IFRS 공통 상위 개념 사용
2. **통화 독립**: `schema:MonetaryAmount` + `schema:currency`
3. **규제기관 ID 분리**: `clair:regulatoryFilingId` (DART/SEC/EDINET)
4. **회계기준 명시**: `clair:accountingStandard` (K-IFRS/US-GAAP/IFRS)

---

## 6. 타임라인

### 6.1 완료

| 시점 | 마일스톤 |
|------|----------|
| 2026-01-13 | PR #11 - KYC/KYB Core 스키마 추가 |
| 2026-01-17 | KYB 문서화 완료 |
| 2026-01-18 | FrAML 스키마 통합 문서 |
| 2026-01-20 | DART 데이터 수집 (상장기업) |

### 6.2 진행중

| 작업 | 상태 |
|------|------|
| Financial 스키마 설계 | ⏳ Draft |
| DART 비상장기업 수집 | ⏳ API 한도 대기 |

### 6.3 계획

| 작업 | 예상 |
|------|------|
| Financial 스키마 TTL 추가 | 다음 PR |
| DART → TTL 변환기 | 스키마 확정 후 |
| SEC 데이터 연동 | 필요 시 |

---

## 7. 설계 원칙

### 7.1 점진적 확장

```
"모든 것을 미리 설계하지 말라.
 필요할 때 확장하고, 사용하지 않는 것은 추가하지 말라."
```

### 7.2 Schema.org 우선

```
"Schema.org에 있으면 쓰고, 없으면 만든다."
```

### 7.3 XBRL 호환

```
"재무 데이터는 XBRL 계정 체계와 매핑 가능해야 한다."
```

### 7.4 FrAML 목적 적합성

```
"FrAML(Fraud & AML) 조사에 직접 필요한 것부터 구현한다."
```

---

## Related Documentation

- 📖 [FrAML 온톨로지 전체](framl-schema-vocabulary.md)
- 📖 [설계 철학](ontology-design-philosophy.md)
- 📖 [KYB Core Schema](schemas/kyb.md)
- 📖 [KYC Schema](schemas/kyc.md)
- 📖 [Financial Schema](schemas/financial.md)
- 📖 [History: PR #11](../../clair-ontology/history/2026-01-13.md)

---

**작성일**: 2026-01-20
**버전**: 1.0
**상태**: Active

*마지막 업데이트: 2026-01-20*
