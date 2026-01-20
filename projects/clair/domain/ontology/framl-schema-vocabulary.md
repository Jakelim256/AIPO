---
title: CLAIR FrAML 온톨로지 (RDFS 기반)
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/framl"
  - "domain/ontology"
  - "standard/rdfs"
triggers:
  - "FrAML Ontology"
  - "RDFS 온톨로지"
  - "온톨로지 설계"
  - "Type Hierarchy"
  - "Property Definitions"
related:
  - "ontology.md"
  - "schemas/kyc.md"
  - "schemas/kyb.md"
  - "schemas/place.md"
  - "schemas/blockchain-entity.md"
  - "schemas/blockchain-action.md"
  - "schemas/risk-intelligence.md"
  - "ontology-model.md"
  - "../../business/business.md"
---

# CLAIR FrAML 온톨로지 (RDFS 기반)

블록체인 FrAML(Fraud & AML) 조사를 위한 RDFS 기반 경량 온톨로지

> "엔티티가 무엇이고, 어떻게 연결되며, 왜 위험한지를 RDF 트리플로 표현한다"

## TL;DR

- **접근 방식**: RDFS + Schema.org 부분 재사용
- **설계 철학**: 경량화 (Lightweight), 쿼리 중심
- **핵심 도메인**: Entity & Identity (KYC/KYB), Action & Flow, Risk Intelligence
- **핵심 요소**: 40+ 타입, 60+ 속성, 5개 쿼리 패턴
- **재사용률**: 75% schema.org, 25% custom (국제화 적용)
- **Place 계층**: Country → State → City → Town → Street (5 Levels)
- **가치**: Multi-hop 관계 탐색을 통한 숨겨진 연결 발견

⏱️ 읽기 시간: ~15분

---

## 1. 설계 기반

> **⚠️ 상세한 설계 철학은 📖 [Ontology Design Philosophy](./ontology-design-philosophy.md) 참조**
>
> 이 섹션은 FrAML 온톨로지의 설계 선택을 요약합니다.

### 1.1 FrAML 온톨로지의 설계 선택

#### RDFS 기반
- ✅ 경량화: OWL 복잡도 불필요
- ✅ 쿼리 최적화: Elasticsearch 구현 가능
- ✅ 실용성: FrAML 조사에 충분한 표현력

📖 **상세**: [왜 RDFS인가?](./ontology-design-philosophy.md#1-왜-rdfs인가)

#### Schema.org 재사용 전략
- **원칙**: "있으면 쓰고, 없으면 만든다"
- **재사용률**: 40% schema.org, 60% custom
- **재사용 예**: Person, Organization, Place, name, location
- **Custom 예**: BlockchainAccount, TransferAction, EntityTag

📖 **상세**: [Schema.org 재사용 전략](./ontology-design-philosophy.md#2-schemaorg-재사용-전략)

#### RDF Triple 기반
- **구조**: Subject-Predicate-Object
- **예시**: `ba:ethereum:0xABC clair:hasOwner user:hong`
- **장점**: 단순성, 그래프 탐색, SPARQL 쿼리

📖 **상세**: [RDF Triple 기반 설계](./ontology-design-philosophy.md#3-rdf-triple-기반-설계)

### 1.2 FrAML 특화 적용

**FrAML 도메인 특성**:
- 블록체인 트랜잭션 추적 (온체인)
- KYC/KYB 연결 (오프체인)
- 위험도 평가 (N-hop 전파)

**설계 결정**:
- Domain 1-3 구조: Entity & Identity, Action & Flow, Risk Intelligence
- Multi-hop 쿼리 패턴: 1-hop ~ N-hop
- Elasticsearch 기반 구현: Triple Store 대신

---

## 2. 도메인 모델 개요

> ⭐ **이 섹션은 FrAML 도메인 간 관계의 정본(正本)입니다.**
>
> 개별 스키마 파일(kyc.md, kyb.md 등)은 **Entity 속성 상세**를 다루고,
> 도메인 간 **관계(Relationships)**는 이 섹션에서 정의합니다.

FrAML 온톨로지는 **3개 핵심 도메인**으로 구성됩니다:

### 2.1 Domain 1: Entity & Identity (엔티티와 신원)

**목적**: 블록체인 주소, 사용자, 조직, UBO 간의 소유 관계 표현

**핵심 타입**:
- `clair:BlockchainAccount`: 블록체인 주소 (온체인)
- `schema:Person`: KYC 인증 고객 / UBO (최종 수익자)
- `schema:Corporation`: 법인
- `schema:Place`: 위치 (KYC-KYB 브릿지)
- `clair:ShareholderRole`: 주주 정보 (Role 패턴)
- `clair:ServiceUserRole`: 서비스 사용자 정보 (Role 패턴)

**핵심 관계**:
```
BlockchainAccount -[allocatedTo/controlledBy]-> Person
BlockchainService -[hasUser]-> ServiceUserRole -[user]-> Person
Person -[homeLocation]-> Place
Corporation -[location]-> Place
Corporation -[hasShareholder]-> ShareholderRole
```

**비즈니스 가치**:
- 온체인 주소 → 오프체인 실명 연결
- 고객 주소 = 법인 본점 → 관계 추정
- UBO 추적으로 최종 책임자 식별

### 2.2 Domain 2: Action & Flow (행위와 흐름)

**목적**: 블록체인 거래와 자금 흐름 추적

**핵심 타입**:
- `clair:TransferAction`: 토큰 전송
- `clair:BridgeAction`: 크로스체인 브릿지
- `clair:TradeAction`: DEX 거래
- `clair:MixingAction`: 믹서 사용

**핵심 관계**:
```
TransferAction -[sender]-> BlockchainAccount
TransferAction -[recipient]-> BlockchainAccount
TransferAction -[sentAmount]-> Amount
```

**비즈니스 가치**:
- 자금 추적 (A → B → C)
- 믹서 사용 탐지
- 크로스체인 추적

### 2.3 Domain 3: Risk Intelligence (위험 정보)

**목적**: 위험도 태그와 제재 대상 식별

**핵심 타입**:
- `clair:EntityTag`: 위험 태그
- 태그 값: Sanctioned, Mixer, PEP, Scam, Gambling 등

**핵심 메커니즘**:
- N-hop 위험도 전파
- 태그 신뢰도 점수 (0.0 ~ 1.0)
- 출처 추적 (OFAC, Chainalysis 등)

**비즈니스 가치**:
- 제재 대상 자동 탐지
- 간접 노출 평가 (2-hop, 3-hop)
- 위험도 점수 계산

### 2.4 전체 관계 다이어그램

```
┌─────────────────────────────────────────────────────────────────────────┐
│                        FrAML Cross-Domain Relationships                 │
└─────────────────────────────────────────────────────────────────────────┘

                              ┌─────────────┐
                              │   Place     │
                              │  (Shared)   │
                              └──────┬──────┘
                                     │
                    ┌────────────────┼────────────────┐
                    │ homeLocation   │ location       │
                    ▼                │                ▼
             ┌──────────┐            │         ┌──────────────┐
             │  Person  │◄───────────┘         │ Corporation  │
             │  (KYC)   │                      │    (KYB)     │
             └────┬─────┘                      └──────┬───────┘
                  │ ▲                                 │
                  │ │ user                            │
                  │ │                                 │
                  │ ┌──────────────────┐              │
                  │ │ ServiceUserRole  │              │
                  │ └────────┬─────────┘              │
                  │          │ hasUser                │
                  │          │                        │
                  │ worksFor │────────────────────────┘
                  │          ▼
    ┌─────────────┼────────────────────┐
    │ allocatedTo │ controlledBy       │
    ▼             ▼                    │
┌───────────────────────────────┬──────┴──────┐
│     BlockchainAccount         │ Blockchain  │
│   (Blockchain Entity)         │   Service   │
└────────────────────┬──────────┴─────────────┘
                     │
                     │ entityTag
                     ▼
              ┌─────────────┐
              │  EntityTag  │
              │   (Risk)    │
              └─────────────┘
```

**관계 요약:**

| From | Relationship | To | 도메인 |
|------|--------------|-----|--------|
| BlockchainAccount | allocatedTo | Person | Entity → KYC |
| BlockchainAccount | controlledBy | Person | Entity → KYC |
| BlockchainService | hasUser | ServiceUserRole | Service → KYC |
| ServiceUserRole | user | Person | KYC 내부 |
| Person | homeLocation | Place | KYC → Shared |
| Person | worksFor | Corporation | KYC → KYB |
| Corporation | location | Place | KYB → Shared |
| Corporation | hasShareholder | Shareholder | KYB 내부 |
| BlockchainAccount | entityTag | EntityTag | Entity → Risk |
| TransferAction | sender/recipient | BlockchainAccount | Action → Entity |

---

## 3. KYC Domain (Know Your Customer)

> 📖 **상세 문서**: [schemas/kyc.md](schemas/kyc.md)

고객 신원 확인을 위한 엔티티와 속성 정의

- **핵심 Entity**: `schema:Person` (Schema.org 표준)
- **서비스 연결**: BlockchainService → ServiceUserRole → Person (Role 패턴)
- **블록체인 연결**: BlockchainAccount → Person (역방향 관계)
- **IP 추적**: `clair:IPAddress`, `clair:IPNetworkAddress`
- **Schema.org 재사용률**: 46% (11개 속성)

**핵심 관계**:
```
BlockchainService -[hasUser]-> ServiceUserRole -[user]-> Person
BlockchainAccount -[allocatedTo]-> Person    (Custodial)
BlockchainAccount -[controlledBy]-> Person   (Non-custodial)
Person -[homeLocation]-> Place
Person -[worksFor]-> Organization
```

---

## 4. KYB Domain (Know Your Business)

> 📖 **상세 문서**: [schemas/kyb.md](schemas/kyb.md)

기업 실사를 위한 엔티티와 속성 정의

- **핵심 Entity**: `schema:Corporation`, `schema:EmployeeRole`, `clair:Shareholder`
- **Schema.org 재사용률**: 69% (24개 속성)
- **국제화**: MIC 코드(ISO 10383), ISIC Rev.4, SEC CIK/DART 지원

**핵심 관계**:
```
Corporation -[employee]-> EmployeeRole -[employee]-> Person
Corporation -[hasShareholder]-> Shareholder
Corporation -[location]-> Place
```

---

## 5. Shared Domain (Place & PostalAddress)

> 📖 **상세 문서**: [schemas/place.md](schemas/place.md)

KYC와 KYB를 연결하는 지역 기반 엔티티

- **계층**: 5 Levels (Country → State → City → Town → Street)
- **Schema.org 재사용**: Country, State, City, PostalAddress
- **Clair 확장**: Town, Street, addressSubLocality

**Place 계층**:
```
Country → State → City → Town → Street
                              (clair 확장)
```

---

## 6. 블록체인 엔티티

> 📖 **상세 문서**: [schemas/blockchain-entity.md](schemas/blockchain-entity.md)

블록체인 계정, 네트워크, 자산, 서비스 스키마

- **핵심 타입**: BlockchainAccount, BlockchainNetwork, DigitalAsset, BlockchainService
- **상위 클래스**: `clair:BlockchainProduct` (schema:Service 확장)
- **멀티체인**: Ethereum, Bitcoin, Tron, Solana 지원

**타입 계층**:
```
clair:BlockchainProduct
├── BlockchainAccount (EOA, CA)
├── BlockchainNetwork
├── DigitalAsset (NativeToken, FungibleToken)
└── BlockchainService (CexService, BridgeProtocol, DexProtocol)
```

---

## 7. 블록체인 액션

> 📖 **상세 문서**: [schemas/blockchain-action.md](schemas/blockchain-action.md)

블록체인 트랜잭션 및 자금 흐름 추적

- **상위 클래스**: `schema:Action`
- **핵심 타입**: TransferAction, TradeAction, BridgeAction
- **자금 추적**: sender → recipient, sentAmount, receivedAmount

**타입 계층**:
```
clair:BlockchainAction
├── DigitalAssetMovement (Transfer, Trade, Bridge)
├── SmartContractInteraction (Swap, Stake, Vote)
└── BlockchainMessage (OP_RETURN, Memo)
```

---

## 8. Risk Intelligence 모델

> 📖 **상세 문서**: [schemas/risk-intelligence.md](schemas/risk-intelligence.md)

위험도 태그 및 AML 분류

- **핵심 Entity**: `clair:EntityTag`
- **위험도 범위**: 0.0 ~ 1.0 (신뢰도 기반)
- **N-hop 전파**: 거리 감쇠 적용

**태그 값 예시**:
| 태그 | 위험도 | 설명 |
|------|--------|------|
| Sanctioned | 1.0 | OFAC/UN 제재 대상 |
| Mixer | 0.8 | Tornado Cash 등 |
| Exchange | 0.2 | 중앙화 거래소 |

---

## 9. 쿼리 패턴

### 9.1 패턴 정의

**쿼리 패턴** = 비즈니스 질문에 답하기 위한 속성 탐색 경로

### 9.2 패턴 1: 직접 연결 (1-hop)

**질문**: "이 주소를 누가 소유하는가?"

```turtle
?account clair:accountAddress "0xABC...DEF" ;
         clair:allocatedTo ?user .
?user schema:name ?userName .
```

**Property Path**: `BlockchainAccount → Person`

**사용 사례**: KYC 고객 조회, 주소 소유자 확인

### 9.3 패턴 2: 신원 브릿지 (2-hop)

**질문**: "이 사용자와 같은 위치에 있는 회사는?"

```turtle
?account clair:allocatedTo ?user .
?user schema:homeLocation ?place .
?company schema:location ?place .
```

**Property Path**: `BlockchainAccount → Person → Place ← Organization`

**사용 사례**: 지역 기반 위험 분석, 동일 지역 법인 탐색

### 9.4 패턴 3: 기업 구조 (3-hop)

**질문**: "이 주소와 연결된 회사의 주요 주주는 누구인가?"

```turtle
?account clair:allocatedTo ?user .
?user schema:homeLocation ?place .
?company schema:location ?place .
?company clair:hasShareholder ?shareholder .
?shareholder schema:name ?shareholderName ;
             clair:ownershipPercentage ?ratio .
FILTER (?ratio >= 5.0)
```

**Property Path**: `BlockchainAccount → Person → Place ← Corporation ← ShareholderRole`

**사용 사례**: UBO(최종 수익자) 식별, 주주 추적

### 9.5 패턴 4: 위험도 전파 (N-hop)

**질문**: "이 주소가 제재 대상 엔티티로부터 N-hop 거리에 있는가?"

```turtle
?targetAccount clair:accountAddress "0xTARGET..." .

?transfer1 clair:sender ?targetAccount ;
           clair:recipient ?intermediate .

?transfer2 clair:sender ?intermediate ;
           clair:recipient ?sanctionedAccount .

?sanctionedAccount clair:entityTag ?tag .
?tag clair:name "Sanctioned" .
```

**Property Path**: `BlockchainAccount → TransferAction → BlockchainAccount → TransferAction → 제재 계정`

**사용 사례**: 제재 대상 간접 노출 탐지, 위험 전파 경로 분석

### 9.6 패턴 5: 내부자 거래 (조직 네트워크)

**질문**: "같은 회사 직원들이 온체인에서 서로 거래하는가?"

```turtle
?user1 schema:worksFor ?org .
?user2 schema:worksFor ?org .
?user1 clair:hasBlockchainAccount ?account1 .
?user2 clair:hasBlockchainAccount ?account2 .
?transfer clair:sender ?account1 ;
          clair:recipient ?account2 .
FILTER (?user1 != ?user2)
```

**Property Path**: `Person → Organization ← Person → BlockchainAccount → TransferAction → BlockchainAccount`

**사용 사례**: 내부자 거래 탐지, 조직 내 자금 흐름 분석

---

## 10. Elasticsearch 매핑 (구현)

### 10.1 RDFS → ES 매핑

RDFS 온톨로지는 **구현 독립적**이지만, Clair는 Elasticsearch를 사용합니다.

**매핑 전략**:
- 각 rdfs:Class → `entity_type` 필드
- 각 rdf:Property → Nested `predicates` 배열
- rdfs:range → ES 필드 타입

```json
{
  "mappings": {
    "properties": {
      "entity_type": {"type": "keyword"},
      "entity_id": {"type": "keyword"},
      "predicates": {
        "type": "nested",
        "properties": {
          "name": {"type": "keyword"},
          "value_uri": {"type": "keyword"},
          "value_keyword": {"type": "keyword"},
          "value_string": {"type": "text"},
          "value_long": {"type": "long"},
          "value_double": {"type": "double"}
        }
      }
    }
  }
}
```

### 10.2 ES 문서 예시

```json
{
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "entity_id": "ba:ethereum:0xABC...DEF",
  "predicates": [
    {"name": "clair:accountAddress", "value_keyword": "0xABC...DEF"},
    {"name": "clair:network", "value_uri": "https://clairx.ai/ethereum"},
    {"name": "clair:entityTag.name", "value_keyword": "Sanctioned"},
    {"name": "clair:entityTag.confidence", "value_double": 0.95},
    {"name": "clair:entityTag.source", "value_keyword": "OFAC"}
  ]
}
```

---

## 11. 확장 가이드

> **⚠️ 상세한 확장 가이드라인은 📖 [Ontology Design Philosophy - 확장 원칙](./ontology-design-philosophy.md#5-확장-원칙) 참조**

**FrAML 온톨로지를 확장하려면**:
1. Schema.org에 유사 개념 확인
2. ontology-design-philosophy.md의 확장 체크리스트 참조
3. clair-v1.ttl에 타입/속성 추가
4. 이 문서의 섹션 12 (어휘 레퍼런스) 업데이트

---

## 12. FrAML 어휘 레퍼런스

### 12.1 타입 인덱스 (40+ 타입)

#### KYC/KYB Domain

| 타입 | 부모 | 도메인 |
|------|------|--------|
| `schema:Corporation` | schema:Organization | KYB |
| `schema:Person` | schema:Thing | KYC/KYB |
| `schema:EmployeeRole` | schema:Role | KYB |
| `clair:ServiceUserRole` | schema:Role | KYC |
| `clair:Shareholder` | schema:Intangible | KYB |
| `clair:IPAddress` | schema:Intangible | KYC |
| `clair:IPNetworkAddress` | schema:StructuredValue | KYC |

#### Place Domain (5-Level)

| 타입 | 부모 | 도메인 |
|------|------|--------|
| `schema:Place` | schema:Thing | Shared |
| `schema:Country` | schema:AdministrativeArea | Level 1 |
| `schema:State` | schema:AdministrativeArea | Level 2 |
| `schema:City` | schema:AdministrativeArea | Level 3 |
| `clair:Town` | schema:AdministrativeArea | Level 4 |
| `clair:Street` | schema:Place | Level 5 |
| `schema:PostalAddress` | schema:ContactPoint | Address |

#### Blockchain Product Domain

| 타입 | 부모 | 도메인 |
|------|------|--------|
| `clair:BlockchainProduct` | schema:Service | 블록체인 |
| `clair:BlockchainAccount` | BlockchainProduct | 블록체인 |
| `clair:BlockchainNetwork` | BlockchainProduct | 블록체인 |
| `clair:DigitalAsset` | BlockchainProduct | 블록체인 |
| `clair:NativeToken` | DigitalAsset | 블록체인 |
| `clair:FungibleToken` | DigitalAsset, SmartContract | 블록체인 |
| `clair:BlockchainService` | BlockchainProduct | 블록체인 |
| `clair:BlockchainExchangeService` | BlockchainService | 블록체인 |
| `clair:CexService` | BlockchainExchangeService | 블록체인 |
| `clair:BlockchainProtocol` | BlockchainService | 블록체인 |
| `clair:BridgeProtocol` | BlockchainProtocol | 블록체인 |
| `clair:DexProtocol` | BlockchainProtocol, ExchangeService | 블록체인 |
| `clair:SmartContract` | schema:CreativeWork | 블록체인 |
| `clair:BlockchainProtocolDeployment` | SmartContract | 블록체인 |
| `clair:DigitalMonetaryAmount` | schema:MonetaryAmount | 블록체인 |

#### Blockchain Action Domain

| 타입 | 부모 | 도메인 |
|------|------|--------|
| `clair:BlockchainTransaction` | schema:Intangible | 액션 |
| `clair:BlockchainAction` | schema:Action | 액션 |
| `clair:DigitalAssetMovement` | BlockchainAction | 액션 |
| `clair:BlockchainTransferAction` | DigitalAssetMovement | 액션 |
| `clair:BlockchainTradeAction` | DigitalAssetMovement | 액션 |
| `clair:BlockchainBridgeDepositAction` | DigitalAssetMovement | 액션 |
| `clair:BlockchainBridgeWithdrawAction` | DigitalAssetMovement | 액션 |
| `clair:SmartContractInteraction` | BlockchainAction | 액션 |
| `clair:ContractSwapCallAction` | SmartContractInteraction | 액션 |
| `clair:ContractStakeAction` | SmartContractInteraction | 액션 |
| `clair:ContractVoteAction` | SmartContractInteraction | 액션 |
| `clair:ContractCustomCallAction` | SmartContractInteraction | 액션 |
| `clair:BlockchainMessage` | BlockchainAction | 액션 |

#### Risk Intelligence Domain

| 타입 | 부모 | 도메인 |
|------|------|--------|
| `clair:EntityTag` | schema:DefinedTerm | Risk |

### 12.2 속성 인덱스 (50+ 속성)

#### Schema.org 재사용 - KYB (국제화)

| 속성 | Domain | Range | 도메인 |
|------|--------|-------|--------|
| `schema:name` | Thing | Text | 공통 |
| `schema:legalName` | Organization | Text | KYB |
| `schema:taxID` | Organization | Text | KYB (EIN/사업자번호) |
| `schema:tickerSymbol` | Organization | Text | KYB (XKRX 005930) |
| `schema:isicV4` | Organization | Text | KYB (업종코드) |
| `schema:employee` | Organization | EmployeeRole | KYB |
| `schema:roleName` | EmployeeRole | Text | KYB (CEO, CFO) |
| `schema:employmentType` | EmployeeRole | Text | KYB (Full-time) |

#### Schema.org 재사용 - Place/Address

| 속성 | Domain | Range | 도메인 |
|------|--------|-------|--------|
| `schema:addressCountry` | PostalAddress, Place | Text | Place Level 1 |
| `schema:addressRegion` | PostalAddress, Place | Text | Place Level 2 |
| `schema:addressLocality` | PostalAddress, Place | Text | Place Level 3 |
| `schema:streetAddress` | PostalAddress | Text | Place Level 5 |
| `schema:postalCode` | PostalAddress | Text | Address |
| `schema:containedInPlace` | Place | Place | Place Hierarchy |
| `schema:homeLocation` | Person | Place | KYC |
| `schema:location` | Organization | Place | KYB |
| `schema:worksFor` | Person | Organization | KYC-KYB Bridge |

#### Clair 확장 - KYB (국제화)

| 속성 | Domain | Range | 도메인 |
|------|--------|-------|--------|
| `clair:regulatoryFilingId` | Organization | Text | KYB (DART/SEC CIK) |
| `clair:exchangeId` | Organization | Text | KYB (MIC: XKRX, XNYS) |
| `clair:fiscalYearEnd` | Organization | Integer | KYB (결산월) |
| `clair:hasShareholder` | Organization | Shareholder | KYB |
| `clair:executiveType` | EmployeeRole | Text | KYB (Officer/Director) |
| `clair:shareholderType` | Shareholder | Text | KYB (Majority/Institutional) |
| `clair:ownershipPercentage` | Shareholder | Number | KYB (지분율) |
| `clair:stockClass` | Shareholder | Text | KYB (Common/Preferred) |
| `clair:careerHistory` | Person | Text | KYB (경력) |

#### Clair 확장 - Place (5 Level)

| 속성 | Domain | Range | 도메인 |
|------|--------|-------|--------|
| `clair:addressSubLocality` ⭐ | PostalAddress, Place | Text | Place Level 4 (읍/면/동) |
| `clair:livesAt` ⭐ | Person | Street | Person → Street |
| `clair:locatedAt` ⭐ | Organization | Street | Organization → Street |
| `clair:connectedFrom` ⭐ | IPAddress | City, State | IPAddress → City |
| `clair:placeCode` | Place | Text | Place ID |
| `clair:placeLevel` | Place | Text | country/region/city/town/street |

#### Clair 확장 - 블록체인 Product

| 속성 | Domain | Range | 설명 |
|------|--------|-------|------|
| `clair:accountAddress` | BlockchainAccount | Text | 계정 주소 |
| `clair:alternativeAddress` | BlockchainAccount | Text | 대체 주소 |
| `clair:accountType` | BlockchainAccount | AccountType | EOA/CA |
| `clair:network` | BlockchainProduct, SmartContract, Action | BlockchainNetwork | 네트워크 |
| `clair:nativeToken` | BlockchainNetwork | NativeToken | 네이티브 토큰 |
| `clair:chainType` | BlockchainNetwork | Text | 체인 타입 (evm) |
| `clair:chainIdentifier` | BlockchainNetwork | Text | 체인 ID |
| `clair:symbol` | DigitalAsset | Text | 심볼 (ETH) |
| `clair:decimals` | DigitalAsset | Integer | 소수점 자릿수 |
| `clair:totalSupply` | FungibleToken | BigInteger | 총 공급량 |
| `clair:tokenStandard` | FungibleToken | Text | 토큰 표준 (ERC-20) |
| `clair:contractAccount` | SmartContract | BlockchainAccount | 컨트랙트 주소 |
| `clair:blockNumberCreated` | SmartContract | Integer | 생성 블록 |
| `clair:transactionIdCreated` | SmartContract | Text | 생성 트랜잭션 |
| `clair:implements` | BlockchainProtocolDeployment | BlockchainProtocol | 구현 프로토콜 |

#### Clair 확장 - 블록체인 계좌 관계

| 속성 | Domain | Range | 설명 |
|------|--------|-------|------|
| `clair:allocatedTo` | BlockchainAccount | Person | Custodial 할당 |
| `clair:controlledBy` | BlockchainAccount | Person | Non-custodial 제어 |
| `clair:issuedBy` | BlockchainAccount | BlockchainService | 서비스 발급 |
| `clair:registeredAt` | BlockchainAccount | BlockchainService | 서비스 등록 |

#### Clair 확장 - ServiceUserRole (서비스 사용자)

| 속성 | Domain | Range | 설명 |
|------|--------|-------|------|
| `clair:hasUser` | BlockchainService | ServiceUserRole | 서비스 → 사용자 역할 |
| `clair:user` | ServiceUserRole | Person | 역할 → 실제 사용자 |
| `clair:userId` | ServiceUserRole | Text | 서비스 내 사용자 ID |
| `clair:registrationDate` | ServiceUserRole | DateTime | 서비스 가입일 |
| `clair:kycStatus` | ServiceUserRole | Text | KYC 상태 (Pending/Verified/Rejected) |
| `clair:kycLevel` | ServiceUserRole | Integer | KYC 레벨 (1/2/3) |

#### Clair 확장 - 블록체인 Action

| 속성 | Domain | Range | 설명 |
|------|--------|-------|------|
| `clair:transactionId` | BlockchainTransaction, Action | Text | 트랜잭션 해시 |
| `clair:blockTimestamp` | BlockchainTransaction, Action | DateTime | 블록 시간 |
| `clair:blockNumber` | BlockchainTransaction, Action | Integer | 블록 번호 |
| `clair:fee` | BlockchainTransaction, Action | DigitalMonetaryAmount | 수수료 |
| `clair:transaction` | BlockchainAction | BlockchainTransaction | 소속 트랜잭션 |
| `clair:executedBy` | BlockchainAction | SmartContract | 실행 컨트랙트 |
| `clair:logIndex` | BlockchainAction | Integer | 로그 인덱스 |
| `clair:traceIndex` | BlockchainAction | Integer | 트레이스 인덱스 |
| `schema:sender` | DigitalAssetMovement | BlockchainAccount | 송신자 |
| `schema:recipient` | DigitalAssetMovement | BlockchainAccount | 수신자 |
| `clair:sentAmount` | DigitalAssetMovement | DigitalMonetaryAmount | 전송 금액 |
| `clair:receivedAmount` | TradeAction, BridgeWithdraw | DigitalMonetaryAmount | 수신 금액 |
| `clair:messageContent` | BlockchainMessage | Text | 메시지 내용 |
| `clair:messageType` | BlockchainMessage | Text | 메시지 유형 |

#### Clair 확장 - DigitalMonetaryAmount

| 속성 | Domain | Range | 설명 |
|------|--------|-------|------|
| `schema:value` | DigitalMonetaryAmount | Number | 금액 값 |
| `clair:asset` | DigitalMonetaryAmount | DigitalAsset | 디지털 자산 |
| `clair:fiatEquivalent` | DigitalMonetaryAmount | MonetaryAmount | 법정화폐 환산 |
| `clair:quotedAt` | MonetaryAmount | DateTime | 환산 시점 |
| `clair:priceSource` | MonetaryAmount | Text | 가격 출처 |

#### Clair 확장 - Risk Intelligence

| 속성 | Domain | Range | 설명 |
|------|--------|-------|------|
| `clair:entityTag` | Thing | EntityTag | 엔티티 태그 |
| `clair:tagName` | BlockchainAccount | Text[] | 태그 이름 (배열) |
| `clair:tagType` | EntityTag | Text | 태그 타입 |
| `clair:tagCategory` | EntityTag | Text | 태그 카테고리 |
| `clair:riskScore` | EntityTag | Number | 위험 점수 |

#### Clair 확장 - IP

| 속성 | Domain | Range | 도메인 |
|------|--------|-------|--------|
| `clair:ipAddress` | IPAddress | Text | IP (IPv4/IPv6) |
| `clair:ipClass` | IPAddress | Text | IP (A/B/C Class) |
| `clair:ipLocation` | IPAddress | Text | IP (GeoIP) |
| `clair:belongsTo` | IPAddress | IPNetworkAddress | IP 네트워크 |
| `clair:networkAddress` | IPNetworkAddress | Text | 네트워크 주소 |

**Note**: Person 정보는 Schema.org 표준 속성 사용 (name, gender, birthDate, nationality, telephone, email, homeLocation, etc.)

---

## 13. 구현 노트

### 13.1 TTL 스키마 위치

**파일**: `~/clair/clair-ontology/ontology/clair/clair-v1.ttl`

### 13.2 Multi-hop 쿼리 성능

| Hops | 처리 방식 | 레이턴시 | 전략 |
|------|----------|---------|------|
| 1-hop | 실시간 | < 100ms | 직접 ES 쿼리 |
| 2-hop | 실시간 | < 500ms | 애플리케이션 조인 |
| 3-hop | 준실시간 | < 1분 | 중간 결과 캐싱 |
| 4-hop+ | 배치 | 매일 | 사전 계산 저장 |

---

## Related Documentation

### Ontology Core
- 📖 [Ontology Design Philosophy](ontology-design-philosophy.md) - ⭐ RDFS 기반, Schema.org 재사용 전략
- 📖 [Ontology Hub](ontology.md) - 개요
- 📖 [Ontology Model](ontology-model.md) - RDF Triple 설계
- 📖 [TTL Schema Management](ttl-schema-management.md) - clair-v1.ttl

### Schema Definitions (상세 스키마)
- 📖 [KYC Schema](schemas/kyc.md) - 고객 신원 확인
- 📖 [KYB Schema](schemas/kyb.md) - 기업 실사
- 📖 [Place Schema](schemas/place.md) - 5-Level 위치 계층
- 📖 [Blockchain Entity](schemas/blockchain-entity.md) - 블록체인 엔티티
- 📖 [Blockchain Action](schemas/blockchain-action.md) - 블록체인 액션
- 📖 [Risk Intelligence](schemas/risk-intelligence.md) - 위험도 태그

### Implementation
- 📖 [Knowledge Graph Hub](../knowledge-graph/knowledge-graph.md) - 쿼리 엔진
- 📖 [Data Pipeline Hub](../data-pipeline/data-pipeline.md) - ETL 파이프라인

### External References
- 🌐 [RDF 1.1 Primer](https://www.w3.org/TR/rdf11-primer/) - W3C RDF 표준
- 🌐 [RDF Schema 1.1](https://www.w3.org/TR/rdf-schema/) - W3C RDFS 표준
- 🌐 [Schema.org](https://schema.org/) - Schema.org 레퍼런스

---

**작성일**: 2026-01-18
**버전**: 5.0
**상태**: 활성
**범위**: Clair FrAML 온톨로지 (RDFS 기반)
**변경 이력**:
- v5.0 - 섹션 3-8 상세 내용을 별도 스키마 파일로 분리, 요약+링크 구조로 변경
- v4.0 - Place 5-Level 계층, KYB 국제화, 데이터 예시 추가
- v3.0 - 설계 철학 중복 제거, ontology-design-philosophy.md 참조 추가

*마지막 업데이트: 2026-01-18*
