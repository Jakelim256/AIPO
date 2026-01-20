---
title: "Lambda Admin Scheduler"
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/lambda-admin"
  - "layer/scheduler"
---

# Lambda Admin Scheduler

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **용도**: Lambda Admin 스케줄러 시스템 (6개 스케줄러)
- **포함 문서**: 6개 (6개 스케줄러 Node)
- **핵심 키워드**: 통계 수집, ES 동기화, 네트워크 발견, Label 동기화

📖 **상위 Hub**: [lambda-admin.md](../lambda-admin.md)

---

## 이 폴더의 문서들

Lambda Admin Scheduler는 **6개의 스케줄러**로 구성되며, 시간 분산을 통해 순차적으로 실행됩니다.

| 스케줄러 | 실행 시간 | 설명 |
|----------|----------|------|
| **BlockchainNetworkDiscoveryScheduler** | 01:00 KST | 새로운 블록체인 네트워크 발견 |
| **DataOtherIndexDiscoveryScheduler** | 02:00 KST | 커스텀 인덱스 발견 |
| **OtherDataIndexMetadataSyncScheduler** | 03:00 KST | 커스텀 인덱스 메타데이터 동기화 |
| **DataLabelHierarchySyncScheduler** | 04:00 KST | Label 계층 동기화 |
| **ServiceStatisticsScheduler** | 06:00 KST | 서비스 통계 집계 |
| **ChainIndexMetadataSyncScheduler** | 10분마다 | 체인 메타데이터 실시간 동기화 |

---

## 스케줄러 실행 타임라인

```mermaid
gantt
    title Lambda Admin Scheduler 실행 타임라인 (KST)
    dateFormat HH:mm
    axisFormat %H:%M

    section Network Discovery
    BlockchainNetworkDiscoveryScheduler :milestone, m1, 01:00, 0m

    section Other Index
    DataOtherIndexDiscoveryScheduler :milestone, m2, 02:00, 0m

    section Other Metadata
    OtherDataIndexMetadataSyncScheduler :milestone, m3, 03:00, 0m

    section Label Sync
    DataLabelHierarchySyncScheduler :milestone, m4, 04:00, 0m

    section Statistics
    ServiceStatisticsScheduler :milestone, m5, 06:00, 0m

    section Chain Metadata (실시간)
    ChainIndexMetadataSyncScheduler :active, t1, 00:00, 10m
    ChainIndexMetadataSyncScheduler :active, t2, 00:10, 10m
    ChainIndexMetadataSyncScheduler :active, t3, 00:20, 10m
```

**실행 순서**:
1. **01:00** - Network Discovery (새 체인 발견)
2. **02:00** - Other Index Discovery (커스텀 인덱스 발견)
3. **03:00** - Other Metadata Sync (커스텀 인덱스 메타데이터)
4. **04:00** - Label Hierarchy Sync (Label 계층 동기화)
5. **06:00** - Service Statistics (통계 집계)
6. **10분마다** - Chain Metadata Sync (체인 메타데이터 실시간)

**의존성**:
- Network Discovery → Chain Metadata Sync (새 체인 발견 후 메타데이터 동기화)
- Label Hierarchy Sync → Service Statistics (Label 동기화 후 통계 집계)

---

## 공통 패턴

### 1. Batch Processing (BATCH_SIZE=3)

**목적**: R2DBC Connection Pool 경합 방지

**모든 스케줄러는 BATCH_SIZE=3**을 사용:

```kotlin
companion object {
    /**
     * 배치 크기: R2DBC 커넥션 풀 크기(기본 10)보다 작게 설정
     * - 각 패턴 처리 시 DB 커넥션 1개 사용
     * - 외부 API 요청(로그인 등)이 동시에 발생할 수 있으므로 여유 확보
     * - 3개씩 병렬 처리하여 커넥션 풀 고갈 방지
     */
    private const val BATCH_SIZE = 3
}
```

**예시**:
```kotlin
indexPatterns.chunked(BATCH_SIZE).forEachIndexed { batchIndex, batch ->
    coroutineScope {
        batch.map { pattern ->
            async { syncIndexPattern(pattern) }
        }.awaitAll()
    }
}
```

### 2. 부분 실패 허용 (Partial Failure Tolerance)

**모든 스케줄러는 개별 실패를 허용**하고 계속 진행:

```kotlin
runCatching {
    processItem(item)
}.fold(
    onSuccess = { result -> logger.info("✓ Success: $item") },
    onFailure = { e -> logger.error("✗ Failed: $item - ${e.message}") }
)
// 다음 아이템 계속 처리
```

### 3. 자동 상태 관리

**ChainIndexMetadataSyncScheduler**만 자동 상태 관리 수행:
- LIVE ↔ DELAYED (1시간 threshold)

---

## Quick Start

### Use Case 1: 네트워크 및 인덱스 발견

1. Network Discovery - 새로운 블록체인 네트워크 자동 발견 (01:00 KST)
2. Other Index Discovery - 커스텀 인덱스 발견 (02:00 KST)
3. Other Metadata Sync - 커스텀 인덱스 메타데이터 동기화 (03:00 KST)

### Use Case 2: 메타데이터 동기화

1. Chain Metadata Sync - 체인 메타데이터 실시간 동기화 (10분마다)

### Use Case 3: Label 및 통계

1. Label Hierarchy Sync - Label 계층 동기화 (04:00 KST)
2. Service Statistics - 서비스 통계 집계 (06:00 KST)

---

## 구현 상세 (repo 참조)

> 각 스케줄러의 구현 상세는 clair-service-api-v2 repo에 있습니다.

```
clair-service-api-v2/knowledge/lambda-admin/scheduler/
├── scheduler.md                    # Hub
├── network-discovery.md            # BlockchainNetworkDiscoveryScheduler
├── other-index-discovery.md        # DataOtherIndexDiscoveryScheduler
├── other-metadata-sync.md          # OtherDataIndexMetadataSyncScheduler
├── label-hierarchy-sync.md         # DataLabelHierarchySyncScheduler
├── service-statistics.md           # ServiceStatisticsScheduler
└── chain-metadata-sync.md          # ChainIndexMetadataSyncScheduler
```

---

## 다음 단계

- 4-Layer 아키텍처 → [../4-layer-architecture.md](../4-layer-architecture.md)
- Label Sync를 보려면 → [../label-sync/label-sync.md](../label-sync/label-sync.md)
- 상위 Hub로 가려면 → [lambda-admin.md](../lambda-admin.md)
