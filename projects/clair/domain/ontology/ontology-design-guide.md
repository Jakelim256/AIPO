---
title: 온톨로지 설계 가이드
akb_type: node
status: active
tags:
  - "type/guide"
  - "domain/ontology"
  - "process/design"
triggers:
  - "온톨로지 설계할 때"
  - "새 속성 추가할 때"
  - "새 클래스 추가할 때"
  - "schema.org 검토할 때"
  - "predicate 리뷰할 때"
  - "클래스 상속 검토할 때"
  - "TTL 동기화할 때"
related:
  - "ontology-design-philosophy.md"
  - "framl-schema-vocabulary.md"
  - "schemas/kyc.md"
  - "schemas/kyb-korea.md"
---

# 온톨로지 설계 가이드

AI와 대화하면서 온톨로지를 설계/리뷰하는 프로세스

## TL;DR

- **방식**: AI와 속성/클래스 하나씩 리뷰하며 진행
- **도구**: `schema-org-property-checker` (벡터 검색)
- **기준**: 유사도 0.55+ → schema.org 대체 고려
- **원칙**: "있으면 쓰고, 없으면 만든다" (FrAML)
- **상속**: `schema:Thing` 대신 구체적 상위 클래스 사용
- **동기화**: clair-ontology → AKB 순서로 TTL 관리

---

## 1. 설계 원칙

### 1.1 FrAML 온톨로지 원칙

> "있으면 쓰고, 없으면 만든다"

- **Schema.org 재사용**: 40% 목표
- **Clair 전용**: 60% (도메인 특화)

📖 상세: [ontology-design-philosophy.md](./ontology-design-philosophy.md)

### 1.2 대체 판단 기준

| 유사도 | 판단 | 액션 |
|--------|------|------|
| **0.60+** | ✅ 대체 가능 | schema.org 사용 |
| **0.50~0.59** | ⚠️ 검토 필요 | 의미 차이 확인 후 결정 |
| **< 0.50** | ❌ 대체 불가 | clair: 속성 유지 |

### 1.3 Role Reification 엄격 기준

> ⚠️ **Schema.org 컨트리뷰터 관점**: 향후 Schema.org 제안을 고려하여 엄격하게 적용

#### 핵심 원칙: "관계에 속성이 붙으면 Role 패턴 필수"

Flat 구조보다 **Schema.org 표준 Role 패턴** 사용:

```
❌ Flat (비권장)
Organization.executiveName = "홍길동"

✅ Entity 분리 (권장)
Organization → EmployeeRole → Person.name = "홍길동"
```

#### 판단 플로우차트

```
관계 추가 시작
    ↓
[Q1] 관계에 추가 속성(기간, 직책, 비율)이 필요한가?
    ↓ NO              ↓ YES
Flat 관계 가능    Role 패턴 필수
    ↓                  ↓
schema: 검색      [Q2] Schema.org 표준 Role 있는가?
    ↓                  ↓ YES              ↓ NO
재사용           재사용 (EmployeeRole)  Custom Role 정의
                                            ↓
                                    rdfs:subClassOf schema:Role
```

#### Flat vs Role 판단 기준

| 관계 | 추가 속성 | 패턴 | Schema.org 속성 |
|------|----------|------|-----------------|
| Person → Corporation (현재 직장만) | 없음 | ✅ Flat | `schema:worksFor` |
| Person → Corporation (재직 기간) | 기간, 직책 | ✅ Role | `schema:hasOccupation` + `EmployeeRole` |
| Corporation → Person (임원) | 직책, 기간 | ✅ Role | `schema:employee` + `EmployeeRole` |
| Corporation → Person (주주) | 지분율, 기준일 | ✅ Role | `clair:hasShareholder` + `ShareholderRole` |
| Person → Place (현재 거주지) | 없음 | ✅ Flat | `schema:homeLocation` |
| Person → Place (거주 이력) | 기간 | ⚠️ Custom Role | `ResidenceInfo` (표준 없음) |

#### 일관성 검증

**같은 종류의 관계는 같은 패턴:**

```turtle
# ✅ 일관된 패턴
:company1 schema:employee :role1 .  # Role
:company2 schema:employee :role2 .  # Role

# ❌ 비일관 (거부 사유)
:company1 schema:employee :role1 .     # Role
:company2 clair:hasEmployee :person .  # Flat
```

---

## 2. 리뷰 프로세스

### Step 1: 속성 목록 확인

```bash
# TTL에서 clair: 속성 추출
grep "clair:" ontology/clair/clair-v1.ttl | grep "a rdf:Property"
```

### Step 2: Schema.org 검색 (벡터)

```bash
cd ~/agentic-knowledge-base-by-seongsu/tools/schema-org

# 속성별 검색
python3 schema_search.py "user identifier" -n 5
python3 schema_search.py "tax identification number" -t property -n 5
```

### Step 3: AI와 리뷰

**프롬프트 예시**:
```
다음 속성 진행해. clair: 속성들 schema-org-property-checker 적극 활용하고
```

**리뷰 형식**:
```markdown
## 속성: clair:businessNumber

### 현재 정의
[TTL 코드]

### Schema.org 대안
- schema:taxID (0.56) - Tax / Fiscal ID

### 질문
대체할까요? (선택지 제시)
```

### Step 4: 결정 및 수정

사용자 확인 후:
1. TTL 파일 수정
2. History 문서 업데이트
3. 커밋

---

## 3. 도구 사용법

### 3.1 schema-org-property-checker

**위치**: `~/agentic-knowledge-base-by-seongsu/tools/schema-org/`

**CLI 사용**:
```bash
# 기본 검색
python3 schema_search.py "tax identification"

# Property만 검색
python3 schema_search.py "location" -t property

# Class만 검색
python3 schema_search.py "organization" -t class

# 결과 개수 조정
python3 schema_search.py "transfer" -n 10
```

**검색 팁**:

| 찾고 싶은 것 | 검색어 예시 |
|-------------|------------|
| 사업자등록번호 | "tax id", "business identifier" |
| 법인등록번호 | "legal entity identifier" |
| 거주지 | "home location", "residence" |
| 소유권 | "ownership", "owns" |
| 종목코드 | "stock ticker symbol" |
| 업종코드 | "industry classification code" |

### 3.2 유사도 점수 해석

```
schema:taxID (0.56) [🔗 Property]
              ^^^^
              유사도 점수 (0.0 ~ 1.0)
```

- **0.60+**: 높은 신뢰도, 대체 권장
- **0.50~0.59**: 중간, 의미 확인 필요
- **< 0.50**: 낮음, 대체 불가

---

## 4. 패턴별 가이드

### 4.1 임원 정보 (Executive)

**❌ Before (Flat)**:
```turtle
:company a schema:Corporation ;
    clair:executiveName "홍길동" ;
    clair:executiveGender "남" .
```

**✅ After (Entity 분리)**:
```turtle
:company a schema:Corporation ;
    schema:employee [
        a schema:EmployeeRole ;
        schema:employee [
            a schema:Person ;
            schema:name "홍길동" ;
            schema:gender schema:Male ;
        ] ;
        schema:roleName "대표이사" ;
        clair:positionType "등기임원" ;  # 한국 특화
    ] .
```

**Schema.org 대체**:
- executiveName → `schema:name` (Person)
- executiveGender → `schema:gender` (Person)
- executivePosition → `schema:roleName` (EmployeeRole)
- executiveTenureEnd → `schema:endDate` (EmployeeRole)

**Clair 유지** (한국 특화):
- `clair:positionType` (등기/미등기)
- `clair:fullTimeStatus` (상근/비상근)
- `clair:responsibility`
- `clair:mainCareer`

### 4.2 기업 식별 (Organization ID)

| Clair 속성 | Schema.org | 이유 |
|-----------|-----------|------|
| `businessNumber` | `schema:taxID` | 사업자등록번호 = Tax ID |
| `stockCode` | `schema:tickerSymbol` | "XKRX 005930" 형식 |
| `industryCode` | `schema:isicV4` | KSIC는 ISIC 기반 |
| `corpCode` | **유지** | DART 고유 (한국 특화) |
| `legalRegistrationNumber` | **유지** | 법인등록번호 (한국 특화) |

### 4.3 주주 정보 (Shareholder)

**권장 구조**:
```turtle
:company a schema:Corporation ;
    clair:hasShareholder [
        a clair:ShareholderRole ;
        schema:name "홍길동" ;
        clair:shareholderRelationship "최대주주" ;
        clair:ownershipPercentage 35.5 ;
        clair:stockType "보통주" ;
    ] .
```

**Schema.org 대체**:
- shareholderName → `schema:name`

**Clair 유지** (도메인 특화):
- `clair:shareholderRelationship`
- `clair:ownershipPercentage`
- `clair:stockType`
- `clair:settlementDate`

### 4.4 대체 불가 속성

**네트워크 인프라** (schema.org 범위 외):
- `clair:ipAddress`
- `clair:networkAddress`
- `clair:ipClass`
- `clair:ipLocation`
- `clair:belongsTo`

> ⚠️ `txEdgeId`, `txDirection` 제거됨 - Transaction-IP 관계로 별도 모델링 필요

**한국 특화**:
- `clair:marketType` (KOSPI/KOSDAQ)
- `clair:accountingMonth`
- `clair:placeCode`
- `clair:placeLevel`

### 4.5 클래스 상속 최적화 (rdfs:subClassOf)

속성뿐 아니라 **클래스 상속 관계**도 schema.org 계층에 맞게 최적화합니다.

**검토 대상**:
```bash
# 현재 상속 관계 확인
grep "rdfs:subClassOf" ontology/clair/clair-v1.ttl
```

**Schema.org 클래스 계층 검색**:
```bash
cd ~/agentic-knowledge-base-by-seongsu/tools/schema-org
python3 schema_search.py "intangible" -t class -n 10
python3 schema_search.py "structured value" -t class -n 10
```

**최적화 판단 기준**:

| 현재 상속 | 검토 | 권장 대안 |
|-----------|------|----------|
| `schema:Thing` (너무 일반적) | ⚠️ 검토 필요 | 더 구체적인 클래스 찾기 |
| `schema:Intangible` | ✅ 적합 | 물리적 실체 없는 개념 |
| `schema:StructuredValue` | ✅ 적합 | 구조화된 데이터 값 |
| `schema:Action` | ✅ 적합 | 행위/이벤트 |
| `schema:CreativeWork` | ⚠️ 검토 필요 | 코드/스마트컨트랙트는 SoftwareApplication 고려 |

**예시: IP 엔티티 최적화**:
```turtle
# ❌ Before (너무 일반적)
clair:IPAddress rdfs:subClassOf schema:Thing .
clair:IPNetworkAddress rdfs:subClassOf schema:Thing .

# ✅ After (의미론적으로 적합)
clair:IPAddress rdfs:subClassOf schema:Intangible .        # 물리적 실체 없음
clair:IPNetworkAddress rdfs:subClassOf schema:StructuredValue .  # 구조화된 값
```

**Schema.org 주요 중간 클래스**:

| 클래스 | 용도 | 예시 |
|--------|------|------|
| `schema:Intangible` | 물리적 실체 없는 것 | 서비스, 예약, IP 주소 |
| `schema:StructuredValue` | 구조화된 데이터 표현 | 좌표, 가격 범위, 네트워크 주소 |
| `schema:Action` | 행위/이벤트 | 트랜잭션, 전송 |
| `schema:CreativeWork` | 창작물 | 문서, 코드 |
| `schema:SoftwareApplication` | 소프트웨어 | 스마트 컨트랙트 |
| `schema:FinancialProduct` | 금융 상품 | 토큰, DeFi 상품 |

---

## 5. TTL 파일 동기화 ⭐

### 5.1 동기화 대상

Clair 온톨로지 TTL은 **두 곳**에서 관리됩니다:

| 위치 | 역할 | 파일 |
|------|------|------|
| **clair-ontology** | 공식 소스 (Source of Truth) | `~/clair/clair-ontology/ontology/clair/clair-v1.ttl` |
| **AKB** | 문서화 + 참조용 사본 | `projects/clair/domain/ontology/clair-v1.ttl` |

### 5.2 동기화 규칙

> ⚠️ **clair-ontology가 항상 기준**입니다. AKB는 사본입니다.

**수정 순서**:
1. `clair-ontology` TTL 먼저 수정
2. 커밋/푸시
3. AKB TTL에 복사하여 동기화
4. AKB 커밋

**동기화 명령**:
```bash
# clair-ontology → AKB 동기화
cp ~/clair/clair-ontology/ontology/clair/clair-v1.ttl \
   ~/agentic-knowledge-base-by-seongsu/projects/clair/domain/ontology/clair-v1.ttl

# 동기화 확인 (차이 없어야 함)
diff ~/clair/clair-ontology/ontology/clair/clair-v1.ttl \
     ~/agentic-knowledge-base-by-seongsu/projects/clair/domain/ontology/clair-v1.ttl
```

### 5.3 동기화 체크리스트

온톨로지 작업 후:

- [ ] clair-ontology TTL 수정 완료
- [ ] clair-ontology history 문서 업데이트
- [ ] clair-ontology 커밋
- [ ] **AKB TTL 동기화** (`cp` 명령)
- [ ] AKB schema 문서 업데이트 (schemas/*.md)
- [ ] AKB 커밋

### 5.4 자주 하는 실수

| 실수 | 문제 | 해결 |
|------|------|------|
| AKB만 수정 | clair-ontology와 불일치 | 항상 clair-ontology 먼저 |
| 동기화 깜빡함 | 두 파일 내용 다름 | `diff`로 확인 후 `cp` |
| 부분 복사 | 일부만 반영됨 | 전체 파일 복사 |

---

## 6. 체크리스트

### 새 속성 추가 시

- [ ] schema-org-property-checker로 검색했는가?
- [ ] 유사도 0.55+ 속성이 있는가?
- [ ] Entity 분리가 필요한가?
- [ ] FrAML 설계 원칙에 맞는가?

### 새 클래스 추가 시

- [ ] 상속 클래스가 `schema:Thing`이 아닌지 확인
- [ ] schema-org-property-checker로 더 구체적인 상위 클래스 검색
- [ ] 의미론적으로 적합한 상속 관계 선택

### Role Reification 체크 (Schema.org 컨트리뷰터 관점)

- [ ] 관계에 속성 필요 → Role 패턴 사용
- [ ] Schema.org 표준 Role 재사용 (예: EmployeeRole)
- [ ] Custom Role은 명확한 근거 + rdfs:subClassOf schema:Role (예: clair:ShareholderRole)
- [ ] 같은 종류 관계는 같은 패턴 (일관성)
- [ ] Flat 관계는 단순 참조만 (속성 불가)

### 리뷰 완료 시

- [ ] clair-ontology TTL 수정 완료
- [ ] clair-ontology History 문서 업데이트
- [ ] clair-ontology 커밋
- [ ] **AKB TTL 동기화** (Section 5 참고)
- [ ] AKB schema 문서 업데이트
- [ ] AKB 커밋

---

## Related Documentation

- 📖 [Ontology Design Philosophy](./ontology-design-philosophy.md) - RDFS, Schema.org 원칙
- 📖 [FrAML Schema Vocabulary](./framl-schema-vocabulary.md) - 전체 온톨로지 구조
- 📖 [KYC Schema](./schemas/kyc.md) - Person 속성 (Schema.org 표준)
- 📖 [KYB Korea Schema](./schemas/kyb-korea.md) - Organization 속성
- 🔧 [Schema Search Tool](../../../../../../tools/schema-org/) - 벡터 검색 도구

---

*마지막 업데이트: 2026-01-14*
