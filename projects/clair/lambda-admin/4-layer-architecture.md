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
- **용어 매핑**: Scope(코드) = Domain(UI), Category(코드) = Type(UI)
- **권한 제어**: Type 단위로 Organization별 접근 권한 부여
- **통일된 구조**: Chain, Label, Other 모두 동일한 계층 구조 적용
- **유연한 확장**: 새로운 Provider/Domain/Type 추가 용이

📖 **상위 Hub**: [lambda-admin.md](./lambda-admin.md)

---

## 계층 구조 개요

Lambda Admin은 **4-Layer 계층 구조**로 모든 데이터를 관리합니다:

```
Provider (데이터 제공자)
  └─ Domain (데이터 도메인)
      └─ Type (데이터 타입)
          └─ Data (실제 데이터)
```

### 계층별 역할

| 계층 | 역할 | 예시 | UI 표시명 | 코드/테이블명 |
|------|------|------|-----------|--------------|
| **Provider** | 데이터 제공자 | lambda256, dart, chainalysis, kisa | Provider | data_provider |
| **Domain** | 데이터 도메인 | bitcoin, ethereum, kyb, kyc, logistics | Domain | data_scope |
| **Type** | 데이터 타입 | transfer, trade, korea-organization, identity | Type | data_category |
| **Data** | 실제 데이터 | Elasticsearch 인덱스, PostgreSQL 레이블 | - | - |

---

## 용어 매핑 (코드 vs UI)

**중요**: 코드와 DDL은 기존 용어를 유지하지만, UI에서는 새로운 용어로 표시됩니다.

| 개념 | 코드/테이블명 | UI 표시명 | 설명 |
|------|--------------|----------|------|
| Layer 2 | `data_scope` | **Domain** | 데이터 도메인 (bitcoin, kyb 등) |
| Layer 3 | `data_category` | **Type** | 데이터 타입 (transfer, korea-organization 등) |

**예시**:
```
코드: lambda256 / scope:ethereum / category:transfer
UI:   lambda256 / Domain:ethereum / Type:transfer

코드: dart / scope:kyb / category:korea-organization
UI:   dart / Domain:kyb / Type:korea-organization
```

**이유**:
- **Domain**: "Scope"보다 데이터의 도메인 영역을 더 명확히 표현
- **Type**: "Category"보다 구체적인 데이터 타입을 더 직관적으로 표현

**기술 부채**: 코드 리팩토링 시 테이블명도 `data_domain`, `data_type`으로 변경 예정

---

## Provider (데이터 제공자)

Lambda Admin은 **여러 Provider 유형**을 관리합니다:

| Provider | 유형 | 주요 Domain | 설명 |
|----------|------|-----------|------|
| **lambda256** | Chain + Other | bitcoin, ethereum, tron, kyb, kyc, logistics | 블록체인 네트워크 + 기타 데이터 |
| **chainalysis** | Label | chain-domain | 외부 레이블 데이터 (Risk, Compliance) |
| **kisa** | Other | test-kisa-domain | KYC/KYB/Compliance 데이터 (테스트) |
| **vv** | Chain | tron | 특정 블록체인 데이터 |

---

## Domain (데이터 도메인)

Domain은 **2가지 유형**으로 나뉩니다:

### 1. Protocol Domain (블록체인별)

각 블록체인 프로토콜별 독립 Domain (코드: `data_scope`)

| Domain | Types 예시 | 설명 |
|--------|-----------|------|
| `bitcoin` | utxo-move, blockchain-account, spent-utxo-record, account-asset-movement | Bitcoin 네트워크 데이터 |
| `bnb` | transfer, trade, blockchain-account, fungible-token | BNB Chain 데이터 |
| `ethereum` | transfer, trade, bridge-deposit, bridge-withdraw, blockchain-account, fungible-token | Ethereum 네트워크 데이터 |
| `kaia` | transfer, trade, blockchain-account, fungible-token | Kaia (Klaytn) 네트워크 데이터 |
| `solana` | transfer, bridge-deposit | Solana 네트워크 데이터 |
| `tron` | transfer, trade, bridge-deposit, bridge-withdraw, blockchain-account, fungible-token | Tron 네트워크 데이터 |

### 2. Other Domain (체인 무관)

Business Data + Identity Data (코드: `data_scope`)

| Provider | Domain | Types 예시 | 설명 |
|----------|--------|-----------|------|
| lambda256 | `kyb` | korea-organization | Know Your Business (기업 정보) |
| lambda256 | `kyc` | identity, service-user | Know Your Customer (개인 정보) |
| lambda256 | `logistics` | order, shipment, warehouse | 물류 데이터 |
| lambda256 | `cex-organization` | binance-organization, upbit-organization | 거래소 조직 정보 |
| chainalysis | `chain-domain` | scam, hack | 리스크/범죄 레이블 |

---

## Type (데이터 타입)

Type은 **2가지 유형**으로 나뉩니다 (코드: `data_category`):

### 1. Chain Data (Elasticsearch 원시 데이터)

블록체인 네트워크 로우 데이터

| Type | 설명 | ES 인덱스 패턴 예시 |
|------|------|---------------------|
| `transfer` | 토큰 전송 | `ethereum_mainnet_blockchain_transfer_action*` |
| `trade` | DEX 거래 | `ethereum_mainnet_blockchain_trade_action*` |
| `bridge-deposit` | 브리지 입금 | `ethereum_mainnet_blockchain_bridge_deposit_action*` |
| `bridge-withdraw` | 브리지 출금 | `ethereum_mainnet_blockchain_bridge_withdraw_action*` |
| `blockchain-account` | 블록체인 계정 | `ethereum_mainnet_blockchain_account*` |
| `fungible-token` | 토큰 메타데이터 | `ethereum_mainnet_fungible_token*` |
| `utxo-move` (Bitcoin) | UTXO 이동 | `bitcoin_mainnet_utxo_move_action*` |

### 2. Other Data (DataService 인덱스)

비블록체인 데이터 (KYB, KYC, Logistics 등)

**인덱스 명명 규칙**: `dataservice_{provider}_{domain}_{type}[_{version}]_{timestamp}`

| Type | 설명 | DataService 인덱스 예시 |
|------|------|---------------------|
| `korea-organization` | 한국 기업 정보 (DART) | `dataservice_dart_kyb_korea-organization_202512` |
| `identity` | 개인 신원 정보 | `dataservice_lambda256_kyc_identity_202512` |
| `service-user` | 서비스 사용자 | `dataservice_lambda256_kyc_service-user_202512` |
| `order` | 물류 주문 정보 | `dataservice_cj-logistics_logistics_order_202601` |
| `shipment` | 물류 배송 정보 | `dataservice_cj-logistics_logistics_shipment_202601` |
| `binance-organization` | Binance 조직 정보 | `dataservice_lambda256_cex-organization_binance-organization_202512` |

---

## 권한 제어

Lambda Admin은 **Type 단위로 권한을 제어**합니다 (코드: `data_category`).

### 권한 부여 예시

```
CLAIR Organization:
  ├─ lambda256/ethereum/transfer → READ ✅
  ├─ lambda256/ethereum/trade → READ ✅
  ├─ lambda256/tron/transfer → READ ✅
  ├─ lambda256/bitcoin/utxo-move → READ ❌ (권한 없음)
  └─ lambda256/kyb/korea-organization → READ ✅

LES Organization:
  ├─ lambda256/ethereum/transfer → READ ✅
  ├─ lambda256/ethereum/trade → READ ❌ (권한 없음)
  ├─ lambda256/tron/transfer → READ ❌ (권한 없음)
  └─ lambda256/kyc/identity → READ ✅
```

**권한 종류**: `READ` (현재는 조회만 지원)

---

## 통일 구조

모든 Provider는 **동일한 4-Layer 구조**를 따릅니다:

### Lambda256 (Chain + Other Data)

```
Lambda256 (Provider)
  ├─ ethereum (Scope - Chain)
  │   ├─ transfer (Category) ⭐
  │   │   └─ ES: ethereum_mainnet_blockchain_transfer_action*
  │   ├─ trade (Category) ⭐
  │   │   └─ ES: ethereum_mainnet_blockchain_trade_action*
  │   ├─ bridge-deposit (Category) ⭐
  │   ├─ bridge-withdraw (Category) ⭐
  │   ├─ blockchain-account (Category) ⭐
  │   └─ fungible-token (Category) ⭐
  │
  ├─ bitcoin (Scope - Chain)
  │   ├─ utxo-move (Category) ⭐
  │   ├─ blockchain-account (Category) ⭐
  │   ├─ spent-utxo-record (Category) ⭐
  │   └─ account-asset-movement (Category) ⭐
  │
  ├─ tron (Scope - Chain)
  │   ├─ transfer (Category) ⭐
  │   ├─ trade (Category) ⭐
  │   ├─ bridge-deposit (Category) ⭐
  │   └─ ...
  │
  ├─ kyb (Scope - Other)
  │   └─ korea-organization (Category) 🔷
  │       └─ DataService: dataservice_dart_kyb_korea-organization*
  │
  ├─ kyc (Scope - Other)
  │   ├─ identity (Category) 🔷
  │   └─ service-user (Category) 🔷
  │
  ├─ logistics (Scope - Other)
  │   ├─ order (Category) 🔷
  │   ├─ shipment (Category) 🔷
  │   └─ warehouse (Category) 🔷
  │
  └─ cex-organization (Scope - Other)
      ├─ binance-organization (Category) 🔷
      └─ upbit-organization (Category) 🔷
```

**⭐ = Chain Data (Elasticsearch 블록체인 인덱스)**
**🔷 = Other Data (DataService 인덱스)**

### Chainalysis (Label Data)

```
Chainalysis (Provider)
  └─ chain-domain (Scope)
      ├─ scam (Category)
      │   └─ Ponzi scheme ABC → 0x1a2b3c4d5...
      └─ hack (Category)
          └─ DeFi Hack 2024 → 0x4d4d4d4d4...
```

### VV (Chain Data)

```
VV (Provider)
  └─ tron (Scope)
      ├─ cex (Category)
      └─ ... (기타 카테고리)
```

---

## DataService 인덱스 통합

Lambda Admin은 **DataService 인덱스**를 자동 파싱하여 4-Layer 구조로 등록합니다.

### 인덱스 명명 규칙

```
dataservice_{provider}_{scope}_{category}[_{version}]_{timestamp}
```

### 파싱 예시

**인덱스**: `dataservice_dart_kyb_korea-organization_202512`

```
split("_"):
[0] dataservice         (protocol)
[1] dart                (provider) → data_provider 테이블에서 조회/생성
[2] kyb                 (scope)    → data_scope 테이블에서 조회/생성
[3] korea-organization  (category) → data_category 테이블에서 조회/생성
[4] 202512              (timestamp)
```

### 스케줄러 자동 등록

**DataOtherIndexDiscoveryScheduler** (매일 02:00 KST):
1. Elasticsearch에서 `dataservice_*` 패턴 인덱스 스캔
2. 인덱스명 파싱 (provider, scope, category 추출)
3. `data_provider`, `data_scope`, `data_category` 자동 생성
4. Organization 권한 부여 가능 상태로 등록

---

## 유연한 확장

4-Layer 구조는 **새로운 데이터 추가가 용이**합니다:

### 1. 새로운 Provider 추가

```sql
INSERT INTO data_provider (name, description)
VALUES ('trm-labs', 'TRM Labs Compliance Data');
```

### 2. 새로운 Scope 추가

```sql
INSERT INTO data_scope (name, description, provider_id)
VALUES ('polygon', 'Polygon Chain', 1);  -- lambda256 Provider
```

### 3. 새로운 Category 추가

```sql
INSERT INTO data_category (name, description, scope_id, index_pattern)
VALUES ('nft-transfer', 'NFT Transfer Actions', 1, 'ethereum_mainnet_nft_transfer_action*');
```

### 4. Organization 권한 부여

```sql
INSERT INTO organization_category_permission (organization_id, data_category_id, permission_type)
VALUES (1, 100, 'READ');  -- CLAIR에게 nft-transfer 권한 부여
```

---

## 코드 위치 (repo 참조)

**테이블 스키마**:
- `db_migration/lambda_admin/api/src/main/resources/db/migration/V*.0__create_4layer_tables.sql`

**Entity**:
- `apps/lambda_admin/api/src/.../common/entity/DataProviderEntity.kt`
- `apps/lambda_admin/api/src/.../common/entity/DataScopeEntity.kt`
- `apps/lambda_admin/api/src/.../common/entity/DataCategoryEntity.kt`
- `apps/lambda_admin/api/src/.../common/entity/OrganizationCategoryPermissionEntity.kt`

**Repository**:
- `apps/lambda_admin/api/src/.../common/repository/DataProviderRepository.kt`
- `apps/lambda_admin/api/src/.../common/repository/DataScopeRepository.kt`
- `apps/lambda_admin/api/src/.../common/repository/DataCategoryRepository.kt`
- `apps/lambda_admin/api/src/.../common/repository/OrganizationCategoryPermissionRepository.kt`

**Scheduler**:
- `apps/lambda_admin/scheduler/src/.../BlockchainNetworkDiscoveryScheduler.kt` (Chain 데이터 자동 발견)
- `apps/lambda_admin/scheduler/src/.../DataOtherIndexDiscoveryScheduler.kt` (DataService 인덱스 자동 파싱)

---

## 다음 단계

- 상위 Hub로 가려면 → [lambda-admin.md](./lambda-admin.md)
- Scheduler 상세 → [scheduler/scheduler.md](./scheduler/scheduler.md)
- Label Sync 상세 → [label-sync/label-sync.md](./label-sync/label-sync.md)
