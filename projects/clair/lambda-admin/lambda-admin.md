---
title: "Lambda Admin"
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/lambda-admin"
  - "platform/backend"
---

# Lambda Admin

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **용도**: Lambda Admin 플랫폼 (Super Admin 백오피스)
- **포함 문서**: 3개 (API, Scheduler, Label Sync)
- **핵심 키워드**: API 도메인, 스케줄러, Label 동기화

---

## 이 폴더의 문서들

Lambda Admin은 **3개의 주요 서브시스템**으로 구성됩니다:

| 서브시스템 | 설명 | 문서 |
|-----------|------|------|
| **API** | 13개 도메인 (auth, user, organization, chain 등) | (repo 참조) |
| **Scheduler** | 6개 스케줄러 (통계 수집, ES 동기화, 네트워크 발견 등) | [scheduler.md](./scheduler/scheduler.md) |
| **Label Sync** | Label 데이터 동기화 시스템 (PostgreSQL Cross-DB) | [label-sync.md](./label-sync/label-sync.md) |

### 핵심 아키텍처 문서

| 문서 | 설명 |
|------|------|
| [4-layer-architecture.md](./4-layer-architecture.md) | Provider → Domain → Type → Data 계층 구조 |
| [label-sync/architecture.md](./label-sync/architecture.md) | 2-Phase Batch Processing 상세 설계 |

---

## 시스템 아키텍처

Lambda Admin은 **Super Admin 백오피스 시스템**으로, 고객사 관리, 블록체인 인덱스 패턴 관리, 레이블 데이터 관리, 대시보드 통계 등의 기능을 제공합니다.

### 핵심 역할

- **Network Data 관리** (Elasticsearch): 블록체인 네트워크 데이터 인덱스 패턴 관리
- **Label Data 관리** (PostgreSQL): Chainalysis, Elliptic 등 외부 레이블 데이터 관리
- **고객사 권한 관리**: Organization별 데이터 접근 권한 제어 (4-Layer 구조)
- **통계 수집 및 시각화**: 서비스 사용 현황 대시보드

### 3대 서브시스템 관계도

```mermaid
graph TB
    subgraph "Lambda Admin Platform"
        subgraph "API (Port 8000)"
            A[API 13개 도메인]
            A1[auth - JWT 인증]
            A2[user - 사용자 관리]
            A3[organization - 고객사 관리]
            A4[chain - 블록체인 인덱스 패턴]
            A5[label - 레이블 데이터]
            A6[dashboard - 통계 대시보드]
            A7[catalog - 데이터 카탈로그]
            A8[audit - 감사 로그]
            A --> A1
            A --> A2
            A --> A3
            A --> A4
            A --> A5
            A --> A6
            A --> A7
            A --> A8
        end

        subgraph "Scheduler (Port 8001)"
            S[Scheduler 6개]
            S1[BlockchainNetworkDiscoveryScheduler<br/>01:00 KST]
            S2[DataOtherIndexDiscoveryScheduler<br/>02:00 KST]
            S3[OtherDataIndexMetadataSyncScheduler<br/>03:00 KST]
            S4[DataLabelHierarchySyncScheduler<br/>04:00 KST]
            S5[ServiceStatisticsScheduler<br/>06:00 KST]
            S6[ChainIndexMetadataSyncScheduler<br/>10분마다]
            S --> S1
            S --> S2
            S --> S3
            S --> S4
            S --> S5
            S --> S6
        end

        subgraph "Label Sync (진행 중)"
            L[Label Sync]
            L1[PostgreSQL Cross-DB 동기화]
            L2[lambda_admin.data_label → org.custom_tags]
            L --> L1
            L --> L2
        end
    end

    subgraph "External Systems"
        ES[(Elasticsearch)]
        PG[(PostgreSQL)]
        CLAIR[CLAIR Service]
        LES[LES Service]
    end

    A4 --> ES
    S1 --> ES
    S2 --> ES
    S3 --> ES
    S6 --> ES

    A --> PG
    S4 --> PG
    S5 --> PG
    L --> PG

    S5 --> CLAIR
    S5 --> LES
```

### 데이터 저장 전략

**Elasticsearch (Network Data)**:
- 블록체인 네트워크 데이터 (transfer_action, trade_action 등)
- 인덱스 패턴: `ethereum_mainnet_blockchain_transfer_action*`
- 시간 기반 인덱스: `ethereum_mainnet_blockchain_transfer_action_20240901`

**PostgreSQL (Label Data + Metadata)**:
- 외부 레이블 데이터 (Chainalysis, Elliptic, TRM Labs 등)
- 고객사 정보, 사용자 정보, 권한 정보
- 통계 데이터 (`service_daily_statistics`)
- 블록체인 인덱스 메타데이터 (`blockchain_network_index`)

---

## Quick Start

### Use Case 1: API 도메인 이해

1. 4-Layer 권한 시스템 → [4-layer-architecture.md](./4-layer-architecture.md)
2. 구현 상세 → `clair-service-api-v2/knowledge/lambda-admin/api/`

### Use Case 2: Scheduler 이해

1. [scheduler/scheduler.md](./scheduler/scheduler.md) - 스케줄러 개요 + 실행 순서
2. 구현 상세 → `clair-service-api-v2/knowledge/lambda-admin/scheduler/`

### Use Case 3: Label Sync 프로젝트 이해

1. [label-sync/label-sync.md](./label-sync/label-sync.md) - Label 동기화 개요
2. [label-sync/architecture.md](./label-sync/architecture.md) - 2-Phase Batch Processing
3. 구현 상세 → `clair-service-api-v2/knowledge/lambda-admin/label-sync/`

---

## 주요 특징

### 1. 4-Layer 데이터 구조

Lambda Admin의 핵심 아키텍처:

```
Provider (데이터 제공자)
  └─ Scope (데이터 범위)
      └─ Category (데이터 카테고리)
          └─ Label/Index (실제 데이터)
```

**예시**:
```
Lambda256 (Provider)
  └─ network (Scope)
      └─ ethereum-data (Category)
          └─ ethereum_mainnet_blockchain_transfer_action* (Index Pattern)
```

📖 상세: [4-layer-architecture.md](./4-layer-architecture.md)

### 2. 자동 상태 관리

ChainIndexMetadataSyncScheduler가 블록체인 인덱스의 상태를 자동 관리:
- **LIVE**: 1시간 이내 데이터 있음
- **DELAYED**: 1시간 이상 데이터 없음

### 3. 배치 처리 전략

모든 스케줄러는 **BATCH_SIZE=3**을 사용하여 R2DBC Connection Pool 경합을 방지합니다.

📖 상세: [scheduler/scheduler.md](./scheduler/scheduler.md)

---

## 구현 상세 (repo 참조)

> Lambda Admin 구현 상세는 clair-service-api-v2 repo에 있습니다.

```
clair-service-api-v2/knowledge/lambda-admin/
├── lambda-admin.md           # Hub
├── api/
│   ├── api.md                # API 13개 도메인 개요
│   ├── organization/
│   │   ├── 4-layer-architecture.md  # ⭐ 4-Layer 상세
│   │   └── permission-control.md
│   └── chain/
│       └── auto-status-management.md
├── scheduler/
│   └── scheduler.md          # 6개 스케줄러 개요
└── label-sync/
    ├── architecture.md       # ⭐ 2-Phase Batch Processing 상세
    └── database-schema.md
```

---

## 다음 단계

- 4-Layer 권한 구조 → [4-layer-architecture.md](./4-layer-architecture.md)
- Scheduler를 보려면 → [scheduler/scheduler.md](./scheduler/scheduler.md)
- Label Sync 프로젝트를 보려면 → [label-sync/label-sync.md](./label-sync/label-sync.md)
- 상위 Hub로 가려면 → [clair.md](../clair.md)
