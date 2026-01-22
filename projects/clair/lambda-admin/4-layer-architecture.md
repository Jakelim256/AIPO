---
title: "4-Layer Data Architecture"
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/lambda-admin"
  - "architecture"
---

# 4-Layer Data Architecture

## TL;DR

Lambda Admin의 모든 데이터는 4-Layer 계층 구조로 관리됩니다.

- **4-Layer 구조**: Provider → Domain → Type → Data
- **핵심 철학**: 데이터 형태(온톨로지/라벨), 저장소(ES/PG/Virtuoso)와 **무관하게** 하나의 시야로 관리
- **용어 매핑**: Scope(코드) = Domain(UI), Category(코드) = Type(UI)
- **권한 제어**: Type 단위로 Organization별 접근 권한 부여
- **통일된 구조**: Chain, Label, Other 모두 동일한 계층 구조 적용

---

## 핵심 원칙: 4-Layer는 메타 분류 체계

### 데이터 형태와 독립

4-Layer는 **온톨로지든 라벨이든** 동일하게 적용됩니다:

| 데이터 형태 | 구조 | 4-Layer 적용 |
|------------|------|-------------|
| **온톨로지** | Subject-Predicate-Object (RDF) | 동일하게 분류 |
| **라벨** | entityId → tag (단순 태그) | 동일하게 분류 |

```
"lambda256의 모든 데이터" → 온톨로지 + 라벨 모두 조회
"ethereum Domain" → 온톨로지 + 라벨 모두 조회
"scam Type" → 온톨로지 + 라벨 모두 조회
```

### 저장소와 독립

4-Layer는 **물리 저장소가 뭐든** 동일하게 적용됩니다:

| 저장소 | 용도 | 4-Layer 적용 |
|--------|------|-------------|
| **Elasticsearch** | 온톨로지 (Chain, Other) | 동일 |
| **PostgreSQL** | 라벨 (Label Mart) | 동일 |
| **Virtuoso** (미래) | 온톨로지 Hot Storage | 동일 |
| **ClickHouse** (미래) | 온톨로지 Cold Storage | 동일 |

> **저장소 진화**: 온톨로지 데이터는 ES → Virtuoso + ClickHouse로 전환 예정. 4-Layer 분류 체계는 변하지 않고, Data 레이어가 가리키는 물리 저장소만 바뀜.

---

## 계층 구조 개요

```
Provider (데이터 제공자)
  └─ Domain (데이터 도메인)
      └─ Type (데이터 타입)
          └─ Data (실제 데이터)
```

### 계층별 역할

| 계층 | 역할 | 예시 | UI 표시명 | 코드/테이블명 |
|------|------|------|-----------|--------------|
| **Provider** | 데이터 제공자 | lambda256, chainalysis, kisa | Provider | data_provider |
| **Domain** | 데이터 도메인 | bitcoin, ethereum, kyb, kyc | Domain | data_scope |
| **Type** | 데이터 타입 | transfer, trade, korea-organization | Type | data_category |
| **Data** | 실제 데이터 | ES 인덱스, PostgreSQL 레이블 | - | - |

### 구체적 계층 예시

**Lambda256 (Chain + Other Data)**:
```
Lambda256 (Provider)
  ├─ ethereum (Domain - Chain)
  │   ├─ transfer (Type) ⭐
  │   ├─ trade (Type) ⭐
  │   ├─ bridge-deposit (Type) ⭐
  │   └─ blockchain-account (Type) ⭐
  │
  ├─ bitcoin (Domain - Chain)
  │   ├─ utxo-move (Type) ⭐
  │   └─ blockchain-account (Type) ⭐
  │
  ├─ kyb (Domain - Other)
  │   └─ korea-organization (Type) 🔷
  │
  └─ kyc (Domain - Other)
      ├─ identity (Type) 🔷
      └─ service-user (Type) 🔷
```

**Chainalysis (Label Data)**:
```
Chainalysis (Provider)
  └─ chain-domain (Domain)
      ├─ scam (Type)
      └─ hack (Type)
```

> **⭐ = Chain Data** (ES 블록체인 인덱스) | **🔷 = Other Data** (DataService 인덱스)

---

## 용어 매핑 (코드 vs UI)

**중요**: 코드와 DDL은 기존 용어를 유지하지만, UI에서는 새로운 용어로 표시됩니다.

| 개념 | 코드/테이블명 | UI 표시명 | 설명 |
|------|--------------|----------|------|
| Layer 2 | `data_scope` | **Domain** | 데이터 도메인 (bitcoin, kyb 등) |
| Layer 3 | `data_category` | **Type** | 데이터 타입 (transfer, korea-organization 등) |

**이유**:
- **Domain**: "Scope"보다 데이터의 도메인 영역을 더 명확히 표현
- **Type**: "Category"보다 구체적인 데이터 타입을 더 직관적으로 표현

**기술 부채**: 코드 리팩토링 시 테이블명도 `data_domain`, `data_type`으로 변경 예정

---

## Provider 유형 (예시)

| Provider | 유형 | 주요 Domain | 설명 |
|----------|------|-------------|------|
| **lambda256** | Chain + Other | ethereum, bitcoin, kyb, kyc | 블록체인 + 비즈니스 데이터 |
| **chainalysis** | Label | chain-domain | 리스크/범죄 레이블 |
| **kisa** | Other | kyc | KYC/Compliance 데이터 |
| **dart** | Other | kyb | DART 공시 기업 정보 |

> 전체 목록: Lambda Admin UI 또는 `data_provider` 테이블 참조

---

## Domain 유형 (예시)

### 1. Protocol Domain (블록체인별)

| Domain | 설명 |
|--------|------|
| `bitcoin` | Bitcoin 네트워크 데이터 |
| `ethereum` | Ethereum 네트워크 데이터 |
| `tron` | Tron 네트워크 데이터 |
| `solana` | Solana 네트워크 데이터 |

### 2. Other Domain (체인 무관)

| Domain | 설명 |
|--------|------|
| `kyb` | Know Your Business (기업 정보) |
| `kyc` | Know Your Customer (개인 정보) |
| `logistics` | 물류 데이터 |
| `cex-organization` | 거래소 조직 정보 |

> 전체 목록: `data_scope` 테이블 참조

---

## 권한 제어

Lambda Admin은 **Type 단위로 권한을 제어**합니다.

### 권한 부여 예시

```
CLAIR Organization:
  ├─ lambda256/ethereum/transfer → READ (허용)
  ├─ lambda256/ethereum/trade → READ (허용)
  ├─ lambda256/bitcoin/utxo-move → READ (거부)
  └─ lambda256/kyb/korea-organization → READ (허용)

LES Organization:
  ├─ lambda256/ethereum/transfer → READ (허용)
  ├─ lambda256/ethereum/trade → READ (거부)
  └─ lambda256/kyc/identity → READ (허용)
```

**권한 종류**: `READ` (현재는 조회만 지원)

---

## 유연한 확장

4-Layer 구조는 **새로운 데이터 추가가 용이**합니다:

1. **새로운 Provider 추가**: TRM Labs, Elliptic 등
2. **새로운 Domain 추가**: Polygon, Arbitrum 등
3. **새로운 Type 추가**: NFT Transfer, Staking 등
4. **Organization 권한 부여**: 새 Type에 대한 권한 즉시 부여 가능

---

## DataService 인덱스 명명 규칙

Other Data(비블록체인)는 **인덱스명에서 4-Layer를 자동 파싱**합니다:

```
dataservice_{provider}_{domain}_{type}[_{version}]_{timestamp}
```

### 파싱 예시

**인덱스**: `dataservice_dart_kyb_korea-organization_202512`

```
dataservice    → (protocol)
dart           → Provider  (data_provider)
kyb            → Domain    (data_scope)
korea-organization → Type  (data_category)
202512         → timestamp
```

> **자동 등록**: 스케줄러가 ES에서 `dataservice_*` 패턴 인덱스를 스캔하여 4-Layer 자동 등록

> **구현 상세** (DDL, Repository, Scheduler): `clair-service-api-v2` repo 참조

---

## 다음 단계

- 상위 Hub로 가려면 → [lambda-admin.md](./lambda-admin.md)
- Label Sync 아키텍처 → [label-sync/architecture.md](./label-sync/architecture.md)
