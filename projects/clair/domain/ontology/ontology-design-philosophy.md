---
title: Clair Ontology Design Philosophy
akb_type: node
status: active
tags:
  - "type/philosophy"
  - "domain/ontology"
  - "standard/rdfs"
  - "standard/schema.org"
triggers:
  - "온톨로지 설계 철학"
  - "RDFS 기반"
  - "Schema.org 재사용"
  - "왜 RDFS"
  - "ontology philosophy"
related:
  - "ontology.md"
  - "ontology-model.md"
  - "framl-schema-vocabulary.md"
---

# Clair Ontology Design Philosophy

Clair 온톨로지의 설계 철학과 핵심 원칙

> "경량화된 지식 표현으로 실용적인 쿼리를 가능하게 한다"

## TL;DR

- **표준**: RDFS (RDF Schema) 기반 경량 온톨로지
- **재사용 전략**: Schema.org 우선 재사용, 없으면 Custom 정의
- **핵심 구조**: RDF Triple (Subject-Predicate-Object)
- **쿼리 패턴**: Property Path 기반 Multi-hop 탐색
- **저장소**: Elasticsearch (Triple Store 대신)
- **확장 원칙**: 스키마 독립적, 동적 바인딩
- **가치**: 복잡한 관계 탐색을 통한 숨겨진 연결 발견

⏱️ 읽기 시간: ~20분

---

## 0. 이 문서를 왜 읽어야 하나?

### ⚠️ 필독 대상

- ✅ **새 Entity 타입을 추가하는 개발자**
- ✅ **TTL 스키마를 확장하는 사람**
- ✅ **온톨로지 기반 쿼리를 작성하는 사람**
- ✅ **Clair 온톨로지를 처음 접하는 사람**

### 읽지 않으면?

- ❌ Schema.org에 있는 속성을 중복 정의
- ❌ OWL 같은 과도한 복잡도 도입
- ❌ Clair의 ES 기반 구현과 충돌하는 설계
- ❌ Property Path 쿼리 최적화 기회 놓침

---

## 1. 왜 RDFS인가?

### 1.1 RDFS (RDF Schema)란?

**RDFS**는 경량 온톨로지를 위한 W3C 표준입니다:

```
RDF (Resource Description Framework)
│
├─ 트리플 구조: <주어> <술어> <목적어>
│
└─ RDFS (RDF Schema)
   ├─ 타입 정의 (rdfs:Class)
   ├─ 속성 정의 (rdf:Property)
   ├─ 계층 구조 (rdfs:subClassOf)
   └─ 속성 제약 (rdfs:domain, rdfs:range)
```

### 1.2 온톨로지 표준 비교

| 표준       | 표현력   | 복잡도   | 추론 엔진 | 학습 곡선  | Clair 적합성 |
| -------- | ----- | ----- | ----- | ------ | --------- |
| **RDFS** | 낮음    | 낮음    | 단순    | 쉬움     | ✅ **최적**  |
| OWL Lite | 중간    | 중간    | 논리 추론 | 중간     | ⚠️ 과도함    |
| OWL DL   | 높음    | 높음    | 복잡 추론 | 어려움    | ❌ 불필요     |
| OWL Full | 매우 높음 | 매우 높음 | 고급 추론 | 매우 어려움 | ❌ 불필요     |

### 1.3 RDFS를 선택한 이유

#### ✅ 1. 경량화 (Lightweight)

**Clair의 필요**: 블록체인 조사에는 복잡한 논리 추론이 불필요

```turtle
# ✅ RDFS로 충분
BlockchainAccount → allocatedTo → Person → homeLocation → Place

# ❌ OWL은 과도함
BlockchainAccount ⊑ ∃allocatedTo.Person ⊓ (∀homeLocation.Place)
```

#### ✅ 2. 쿼리 최적화

**Clair의 구현**: Triple Store 대신 Elasticsearch 사용

- RDFS는 ES로 구현 가능
- OWL 추론은 ES에서 불가능
- Property Path 쿼리가 ES nested query로 변환됨

#### ✅ 3. 실용성

**Clair가 필요한 표현력**:
- ✅ 타입 계층 (rdfs:subClassOf) → RDFS로 가능
- ✅ 속성 정의 (rdf:Property) → RDFS로 가능
- ✅ Multi-hop 관계 탐색 → RDFS로 가능
- ❌ Disjoint Classes, Cardinality 제약 → 불필요

#### ✅ 4. 확장성

**Schema.org와의 호환**:
- Schema.org는 RDFS 기반
- Clair는 Schema.org 타입을 상속 가능
- Custom 확장이 자연스러움

### 1.4 Lightweight vs Heavyweight 철학

**Clair의 철학**: "필요한 만큼만 표현한다"

```
Heavyweight (OWL)                Lightweight (RDFS)
─────────────────                ───────────────────
복잡한 논리 제약                    단순한 타입 계층
추론 엔진 필요                     쿼리로 해결
학습 곡선 높음                     직관적
성능 오버헤드                      쿼리 최적화 가능
Triple Store 필수                ES로 구현 가능
                                👈 Clair의 선택
```

---

## 2. Schema.org 재사용 전략

### 2.1 핵심 원칙: "있으면 쓰고, 없으면 만든다"

**원칙**:
1. Schema.org에 **적합한 타입/속성**이 있으면 **그대로 사용** (비슷하더라도 사용한다.)
2. Schema.org에 **없거나 부족**하면 **clair: namespace로 확장**
3. Custom 확장도 **Schema.org 타입을 상속**

### 2.2 재사용 예시

#### ✅ Schema.org 재사용

```turtle
# Person, Corporation, Place → 그대로 사용
schema:Person, schema:Corporation, schema:Place

# 속성도 재사용
schema:name, schema:location, schema:homeLocation, schema:worksFor, schema:tickerSymbol
```

**Note**: Corporation은 Organization의 서브타입으로, 법인(주식회사)에 특화된 타입입니다. KYB 데이터가 상장 법인만 다루고 `tickerSymbol` 속성을 사용하므로 Corporation을 선택했습니다.

#### ❌ Custom 정의 (Schema.org에 없음)

```turtle
# 블록체인 개념은 Schema.org에 없음
clair:BlockchainAccount rdfs:subClassOf schema:Intangible .
clair:TransferAction rdfs:subClassOf schema:Action .

# 도메인 특화 속성
clair:accountAddress, clair:hasBlockchainAccount, clair:entityTag
```

### 2.3 재사용 vs Custom 판단 기준

| 상황 | 판단 | 예시 |
|------|------|------|
| Schema.org에 **정확히 일치** | ✅ 재사용 | Person, Corporation, name, location |
| Schema.org에 **유사하지만 부족** | ⚠️ Custom | Ownership (shareRatio 필요) |
| Schema.org에 **전혀 없음** | ❌ Custom | BlockchainAccount, TransferAction |

### 2.4 재사용의 이점

#### 1. 상호운용성 (Interoperability)

```turtle
# Clair의 데이터를 다른 시스템에서도 이해 가능
?org schema:legalName "삼성전자" .  # 👈 표준 어휘
```

#### 2. 문서화 절약

```turtle
# Schema.org 문서를 참조하면 됨
schema:worksFor  # 👉 https://schema.org/worksFor
```

#### 3. 생태계 활용

```turtle
# Schema.org 기반 도구들 사용 가능
# - Google Structured Data
# - JSON-LD processors
# - RDF validators
```

### 2.5 Clair의 재사용률

| 범주 | Schema.org | Custom | 비율 |
|------|-----------|--------|------|
| **타입** | Person, Corporation, Place, Action | BlockchainAccount, EntityTag, DigitalAsset | 50% / 50% |
| **속성** | name, location, worksFor, owns | accountAddress, allocatedTo, controlledBy, entityTag | 40% / 60% |
| **전체** | - | - | **45% / 55%** |

---

## 3. RDF Triple 기반 설계

### 3.1 Triple 구조

**모든 지식은 Subject-Predicate-Object 트리플로 표현**:

```
<Subject>  <Predicate>  <Object>
   주어        술어        목적어
```

### 3.2 Triple 예시

#### 예시 1: 소유 관계

```turtle
ba:ethereum:0xABC  clair:allocatedTo  person:hong .

Subject: ba:ethereum:0xABC (BlockchainAccount)
Predicate: clair:allocatedTo
Object: person:hong (Person)
```

#### 예시 2: 위치 관계

```turtle
person:hong  schema:homeLocation  place:seoul .

Subject: person:hong (Person)
Predicate: schema:homeLocation
Object: place:seoul (Place)
```

#### 예시 3: 전송 행위

```turtle
tx:ethereum:0x123  clair:sender      ba:ethereum:0xABC .
tx:ethereum:0x123  clair:recipient   ba:ethereum:0xDEF .
tx:ethereum:0x123  clair:sentAmount  [schema:value 100.5] .

Subject: tx:ethereum:0x123 (TransferAction)
Predicate: clair:sender, clair:recipient, clair:sentAmount
Object: BlockchainAccount, BlockchainAccount, Amount
```

### 3.3 Triple의 장점

| 장점 | 설명 | 예시 |
|------|------|------|
| **단순성** | 주어-술어-목적어 직관적 | "홍길동은 서울에 산다" |
| **확장성** | 새 Predicate 추가 용이 | hasOwner, hasMember 등 자유롭게 |
| **그래프 탐색** | 자연스러운 관계 탐색 | A → B → C → D |
| **표준 쿼리** | SPARQL 쿼리 가능 | Property Path, FILTER |

### 3.4 Graph vs Triple Store

**Clair의 선택**: Triple Store 대신 Elasticsearch

```
Traditional Triple Store (Jena, Virtuoso)
│
├─ SPARQL 완전 지원
├─ 추론 엔진
└─ 성능 제한 (수억 건)

Clair (Elasticsearch)
│
├─ SPARQL-like 쿼리 (Property Path)
├─ 추론 없음 (불필요)
└─ 확장성 (수십억 건) ✅
```

**트레이드오프**:
- ❌ SPARQL 완전 지원 불가
- ✅ 성능과 확장성 확보
- ✅ ES 생태계 활용 (Kibana, 전문 검색 등)

---

## 4. Property Path와 쿼리 설계

### 4.1 Property Path란?

**Property Path** = 엔티티 간 관계 탐색 경로

```
A -[predicate1]-> B -[predicate2]-> C
```

### 4.2 Multi-hop 패턴

#### 1-hop: 직접 연결

```turtle
?account clair:allocatedTo ?user .
```

```
BlockchainAccount → Person
```

#### 2-hop: 브릿지

```turtle
?account clair:allocatedTo ?user .
?user schema:homeLocation ?place .
?company schema:location ?place .
```

```
BlockchainAccount → Person → Place ← Organization
```

#### 3-hop: 기업 구조

```turtle
?account clair:allocatedTo ?user .
?user schema:homeLocation ?place .
?company schema:location ?place .
?company clair:hasShareholder ?shareholder .
?shareholder schema:name ?uboName .
```

```
BlockchainAccount → Person → Place ← Corporation ← ShareholderRole
```

#### N-hop: 위험도 전파

```turtle
?target clair:accountAddress "0xTARGET..." .
?transfer1 clair:sender ?target ;
           clair:recipient ?intermediate .
?transfer2 clair:sender ?intermediate ;
           clair:recipient ?sanctioned .
?sanctioned clair:entityTag ?tag .
?tag clair:name "Sanctioned" .
```

```
Target Account → [Transfer] → Intermediate → [Transfer] → Sanctioned Account
```

### 4.3 쿼리 성능 전략

| Hops | 처리 방식 | 레이턴시 | 구현 전략 |
|------|----------|---------|----------|
| **1-hop** | 실시간 | < 100ms | 직접 ES 쿼리 |
| **2-hop** | 실시간 | < 500ms | 애플리케이션 조인 (2회 쿼리) |
| **3-hop** | 준실시간 | < 1분 | 중간 결과 캐싱 |
| **4-hop+** | 배치 | 매일 | 사전 계산 저장 (precomputed) |

### 4.4 설계 원칙

1. **1-hop 우선**: 가능하면 직접 연결
2. **Denormalization 활용**: 자주 쓰는 2-hop은 1-hop으로 평탄화
3. **캐싱 전략**: 3-hop 이상은 중간 결과 저장
4. **배치 계산**: N-hop 위험도는 매일 계산

---

## 5. 확장 원칙

### 5.1 새 타입 추가

#### Step 1: Schema.org 확인

```turtle
# Schema.org에 적합한 부모 클래스가 있는가?
# https://schema.org/
```

#### Step 2: rdfs:Class 정의

```turtle
clair:NewEntityType a rdfs:Class ;
    rdfs:label "새 엔티티 타입" ;
    rdfs:comment "설명" ;
    rdfs:subClassOf schema:ParentClass ;  # Schema.org 상속
    schema:source <https://clairx.ai/docs/ontology> .
```

#### Step 3: TTL 파일에 추가

**파일**: `~/clair/clair-ontology/ontology/clair/clair-v1.ttl`

### 5.2 새 속성 추가

#### Step 1: Schema.org 확인

```turtle
# Schema.org에 동등한 속성이 있는가?
# name, location, worksFor 등
```

#### Step 2: rdf:Property 정의

```turtle
clair:newProperty a rdf:Property ;
    rdfs:label "새 속성" ;
    rdfs:comment "설명" ;
    schema:domainIncludes clair:SourceType ;
    schema:rangeIncludes schema:TargetType .
```

#### Step 3: Range 타입 선택

| Range | ES 타입 | 용도 |
|-------|---------|------|
| `schema:Text` | `value_string` (text) | 전문 검색 필요 |
| `schema:Text` | `value_keyword` (keyword) | 정확한 매칭 |
| `schema:Number` | `value_long` | 정수 |
| `schema:Number` | `value_double` | 실수 |
| `schema:URL` | `value_uri` | 엔티티 참조 |

### 5.3 확장 체크리스트

```markdown
## 새 타입/속성 추가 체크리스트

- [ ] Schema.org에 유사 개념 확인
- [ ] 재사용 vs Custom 판단
- [ ] rdfs:Class 또는 rdf:Property 정의
- [ ] rdfs:label, rdfs:comment 작성 (한글 + 영문)
- [ ] rdfs:subClassOf 상속 관계 정의
- [ ] schema:domainIncludes, schema:rangeIncludes 정의
- [ ] clair-v1.ttl에 추가
- [ ] 문서화 (schemas/ 폴더)
- [ ] ES 매핑 호환성 확인
```

---

## 6. 구현 전략: Elasticsearch 매핑

### 6.1 RDFS → ES 매핑

**원칙**: 온톨로지는 구현 독립적, ES는 구현 방식

```
RDFS (표준)                     Elasticsearch (구현)
───────────                     ─────────────────────
rdfs:Class                  →   entity_type (keyword)
rdf:Property                →   predicates (nested)
rdfs:range (Text)           →   value_string / value_keyword
rdfs:range (Number)         →   value_long / value_double
rdfs:range (URL)            →   value_uri
```

### 6.2 ES 인덱스 구조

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

### 6.3 ES 문서 예시

```json
{
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "entity_id": "https://clairx.ai/BlockchainAccount/ethereum/0xABC...DEF",
  "predicates": [
    {"name": "clair:accountAddress", "value_keyword": "0xABC...DEF"},
    {"name": "clair:network", "value_uri": "https://clairx.ai/ethereum"},
    {"name": "clair:allocatedTo", "value_uri": "https://clairx.ai/Person/hong"},
    {"name": "clair:balance", "value_double": 1000.5},
    {"name": "clair:entityTag.name", "value_keyword": "Sanctioned"},
    {"name": "clair:entityTag.confidence", "value_double": 0.95}
  ]
}
```

### 6.4 스키마 독립성

**Clair의 강점**: 스키마 변경 없이 새 타입/속성 추가 가능

```
새 Entity 추가:
1. clair-v1.ttl에 정의
2. ES에 적재
3. Knowledge Graph API 자동 인식 ✅

코드 수정 불필요!
```

---

## 7. 적용 사례

### 7.1 FrAML 온톨로지

**문서**: `framl-schema-vocabulary.md`

**적용 내용**:
- RDFS 기반 15개 타입 정의
- Schema.org 40% 재사용
- 3개 도메인 (Entity & Identity, Action & Flow, Risk Intelligence)
- 5가지 쿼리 패턴 (1-hop ~ N-hop)

### 7.2 KYB Korea 온톨로지

**문서**: `schemas/kyb-korea.md`

**적용 내용**:
- Schema.org Corporation, Person 재사용 (상장 법인에 특화)
- Custom: Ownership (지분율, 신뢰도 추가)
- DART 데이터 3,922개 상장 법인 매핑

### 7.3 Logistics 온톨로지

**문서**: `schemas/logistics.md`

**적용 내용**:
- Schema.org Order, Product, Person 재사용
- Custom: Shipment, Carrier
- KYC와 연결 (Person → Order)

---

## 8. 원칙 요약

### 8.1 핵심 원칙 (5가지)

| # | 원칙 | 설명 |
|---|------|------|
| 1 | **경량화 우선** | RDFS로 충분, OWL 불필요 |
| 2 | **재사용 우선** | Schema.org 먼저, Custom은 필요 시 |
| 3 | **Triple 기반** | Subject-Predicate-Object 구조 |
| 4 | **Property Path** | Multi-hop 관계 탐색 설계 |
| 5 | **구현 독립** | 온톨로지는 표준, 구현은 ES |

### 8.2 금지 사항

| ❌ 금지 | 이유 |
|--------|------|
| OWL 복잡한 제약 | ES로 구현 불가, 성능 저하 |
| Schema.org 중복 정의 | 상호운용성 저해 |
| 평탄한 구조 | 타입 계층 없으면 확장 어려움 |
| 임의의 namespace | clair: 또는 schema: 사용 |

### 8.3 권장 사항

| ✅ 권장 | 이유 |
|--------|------|
| 1-hop 우선 설계 | 쿼리 성능 최적화 |
| Denormalization | 자주 쓰는 2-hop 평탄화 |
| 명확한 rdfs:label | AI/사람 모두 이해 가능 |
| 예시 데이터 | 문서에 TTL 예시 포함 |

---

## 9. Schema.org 컨트리뷰터 관점의 설계 기준

> ⚠️ **Clair 온톨로지는 Schema.org Extension 제안을 목표로 설계됩니다**
>
> 모든 설계 결정은 Schema.org 커뮤니티의 리뷰를 통과할 수 있는 수준이어야 합니다.

### 9.1 왜 Schema.org 표준 준수가 중요한가?

#### 목표: Schema.org 블록체인 도메인 Extension

**현재 상황**:
- Schema.org에 블록체인/AML 도메인 거의 없음
- 글로벌 표준 선점 기회
- Google, Bing 등 검색엔진 표준

**Clair의 전략**:
1. 기존 Schema.org 타입/속성 최대 재사용
2. Custom 확장은 진짜 필요한 것만
3. 일관된 모델링 패턴 준수
4. **향후 Schema.org에 제안 가능한 수준으로 설계**

#### Schema.org 리뷰 통과 조건

| 조건 | 설명 | Clair 대응 |
|------|------|-----------|
| **재사용 우선** | 중복 정의 금지 | Schema.org 재사용률 80% 목표 |
| **패턴 준수** | Role, StructuredValue 등 표준 패턴 | Role Reification 엄격 적용 |
| **일관성** | 같은 개념은 같은 방식으로 | Flat vs Role 명확한 기준 |
| **Use Case** | 실제 사용 사례 필요 | Clair Investigation 실 서비스 |
| **문서화** | 명확한 정의와 예시 | TTL + 예시 데이터 필수 |

---

### 9.2 Role Reification 엄격 기준

#### 원칙: "관계에 속성이 붙으면 Role 패턴 필수"

**Schema.org의 철학**:
- 단순 관계: Binary relation (A → B)
- 복잡한 관계: Role/StructuredValue로 Reification

#### 판단 기준

| 관계 | 추가 속성 | 패턴 | 예시 |
|------|----------|------|------|
| **Person → Corporation** | 없음 | ❌ Flat | `schema:worksFor` |
| **Person → Corporation** | 직책, 기간 | ✅ Role | `EmployeeRole` |
| **Corporation → Person** | 지분율, 기준일 | ✅ Role | `clair:ShareholderRole` |
| **Person → Place** | 없음 | ❌ Flat | `schema:homeLocation` |
| **Person → Place** | 거주 기간 | ✅ Custom Role | `ResidenceInfo` |

#### Schema.org Role Pattern 핵심 규칙: 양쪽 속성명 일치

> **⚠️ 필수 규칙**: Role 패턴에서 **양쪽 끝의 속성명은 반드시 동일**해야 합니다.

Schema.org Role Pattern의 가장 중요한 규칙입니다:

```turtle
# ✅ 올바른 패턴: 양쪽 속성명 동일 (member)
:team schema:member [
    a schema:OrganizationRole ;
    schema:member :person ;      # ← "member" (동일)
    schema:startDate "2020-01-01" ;
] .

# ❌ 잘못된 패턴: 양쪽 속성명 다름
:org clair:hasExecutive [
    a clair:ExecutiveRole ;
    clair:executive :person ;    # ← "hasExecutive" ≠ "executive" (불일치!)
] .
```

**왜 이 규칙이 중요한가?**

1. **RDF 의미론**: Role은 관계를 구체화(reify)하며, 양쪽이 동일한 관계를 표현
2. **Schema.org 표준**: 모든 표준 Role (EmployeeRole, OrganizationRole)이 이 규칙 준수
3. **SPARQL 쿼리**: Property Path에서 양방향 대칭 작동
4. **상호운용성**: 다른 시스템과 연동 시 혼란 방지

**Clair Custom Role 정의 규칙:**

| 패턴 | Entity → Role | Role → Entity | 비고 |
|------|---------------|---------------|------|
| ExecutiveRole | `executive` | `executive` | ✅ 동일 |
| ShareholderRole | `shareholder` | `shareholder` | ✅ 동일 |
| ServiceUserRole | `user` | `user` | ✅ 동일 |

#### Schema.org Role Pattern 문서화 규칙: 속성 정의에 Role 포함하지 않음

> **⚠️ Schema.org 컨벤션**: 속성 정의의 `domainIncludes`/`rangeIncludes`에 Role을 명시하지 않습니다.

Schema.org는 Role을 "암묵적으로 모든 entity-valued 속성에서 사용 가능"하다고 간주합니다:

```turtle
# Schema.org의 member 속성 정의 (Role 없음!)
schema:member a rdf:Property ;
    schema:domainIncludes schema:Organization ;
    schema:rangeIncludes schema:Person, schema:Organization .
    # OrganizationRole이 없음!

# 하지만 예시에서는 Role 사용
:team schema:member [
    a schema:OrganizationRole ;
    schema:member :person ;
] .
```

**문서화 위치:**

| 위치 | Role 언급 | 설명 |
|------|----------|------|
| 속성 정의 (domainIncludes/rangeIncludes) | ❌ 없음 | Schema.org 컨벤션 |
| 속성 rdfs:comment | ⚠️ 힌트만 | "Can be qualified with Role..." |
| Role 클래스 rdfs:comment | ✅ 명시 | 어떤 속성과 사용되는지 설명 |
| 속성 페이지 예시 | ✅ 있음 | JSON-LD 예시로 패턴 시연 |

**Clair 적용:**

```turtle
# 속성 정의 - Role 없음 (Schema.org 컨벤션)
clair:user a rdf:Property ;
    schema:domainIncludes schema:Service ;
    schema:rangeIncludes schema:Person ;
    rdfs:comment "A user of a service. Can be qualified with ServiceUserRole for additional metadata." .

# Role 클래스 정의 - 속성 사용법 명시
clair:ServiceUserRole a rdfs:Class ;
    rdfs:comment "A role representing a person's membership in a service. Used with clair:user property following Schema.org Role Pattern: Service -[user]-> ServiceUserRole -[user]-> Person." ;
    rdfs:subClassOf schema:Role .
```

**참고 자료:**
- [Schema.org Role](https://schema.org/Role)
- [GitHub Issue #2787 - OrganizationRole inconsistency](https://github.com/schemaorg/schemaorg/issues/2787)
- [W3C Roles in Schema.org](https://www.w3.org/wiki/images/c/c8/RolesinSchema.orgMay8.pdf)

#### Clair 적용 예시

**✅ 올바른 패턴 (EmployeeRole):**

```turtle
# 임원 정보 - 직책/기간 필요 → Role 필수
:company a schema:Corporation ;
    schema:employee [
        a schema:EmployeeRole ;
        schema:employee :person ;     # ← 양쪽 "employee" 동일
        schema:roleName "CEO" ;
        schema:startDate "2020-01-01" ;
        schema:endDate "2024-12-31" ;
    ] .
```

**⚠️ 검토 필요 (worksFor):**

```turtle
# 현재 직장만 필요 → Flat 가능
:user schema:worksFor :company .

# 만약 재직 기간 추적 필요 → Role로 변경
:user schema:hasOccupation [
    a schema:EmployeeRole ;
    schema:worksFor :company ;
    schema:startDate "2020-01-01" ;
] .
```

**❌ 잘못된 패턴 (Flat에 속성):**

```turtle
# ❌ 이런 식은 불가능 (worksFor는 Corporation을 가리킴)
:user schema:worksFor :company ;
      schema:startDate "2020-01-01" .  # ← Person에 붙음 (의미 모호)

# ✅ Role로 해야 함
:user schema:hasOccupation [
    a schema:EmployeeRole ;
    schema:worksFor :company ;
    schema:startDate "2020-01-01" ;  # ← Role에 붙음 (의미 명확)
] .
```

---

### 9.3 블록체인 Extension의 명확한 의도 표현

#### 원칙: "의미를 희석하지 말고, 도메인 특수성을 명확히 표현하라"

> ⚠️ **중요:** Schema.org 재사용은 수단이지 목적이 아니다
>
> 블록체인 Extension의 목표는 **블록체인 도메인을 정확히 표현**하는 것이다.
> 기존 속성에 억지로 끼워 맞추면 "이도저도 아닌" 모호한 모델이 된다.

**체크리스트** (새 타입/속성 추가 전):

```markdown
1. [ ] 이 개념이 블록체인 도메인 고유인가?
   YES → Custom 정의 (명확한 의도)
   NO  → Schema.org 검색

2. [ ] Schema.org 기존 속성으로 정확히 표현 가능한가?
   YES → 재사용
   NO  → Custom 정의 (의미 손실 방지)

3. [ ] 범용 속성(owns, provider 등)으로 표현하면?
   의미 모호 → Custom 정의
   의미 명확 → 재사용 고려

4. [ ] 이 Custom 정의가 Schema.org 컨트리뷰트 명분이 되는가?
   YES → 명확한 근거와 Use Case 문서화
   NO  → 재검토
```

#### 예시: 판단 기준

| 개념 | Schema.org | 판단 | 이유 |
|------|-----------|------|------|
| **재사용 사례** ||||
| 사업자번호 | `schema:taxID` | ✅ 재사용 | Tax ID와 동일 개념 |
| 종목코드 | `schema:tickerSymbol` | ✅ 재사용 | 주식 티커와 동일 |
| 임원 직책 | `schema:roleName` | ✅ 재사용 | EmployeeRole 사용 |
| **명확한 Custom 사례** ||||
| 블록체인 주소 | 없음 | ✅ Custom | 블록체인 고유 개념 |
| 트랜잭션 해시 | 없음 | ✅ Custom | 블록체인 고유 개념 |
| Custodial 할당 | `owns`? | ✅ Custom (`allocatedTo`) | PK 보관 주체 명확화 필요 |
| Non-custodial 제어 | `owns`? | ✅ Custom (`controlledBy`) | PK 소유 명시 필요 |
| 서비스 발급 | `issuedBy` | ✅ Custom 확장 | Domain 확장 (BlockchainAccount) |
| 서비스 등록 | 없음 | ✅ Custom (`registeredAt`) | 블록체인 특화 (출금 주소) |
| **모호한 사례 (주의)** ||||
| 계좌 소유 | `schema:owns` | ❌ 모호 | Custodial/Non-custodial 구분 불가 |
| 지분율 | `schema:shareValue` | ⚠️ 검토 | Shareholder Role로 해결 가능 |

#### Custom 정의 가이드라인

**✅ Custom을 써야 하는 경우:**

```turtle
# 1. 블록체인 고유 개념
clair:BlockchainAccount rdfs:subClassOf clair:BlockchainProduct .
clair:accountAddress a rdf:Property .
clair:transactionId a rdf:Property .

# 2. 블록체인 서비스 특화 관계
clair:allocatedTo a rdf:Property ;
    rdfs:comment "Custodial account allocation (service holds private key)" .

clair:controlledBy a rdf:Property ;
    rdfs:comment "Non-custodial account control (user holds private key)" .

clair:registeredAt a rdf:Property ;
    rdfs:comment "Service where account is registered for interaction" .

# 3. AML 도메인 특화
clair:EntityTag rdfs:subClassOf schema:DefinedTerm .
clair:riskScore a rdf:Property .

# 4. 국가별 규제 요구사항
clair:legalRegistrationNumber a rdf:Property .  # 법인등록번호 (한국)
clair:fiscalYearEnd a rdf:Property .            # 결산월 (국가별 상이)
```

**❌ Custom을 쓰면 안 되는 경우:**

```turtle
# ❌ Schema.org에 정확히 일치하는 개념
clair:companyName  → schema:legalName
clair:address      → schema:address
clair:phoneNumber  → schema:telephone

# ❌ Role 패턴으로 해결 가능
clair:employeeName         → EmployeeRole + schema:name
clair:employeeStartDate    → EmployeeRole + schema:startDate
clair:shareholderPercentage → Shareholder (Role) + clair:ownershipPercentage
```

**⚠️ 억지 재사용 (Anti-pattern):**

```turtle
# ❌ 범용 속성으로 블록체인 특수성 손실
:account schema:owns :user .
# 문제: Custodial/Non-custodial 구분 불가
# 문제: Private Key 보관 주체 불명확

# ✅ 명확한 Custom 정의
:account clair:allocatedTo :user .  # Custodial (서비스가 PK 보관)
:account clair:controlledBy :user . # Non-custodial (사용자가 PK 소유)
```

---

### 9.4 일관성 검증 체크리스트

#### 패턴 일관성

**같은 종류의 관계는 같은 패턴 사용:**

| 관계 종류 | 패턴 | 예시 |
|----------|------|------|
| **고용 관계** | 모두 Role | Corporation → EmployeeRole → Person |
| | | Person → EmployeeRole → Corporation |
| **소유 관계** | 모두 Role | Corporation → ShareholderRole |
| | | Person → owns → Product (단순 소유는 Flat 가능) |
| **위치 관계** | 기간 없으면 Flat | Person → homeLocation → Place |
| | 기간 있으면 Role | Person → ResidenceInfo → Place |

#### 체크 포인트

**새 관계 추가 시:**

```markdown
1. 기존에 비슷한 관계가 있는가?
   → 같은 패턴 사용

2. 속성이 필요한가?
   YES → Role 패턴
   NO  → Flat 관계

3. Schema.org에 표준 Role이 있는가?
   YES → 재사용 (EmployeeRole)
   NO  → Custom Role 정의 (예: clair:ShareholderRole, 명확한 근거 필요)

4. 다른 도메인에서 재사용 가능한가?
   YES → schema: namespace 제안 고려
   NO  → clair: namespace 사용
```

---

### 9.5 Schema.org 거부 사유 회피

#### Top 3 거부 사유와 대응

**1. 중복 정의 (Duplicate Definition)**

```turtle
# ❌ 거부 사유
clair:taxIdentifier  # schema:taxID 이미 존재

# ✅ 대응
schema:taxID  # 재사용
```

**대응책:**
- 새 속성 추가 전 Schema.org 검색 필수
- `schema-org-property-checker` 도구 활용
- 유사도 0.55+ 이면 재사용 검토

---

**2. 패턴 미준수 (Pattern Violation)**

```turtle
# ❌ 거부 사유: Flat 구조에 속성
:company clair:executiveName "홍길동" ;
         clair:executiveTitle "CEO" ;
         clair:executiveStartDate "2020-01-01" .

# ✅ 대응: Role 패턴
:company schema:employee [
    a schema:EmployeeRole ;
    schema:employee [ schema:name "홍길동" ] ;
    schema:roleName "CEO" ;
    schema:startDate "2020-01-01" ;
] .
```

**대응책:**
- 관계에 속성 필요 = Role 패턴 필수
- Schema.org 기존 Role 우선 재사용 (예: EmployeeRole)
- 표준 없으면 Custom Role 정의 (예: clair:ShareholderRole)

---

**3. 일관성 부족 (Inconsistency)**

```turtle
# ❌ 거부 사유: 같은 개념을 다르게 표현
:company1 schema:employee :employeeRole .  # Role 사용
:company2 clair:hasEmployee :person .      # Flat 사용

# ✅ 대응: 일관된 패턴
:company1 schema:employee :employeeRole1 .
:company2 schema:employee :employeeRole2 .
```

**대응책:**
- 전체 온톨로지 패턴 통일성 확인
- 문서에 패턴 선택 기준 명시
- 리뷰 시 일관성 체크리스트 사용

---

### 9.6 실무 적용 가이드

#### 온톨로지 설계 시 질문 목록

**새 관계 추가할 때:**

```
Q1. 이 관계에 추가 속성(기간, 직책, 비율 등)이 필요한가?
    YES → Q2로
    NO  → Flat 관계 (schema: 속성 검색)

Q2. Schema.org에 표준 Role이 있는가?
    YES → 재사용 (예: EmployeeRole)
    NO  → Q3으로

Q3. 다른 도메인에서도 쓸 수 있는 일반적 개념인가?
    YES → Schema.org 제안 고려 (문서화 강화)
    NO  → clair: Custom Role 정의

Q4. 기존 관계와 일관성이 있는가?
    → 전체 온톨로지 패턴 검토
```

#### 리뷰 체크리스트

**TTL 커밋 전 확인:**

```markdown
### Schema.org 준수
- [ ] 중복 정의 없음 (schema-org-property-checker 검색)
- [ ] 재사용 가능한 속성은 schema: 사용
- [ ] Custom 정의는 명확한 근거 문서화

### Role 패턴
- [ ] 관계에 속성 필요 → Role 패턴 사용
- [ ] Schema.org 표준 Role 우선 재사용
- [ ] Custom Role은 rdfs:subClassOf schema:Role

### 일관성
- [ ] 같은 종류 관계는 같은 패턴
- [ ] EmployeeRole 사용 예시와 일치
- [ ] 네이밍 컨벤션 준수 (camelCase)

### 문서화
- [ ] rdfs:label (한글/영문)
- [ ] rdfs:comment (설명)
- [ ] TTL 예시 데이터
- [ ] Use Case 문서
```

---

### 9.7 핵심 원칙 요약

| # | 원칙 | 기준 |
|---|------|------|
| **1** | **Schema.org 우선** | 없을 때만 clair: 사용 |
| **2** | **Role 패턴 엄격** | 속성 필요 = Role 필수 |
| **3** | **일관성 유지** | 같은 개념 = 같은 패턴 |
| **4** | **문서화 철저** | 모든 결정에 근거 명시 |
| **5** | **표준 지향** | 향후 제안 가능한 수준 |

**금언:**
> "Schema.org 커뮤니티가 리뷰한다고 가정하고 설계하라"

---

## 10. 다음 단계

### 실제 작업 시 참조 문서

| 작업 | 문서 |
|------|------|
| **온톨로지 이해** | 📖 [Ontology Hub](ontology.md) |
| **구현 세부사항** | 📖 [Ontology Model](ontology-model.md) |
| **FrAML 적용 사례** | 📖 [FrAML Ontology](framl-schema-vocabulary.md) |
| **TTL 스키마 관리** | 📖 [TTL Schema Management](ttl-schema-management.md) |
| **Entity ID 체계** | 📖 [Entity ID System](../entity-id-system.md) |
| **데이터 파이프라인** | 📖 [Data Pipeline Hub](../../data-pipeline/data-pipeline.md) |

---

## Related Documentation

### Ontology Core
- 📖 [Ontology Hub](ontology.md) - 전체 개요
- 📖 [Ontology Model](ontology-model.md) - 구현 세부사항
- 📖 [FrAML Ontology](framl-schema-vocabulary.md) - FrAML 적용 사례

### Standards
- 🌐 [RDF 1.1 Primer](https://www.w3.org/TR/rdf11-primer/) - W3C RDF 표준
- 🌐 [RDF Schema 1.1](https://www.w3.org/TR/rdf-schema/) - W3C RDFS 표준
- 🌐 [Schema.org](https://schema.org/) - Schema.org 레퍼런스

### Implementation
- 📖 [Knowledge Graph Hub](../../knowledge-graph/knowledge-graph.md) - 쿼리 엔진
- 📖 [Elasticsearch Hub](../../storage/elasticsearch/elasticsearch.md) - 저장소

---

**작성일**: 2026-01-13
**버전**: 1.0
**상태**: 활성
**범위**: Clair 온톨로지 전체
