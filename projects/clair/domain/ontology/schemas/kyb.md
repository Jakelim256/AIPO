---
title: KYB Domain Schema (Know Your Business)
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/kyb"
  - "domain/framl"
  - "standard/rdfs"
triggers:
  - "KYB Schema"
  - "Corporation Schema"
  - "기업 실사"
  - "EmployeeRole"
  - "Shareholder"
related:
  - "../framl-schema-vocabulary.md"
  - "kyc.md"
  - "place.md"
  - "blockchain-entity.md"
  - "risk-intelligence.md"
---

# KYB Domain Schema (Know Your Business)

기업 실사를 위한 엔티티와 속성 정의

> 📖 **FrAML 전체 온톨로지**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md)

## TL;DR

- **핵심 Entity**: `schema:Corporation`, `schema:EmployeeRole`, `clair:Shareholder`
- **Schema.org 재사용률**: 69% (24개 속성)
- **Clair 확장**: 31% (11개 속성, 국제화/규제 특화)
- **국제화**: MIC 코드(ISO 10383), ISIC Rev.4, SEC CIK/DART 지원
- **Role Pattern**: 임원(EmployeeRole), 주주(Shareholder) 분리

⏱️ 읽기 시간: ~15분

---

## 문서 구조

이 문서는 **두 부분**으로 구성됩니다:

| 구분 | 내용 | 다른 도메인 사용 |
|------|------|-----------------|
| **Core Schema** | Corporation, EmployeeRole, Shareholder | ✅ 가능 |
| **FrAML Context** | Person → BlockchainAccount 연결 맥락 | FrAML 전용 |

> 📖 **도메인 간 관계의 정본**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md) Section 2

**Note**: KYB 스키마 자체는 도메인 무관(Core)이지만, FrAML에서는 Person을 통해 BlockchainAccount와 연결됩니다.

---

## 1. 도메인 전체 구조 (Core Schema)

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                   KYB DOMAIN                                    │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│                               schema:Corporation                                │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─ Schema.org 표준 ────────────────────────────────────────────────────────┐  │
│  │ schema:name                  # 기업명                                    │   │
│  │ schema:legalName             # 정식 법인명                                │   │
│  │ schema:alternateName         # 약칭                                     │   │
│  │ schema:taxID                 # Tax ID (사업자등록번호 / EIN)               │   │
│  │ schema:tickerSymbol          # "XKRX 005930" / "XNAS AAPL"             │   │
│  │ schema:isicV4                # 업종코드 (ISIC Rev.4 / NAICS)             │   │
│  │ schema:foundingDate          # 설립일                                    │   │
│  │ schema:address               # 주소                                     │   │
│  │ schema:addressRegion         # 지역 코드                                 │   │
│  │ schema:location              # ──────────────────────────► Place       │   │
│  │ schema:url                   # 웹사이트                                  │   │
│  │ schema:telephone             # 전화번호                                  │   │
│  │ schema:numberOfEmployees     # 직원 수                                   │   │
│  │ schema:employee              # ──────────────────────────► EmployeeRole│   │
│  └────────────────────────────────────────────────────────────────────────┘   │
│  ┌─ Clair 확장 (국제화) ──────────────────────────────────────────────────────┐  │
│  │ clair:regulatoryFilingId     # 규제기관 제출 ID                            │   │
│  │                              # Korea: DART corpCode (00126380)         │   │
│  │                              # US: SEC CIK (0000320193)                │   │
│  │ clair:legalRegistrationNumber # 법인등록번호 / State Registration#         │   │
│  │ clair:exchangeId             # MIC 코드 (ISO 10383)                     │   │
│  │                              # XKRX (KRX), XNYS (NYSE), XNAS (NASDAQ)  │   │
│  │ clair:fiscalYearEnd          # 결산월 (1-12)                             │   │
│  │ clair:shareholder         # ──────────────────────────► Shareholder │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
         │                              │                              │
         │ employee                     │ location                     │ shareholder
         ▼                              ▼                              ▼
┌─────────────────┐              ┌─────────────┐              ┌─────────────────┐
│  EmployeeRole   │              │    Place    │              │   Shareholder   │
└────────┬────────┘              └─────────────┘              └─────────────────┘
         │
         │ employee
         ▼
┌─────────────────┐
│     Person      │
└─────────────────┘


┌─────────────────────────────────────────────────────────────────────────────────┐
│                               schema:EmployeeRole                               │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─ Schema.org 표준 ────────────────────────────────────────────────────────┐  │
│  │ schema:employee           # ───────────────────────────► Person        │   │
│  │ schema:roleName           # 직위 (CEO, CFO, Director)                   │   │
│  │ schema:startDate          # 취임일                                       │   │
│  │ schema:endDate            # 퇴임일                                       │   │
│  │ schema:employmentType     # Full-time, Part-time, Contract             │   │
│  │ schema:responsibilities   # 담당 업무                                    │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
│  ┌─ Clair 확장 ─────────────────────────────────────────────────────────────┐  │
│  │ clair:executiveType       # Officer, Director, Non-Executive           │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────────────────────────┐
│                                clair:Shareholder                                │
│                           (extends schema:Intangible)                           │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─ Schema.org 표준 ────────────────────────────────────────────────────────┐  │
│  │ schema:name               # 주주명                                       │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
│  ┌─ Clair 확장 ─────────────────────────────────────────────────────────────┐  │
│  │ clair:shareholderType     # Majority, Institutional, Related Party     │   │
│  │ clair:ownershipPercentage # 지분율 (%)                                   │   │
│  │ clair:stockClass          # Common, Preferred                          │   │
│  │ clair:recordDate          # 기준일 (Record Date)                         │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────────────────────────┐
│                                  schema:Person                                  │
│                                  (임원 정보 저장)                                   │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─ Schema.org 표준 ────────────────────────────────────────────────────────┐  │
│  │ schema:name               # 성명                                        │   │
│  │ schema:gender             # 성별                                        │   │
│  │ schema:birthDate          # 생년월일                                     │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
│  ┌─ Clair 확장 ─────────────────────────────────────────────────────────────┐  │
│  │ clair:careerHistory       # 주요 경력                                    │   │
│  └────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. 속성 요약 (Core Schema)

| 클래스 | Schema.org | Clair | 합계 |
|--------|------------|-------|------|
| Corporation | 14개 | 5개 | 19개 |
| EmployeeRole | 6개 | 1개 | 7개 |
| Shareholder | 1개 | 4개 | 5개 |
| Person (임원) | 3개 | 1개 | 4개 |
| **합계** | **24개 (69%)** | **11개 (31%)** | **35개** |

---

## 3. 데이터 예시

### Corporation

| 속성 | 한국 예시 (삼성전자) | 미국 예시 (Apple) |
|------|---------------------|-------------------|
| **schema:name** | `삼성전자` | `Apple Inc.` |
| **schema:legalName** | `삼성전자주식회사` | `Apple Inc.` |
| **schema:alternateName** | `Samsung Electronics` | `AAPL` |
| **schema:taxID** | `124-81-00998` | `94-2404110` (EIN) |
| **schema:tickerSymbol** | `XKRX 005930` | `XNAS AAPL` |
| **schema:isicV4** | `2640` (전자부품) | `3341` (컴퓨터 제조) |
| **schema:foundingDate** | `1969-01-13` | `1977-04-01` |
| **schema:address** | `경기도 수원시 영통구 삼성로 129` | `One Apple Park Way, Cupertino, CA` |
| **schema:addressRegion** | `gyeonggi` | `california` |
| **schema:location** | `Place/gyeonggi` | `Place/california` |
| **schema:url** | `https://samsung.com` | `https://apple.com` |
| **schema:numberOfEmployees** | `267937` | `164000` |
| **clair:regulatoryFilingId** | `00126380` (DART) | `0000320193` (SEC CIK) |
| **clair:legalRegistrationNumber** | `130111-0006246` | `C0806592` (CA) |
| **clair:exchangeId** | `XKRX` | `XNAS` |
| **clair:fiscalYearEnd** | `12` | `9` |

### EmployeeRole

| 속성 | 한국 예시 | 미국 예시 |
|------|----------|----------|
| **schema:roleName** | `대표이사` | `Chief Executive Officer` |
| **schema:startDate** | `2022-03-18` | `2011-08-24` |
| **schema:endDate** | `2025-03-17` | _(현직)_ |
| **schema:employmentType** | `Full-time` | `Full-time` |
| **schema:responsibilities** | `경영 총괄` | `Overall management` |
| **clair:executiveType** | `Officer` | `Officer` |

### Shareholder

| 속성 | 한국 예시 (국민연금) | 미국 예시 (Vanguard) |
|------|---------------------|---------------------|
| **schema:name** | `국민연금공단` | `The Vanguard Group` |
| **clair:shareholderType** | `Institutional` | `Institutional` |
| **clair:ownershipPercentage** | `8.51` | `7.56` |
| **clair:stockClass** | `Common` | `Common` |
| **clair:recordDate** | `2025-12-31` | `2025-12-31` |

### Person (임원)

| 속성 | 한국 예시 | 미국 예시 |
|------|----------|----------|
| **schema:name** | `한종희` | `Tim Cook` |
| **schema:gender** | `Male` | `Male` |
| **schema:birthDate** | `1962-03` | `1960-11` |
| **clair:careerHistory** | `삼성전자 영상디스플레이사업부장` | `Former COO at Apple` |

---

## 4. 국제화 속성 매핑

| 속성 | 한국 예시 | 미국 예시 | 비고 |
|------|----------|----------|------|
| **schema:taxID** | 124-81-00998 | 94-2404110 (EIN) | 범용 |
| **schema:tickerSymbol** | XKRX 005930 | XNAS AAPL | MIC + 종목코드 |
| **clair:regulatoryFilingId** | 00126380 (DART) | 0000320193 (SEC CIK) | 규제기관별 |
| **clair:exchangeId** | XKRX | XNYS, XNAS | ISO 10383 MIC |
| **clair:shareholderType** | 최대주주 | Majority Shareholder | 범용 |
| **clair:stockClass** | 보통주 | Common Stock | 범용 |
| **clair:executiveType** | 등기임원 | Officer | 범용 |
| **schema:employmentType** | 상근 | Full-time | Schema.org 표준 |

---

## 5. 임원 정보 모델 (Entity 분리 패턴)

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│  ❌ Before (Flat 구조) - 비권장                                                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  Organization                                                                   │
│      clair:executiveName "홍길동"                                                 │
│      clair:executiveGender "남"                                                  │
│      clair:executivePosition "대표이사"                                           │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│  ✅ After (Entity 분리) - 권장                                                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  Organization ──employee──► EmployeeRole ──employee──► Person                   │
│                                  │                         │                    │
│                                  │ roleName                │ name               │
│                                  │ startDate               │ gender             │
│                                  │ endDate                 │ birthDate          │
│                                  │ executiveType           │ careerHistory      │
│                                  ▼                         ▼                    │
│                             "대표이사"                   "홍길동"                   │
│                             "Officer"                    "Male"                 │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 6. Entity ID 체계

### Corporation ID

```
https://clairx.ai/Corporation/{country}/{identifier}
```

**예시:**
- 한국: `https://clairx.ai/Corporation/.korea/1248100998` (사업자번호)
- 미국: `https://clairx.ai/Corporation/.us/0000320193` (SEC CIK)

### Person ID (임원)

```
https://clairx.ai/Person/{country}/{person_id_hash}
```

**person_id_hash**: SHA256(name + birthYearMonth + company_code)

---

## 7. TTL 정의

### Corporation

```turtle
@prefix schema: <https://schema.org/> .
@prefix clair: <https://clairx.ai/ontology#> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .

:samsung a schema:Corporation ;
    schema:name "삼성전자" ;
    schema:legalName "삼성전자주식회사" ;
    schema:taxID "1248100998" ;
    schema:tickerSymbol "XKRX 005930" ;
    schema:isicV4 "2640" ;
    schema:foundingDate "1969-01-13"^^xsd:date ;
    schema:location :place_gyeonggi ;
    clair:regulatoryFilingId "00126380" ;
    clair:exchangeId "XKRX" ;
    clair:fiscalYearEnd 12 ;
    schema:employee :emp_role_ceo ;
    clair:shareholder :shareholder_nps .
```

### EmployeeRole

```turtle
:emp_role_ceo a schema:EmployeeRole ;
    schema:employee :person_han ;
    schema:roleName "대표이사" ;
    schema:startDate "2022-03-18"^^xsd:date ;
    schema:employmentType "Full-time" ;
    clair:executiveType "Officer" .

:person_han a schema:Person ;
    schema:name "한종희" ;
    schema:gender "Male" ;
    schema:birthDate "1962-03" ;
    clair:careerHistory "삼성전자 영상디스플레이사업부장" .
```

### Shareholder

```turtle
clair:Shareholder a rdfs:Class ;
    rdfs:label "Shareholder" ;
    rdfs:comment "Shareholder information with ownership details" ;
    rdfs:subClassOf schema:Intangible ;
    schema:isPartOf <https://clairx.ai> .

:shareholder_nps a clair:Shareholder ;
    schema:name "국민연금공단" ;
    clair:shareholderType "Institutional" ;
    clair:ownershipPercentage 8.51 ;
    clair:stockClass "Common" ;
    clair:recordDate "2025-12-31"^^xsd:date .
```

---

## 8. 데이터 통계 (한국)

### 현재 데이터 현황 (2025-12)

| Metric | Value |
|--------|-------|
| **총 기업 수** | 3,922개 |
| **시장별** | KOSPI + KOSDAQ + KONEX |
| **주주 정보 보유** | 2,898개 기업 |
| **임원 정보 보유** | 2,898개 기업 |
| **총 주주 수** | 25,138명 |
| **총 임원 수** | 34,911명 |

### 지역별 분포

| 지역 | 기업 수 | 비율 |
|------|---------|------|
| 서울 | 1,676 | 43.2% |
| 경기 | 1,037 | 26.7% |
| 충남 | 149 | 3.8% |
| 부산 | 142 | 3.7% |
| 기타 | 918 | 23.6% |

---

## Related Documentation

- 📖 [FrAML 온톨로지 전체](../framl-schema-vocabulary.md) - 전체 도메인 개요
- 📖 [KYC Schema](kyc.md) - 고객 신원 확인 도메인
- 📖 [Place Schema](place.md) - 지역 기반 엔티티
- 📖 [Blockchain Entity Schema](blockchain-entity.md) - BlockchainAccount 연결
- 📖 [Risk Intelligence Schema](risk-intelligence.md) - EntityTag 도메인
- 📖 [설계 철학](../ontology-design-philosophy.md) - Schema.org 재사용 원칙
- 📖 [Entity ID System](../../entity-id-system.md) - Entity ID 체계

---

*마지막 업데이트: 2026-01-17*
