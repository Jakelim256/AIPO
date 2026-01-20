---
title: KYC Domain Schema (Know Your Customer)
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/kyc"
  - "domain/framl"
  - "standard/rdfs"
triggers:
  - "KYC Schema"
  - "Person Schema"
  - "ServiceUserRole"
  - "고객 신원 확인"
  - "IPAddress"
related:
  - "../framl-schema-vocabulary.md"
  - "kyb.md"
  - "place.md"
  - "blockchain-entity.md"
  - "blockchain-action.md"
  - "risk-intelligence.md"
---

# KYC Domain Schema (Know Your Customer)

고객 신원 확인을 위한 엔티티와 속성 정의

> 📖 **FrAML 전체 온톨로지**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md)

## TL;DR

- **핵심 Entity**: `schema:Person` (Schema.org 표준), `clair:ServiceUserRole`
- **저장 패턴**: Entity (필수 + 선택) + Relationship Index (예외)
- **필수 필드**: identifier, rdf:type, schema:name (3개)
- **선택 필드**: gender, birthDate, address 등 (소스에서 제공하면 저장)
- **서비스 사용자 연결**: `BlockchainService -[user]-> ServiceUserRole -[user]-> Person`
- **주소 체계**: `schema:address` (상세 주소) + `schema:homeLocation` (지역 연결)
- **블록체인 연결**: BlockchainAccount → Person (역방향 관계)
- **Relationship Index**: 소스별 특수 필드, 추후 추가되는 예외 필드

⏱️ 읽기 시간: ~10분

---

## 문서 구조

이 문서는 **세 부분**으로 구성됩니다:

| 구분 | 내용 | 저장 위치 |
|------|------|----------|
| **Entity Schema** | 필수 + 선택 속성 (표준 정의) | Entity Index |
| **FrAML Extensions** | BlockchainAccount 관계, IP 추적 | Entity Index |
| **Relationship Index** | 예외적 필드 (소스별 특수) | Relationship Index |

> 📖 **도메인 간 관계의 정본**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md) Section 2
> 📖 **Relationship Index 패턴**: [relationship-entity-migration.md](../../data-pipeline/relationship-entity-migration.md)

---

## 1. 도메인 전체 구조

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                                   KYC DOMAIN                                    │
│                     Entity (필수 + 선택) + Relationship (예외)                    │
└─────────────────────────────────────────────────────────────────────────────────┘

╔═════════════════════════════════════════════════════════════════════════════════╗
║                        ENTITY INDEX: schema:Person                              ║
╠═════════════════════════════════════════════════════════════════════════════════╣
║  ┌─ 필수 (Required) ────────────────────────────────────────────────────────┐   ║
║  │ identifier              # Entity ID                                       │   ║
║  │ rdf:type                # https://schema.org/Person                       │   ║
║  │ schema:name             # 이름                                            │   ║
║  └──────────────────────────────────────────────────────────────────────────┘   ║
║                                                                                 ║
║  ┌─ 선택 (Optional) - 소스에서 제공하면 저장 ───────────────────────────────┐   ║
║  │ schema:gender               # 성별                                        │   ║
║  │ schema:birthDate            # 생년월일                                     │   ║
║  │ schema:nationality          # 국적                                        │   ║
║  │ schema:telephone            # 전화번호                                     │   ║
║  │ schema:email                # 이메일                                       │   ║
║  │ schema:jobTitle             # 직업                                        │   ║
║  │ schema:occupationalCategory # 직업분류 (ISCO-08, SOC 등)                    │   ║
║  └──────────────────────────────────────────────────────────────────────────┘   ║
║                                                                                 ║
║  ┌─ 주소 (🆕 상세 + 지역) ───────────────────────────────────────────────────┐   ║
║  │ schema:address.streetAddress    # 상세 주소 (테헤란로 521)                  │   ║
║  │ schema:address.addressLocality  # 구/군 (강남구)                           │   ║
║  │ schema:address.addressRegion    # 시/도 (서울특별시)                        │   ║
║  │ schema:address.postalCode       # 우편번호 (06164)                         │   ║
║  │ schema:homeLocation ────────────────────────────────► Place (지역 연결)    │   ║
║  └──────────────────────────────────────────────────────────────────────────┘   ║
║                                                                                 ║
║  ┌─ Entity 연결 ────────────────────────────────────────────────────────────┐   ║
║  │ schema:worksFor ────────────────────────────────────► Organization        │   ║
║  └──────────────────────────────────────────────────────────────────────────┘   ║
╚═════════════════════════════════════════════════════════════════════════════════╝
         │                              │
         │ homeLocation                 │ worksFor
         ▼                              ▼
    ┌─────────┐                  ┌──────────────┐
    │  Place  │                  │ Organization │
    └─────────┘                  └──────────────┘


┌─────────────────────────────────────────────────────────────────────────────────┐
│                            SERVICE USER ROLE PATTERN                            │
│               (KYB의 EmployeeRole, Shareholder 패턴과 일관됨)                       │
└─────────────────────────────────────────────────────────────────────────────────┘

  BlockchainService ──user──► ServiceUserRole ──user──► Person
                                       │
                                       │ userId, registrationDate
                                       │ kycStatus, kycLevel
                                       │ personalIdentificationNumber
                                       ▼

┌─────────────────────────────────────────────────────────────────────────────────┐
│                             clair:ServiceUserRole                               │
│                            (rdfs:subClassOf schema:Role)                        │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─ Schema.org 표준 ────────────────────────────────────────────────────────┐  │
│  │ clair:user               # ───────────────────────────► Person            │  │
│  └────────────────────────────────────────────────────────────────────────┘   │
│  ┌─ Clair 확장 ─────────────────────────────────────────────────────────────┐  │
│  │ clair:userId                    # 서비스 내 고유 사용자 ID                   │  │
│  │ clair:registrationDate          # 가입일                                   │  │
│  │ clair:kycStatus                 # KYC 상태 (Verified, Pending, Rejected)  │  │
│  │ clair:kycLevel                  # KYC 레벨 (1, 2, 3)                       │  │
│  │ clair:personalIdentificationNumber # 주민등록번호 / SSN                     │  │
│  └────────────────────────────────────────────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────────────────────┘
┌─────────────────────────────────────────────────────────────────────────────────┐
│                RELATIONSHIP INDEX: clair:BlockchainAccount 관계                  │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│  Custodial (Service holds private key):                                         │
│    clair:issuedBy      ───────────────────► BlockchainService                   │
│    clair:allocatedTo   ───────────────────► Person                              │
│                                                                                 │
│  Non-custodial (User holds private key):                                        │
│    clair:controlledBy  ───────────────────► Person                              │
│    clair:registeredAt  ───────────────────► BlockchainService (optional)        │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘


┌─────────────────────────────────────────────────────────────────────────────────┐
│                                 clair:IPAddress                                 │
│                           (extends schema:Intangible)                           │
├─────────────────────────────────────────────────────────────────────────────────┤
│  clair:ipAddress          # IP 주소 (192.168.1.100)                              │
│  clair:ipLocation         # IP 위치 ─────────────────────► PostalAddress         │
│  clair:networkAddress     # 네트워크 주소                                           │
│  clair:ipClass            # IP 클래스 (A, B, C)                                   │
│  clair:belongsTo          # ─────────────────────────────► IPNetworkAddress     │
│  clair:connectedFrom      # IP 연결 위치 ────────────────► City, State            │
└─────────────────────────────────────────────────────────────────────────────────┘
                                        │
                                        │ belongsTo
                                        ▼
┌─────────────────────────────────────────────────────────────────────────────────┐
│                             clair:IPNetworkAddress                              │
│                        (extends schema:StructuredValue)                         │
├─────────────────────────────────────────────────────────────────────────────────┤
│  clair:networkAddress     # 네트워크 주소 (192.168.1.0)                             │
│  clair:ipClass            # IP 클래스 (A, B, C)                                   │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 2. 속성 요약

### 저장 패턴별 분류

| 저장 위치 | 속성 | 설명 |
|----------|------|------|
| **Entity Index** | 필수 3개 + 선택 15개+ | 표준 정의된 필드 |
| **Relationship Index** | 예외 필드 | 소스별 특수 필드, 추후 확장 |

### 필수 속성 (Required)

| 속성 | Type | 설명 | 예시 |
|------|------|------|------|
| `identifier` | URI | Entity ID | `https://clairx.ai/Person/hong_001` |
| `rdf:type` | URI | 타입 | `https://schema.org/Person` |
| `schema:name` | String | 이름 | "홍길동" |

### 선택 속성 (Optional) - Entity Index

> 📋 소스에서 제공하는 필드만 저장. 제공하지 않으면 비어있음.

#### 기본 정보 (리터럴)

| 속성 | Type | 설명 | 예시 |
|------|------|------|------|
| `schema:gender` | String | 성별 | "Male", "Female" |
| `schema:birthDate` | Date | 생년월일 | "1990-05-15" |
| `schema:nationality` | String | 국적 | "KR" |
| `schema:telephone` | String | 전화번호 | "+82-10-1234-5678" |
| `schema:email` | String | 이메일 | "kimms@example.com" |
| `schema:jobTitle` | String | 직업 | "Software Engineer" |
| `schema:occupationalCategory` | String | 직업분류 코드 | "2512" (KSCO) |

#### 주소 정보 (🆕 상세 + 지역)

| 속성 | Type | 설명 | 예시 |
|------|------|------|------|
| `schema:address.streetAddress` | String | 상세 주소 | "테헤란로 521" |
| `schema:address.addressLocality` | String | 구/군 | "강남구" |
| `schema:address.addressRegion` | String | 시/도 | "서울특별시" |
| `schema:address.postalCode` | String | 우편번호 | "06164" |
| `schema:address.addressCountry` | String | 국가 | "KR" |
| `schema:homeLocation` | Place | 거주 지역 (연결용) | Place/seoul |

> **schema:address vs schema:homeLocation**
> - `address`: 상세 주소 (KYC 실무용, 우편 배달 가능한 주소)
> - `homeLocation`: 지역 연결 (KYB 통합 검색, Place Entity 참조)

#### Entity 연결

| 속성 | Type | 설명 | 예시 |
|------|------|------|------|
| `schema:worksFor` | Organization | 직장 | Organization/.korea/1248100998 |

> **Note**: 서비스 소속 관계는 `ServiceUserRole` 패턴을 통해 표현합니다.
> - 기존: `Person -[memberOf]-> Service` (deprecated)
> - 신규: `Service -[user]-> ServiceUserRole -[user]-> Person`

### 소스별 필드 커버리지

> 📋 **다양한 데이터 소스에서 제공하는 필드가 다릅니다.**
> 모든 필드는 Entity에 저장하되, 소스에서 제공하지 않으면 비어있습니다.

| 필드 | 거래소 KYC | 공공데이터 | 내부DB |
|------|-----------|----------|--------|
| **필수 (Required)** | | | |
| identifier | ✅ | ✅ | ✅ |
| rdf:type | ✅ | ✅ | ✅ |
| schema:name | ✅ | ✅ | ✅ |
| **선택 (Optional)** | | | |
| schema:gender | ✅ | ❌ | ❌ |
| schema:birthDate | ✅ | ❌ | ❌ |
| schema:nationality | ✅ | ❌ | ❌ |
| schema:telephone | ✅ | ❌ | ❌ |
| schema:email | ✅ | ❌ | ❌ |
| schema:address.* | ✅ | ✅ | ❌ |
| schema:homeLocation | ✅ | ✅ | ❌ |
| schema:worksFor | ❌ | ✅ | ❌ |
| **ServiceUserRole** | ✅ | ❌ | ✅ |
| BlockchainAccount | ✅ | ❌ | ✅ |

### Relationship Index 사용 시점 (예외)

> ⚠️ **기본 원칙**: 표준 정의된 필드는 모두 Entity에 저장
> **Relationship Index**: 아래와 같은 예외 상황에서만 사용

| 상황 | 예시 | Relationship Index 사용 |
|------|------|------------------------|
| 소스별 특수 필드 | 특정 거래소만 제공하는 VIP 등급 | ✅ |
| 추후 추가되는 필드 | 새 규제로 인한 추가 정보 | ✅ |
| 다대다 관계 | Person ↔ 여러 BlockchainAccount | ✅ |
| 표준 정의 필드 | gender, birthDate, address 등 | ❌ Entity에 저장 |

### ServiceUserRole (서비스 사용자 역할)

> KYB의 `EmployeeRole`, `Shareholder` 패턴과 일관된 Role Pattern

**패턴**: `BlockchainService -[user]-> ServiceUserRole -[user]-> Person`

| 속성 | Type | 설명 | 예시 |
|------|------|------|------|
| `clair:user` | Person | 연결된 사용자 | Person/hong_001 |
| `clair:userId` | String | 서비스 내 고유 ID | "U123456789" |
| `clair:registrationDate` | Date | 가입일 | "2021-03-15" |
| `clair:kycStatus` | String | KYC 상태 | "Verified", "Pending", "Rejected" |
| `clair:kycLevel` | Integer | KYC 레벨 | 1, 2, 3 |
| `clair:personalIdentificationNumber` | String | 주민등록번호/SSN | "900315-*******" |

> **장점**:
> - 한 사람이 여러 서비스에 가입한 경우 각각의 KYC 상태/레벨 관리 가능
> - 서비스별 userId, registrationDate 등 독립적 관리
> - KYB의 임원(EmployeeRole), 주주(Shareholder) 패턴과 일관성 유지

### FrAML Extension: BlockchainAccount 관계

> ⚠️ **FrAML 전용**: 이 관계들은 FrAML 도메인에서만 사용됩니다.
> 다른 도메인에서 Person을 사용할 경우, 해당 도메인의 vocabulary를 참조하세요.

| 속성 | 대상 | 설명 |
|------|------|------|
| `clair:allocatedTo` | Person | Custodial 할당 (서비스가 PK 보관) |
| `clair:controlledBy` | Person | Non-custodial 제어 (사용자가 PK 보관) |
| `clair:issuedBy` | BlockchainService | 서비스가 생성 |
| `clair:registeredAt` | BlockchainService | 서비스에 등록 (출금용) |

> **중요**: Person은 BlockchainAccount와 **역방향 관계**로 연결됩니다.
> - `BlockchainAccount → clair:allocatedTo → Person` (Custodial)
> - `BlockchainAccount → clair:controlledBy → Person` (Non-custodial)

### FrAML Extension: IP 추적

| 클래스 | 속성 | Type | 설명 |
|--------|------|------|------|
| IPAddress | `clair:ipAddress` | String | IP 주소 (192.168.1.100) |
| IPAddress | `clair:ipLocation` | PostalAddress | IP 위치 |
| IPAddress | `clair:networkAddress` | String | 네트워크 주소 |
| IPAddress | `clair:ipClass` | String | IP 클래스 (A, B, C) |
| IPAddress | `clair:belongsTo` | IPNetworkAddress | 네트워크 소속 |
| IPAddress | `clair:connectedFrom` | Place | IP 연결 위치 |
| IPNetworkAddress | `clair:networkAddress` | String | 네트워크 주소 (192.168.1.0) |
| IPNetworkAddress | `clair:ipClass` | String | IP 클래스 (A, B, C) |

---

## 3. 데이터 예시

### Entity Index: Person (필수 + 선택)

```json
{
  "entity_id": "https://clairx.ai/Person/hong_001",
  "entity_type": "https://schema.org/Person",
  "graph": "https://clairx.ai/graph/kyc/korea",
  "predicates": [
    // 필수 (Required)
    { "name": "identifier", "value_keyword": "https://clairx.ai/Person/hong_001" },
    { "name": "rdf:type", "value_uri": "https://schema.org/Person" },
    { "name": "schema:name", "value_keyword": "홍길동", "value_string": "홍길동" },

    // 선택 (Optional) - 소스에서 제공하는 것만
    { "name": "schema:gender", "value_keyword": "Male" },
    { "name": "schema:birthDate", "value_date": "1990-03-15" },
    { "name": "schema:nationality", "value_keyword": "KR" },
    { "name": "schema:telephone", "value_keyword": "+82-10-1234-5678" },
    { "name": "schema:email", "value_keyword": "hong@naver.com" },
    { "name": "schema:jobTitle", "value_keyword": "소프트웨어 엔지니어" },
    { "name": "schema:occupationalCategory", "value_keyword": "2512" },

    // 🆕 주소 (상세 + 지역)
    { "name": "schema:address.streetAddress", "value_keyword": "테헤란로 521" },
    { "name": "schema:address.addressLocality", "value_keyword": "강남구" },
    { "name": "schema:address.addressRegion", "value_keyword": "서울특별시" },
    { "name": "schema:address.postalCode", "value_keyword": "06164" },
    { "name": "schema:homeLocation", "value_uri": "https://clairx.ai/Place/seoul" }
  ]
}
```

### Entity Index: ServiceUserRole (서비스 사용자 연결)

> KYB의 EmployeeRole 패턴과 동일: `Service -[user]-> ServiceUserRole -[user]-> Person`

```json
{
  "entity_id": "https://clairx.ai/ServiceUserRole/upbit/hong_001",
  "entity_type": "https://clairx.ai/ontology#ServiceUserRole",
  "graph": "https://clairx.ai/graph/kyc/korea",
  "predicates": [
    { "name": "identifier", "value_keyword": "https://clairx.ai/ServiceUserRole/upbit/hong_001" },
    { "name": "rdf:type", "value_uri": "https://clairx.ai/ontology#ServiceUserRole" },

    // Person 연결
    { "name": "clair:user", "value_uri": "https://clairx.ai/Person/hong_001" },

    // 서비스별 사용자 정보
    { "name": "clair:userId", "value_keyword": "U123456789" },
    { "name": "clair:registrationDate", "value_date": "2021-03-15" },
    { "name": "clair:kycStatus", "value_keyword": "Verified" },
    { "name": "clair:kycLevel", "value_integer": 3 },
    { "name": "clair:personalIdentificationNumber", "value_keyword": "900315-*******" }
  ]
}
```

> **Service에서의 연결**: `BlockchainService -[clair:user]-> ServiceUserRole`

### Relationship Index: 예외 필드 (필요 시)

> ⚠️ 표준 정의 필드는 Entity에 저장. Relationship Index는 예외적인 경우만 사용.

```json
// 예시: 소스별 특수 필드 (VIP 등급 - 특정 거래소만 제공)
[
  {
    "subject": "https://clairx.ai/Person/hong_001",
    "predicate": "clair:vipLevel",
    "object_literal": "Gold",
    "source": "upbit"
  }
]

// 예시: 추후 규제로 추가된 필드
[
  {
    "subject": "https://clairx.ai/Person/hong_001",
    "predicate": "clair:travelRuleId",
    "object_literal": "TR-2026-001",
    "source": "regulation"
  }
]
```

### Person 속성 참조 (한국 vs 미국)

| 속성 | 한국 예시 | 미국 예시 |
|------|----------|----------|
| **schema:name** | `홍길동` | `John Smith` |
| **schema:gender** | `Male` | `Male` |
| **schema:birthDate** | `1990-03-15` | `1985-07-22` |
| **schema:nationality** | `KR` | `US` |
| **schema:telephone** | `+82-10-1234-5678` | `+1-415-555-0123` |
| **schema:email** | `hong@naver.com` | `john@gmail.com` |
| **schema:address.streetAddress** | `테헤란로 521` | `123 Main St` |
| **schema:address.addressLocality** | `강남구` | `San Francisco` |
| **schema:address.addressRegion** | `서울특별시` | `California` |
| **schema:address.postalCode** | `06164` | `94105` |
| **schema:homeLocation** | `Place/seoul` | `Place/california` |
| **schema:worksFor** | `Organization/.korea/1248100998` | `Organization/.us/0000320193` |

### ServiceUserRole 속성 참조 (한국 vs 미국)

| 속성 | 한국 예시 | 미국 예시 |
|------|----------|----------|
| **clair:user** | `Person/hong_001` | `Person/john_smith_001` |
| **clair:userId** | `U123456789` | `USR-98765432` |
| **clair:registrationDate** | `2021-03-15` | `2020-11-20` |
| **clair:kycStatus** | `Verified` | `Verified` |
| **clair:kycLevel** | `3` | `2` |
| **clair:personalIdentificationNumber** | `900315-*******` | `***-**-6789` |

### IPAddress

| 속성 | 한국 예시 | 미국 예시 |
|------|----------|----------|
| **clair:ipAddress** | `211.234.56.78` | `172.16.254.1` |
| **clair:ipLocation** | `Seoul, KR` | `San Francisco, US` |
| **clair:networkAddress** | `211.234.56.0` | `172.16.254.0` |
| **clair:ipClass** | `C` | `B` |
| **clair:belongsTo** | `IPNetworkAddress/211.234.56.0` | `IPNetworkAddress/172.16.254.0` |

### BlockchainAccount 관계 (Custodial vs Non-custodial)

**Custodial (업비트 내부 지갑):**

| 속성 | 값 | 설명 |
|------|-----|------|
| **clair:accountAddress** | `0x123...` | 계좌 주소 |
| **clair:issuedBy** | `Upbit` | 업비트가 생성 |
| **clair:allocatedTo** | `홍길동` | 홍길동에게 할당 (업비트가 PK 보관) |

**Non-custodial (외부 등록 지갑):**

| 속성 | 값 | 설명 |
|------|-----|------|
| **clair:accountAddress** | `0xabc...` | 계좌 주소 |
| **clair:controlledBy** | `홍길동` | 홍길동이 PK 소유 |
| **clair:registeredAt** | `Upbit` | 업비트에 출금용 등록 |

---

## 4. 사용 시나리오

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│  시나리오 1: Custodial 계좌 추적                                                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│    BlockchainAccount ──allocatedTo──► Person ──► Transaction                    │
│    (0x123... - 업비트)                (홍길동)                                      │
│         ▲                                                                       │
│         │ issuedBy                                                              │
│    BlockchainService (Upbit)                                                    │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│  시나리오 2: Non-custodial 계좌 등록                                                 │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│    BlockchainAccount ──controlledBy──► Person                                   │
│    (0xabc... - 외부)                  (홍길동)                                     │
│         │                                                                       │
│         │ registeredAt                                                          │
│         ▼                                                                       │
│    BlockchainService (Upbit - 출금용)                                             │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│  시나리오 3: 지역 기반 통합 검색 (KYC + KYB)                                           │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│    Person ──homeLocation──┐                                                     │
│    (고객)                  │                                                     │
│                            ├──► Place/seoul ◄──┬── Organization                 │
│    Organization ──location─┘    (서울)          │   (기업)                        │
│    (기업)                                        │                               │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────────┐
│  시나리오 4: IP 네트워크 그룹 분석                                                     │
├─────────────────────────────────────────────────────────────────────────────────┤
│                                                                                 │
│    IPAddress (192.168.1.100) ──belongsTo──┐                                     │
│    IPAddress (192.168.1.101) ──belongsTo──┼──► IPNetworkAddress (192.168.1.0)   │
│    IPAddress (192.168.1.102) ──belongsTo──┘                                     │
│                                                                                 │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. Entity ID 체계

### Person ID

```
https://clairx.ai/Person/{identifier}
```

**예시:**
- `https://clairx.ai/Person/kim_minsu_001`
- `https://clairx.ai/Person/hong_gildong_002`

### ServiceUserRole ID

```
https://clairx.ai/ServiceUserRole/{serviceName}/{person_identifier}
```

**예시:**
- `https://clairx.ai/ServiceUserRole/upbit/hong_001`
- `https://clairx.ai/ServiceUserRole/coinbase/john_smith_001`

### Service ID

```
https://clairx.ai/Service/{serviceName}
```

**예시:**
- `https://clairx.ai/Service/upbit`
- `https://clairx.ai/Service/coinbase`

### Place ID

```
https://clairx.ai/Place/{locationIdentifier}
```

**예시:**
- `https://clairx.ai/Place/seoul`
- `https://clairx.ai/Place/california`

---

## 6. 쿼리 패턴

### 변수 바인딩 원칙

- **같은 변수 사용** = 같은 값이어야 함 (equality constraint)
- **다른 변수 사용** = 다른 값도 허용

### 내부자 거래 (같은 서비스 사용자 간)

```json
{
  "where": [
    // ServiceUserRole 패턴: Service -[user]-> Role -[user]-> Person
    {"subject": "?service", "predicate": "clair:user", "object": "?role1"},
    {"subject": "?role1", "predicate": "clair:user", "object": "?user1"},
    {"subject": "?service", "predicate": "clair:user", "object": "?role2"},
    {"subject": "?role2", "predicate": "clair:user", "object": "?user2"},
    // BlockchainAccount 연결
    {"subject": "?account1", "predicate": "clair:allocatedTo", "object": "?user1"},
    {"subject": "?account2", "predicate": "clair:allocatedTo", "object": "?user2"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account1"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?account2"}
  ]
}
```

### 자전거래 (sender = recipient)

```json
{
  "where": [
    {"subject": "?account", "predicate": "clair:allocatedTo", "object": "?user"},
    {"subject": "?transfer", "predicate": "sender.sameAs", "object": "?account"},
    {"subject": "?transfer", "predicate": "recipient.sameAs", "object": "?account"}
  ]
}
```

---

## 7. TTL 정의

### Person (Schema.org 사용)

```turtle
@prefix schema: <https://schema.org/> .
@prefix clair: <https://clairx.ai/ontology#> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .

# Person은 Schema.org 표준 사용 (별도 정의 불필요)

# 예시 인스턴스
:person_hong a schema:Person ;
    schema:name "홍길동" ;
    schema:gender "Male" ;
    schema:birthDate "1990-03-15"^^xsd:date ;
    schema:nationality "KR" ;
    schema:telephone "+82-10-1234-5678" ;
    schema:email "hong@naver.com" ;
    schema:homeLocation :place_seoul ;
    schema:worksFor :org_samsung ;
    schema:jobTitle "소프트웨어 엔지니어" ;
    schema:occupationalCategory "2512" .  # KSCO
```

### ServiceUserRole (Clair 확장)

```turtle
# ServiceUserRole 클래스 정의
clair:ServiceUserRole a rdfs:Class ;
    rdfs:label "Service User Role" ;
    rdfs:comment "Role class representing a user's membership in a blockchain service, including KYC status" ;
    rdfs:subClassOf schema:Role ;
    schema:isPartOf <https://clairx.ai> .

# 속성 정의 (Schema.org Role Pattern: 양쪽 속성명 동일)
clair:user a rdf:Property ;
    rdfs:label "user" ;
    rdfs:comment "Links Service to ServiceUserRole, or ServiceUserRole to Person. Same property name on both sides following Schema.org Role Pattern." ;
    schema:domainIncludes clair:BlockchainService, clair:CexService, clair:ServiceUserRole ;
    schema:rangeIncludes clair:ServiceUserRole, schema:Person .

clair:userId a rdf:Property ;
    rdfs:label "user ID" ;
    rdfs:comment "Service-specific user identifier" ;
    schema:domainIncludes clair:ServiceUserRole ;
    schema:rangeIncludes xsd:string .

clair:registrationDate a rdf:Property ;
    rdfs:label "registration date" ;
    rdfs:comment "Date when user registered with the service" ;
    schema:domainIncludes clair:ServiceUserRole ;
    schema:rangeIncludes xsd:date .

clair:kycStatus a rdf:Property ;
    rdfs:label "KYC status" ;
    rdfs:comment "KYC verification status (Verified, Pending, Rejected)" ;
    schema:domainIncludes clair:ServiceUserRole ;
    schema:rangeIncludes xsd:string .

clair:kycLevel a rdf:Property ;
    rdfs:label "KYC level" ;
    rdfs:comment "KYC verification level (1, 2, 3)" ;
    schema:domainIncludes clair:ServiceUserRole ;
    schema:rangeIncludes xsd:integer .

clair:personalIdentificationNumber a rdf:Property ;
    rdfs:label "personal identification number" ;
    rdfs:comment "National ID number (주민등록번호, SSN, etc.)" ;
    schema:domainIncludes clair:ServiceUserRole ;
    schema:rangeIncludes xsd:string .

# 예시 인스턴스
:service_upbit a clair:BlockchainService ;
    schema:name "Upbit" ;
    clair:user :user_role_hong_upbit .

:user_role_hong_upbit a clair:ServiceUserRole ;
    clair:user :person_hong ;
    clair:userId "U123456789" ;
    clair:registrationDate "2021-03-15"^^xsd:date ;
    clair:kycStatus "Verified" ;
    clair:kycLevel 3 ;
    clair:personalIdentificationNumber "900315-*******" .
```

### IPAddress / IPNetworkAddress (Clair 확장)

```turtle
clair:IPAddress a rdfs:Class ;
    rdfs:label "IP Address" ;
    rdfs:comment "Individual IP address for tracking user connections" ;
    rdfs:subClassOf schema:Intangible ;
    schema:isPartOf <https://clairx.ai> .

clair:IPNetworkAddress a rdfs:Class ;
    rdfs:label "IP Network Address" ;
    rdfs:comment "Network address for grouping related IPs" ;
    rdfs:subClassOf schema:StructuredValue ;
    schema:isPartOf <https://clairx.ai> .

clair:ipAddress a rdf:Property ;
    rdfs:label "IP Address" ;
    schema:domainIncludes clair:IPAddress ;
    schema:rangeIncludes xsd:string .

clair:belongsTo a rdf:Property ;
    rdfs:label "belongs to" ;
    schema:domainIncludes clair:IPAddress ;
    schema:rangeIncludes clair:IPNetworkAddress .
```

---

## Related Documentation

### 파이프라인 & EntityConfig
- [EntityConfig 정책](../../../data-pipeline/auto-pipeline.md) - 필드 저장 위치 정책 (Entity vs Relationship)
- [n8n 파이프라인](../../../data-pipeline/n8n-pipelines.md) - Person_KYC_Load 워크플로우

### 온톨로지
- [FrAML 온톨로지 전체](../framl-schema-vocabulary.md) - 전체 도메인 개요
- [KYB Schema](kyb.md) - 기업 실사 도메인
- [Place Schema](place.md) - 지역 기반 엔티티
- [Blockchain Entity](blockchain-entity.md) - BlockchainAccount 상세
- [Blockchain Action](blockchain-action.md) - 자금 흐름 추적
- [Risk Intelligence](risk-intelligence.md) - EntityTag 적용
- [설계 철학](../ontology-design-philosophy.md) - Schema.org 재사용 원칙

---

*마지막 업데이트: 2026-01-19*
