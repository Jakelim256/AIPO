---
title: "Label Sync Architecture"
akb_type: node
status: active
tags:
  - "type/node"
  - "domain/lambda-admin"
  - "layer/label-sync"
  - "architecture"
---

# Label Sync Architecture

## TL;DR

- **2-Phase Batch Processing**: Phase 1 배치 처리 → Phase 2 개별 재처리 (실패 시)
- **PostgreSQL Cross-Database**: Application-level 동기화 (DB간 JOIN 불가)
- **데이터 규모**: lambda_admin.data_label (~200k) → Organization custom_tags (최대 10M)
- **핵심 전략**: 메타데이터 캐싱, 배치별 비교, 인덱스 활용, Connection Pool 제한

📖 **상위 Hub**: [label-sync.md](./label-sync.md)

---

## 시스템 개요

Label Sync는 **Lambda Admin의 마스터 레이블 데이터를 각 Organization의 서비스 DB로 동기화**하는 시스템입니다.

### 핵심 과제

| 과제 | 해결 방법 |
|------|-----------|
| **Cross-Database 제약** | Application-level 비교 및 동기화 |
| **대용량 데이터** (10M) | 메타데이터 캐싱 + 배치별 비교 |
| **동적 연결 관리** | 1:N Organization DB 연결 정보 |
| **보안** | RSA 암호화 패스워드 저장 |

### 데이터 플랫폼 팀 워크플로우

```
1. 데이터 플랫폼 팀 → CSV 파일 업로드 (Chainalysis, Elliptic 등)
   ↓
2. lambda_admin.data_label 테이블에 직접 INSERT (label_source='admin')
   ↓
3. Super Admin이 Label Sync 실행
   ↓
4. Organization별 custom_tags 테이블로 동기화
   ↓
5. Investigation API가 custom_tags 조회 (Tag 검색, Graph Enrichment)
```

---

## 시스템 아키텍처 다이어그램

```mermaid
graph TB
    subgraph "데이터 플랫폼 팀"
        DP[Data Platform Team<br/>마스터 레이블 관리]
    end

    subgraph "PostgreSQL Server"
        subgraph "lambda_admin DB"
            A[data_label 테이블<br/>~200,000 records<br/>label_source='admin']
        end

        subgraph "organization_1 DB (CLAIR)"
            B[(custom_tags<br/>5M+ records)]
        end

        subgraph "organization_2 DB (LES)"
            C[(custom_tags<br/>5M+ records)]
        end
    end

    subgraph "Lambda Admin API"
        API[Label Sync Service<br/>2-Phase Batch Processing]
    end

    subgraph "Frontend UI"
        UI[Label Sync Dashboard]
    end

    DP -->|INSERT/UPDATE<br/>마스터 레이블 등록| A
    A -->|SELECT<br/>Master 조회| API
    B -->|SELECT<br/>EXISTS 확인| API
    C -->|SELECT<br/>EXISTS 확인| API
    API -->|INSERT/UPDATE<br/>동기화| B
    API -->|INSERT/UPDATE<br/>동기화| C
    UI -->|HTTP Request<br/>동기화 실행| API
```

---

## Database 구조 (Multi-Database)

### 데이터베이스 관계

```
PostgreSQL Server(s)
├─ Database: lambda_admin (Super Admin)
│   ├─ data_label (마스터 레이블, ~200,000개)
│   ├─ organization (Organization 정보)
│   ├─ organization_database_connection (DB 연결 정보)
│   ├─ migration_log (동기화 이력)
│   ├─ migration_tracking (배치 단위 추적)
│   └─ migration_failed_records (실패 레코드 상세)
│
├─ Database: clair (CLAIR 서비스)
│   └─ custom_tags (5M+ records, CLAIR 전용)
│
├─ Database: les (LES 서비스)
│   └─ custom_tags (5M+ records, LES 전용)
│
└─ ... (추가 Organization DB)
```

### 동기화 방향

```
lambda_admin.data_label (Master)
    ↓
    ├─→ clair.custom_tags (Organization 1)
    ├─→ les.custom_tags (Organization 2)
    └─→ {org_n}.custom_tags (Organization N)
```

### 핵심 제약사항

- **PostgreSQL Cross-Database JOIN 불가능** → Application-level 비교 필수
- Organization별 DB 연결 정보 동적 관리 (1:N 관계)
- DB 패스워드 RSA 암호화 저장 및 복호화

---

## 테이블 스키마

### 1. organization_database_connection (1:1)

**목적**: Organization별 외부 DB 연결 정보 관리

```sql
CREATE TABLE organization_database_connection (
    id                    BIGSERIAL PRIMARY KEY,
    organization_id       BIGINT NOT NULL UNIQUE,  -- 1:1 관계

    -- 연결 정보
    host                  VARCHAR(255) NOT NULL,
    port                  INTEGER NOT NULL DEFAULT 5432,
    database_name         VARCHAR(255) NOT NULL,
    username              VARCHAR(255) NOT NULL,
    encrypted_password    TEXT NOT NULL,           -- RSA 암호화

    -- 연결 상태
    connection_status     VARCHAR(20) DEFAULT 'UNKNOWN',  -- CONNECTED, DISCONNECTED
    last_connected_at     TIMESTAMP WITH TIME ZONE,

    created_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

**암호화 방식**:
- 사용자 패스워드와 동일한 RSA 암호화 사용
- 공개키로 암호화 → DB 저장
- 개인키로 복호화 → 동적 DB 연결 생성

---

### 2. migration_log (동기화 실행 이력)

**목적**: 각 동기화 작업의 메인 로그

```sql
CREATE TABLE migration_log (
    id                    BIGSERIAL PRIMARY KEY,
    organization_id       BIGINT NOT NULL,
    connection_id         BIGINT NOT NULL,

    -- 실행 정보
    execution_id          VARCHAR(36) NOT NULL UNIQUE,  -- UUID
    status                VARCHAR(20) NOT NULL,  -- PENDING, RUNNING, COMPLETED, FAILED

    -- 통계
    total_records         INTEGER DEFAULT 0,
    processed_records     INTEGER DEFAULT 0,
    success_count         INTEGER DEFAULT 0,
    failed_count          INTEGER DEFAULT 0,

    -- 시간 정보
    started_at            TIMESTAMP WITH TIME ZONE,
    finished_at           TIMESTAMP WITH TIME ZONE,

    created_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

**상태 전이**:
```
PENDING → RUNNING → COMPLETED
                 → FAILED
                 → CANCELLED
```

---

### 3. migration_tracking (배치 단위 추적)

**목적**: 2-Phase 배치 처리 진행 상태 추적

```sql
CREATE TABLE migration_tracking (
    id                    BIGSERIAL PRIMARY KEY,
    migration_log_id      BIGINT NOT NULL,

    -- 배치 정보
    batch_number          INTEGER NOT NULL,              -- 배치 번호 (1, 2, 3, ...)
    batch_size            INTEGER NOT NULL DEFAULT 1000,

    -- 2-Phase 정보
    phase                 VARCHAR(10) NOT NULL,          -- PHASE_1, PHASE_2
    status                VARCHAR(20) NOT NULL,          -- PENDING, PROCESSING, COMPLETED, FAILED

    -- 오프셋 정보 (재시작용)
    start_offset          INTEGER NOT NULL,
    end_offset            INTEGER NOT NULL,

    created_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

**성능 개선**:
- 200,000건 동기화 → **migration_tracking 200개** 레코드만 생성
- 기존 200,000개 대비 **1000배 감소**

---

### 4. migration_failed_records (실패 레코드 상세)

**목적**: 실패한 개별 레코드만 상세 추적 (배치 실패 시에만 생성)

```sql
CREATE TABLE migration_failed_records (
    id                    BIGSERIAL PRIMARY KEY,
    migration_log_id      BIGINT NOT NULL,
    tracking_id           BIGINT,                        -- 어느 배치에서 실패했는지

    -- 실패한 레코드 정보
    data_label_id         BIGINT NOT NULL,               -- data_label.id
    label_name            VARCHAR(255),
    target_id             VARCHAR(255),
    provider              VARCHAR(100),

    -- 에러 정보
    error_code            VARCHAR(50),                   -- DUPLICATE_KEY, CONSTRAINT_VIOLATION, ...
    error_message         TEXT,

    created_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

**성능**:
- 성공한 배치는 생성 안 됨 (저장 공간 대폭 절약)
- 50건 실패 시 → 50개 레코드만 생성

---

### 5. label_sync_status (동기화 현황 캐시)

**목적**: Organization별 동기화 상태 요약 (UI 대시보드용)

```sql
CREATE TABLE label_sync_status (
    id                    BIGSERIAL PRIMARY KEY,
    organization_id       BIGINT NOT NULL UNIQUE,        -- 1:1 관계

    -- 동기화 통계
    total_labels          INTEGER DEFAULT 0,             -- 전체 레이블 수
    synced_labels         INTEGER DEFAULT 0,             -- 동기화된 개수
    pending_labels        INTEGER DEFAULT 0,             -- 미동기화 개수
    failed_labels         INTEGER DEFAULT 0,             -- 실패 개수

    -- 상태
    sync_status           VARCHAR(20) DEFAULT 'NEVER',   -- NEVER, SYNCED, PARTIAL, FAILED

    -- 마지막 동기화 정보
    last_sync_at          TIMESTAMP WITH TIME ZONE,
    last_sync_log_id      BIGINT,

    created_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
    updated_at            TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);
```

**갱신 시점**:
- 동기화 완료 시 자동 업데이트
- 사용자가 "새로고침" 버튼 클릭 시 재계산
- **스케줄러 자동 갱신**: 매일 KST 04:00

---

## 필드 매핑

### data_label → custom_tags

```
data_label                → custom_tags
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
name                      → name
description               → description
target_id                 → target_id
category_name             → category
provider_name             → provider
type                      → type
created_at                → created_at
scope_name                → (매핑 안 함, custom_tags에 없음)
(고정값 TRUE)              → is_stopping_point
(고정값 FALSE)             → continue_tracking
```

### UNIQUE 키 매핑

**data_label**: 5개 필드
```
(target_id, provider_name, scope_name, category_name, name)
```

**custom_tags**: 3개 필드
```
(name, target_id, provider)
```

**매칭 전략**: 3개 필드만 사용
```
(data_label.name, data_label.target_id, data_label.provider_name)
↕
(custom_tags.name, custom_tags.target_id, custom_tags.provider)
```

---

## Modified Label 판별 로직

### 1단계: 동일 레이블 식별 (UNIQUE 키 매칭)

```sql
SELECT name, target_id, provider, description, category
FROM custom_tags
WHERE (name, target_id, provider) IN (
    ('Binance Hot Wallet', '0x123...', 'Chainalysis'),
    ('Tornado Cash', '0xabc...', 'Chainalysis'),
    ...  -- 1000개
)
AND deleted_at IS NULL
```

### 2단계: 내용 변경 감지 (필드값 비교)

```kotlin
// Application-level 비교
val isModified = when {
    existing == null -> false  // Missing (Not Modified)
    existing.description != label.description -> true
    existing.category != label.categoryName -> true
    existing.type != label.type -> true
    else -> false  // Synced
}
```

### 판별 로직 요약

```
IF EXISTS (matching UNIQUE key)  // 1단계: 동일 레이블 찾기
    IF (description 다름 OR category 다름 OR type 다름)  // 2단계: 내용 변경 감지
        → Modified Label
    ELSE
        → Synced Label (이미 동기화됨)
ELSE
    → Missing Label (Organization에 없음)
```

---

## 2-Phase Batch Processing

### Phase 1: 배치 단위 빠른 처리

**목표**: 1000건을 한 번에 처리 (초고속)

```kotlin
try {
    // BEGIN TRANSACTION (Org DB)
    orgDbConnection.setAutoCommit(false)

    // Batch INSERT/UPDATE (1000건 한번에)
    batch.forEach { label ->
        INSERT INTO custom_tags (...)
        ON CONFLICT (name, target_id, provider)
        DO UPDATE SET ...
    }

    // COMMIT
    orgDbConnection.commit()

    // migration_tracking INSERT (1건만)
    INSERT INTO migration_tracking (
        migration_log_id, batch_number, phase='PHASE_1',
        status='COMPLETED', batch_size=1000
    )

} catch (e: Exception) {
    // ROLLBACK → Phase 2 진입
    orgDbConnection.rollback()
}
```

**성능**:
- 1000건당 ~2초 (대부분 케이스)
- migration_tracking INSERT: **1건만** (기존 1000건 대비 1000배 향상)

---

### Phase 2: 개별 레코드 처리 (Fallback)

**트리거**: Phase 1 실패 시 자동 진입

```kotlin
// Phase 1 실패 → Phase 2 자동 진입
var successCount = 0
val failedRecords = mutableListOf<FailedRecord>()

batch.forEach { label ->
    try {
        // BEGIN TRANSACTION
        orgDbConnection.setAutoCommit(false)

        // INSERT/UPDATE 1건
        INSERT INTO custom_tags (...) ON CONFLICT DO UPDATE ...

        // COMMIT
        orgDbConnection.commit()
        successCount++

    } catch (e: Exception) {
        // ROLLBACK
        orgDbConnection.rollback()
        failedRecords.add(FailedRecord(label, e.message))
    }
}

// migration_tracking INSERT (배치 요약 1건만)
INSERT INTO migration_tracking (
    migration_log_id, batch_number, phase='PHASE_2',
    status='COMPLETED', successful_count=950, failed_count=50
)

// migration_failed_records INSERT (실패한 50건만)
failedRecords.forEach { failed ->
    INSERT INTO migration_failed_records (
        migration_log_id, tracking_id, data_label_id,
        error_code, error_message
    )
}
```

**성능**:
- 1000건당 ~10초 (소수 케이스)
- migration_tracking INSERT: **1건** (배치 요약)
- migration_failed_records INSERT: **실패 건수만** (50건 실패 시 50개)

---

## 동기화 실행 플로우

### 전체 실행 순서

```mermaid
sequenceDiagram
    autonumber
    actor User as Super Admin
    participant FE as Lambda Admin FE
    participant API as Label Sync API
    participant AdminDB as lambda_admin DB
    participant OrgDB as Organization DB

    User->>FE: "Sync All" 버튼 클릭 (CLAIR)
    FE->>API: POST /api/v1/label-sync/organizations/{orgId}/sync

    API->>AdminDB: SELECT organization_database_connection
    AdminDB-->>API: CLAIR DB 연결 정보

    API->>API: RSA 복호화(DB 패스워드)

    API->>AdminDB: BEGIN TRANSACTION<br/>INSERT INTO migration_log<br/>(status='RUNNING')
    AdminDB-->>API: execution_id

    Note over API: 2-Phase Batch Processing<br/>배치별 비교 + UPSERT

    loop Master 배치별 처리 (BATCH_SIZE=1000)
        API->>AdminDB: SELECT data_label<br/>LIMIT 1000 OFFSET {offset}
        AdminDB-->>API: 1000건

        API->>OrgDB: SELECT EXISTS<br/>WHERE (name, target_id, provider) IN (:keys)
        OrgDB-->>API: EXISTS 결과

        API->>API: Missing/Modified 판별

        Note over API: Phase 1: 배치 단위 빠른 처리

        API->>OrgDB: BEGIN TRANSACTION
        API->>OrgDB: Batch INSERT/UPDATE (1000건)

        alt Phase 1 성공
            API->>OrgDB: COMMIT
            API->>AdminDB: INSERT migration_tracking<br/>(phase=PHASE_1, status=COMPLETED)
        else Phase 1 실패
            API->>OrgDB: ROLLBACK

            Note over API: Phase 2: 개별 처리 진입

            loop 각 레코드 개별 처리 (1000번)
                API->>OrgDB: BEGIN → INSERT/UPDATE → COMMIT/ROLLBACK
            end

            API->>AdminDB: INSERT migration_tracking<br/>(phase=PHASE_2, successful=950, failed=50)
            API->>AdminDB: Bulk INSERT migration_failed_records (50건)
        end
    end

    API->>AdminDB: UPDATE migration_log<br/>SET status='COMPLETED'

    API-->>FE: SyncResultResponse
    FE-->>User: 동기화 완료 메시지
```

---

## 실패한 배치 재실행 (Retry Failed)

### Organization 식별 방법

```
Q: 실패한 레코드를 어느 Organization DB에 넣을지 어떻게 아나?
A: execution_id로 자동 식별!

데이터 흐름:
1. 동기화 실행 시
   POST /api/v1/label-sync/organizations/1/sync (CLAIR)
   → migration_log에 execution_id 생성
   → organization_id=1, database_name='clair' 함께 저장

2. 이력 조회 (UI에서)
   GET /api/v1/label-sync/history
   → Response: [{ executionId, organizationName: "CLAIR", failedCount: 50 }]

3. Retry 버튼 클릭
   POST /api/v1/label-sync/retry-failed/{executionId}
                                          ↑ execution_id 전달

4. Backend 처리
   SELECT organization_id, database_name
   FROM migration_log
   WHERE execution_id = :executionId
   → organization_id=1 (CLAIR), database_name='clair' 확인
   → CLAIR DB 연결 생성
   → 해당 Organization DB에만 재시도
```

### 재시도 플로우

```
1. migration_failed_records에서 실패 레코드 조회
   SELECT data_label_id
   FROM migration_failed_records mfr
   JOIN migration_tracking mt ON mt.id = mfr.tracking_id
   WHERE mt.migration_log_id = (
       SELECT id FROM migration_log WHERE execution_id = :executionId
   )

2. 실패한 50건만 재동기화
   - 새로운 execution_id 생성
   - 2-Phase 동일하게 적용:
     * Phase 1: 50건 Batch INSERT 시도
     * Phase 2 (실패 시): 개별 처리

3. 성공 시 기존 migration_tracking 상태 업데이트
   UPDATE migration_tracking SET status='RETRIED'
   WHERE migration_log_id = (old_migration_log_id)

4. 새로운 migration_log 생성
   INSERT INTO migration_log (execution_id, status='COMPLETED', ...)
```

---

## 성능 최적화 전략

### 1. 메타데이터 캐싱

**문제**: 천만 건 custom_tags 전체 비교 시 응답 시간 5초 이상

**해결**: label_sync_status 테이블로 동기화율 사전 계산

```kotlin
// AS-IS: 천만 건 전체 비교 (~5초)
val totalLabels = dataLabelRepository.count()
val existingTags = orgDbTemplate.select("SELECT * FROM custom_tags").collectList().awaitSingle()
val syncRate = calculateSyncRate(totalLabels, existingTags)  // 메모리 부족 위험

// TO-BE: 캐시된 메타데이터 조회 (~50ms)
val syncStatus = labelSyncStatusRepository.findByOrganizationId(orgId).awaitSingle()
return SyncStatusResponse(syncStatus.syncRate, syncStatus.lastSyncAt)
```

**응답 속도**: ~5초 → ~50ms (**100배 개선**)

---

### 2. 배치별 비교

**문제**: 200,000건 Master를 한 번에 메모리 로드 시 OOM 위험

**해결**: 1000건씩 배치 단위 EXISTS 쿼리

```kotlin
// AS-IS: 전체 로드 (메모리 위험)
val allMasterLabels = dataLabelRepository.findAll().collectList().awaitSingle()  // 200k

// TO-BE: 배치별 처리
val masterLabels = dataLabelRepository.findAll()
    .buffer(BATCH_SIZE)  // 1000건씩
    .collect { batch ->
        val keys = batch.map { Triple(it.name, it.targetId, it.providerName) }
        val existingTags = orgDbTemplate.sql(
            "SELECT ... WHERE (name, target_id, provider) IN (:keys)"
        ).bind("keys", keys).fetch().all().collectList().awaitSingle()
        // 배치별 비교
    }
```

**메모리 사용량**: ~2GB → ~100MB

---

### 3. 인덱스 활용

**custom_tags UNIQUE 인덱스**:
```sql
CREATE UNIQUE INDEX idx_custom_tags_unique
ON custom_tags(name, target_id, provider)
WHERE deleted_at IS NULL;
```

**EXISTS 쿼리 최적화**:
```sql
-- ✅ UNIQUE 인덱스 활용 (빠름)
SELECT name, target_id, provider, description, category
FROM custom_tags
WHERE (name, target_id, provider) IN (
    ('Binance', '0x123...', 'Chainalysis'),
    ...  -- 1000개
)
AND deleted_at IS NULL

-- ❌ 전체 스캔 (느림, 절대 사용 금지)
SELECT * FROM custom_tags WHERE deleted_at IS NULL
```

**쿼리 속도**: ~5초 → ~100ms (**50배 개선**)

---

### 4. Connection Pool 제한

**설정**: Organization당 최대 5개 연결

```kotlin
val connectionFactory = ConnectionFactories.get(
    ConnectionFactoryOptions.builder()
        .option(ConnectionFactoryOptions.DRIVER, "postgresql")
        .option(ConnectionFactoryOptions.HOST, config.host)
        .option(ConnectionFactoryOptions.PORT, config.port)
        .option(ConnectionFactoryOptions.DATABASE, config.databaseName)
        .option(ConnectionFactoryOptions.USER, config.username)
        .option(ConnectionFactoryOptions.PASSWORD, decryptedPassword)
        .option(ConnectionFactoryOptions.MAX_SIZE, 5)  // Connection Pool 최대 5개
        .build()
)
```

**이유**: Organization DB별 Connection Pool 과다 생성 방지

---

## 관련 파일 (repo 참조)

**Service**:
- `api/label/service/sync/LabelSyncOrchestrationService.kt` - 동기화 오케스트레이션
- `api/label/service/sync/DataLabelBatchProcessor.kt` - 2-Phase Batch Processing
- `api/label/service/sync/OrganizationDbConnectionService.kt` - DB 연결 관리

**Repository**:
- `common/repository/OrganizationDatabaseConnectionRepository.kt` - DB 연결 정보
- `common/repository/MigrationLogRepository.kt` - 동기화 이력
- `common/repository/MigrationTrackingRepository.kt` - 배치 추적
- `common/repository/MigrationFailedRecordsRepository.kt` - 실패 레코드
- `common/repository/LabelSyncStatusRepository.kt` - 동기화 현황 캐시

---

## 다음 단계

- Label Sync Hub → [label-sync.md](./label-sync.md)
- Scheduler 상세 → [../scheduler/scheduler.md](../scheduler/scheduler.md)
- 4-Layer 아키텍처 → [../4-layer-architecture.md](../4-layer-architecture.md)
- 상위 Hub로 가려면 → [../lambda-admin.md](../lambda-admin.md)
