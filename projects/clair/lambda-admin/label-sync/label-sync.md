---
title: "Label Sync"
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/lambda-admin"
  - "project/label-sync"
---

# Label Sync

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **용도**: Label 동기화 프로젝트 (PostgreSQL Cross-DB)
- **포함 문서**: 3개 (architecture, migration-guide, database-schema)
- **핵심 키워드**: 2-Phase Batch Processing, Cross-DB, migration_tracking

📖 **상위 Hub**: [lambda-admin.md](../lambda-admin.md)

---

## 이 폴더의 문서들

Label Sync 프로젝트는 **PostgreSQL Cross-Database 동기화 시스템**입니다.

| 문서 | 설명 |
|------|------|
| [architecture.md](./architecture.md) | 테이블 설계, 시퀀스 다이어그램, 2-Phase Batch Processing |

> 구현 상세 (migration-guide, database-schema)는 repo 참조

---

## 프로젝트 개요

### 목적

Lambda Admin의 마스터 라벨 데이터(`lambda_admin.data_label`)를 각 Organization의 서비스 DB(`custom_tags`)로 동기화하는 **모니터링 및 실행 기능**

### Organization = 런칭된 서비스

- **CLAIR**: PostgreSQL DB `clair` 사용 (자체 custom_tags)
- **LES**: PostgreSQL DB `les` 사용 (자체 custom_tags)
- 각 Organization마다 독립적인 DB와 custom_tags 테이블 보유

### 핵심 과제

- PostgreSQL Cross-Database 제약 → **Application-level 비교 및 동기화**
- Organization별 DB 연결 정보 동적 관리 (1:N 관계)
- DB 패스워드 RSA 암호화 저장 및 복호화

### 데이터 규모

- `lambda_admin.data_label`: ~200,000건 (label_source='admin')
- **Organization별 custom_tags: 최대 1,000만 건** (admin + user 라벨 혼재)

---

## 2-Phase Batch Processing

Label Sync의 핵심 성능 최적화 전략:

### Phase 1: Batch 단위 빠른 처리

- 1000건 Batch INSERT/UPDATE 시도
- 성공 시: `migration_tracking` 1건만 INSERT (초고속)
- 대부분의 배치가 Phase 1에서 성공 (800개 중 790개)

### Phase 2: 개별 레코드 처리 (Fallback)

- Phase 1 실패 시 자동 진입
- 개별 레코드별 재처리 (1000번 루프)
- 성공/실패 정확히 구분
- `migration_tracking` 1건 + `migration_failed_records` N건 INSERT

### 성능 개선

- `migration_tracking` INSERT: 배치당 1건 (기존 1000건 대비 **1000배 향상**)
- 200,000건 동기화 → `migration_tracking` **200개** (기존 200,000개 대비 **1000배 감소**)
- `migration_failed_records`: 실패 레코드만 (50건 실패 시 50개만)

📖 상세: [architecture.md](./architecture.md)

---

## 동기화 플로우

### 1. Organization DB 연결

```kotlin
// 1. Organization DB 연결 정보 조회
val connection = organizationDatabaseConnectionRepository
    .findByOrganizationId(organizationId)
    .awaitSingle()

// 2. RSA 복호화로 DB 패스워드 획득
val password = rsaService.decrypt(connection.encryptedPassword)

// 3. 동적 R2DBC ConnectionFactory 생성
val connectionFactory = createConnectionFactory(
    host = connection.dbHost,
    port = connection.dbPort,
    database = connection.dbName,
    username = connection.dbUser,
    password = password
)
```

### 2. Migration Log 시작

```kotlin
// migration_log 시작 기록
val migrationId = migrationLogRepository.insert(
    organizationId = organizationId,
    sourceDb = "lambda_admin",
    targetDb = connection.dbName,
    status = "in_progress"
).awaitSingle()
```

### 3. 배치별 동기화 (2-Phase)

```kotlin
data_label.chunked(BATCH_SIZE).forEachIndexed { batchIndex, batch ->
    // Phase 1: Batch INSERT 시도
    try {
        orgDbConnection.setAutoCommit(false)
        batch.forEach { label -> INSERT INTO custom_tags ... }
        orgDbConnection.commit()

        // 성공 시 migration_tracking 1건만 INSERT
        migrationTrackingRepository.insert(
            migrationId = migrationId,
            batchNumber = batchIndex + 1,
            status = "success",
            recordCount = 1000
        )
    } catch (e: Exception) {
        // Phase 2: 개별 레코드 처리
        orgDbConnection.rollback()

        val (successCount, failedRecords) = batch.mapIndexed { idx, label ->
            runCatching {
                orgDbConnection.setAutoCommit(false)
                INSERT INTO custom_tags (label)
                orgDbConnection.commit()
            }.fold(
                onSuccess = { successCount++ },
                onFailure = { failedRecords.add(label) }
            )
        }

        // migration_tracking 배치 요약 1건 INSERT
        migrationTrackingRepository.insert(
            migrationId = migrationId,
            batchNumber = batchIndex + 1,
            status = "partial_failure",
            successfulCount = successCount,
            failedCount = failedRecords.size
        )

        // migration_failed_records 실패 레코드만 INSERT
        migrationFailedRecordsRepository.bulkInsert(
            failedRecords.map { label ->
                MigrationFailedRecord(
                    dataLabelId = label.id,
                    errorMessage = ...,
                    conflictType = ...
                )
            }
        )
    }
}
```

### 4. Migration Log 완료

```kotlin
migrationLogRepository.update(
    migrationId = migrationId,
    status = "completed",
    insertedRecords = 199950,
    failedRecords = 50
)
```

---

## Failed Batch Retry

실패한 레코드만 재시도:

### Organization 자동 식별

```kotlin
// 1. UI에서 migration_id 획득
POST /api/v1/label-sync/retry-failed/123

// 2. Backend에서 Organization 자동 식별
val migration = migrationLogRepository.findById(123).awaitSingle()
val organizationId = migration.organizationId  // Organization 자동 식별!
val targetDb = migration.targetDb              // "clair"

// 3. CLAIR DB 연결 생성
val connection = organizationDatabaseConnectionRepository
    .findByOrganizationId(organizationId)
    .awaitSingle()

// 4. 실패한 레코드만 재시도
val failedLabelIds = migrationFailedRecordsRepository
    .findByMigrationId(123)
    .map { it.dataLabelId }
    .collectList()
    .awaitSingle()

// 5. 새로운 migration #124 생성 후 재시도 (2-Phase 동일 적용)
```

**장점**:
- **효율성**: 50건 실패 시 50건만 재시도 (200,000건 전체 재동기화 불필요)
- **추적성**: `migration_failed_records`에 실패 레코드 상세 이력
- **유연성**: 에러 원인 해결 후 선택적 재시도 가능

📖 상세: [architecture.md](./architecture.md)

---

## 주요 테이블

### lambda_admin DB

| 테이블 | 역할 |
|--------|------|
| `data_label` | 마스터 라벨 (~200,000건) |
| `organization_database_connection` | Organization별 DB 연결 정보 (RSA 암호화) |
| `migration_log` | 전체 migration 요약 통계 |
| `migration_tracking` | 배치(1000건 단위) 추적 |
| `migration_failed_records` | 실패한 개별 레코드만 상세 추적 |
| `label_sync_status` | Organization별 동기화율 캐시 |

### Organization DB (CLAIR, LES 등)

| 테이블 | 역할 |
|--------|------|
| `custom_tags` | 동기화 대상 (5M+ records) |

---

## Quick Start

### Use Case 1: 아키텍처 이해

1. [architecture.md](./architecture.md) - 2-Phase Batch Processing, 시퀀스 다이어그램

### Use Case 2: 마이그레이션 절차

1. `clair-service-api-v2/knowledge/lambda-admin/label-sync/migration-guide.md`

### Use Case 3: DB 스키마

1. `clair-service-api-v2/knowledge/lambda-admin/label-sync/database-schema.md`

---

## 다음 단계

- 아키텍처를 보려면 → [architecture.md](./architecture.md)
- Scheduler를 보려면 → [../scheduler/scheduler.md](../scheduler/scheduler.md)
- 4-Layer 아키텍처 → [../4-layer-architecture.md](../4-layer-architecture.md)
- 상위 Hub로 가려면 → [lambda-admin.md](../lambda-admin.md)
