---
title: Category Index Mapping - Lambda Admin 권한 시스템 연동
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/storage"
---
# Category Index Mapping - Lambda Admin 권한 시스템 연동

## TL;DR

Lambda Admin 권한 시스템과 ES 인덱스 연동 설계입니다.

- **CategoryIndexMapping**: Category → (Network + ManagedIndexType) 권한 범위 정의
- **IndexMetadataService**: (Network + ManagedIndexType + 날짜) → 실제 ES 인덱스 선택
- **핵심**: 두 시스템은 중복이 아닌 협력 관계 (권한 범위 지정 + 쿼리 최적화)

## 목차

- [1. 개요](#1-개요)
- [2. 전체 데이터 흐름](#2-전체-데이터-흐름)
- [3. IndexMetadataService vs CategoryIndexMapping](#3-indexmetadataservice-vs-categoryindexmapping)
- [4. CategoryIndexMapping 설계](#4-categoryindexmapping-설계)
- [5. 통합 아키텍처](#5-통합-아키텍처)
- [6. 사용 예시](#6-사용-예시)
- [7. FAQ](#7-faq)

---

## 1. 개요

Investigation API의 Data Access Permission 시스템은 **두 가지 독립적인 시스템**을 조합하여 동작합니다:

1. **CategoryIndexMapping** (권한 범위 지정 레이어)
   - Lambda Admin Category → (Network + ManagedIndexType) 매핑
   - 사용자가 **어떤 네트워크**의 **어떤 종류의 인덱스**에 접근할 수 있는지 정의
   - 정적 Enum 기반

2. **IndexMetadataService** (쿼리 최적화 레이어)
   - (Network + ManagedIndexType + 날짜 범위) → 정확한 인덱스 리스트
   - ES 쿼리 성능 최적화
   - DB 기반 동적 메타데이터

### 올바른 플로우

```
Category → (Network + ManagedIndexType) → IndexMetadataService → 정확한 ES Index
```

### 왜 두 시스템이 필요한가?

**중복이 아니라 협력 관계**입니다:

- **CategoryIndexMapping**: "이 Category는 어떤 네트워크의 어떤 종류의 인덱스에 접근 가능한가?" (권한 범위 지정)
- **IndexMetadataService**: "해당 네트워크+타입의 특정 날짜 범위 데이터는 어떤 인덱스에 있는가?" (쿼리 최적화)

---

## 2. 전체 데이터 흐름

### 2.1 아키텍처 개요

#### 플로우 1: Organization 권한 동기화 및 Role 생성

```mermaid
sequenceDiagram
    participant LA as Lambda Admin
    participant Webhook as Webhook Handler
    participant OrgRepo as OrganizationDataAccessPermissionRepository
    participant Admin as Client Admin UI
    participant RoleService as RoleService
    participant DataRepo as DataAccessPermissionRepository
    participant MappingRepo as RoleDataAccessPermissionRepository

    %% 1. Lambda Admin → Organization Permission 동기화
    LA->>Webhook: POST /webhooks/permissions-changed
    Note over LA,Webhook: Organization 권한 변경 알림
    Webhook->>OrgRepo: updateIsActiveByOrganizationId(isActive=false)
    Note over Webhook,OrgRepo: 기존 권한 전체 비활성화 (Soft Delete)
    Webhook->>OrgRepo: save(new permissions, isActive=true)
    Note over Webhook,OrgRepo: 새로운 권한 목록 저장

    %% 2. Role 생성 (Organization 범위 내에서)
    Admin->>RoleService: POST /roles (CreateRoleRequest)
    Note over Admin,RoleService: dataAccessPermissions 포함
    RoleService->>OrgRepo: findByOrganizationId(orgId)
    Note over RoleService,OrgRepo: Organization 전체 권한 범위 조회
    RoleService->>RoleService: 교집합 계산 (요청 ∩ Organization 범위)
    RoleService->>DataRepo: save(filtered permissions)
    Note over RoleService,DataRepo: 항상 새로운 레코드 생성
    RoleService->>MappingRepo: save(role ↔ permissions 매핑)
    Note over RoleService,MappingRepo: roles_data_access_permissions 테이블
    RoleService-->>Admin: RoleResponse
```

#### 플로우 2: User 검색 요청 처리

```mermaid
sequenceDiagram
    participant User as User (검색 요청)
    participant Router as SearchRouter
    participant Handler as SearchHandler
    participant Checker as DataAccessPermissionChecker
    participant DataRepo as DataAccessPermissionRepository
    participant CategoryMap as CategoryIndexMapping
    participant IndexMeta as IndexMetadataService
    participant ES as Elasticsearch

    User->>Router: GET /search/transactions?network=ethereum
    Router->>Handler: searchTransactions(request)

    %% 1. 권한 확인
    Handler->>Checker: getEffectivePermissions(userId)
    Checker->>DataRepo: findByRoleId(user.roleId)
    Note over Checker,DataRepo: User의 Role Permission 조회
    DataRepo-->>Checker: List<DataAccessPermissionEntity>
    Note over DataRepo,Checker: categoryName + startDate + endDate
    Checker->>Checker: Ontology 타입 필터링
    Checker->>Checker: 요청 네트워크와 매칭
    Checker-->>Handler: List<AllowedPermission>

    %% 2. CategoryIndexMapping: Category → Network + ManagedIndexType
    Handler->>CategoryMap: findByCategory(categoryName)
    Note over Handler,CategoryMap: Category → Network + ManagedIndexType
    CategoryMap-->>Handler: network + managedTypes + additionalIndices

    %% 3. IndexMetadataService: 정확한 인덱스 조회
    Handler->>IndexMeta: findIndicesForQuery(network, managedType, from, to)
    Note over Handler,IndexMeta: Permission 시간 범위 전달
    IndexMeta-->>Handler: 정확한 인덱스 리스트
    Note over IndexMeta,Handler: Action 인덱스 (날짜 필터링 O)

    Handler->>Handler: 마스터 데이터 인덱스 추가
    Note over Handler: 날짜 필터링 X

    %% 4. ES 쿼리 실행
    Handler->>ES: search(indices, query)
    ES-->>Handler: 검색 결과
    Handler-->>Router: SearchResponse
    Router-->>User: SearchResponse
```

### 3.2 단계별 상세 설명

#### Step 1: Lambda Admin → Organization Permission 동기화

**트리거:** Lambda Admin에서 Organization 권한 변경 (계약 업데이트)

**Webhook 처리:**
```kotlin
@PostMapping("/api/v1/webhooks/super-admin/permissions-changed")
suspend fun syncOrganizationPermissions(request: WebhookRequest) {
    // 1. 기존 권한 전체 비활성화 (Soft Delete, Race Condition 방지)
    organizationDataAccessPermissionRepository
        .updateIsActiveByOrganizationId(
            organizationId = request.organizationId,
            isActive = false,
            updatedAt = Instant.now()
        )

    // 2. 새로운 권한 목록 저장
    val entities = request.dataPermissions.flatMap { provider ->
        provider.scopes.flatMap { scope ->
            scope.categories.map { category ->
                OrganizationDataAccessPermissionEntity(
                    organizationId = request.organizationId,
                    lambdaAdminProviderId = provider.providerId,
                    lambdaAdminScopeId = scope.scopeId,
                    lambdaAdminCategoryId = category.categoryId,
                    providerName = provider.providerName,
                    scopeName = scope.scopeName,
                    categoryName = category.categoryName,  // "ethereum-data", "tron-data", ...
                    categoryType = CategoryType.valueOf(category.categoryType.uppercase()),
                    storageType = StorageType.valueOf(scope.storageType.uppercase()),
                    startDate = category.startDate?.toInstant(),
                    endDate = category.endDate?.toInstant(),
                    isActive = true,
                    lastSyncedAt = Instant.now()
                )
            }
        }
    }

    organizationDataAccessPermissionRepository.saveAll(entities)
}
```

**결과 (DB):**
```sql
-- organization_data_access_permissions 테이블
| id | organization_id | category_name  | start_date | end_date | is_active |
|----|-----------------|----------------|------------|----------|-----------|
| 1  | 100            | ethereum-data  | 2024-01-01 | NULL     | true      |
| 2  | 100            | tron-data      | 2024-01-01 | NULL     | true      |
| 3  | 100            | bitcoin-data   | 2024-01-01 | NULL     | true      |
```

#### Step 2: Role 생성 (Organization 범위 내에서)

**트리거:** Client Admin이 Role 생성 요청

**교집합 계산 로직:**
```kotlin
@PostMapping("/api/v1/roles")
suspend fun createRole(
    @AuthenticationPrincipal user: UserPrincipal,
    @RequestBody request: CreateRoleRequestDTO
): RoleResponse {
    // 1. Organization 전체 권한 범위 조회
    val organizationPermissions = organizationDataAccessPermissionRepository
        .findByOrganizationIdAndIsActive(user.organizationId, isActive = true)

    // 2. 요청된 Permission과 Organization 범위의 교집합 계산
    val filteredPermissions = request.dataAccessPermissions?.mapNotNull { requestPermission ->
        // Organization에 해당 Category가 있는지 확인
        val orgPermission = organizationPermissions.find {
            it.categoryName == requestPermission.categoryName
        } ?: return@mapNotNull null  // Organization 범위 밖 → 거부

        // 시간 범위도 Organization 범위 내인지 확인
        val effectiveStartDate = maxOf(
            requestPermission.startDate ?: Instant.MIN,
            orgPermission.startDate ?: Instant.MIN
        )
        val effectiveEndDate = minOf(
            requestPermission.endDate ?: Instant.MAX,
            orgPermission.endDate ?: Instant.MAX
        )

        // Organization 범위 내에서만 Permission 생성
        DataAccessPermissionEntity(
            lambdaAdminProviderId = requestPermission.providerId,
            lambdaAdminScopeId = requestPermission.scopeId,
            lambdaAdminCategoryId = requestPermission.categoryId,
            providerName = requestPermission.providerName,
            scopeName = requestPermission.scopeName,
            categoryName = requestPermission.categoryName,
            categoryType = requestPermission.categoryType,
            storageType = requestPermission.storageType,
            startDate = effectiveStartDate,
            endDate = effectiveEndDate
        )
    } ?: emptyList()

    // 3. DataAccessPermission 저장 (항상 새로운 레코드)
    val savedPermissions = dataAccessPermissionRepository.saveAll(filteredPermissions)

    // 4. Role 생성
    val role = roleRepository.save(
        RoleEntity(
            name = request.name,
            description = request.description,
            organizationId = user.organizationId
        )
    )

    // 5. Role ↔ DataAccessPermission 매핑
    val mappings = savedPermissions.map { permission ->
        RoleDataAccessPermissionEntity(
            roleId = role.id!!,
            dataAccessPermissionId = permission.id!!
        )
    }
    roleDataAccessPermissionRepository.saveAll(mappings)

    return RoleResponse.from(role, savedPermissions)
}
```

**예시 시나리오:**

```kotlin
// Organization 권한: ethereum-data (2024-01-01 ~ 무제한), tron-data (2024-01-01 ~ 무제한)
// Admin이 요청: ethereum-data (2024-06-01 ~ 2024-12-31), bitcoin-data (전체)

// 결과:
// ✅ ethereum-data (2024-06-01 ~ 2024-12-31) → Organization 범위 내 ∩ 요청
// ❌ bitcoin-data → Organization 범위 밖 (거부)
```

**결과 (DB):**
```sql
-- data_access_permissions 테이블
| id | category_name  | start_date | end_date   |
|----|----------------|------------|------------|
| 10 | ethereum-data  | 2024-06-01 | 2024-12-31 |

-- roles_data_access_permissions 테이블 (N:M 매핑)
| role_id | data_access_permission_id |
|---------|---------------------------|
| 5       | 10                        |
```

#### Step 3: User 검색 요청 처리

**트리거:** User가 검색 API 호출

**전체 플로우:**
```kotlin
@GetMapping("/api/v1/search/transactions")
suspend fun searchTransactions(
    @AuthenticationPrincipal user: UserPrincipal,
    request: TransactionSearchRequest
): SearchResponse {
    // ========== 1. User의 Role Permission 조회 ==========
    val permissions = dataAccessPermissionRepository.findByRoleId(user.roleId)
    // 결과: [
    //   DataAccessPermissionEntity(
    //     categoryName = "ethereum-data",
    //     startDate = 2024-06-01,
    //     endDate = 2024-12-31
    //   )
    // ]

    // ========== 2. CategoryIndexMapping: Category → Network + ManagedIndexType ==========
    val allIndices = permissions.flatMap { permission ->
        val category = CategoryIndexMapping.findByCategory(permission.categoryName)
            ?: return@flatMap emptyList()

        // category.network = Network.ETHEREUM
        // category.managedTypes = [TRANSFER_ACTION, TRADE_ACTION, BRIDGE_DEPOSIT_ACTION, ...]

        // ========== 3. IndexMetadataService: 정확한 인덱스 조회 ==========
        // 사용자 요청 시간 범위 ∩ Permission 시간 범위
        val effectiveFrom = maxOf(
            request.timeFrom ?: LocalDate.MIN,
            permission.startDate?.toLocalDate() ?: LocalDate.MIN
        )
        val effectiveTo = minOf(
            request.timeTo ?: LocalDate.MAX,
            permission.endDate?.toLocalDate() ?: LocalDate.MAX
        )

        // ManagedIndexType별로 정확한 인덱스 조회 (날짜 필터링 O)
        val actionIndices = category.managedTypes.flatMap { managedType ->
            indexMetadataService.findIndicesForQuery(
                network = category.network,
                managedType = managedType,
                from = effectiveFrom,  // 2024-06-01 (permission의 시간 범위!)
                to = effectiveTo       // 2024-12-31
            )
        }
        // 결과: [
        //   "ethereum_mainnet_blockchain_transfer_action_from20240601to20240615_20240601",
        //   "ethereum_mainnet_blockchain_transfer_action_from20240616to20240630_20240616",
        //   "ethereum_mainnet_blockchain_trade_action__20240627",
        //   ...
        // ]

        // 마스터 데이터 추가 (날짜 필터링 X)
        val masterIndices = category.additionalIndices
        // 결과: [
        //   "ethereum_mainnet_blockchain_account",
        //   "ethereum_mainnet_fungible_token"
        // ]

        actionIndices + masterIndices
    }.distinct()

    // ========== 4. ES 쿼리 실행 ==========
    return elasticsearchClient.search(
        indices = allIndices.joinToString(","),
        query = buildQuery(request)
    )
}
```

### 3.3 시간 범위 적용 순서

**3단계 필터링:**

```
1. Organization Permission (Lambda Admin이 설정)
   ↓
2. Role Permission (Admin이 요청, Organization 범위 내)
   ↓
3. User 검색 요청 (User가 요청, Role 범위 내)
```

**예시:**
```kotlin
// 1. Organization Permission: ethereum-data (2024-01-01 ~ 무제한)
OrganizationDataAccessPermissionEntity(
    categoryName = "ethereum-data",
    startDate = 2024-01-01,
    endDate = null
)

// 2. Role Permission: ethereum-data (2024-06-01 ~ 2024-12-31)
//    → Organization 범위 내에서 더 좁게 설정
DataAccessPermissionEntity(
    categoryName = "ethereum-data",
    startDate = 2024-06-01,
    endDate = 2024-12-31
)

// 3. User 검색 요청: 2024-07-01 ~ 2024-08-31
//    → Role 범위 내에서 더 좁게 요청
TransactionSearchRequest(
    timeFrom = 2024-07-01,
    timeTo = 2024-08-31
)

// 최종 적용 시간 범위: 2024-07-01 ~ 2024-08-31 (교집합)
val effectiveFrom = maxOf(request.timeFrom, permission.startDate)  // 2024-07-01
val effectiveTo = minOf(request.timeTo, permission.endDate)        // 2024-08-31

// IndexMetadataService 호출
indexMetadataService.findIndicesForQuery(
    network = Network.ETHEREUM,
    managedType = ManagedIndexType.TRANSFER_ACTION,
    from = effectiveFrom,  // 2024-07-01
    to = effectiveTo       // 2024-08-31
)
// 결과: ["ethereum_mainnet_blockchain_transfer_action_from20240701to20240715_20240701",
//       "ethereum_mainnet_blockchain_transfer_action_from20240716to20240731_20240716",
//       "ethereum_mainnet_blockchain_transfer_action_from20240801to20240815_20240801"]
```

### 2.4 핵심 포인트

1. **OrganizationDataAccessPermissionRepository**: Lambda Admin이 설정한 Organization 전체 범위
   - Webhook으로 동기화
   - Soft Delete로 Race Condition 방지

2. **DataAccessPermissionRepository**: Role별 권한 (Organization 범위 내)
   - Admin이 Role 생성 시 교집합 계산
   - 항상 새로운 레코드 생성 (재사용 X)

3. **CategoryIndexMapping**: Category → Network + ManagedIndexType 매핑만
   - 시간 범위는 처리하지 않음
   - DataAccessPermissionEntity의 startDate/endDate를 IndexMetadataService에 전달

4. **IndexMetadataService**: 정확한 인덱스 리스트 반환
   - Network + ManagedIndexType + 시간 범위로 조회
   - DB 기반 동적 메타데이터

---

## 3. IndexMetadataService vs CategoryIndexMapping

### 3.1 비교표

| 구분 | IndexMetadataService | CategoryIndexMapping |
|------|----------------------|----------------------|
| **목적** | ES 쿼리 최적화 (날짜 기반 정확한 인덱스 선택) | 권한 범위 지정 (Category → Network + ManagedIndexType 매핑) |
| **레이어** | 인프라 레이어 (성능 최적화) | 비즈니스 레이어 (권한 관리) |
| **데이터 소스** | DB (`index_metadata` 테이블) | Enum (정적 매핑) |
| **입력** | Network + ManagedIndexType + 날짜 범위 | Category Name (Lambda Admin) |
| **출력** | 정확한 인덱스 리스트 (날짜 필터링) | Network + ManagedIndexType 리스트 + 추가 인덱스 |
| **업데이트** | 동적 (Batch가 주기적으로 DB 업데이트) | 정적 (새 블록체인 추가 시 코드 수정) |
| **사용 시점** | ES 쿼리 실행 직전 | 권한 체크 단계 (IndexMetadataService 호출 전) |
| **캐싱** | 메모리 캐시 (1시간 주기 갱신) | JVM 메모리 (Enum) |
| **관련 문서** | `index-level-caching-system.md` | `data-access-permission.md` |

### 3.2 IndexMetadataService 상세

**목적:** ES 쿼리 성능 최적화

**핵심 기능:**
- Wildcard 패턴 대신 정확한 인덱스 리스트 반환
- 날짜 범위로 인덱스 필터링 (파티셔닝된 인덱스 대응)
- 2-group caching: confirmed(`dataRangeTo` != null) vs unconfirmed(`dataRangeTo` == null)

**사용 예시:**
```kotlin
// 2025년 1월 15일 ~ 31일 Tron 전송 액션 조회
val indices = indexMetadataService.findIndicesForQuery(
    network = Network.TRON,
    managedType = ManagedIndexType.TRANSFER_ACTION,
    from = LocalDate.of(2025, 1, 15),
    to = LocalDate.of(2025, 1, 31)
)
// 결과:
// ["tron_mainnet_blockchain_transfer_action_from20250101to20250115_20250101",
//  "tron_mainnet_blockchain_transfer_action_from20250116to20250131_20250116"]
```

**장점:**
- ✅ 정확한 인덱스만 쿼리 → 성능 향상
- ✅ Wildcard 패턴 사용 안 함 → ES 부하 감소
- ✅ 동적 업데이트 → 새 인덱스 자동 반영

### 3.3 CategoryIndexMapping 상세

**목적:** Lambda Admin 권한 시스템 연동 - 권한 범위 지정

**핵심 기능:**
- Lambda Admin Category → (Network + ManagedIndexType 리스트 + 추가 인덱스) 매핑
- 권한 범위 지정: Category가 어떤 네트워크의 어떤 종류의 인덱스에 접근 가능한지 정의
- 정적 Enum으로 간단한 조회

**데이터 구조:**
```kotlin
enum class CategoryIndexMapping(
    val categoryName: String,
    val network: Network,                    // 어떤 네트워크인가?
    val managedTypes: List<ManagedIndexType>, // 어떤 Action 인덱스 타입인가? (날짜 필터링 O)
    val additionalIndices: List<String>       // 마스터 데이터 (날짜 필터링 X)
)
```

**사용 예시:**
```kotlin
// Category Name → Network
CategoryIndexMapping.getNetwork("ethereum-data")
// 결과: Network.ETHEREUM

// Category Name → ManagedIndexType 리스트
CategoryIndexMapping.getManagedTypes("ethereum-data")
// 결과: [TRANSFER_ACTION, TRADE_ACTION, BRIDGE_DEPOSIT_ACTION, BRIDGE_WITHDRAW_ACTION]

// Category Name → 추가 인덱스 (마스터 데이터)
CategoryIndexMapping.getAdditionalIndices("ethereum-data")
// 결과:
// ["ethereum_mainnet_blockchain_account",
//  "ethereum_mainnet_blockchain_protocol_deployment",
//  "ethereum_mainnet_fungible_token"]
```

**장점:**
- ✅ 간단한 매핑: Category 수 = 네트워크 수 (Ethereum 1개, Tron 1개, Bitcoin 1개)
- ✅ 시간 범위 일관성: 같은 네트워크의 모든 Action 인덱스가 동일한 시간 범위 적용
- ✅ 확장 용이: 새 블록체인 추가 시 enum 항목 1개만 추가
- ✅ 명확한 구분: ManagedIndexType (날짜 필터링 O) vs 추가 인덱스 (날짜 필터링 X)

---

## 3. CategoryIndexMapping 설계

### 3.1 설계 원칙

#### 원칙 1: Network 단위 통합

하나의 Category = 하나의 블록체인 네트워크입니다.

**이유:**
- Lambda Admin에서 "Ethereum 데이터 권한"을 부여하면
- Investigation API는 Ethereum의 **모든 종류의 인덱스**에 접근할 수 있어야 함
- 네트워크 단위로 통합하면 Lambda Admin과의 매핑이 간단해짐

**데이터 구조:**
```kotlin
ETHEREUM_DATA(
    categoryName = "ethereum-data",
    network = Network.ETHEREUM,  // 어떤 네트워크인가?
    managedTypes = listOf(       // 어떤 Action 인덱스 타입인가? (날짜 필터링 O)
        ManagedIndexType.TRANSFER_ACTION,
        ManagedIndexType.TRADE_ACTION,
        ManagedIndexType.BRIDGE_DEPOSIT_ACTION,
        ManagedIndexType.BRIDGE_WITHDRAW_ACTION
    ),
    additionalIndices = listOf(  // 마스터 데이터 (날짜 필터링 X)
        "ethereum_mainnet_blockchain_account",
        "ethereum_mainnet_blockchain_protocol_deployment",
        "ethereum_mainnet_fungible_token"
    )
)
```

**IndexMetadataService와의 연동:**
```kotlin
// 1. Category → Network + ManagedIndexType 추출
val category = CategoryIndexMapping.findByCategory("ethereum-data")
val network = category.network  // Network.ETHEREUM
val managedTypes = category.managedTypes  // [TRANSFER_ACTION, TRADE_ACTION, ...]

// 2. IndexMetadataService로 정확한 인덱스 조회
val actionIndices = managedTypes.flatMap { managedType ->
    indexMetadataService.findIndicesForQuery(
        network = network,
        managedType = managedType,
        from = permission.startDate,
        to = permission.endDate
    )
}
// 결과: ["ethereum_mainnet_blockchain_transfer_action_from20250101to20250115_20250101",
//       "ethereum_mainnet_blockchain_transfer_action_from20250116to20250131_20250116",
//       "ethereum_mainnet_blockchain_trade_action__20250127", ...]

// 3. 마스터 데이터 추가
val masterIndices = category.additionalIndices
// 결과: ["ethereum_mainnet_blockchain_account",
//       "ethereum_mainnet_blockchain_protocol_deployment",
//       "ethereum_mainnet_fungible_token"]

// 4. 전체 인덱스
val allIndices = actionIndices + masterIndices
```

#### 원칙 2: 시간 범위 일관성

같은 Category 내 모든 Action 인덱스는 **동일한 시간 범위** 적용됩니다.

**이유:**
- CategoryType.ONTOLOGY (ES 인덱스) → `startDate`, `endDate` 적용
- 같은 네트워크의 모든 ManagedIndexType (TRANSFER_ACTION, TRADE_ACTION, ...)에 동일한 기간 제한
- 마스터 데이터 인덱스 (account, token, ...)는 시간 필터링 불필요

**예시:**
```kotlin
// Permission: ethereum-data (2024-01-01 ~)
val permission = DataAccessPermissionEntity(
    categoryName = "ethereum-data",
    categoryType = CategoryType.ONTOLOGY,
    startDate = LocalDate.of(2024, 1, 1),
    endDate = null
)

val category = CategoryIndexMapping.findByCategory(permission.categoryName)

// 모든 ManagedIndexType에 동일한 시간 범위 적용
val actionIndices = category.managedTypes.flatMap { managedType ->
    indexMetadataService.findIndicesForQuery(
        network = category.network,
        managedType = managedType,
        from = permission.startDate,  // 2024-01-01
        to = permission.endDate       // null (무제한)
    )
}

// 결과: Ethereum의 모든 Action 인덱스가 2024-01-01 이후 데이터만 반환
// - ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101
// - ethereum_mainnet_blockchain_transfer_action_from20240116to20240131_20240116
// - ethereum_mainnet_blockchain_trade_action__20240127
// - ...

// 마스터 데이터는 시간 제한 없음
val masterIndices = category.additionalIndices
// - ethereum_mainnet_blockchain_account (전체)
// - ethereum_mainnet_fungible_token (전체)
```

#### 원칙 3: 확장 용이성

새 블록체인 추가 시 enum 항목 1개만 추가하면 됩니다.

**예시: Polygon 추가**
```kotlin
enum class CategoryIndexMapping(
    val categoryName: String,
    val indexPatterns: List<String>,
    val network: String
) {
    ETHEREUM_DATA(...),
    TRON_DATA(...),
    BITCOIN_DATA(...),

    // 새 블록체인 추가
    POLYGON_DATA(
        "polygon-data",
        listOf(
            "polygon_mainnet_blockchain_transfer_action*",
            "polygon_mainnet_blockchain_trade_action*",
            "polygon_mainnet_blockchain_bridge_deposit_action*",
            "polygon_mainnet_blockchain_bridge_withdraw_action*",
            "polygon_mainnet_blockchain_account",
            "polygon_mainnet_blockchain_protocol_deployment",
            "polygon_mainnet_fungible_token"
        ),
        "polygon"
    );
}
```

### 3.2 주요 메서드

#### getIndexPatterns(categoryName: String): List<String>

**목적:** Category Name → Index Patterns 변환 (권한 체크용)

**반환값:** Wildcard 패턴 리스트

**사용 시점:** 권한 체크 단계 (사용자가 어떤 인덱스에 접근할 수 있는지 판단)

```kotlin
val patterns = CategoryIndexMapping.getIndexPatterns("ethereum-data")
// ["ethereum_mainnet_blockchain_transfer_action*",
//  "ethereum_mainnet_blockchain_trade_action*", ...]
```

#### toNetwork(categoryName: String): Network?

**목적:** Category Name → Network enum 변환 (IndexMetadataService 연동용)

**반환값:** Network enum 값

**사용 시점:** IndexMetadataService 호출 전 (Network 파라미터로 전달)

```kotlin
val network = CategoryIndexMapping.toNetwork("ethereum-data")
// Network.ETHEREUM

// IndexMetadataService와 연동
val indices = indexMetadataService.findIndicesForQuery(
    network = network,  // CategoryIndexMapping에서 추출한 Network
    managedType = ManagedIndexType.TRANSFER_ACTION,
    from = request.timeFrom,
    to = request.timeTo
)
```

#### getManagedTypes(categoryName: String): List<ManagedIndexType>

**목적:** Category Name → ManagedIndexType 리스트 변환

**반환값:** 해당 Category에 포함된 ManagedIndexType 리스트

**사용 시점:** IndexMetadataService로 모든 타입의 인덱스를 조회할 때

```kotlin
val managedTypes = CategoryIndexMapping.getManagedTypes("ethereum-data")
// [TRANSFER_ACTION, TRADE_ACTION, BRIDGE_DEPOSIT_ACTION, BRIDGE_WITHDRAW_ACTION]

// 모든 타입의 인덱스 조회
val allIndices = managedTypes.flatMap { managedType ->
    indexMetadataService.findIndicesForQuery(
        network = Network.ETHEREUM,
        managedType = managedType,
        from = request.timeFrom,
        to = request.timeTo
    )
}
```

---

## 4. 통합 아키텍처

### 4.1 전체 워크플로우

```mermaid
graph TD
    A[사용자 요청] --> B[Category 권한 확인]
    B --> C{권한 있음?}
    C -->|No| D[403 Forbidden]
    C -->|Yes| E[CategoryIndexMapping 조회]
    E --> F[Network + ManagedIndexType 추출]
    F --> G[IndexMetadataService 호출]
    G --> H[Action 인덱스 조회<br/>날짜 필터링 O]
    H --> I[마스터 데이터 인덱스 추가<br/>날짜 필터링 X]
    I --> J[전체 인덱스 리스트]
    J --> K[ES 쿼리 실행]
    K --> L[결과 반환]
```

### 4.2 코드 예시: Search API

```kotlin
suspend fun searchTransactionsByAddress(
    userId: Long,
    request: TransactionByAddressSearchRequest
): SearchResponse {
    // ========== Phase 1: Category 권한 확인 ==========
    val permissions = getEffectiveDataAccessPermissions(userId)

    // Ontology 타입 (ES 인덱스) 권한만 필터링
    val ontologyPermissions = permissions.filter {
        it.categoryType == CategoryType.ONTOLOGY
    }

    // 요청된 네트워크에 해당하는 권한 확인
    val allowedPermissions = when {
        request.network != null -> {
            // 특정 네트워크 요청: categoryName → network 매핑으로 필터링
            ontologyPermissions.filter { permission ->
                val network = CategoryIndexMapping.getNetwork(permission.categoryName)
                network == Network.valueOf(request.network.uppercase())
            }
        }
        else -> ontologyPermissions  // 전체 네트워크
    }

    if (allowedPermissions.isEmpty()) {
        return SearchResponse.empty()  // 권한 없음 → 빈 결과
    }

    // ========== Phase 2: CategoryIndexMapping 조회 ==========
    val allIndices = allowedPermissions.flatMap { permission ->
        val category = CategoryIndexMapping.findByCategory(permission.categoryName)
            ?: return@flatMap emptyList()

        // 시간 범위 계산 (사용자 요청 시간 ∩ 권한 시간)
        val effectiveFrom = maxOf(
            request.timeFrom ?: LocalDate.MIN,
            permission.startDate ?: LocalDate.MIN
        )
        val effectiveTo = minOf(
            request.timeTo ?: LocalDate.MAX,
            permission.endDate ?: LocalDate.MAX
        )

        // ManagedIndexType 기반 Action 인덱스 조회 (날짜 필터링 O)
        val actionIndices = category.managedTypes.flatMap { managedType ->
            indexMetadataService.findIndicesForQuery(
                network = category.network,
                managedType = managedType,
                from = effectiveFrom,
                to = effectiveTo
            )
        }

        // 마스터 데이터 인덱스 추가 (날짜 필터링 X)
        val masterIndices = category.additionalIndices

        actionIndices + masterIndices
    }.distinct()

    // ========== Phase 3: ES 쿼리 실행 ==========
    return elasticsearchClient.search(
        indices = allIndices.joinToString(","),
        query = buildQuery(request)
    )
}
```

### 4.3 단계별 설명

#### Phase 1: Category 권한 확인

**목적:** 사용자가 어떤 Category에 접근할 수 있는지 판단

**과정:**
1. 사용자의 Data Access Permission 조회 (`getEffectiveDataAccessPermissions`)
2. Ontology 타입 (ES 인덱스) 권한만 필터링
3. 요청된 네트워크와 매칭되는 Permission 필터링

**결과:**
```kotlin
allowedPermissions = [
    DataAccessPermissionEntity(
        categoryName = "ethereum-data",
        startDate = 2024-01-01,
        endDate = null
    ),
    DataAccessPermissionEntity(
        categoryName = "tron-data",
        startDate = 2024-01-01,
        endDate = null
    )
]
```

#### Phase 2: CategoryIndexMapping 조회 및 IndexMetadataService 호출

**목적:** Category → (Network + ManagedIndexType) → 정확한 인덱스 리스트

**과정:**
1. 각 Permission의 categoryName으로 CategoryIndexMapping 조회
2. Network + ManagedIndexType 추출
3. IndexMetadataService로 Action 인덱스 조회 (날짜 필터링 O)
4. 추가 인덱스 (마스터 데이터) 추가 (날짜 필터링 X)

**결과:**
```kotlin
allIndices = [
    // Ethereum Action 인덱스 (ManagedIndexType, 날짜 필터링 O)
    "ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101",
    "ethereum_mainnet_blockchain_transfer_action_from20240116to20240131_20240116",
    "ethereum_mainnet_blockchain_trade_action__20240127",

    // Ethereum 마스터 데이터 (날짜 필터링 X)
    "ethereum_mainnet_blockchain_account",
    "ethereum_mainnet_fungible_token",

    // Tron Action 인덱스
    "tron_mainnet_blockchain_transfer_action_from20240101to20240115_20240101",
    "tron_mainnet_blockchain_transfer_action_from20240116to20240131_20240116",

    // Tron 마스터 데이터
    "tron_mainnet_blockchain_account",
    "tron_mainnet_fungible_token"
]
```

#### Phase 3: ES 쿼리 실행

**목적:** 정확한 인덱스만 쿼리하여 성능 최적화

**과정:**
1. 인덱스 리스트를 콤마로 연결
2. ES 쿼리 실행
3. 결과 반환

---

## 5. 사용 예시

### 5.1 AutoTrace API: Cross-chain 권한 체크

```kotlin
suspend fun filterAutoTraceStartPoints(
    userId: Long,
    startPoints: List<StartPoint>
): List<StartPoint> {
    val permissions = getEffectiveDataAccessPermissions(userId)
    val ontologyPermissions = permissions.filter { it.categoryType == CategoryType.ONTOLOGY }

    return startPoints.filter { startPoint ->
        val network = extractNetworkFromEntityId(startPoint.entityId)

        // 해당 네트워크에 대한 권한이 있는지 확인
        ontologyPermissions.any { permission ->
            CategoryIndexMapping.getNetwork(permission.categoryName) == network
        }
    }
}
```

**시나리오:**
```kotlin
// 사용자 권한: ethereum-data, tron-data
// 시작점: [Ethereum 주소, Bitcoin 주소, Tron 주소]
val startPoints = listOf(
    StartPoint(entityId = "evm.1/0x1234..."),  // Ethereum
    StartPoint(entityId = "bitcoin.1/bc1q..."),  // Bitcoin
    StartPoint(entityId = "evm.728126428/T9yD...") // Tron
)

val filtered = filterAutoTraceStartPoints(userId, startPoints)
// 결과: [Ethereum 주소, Tron 주소]
// Bitcoin 주소는 권한 없어서 필터링됨
```

### 5.2 Graph API: Network별 권한 체크

```kotlin
suspend fun getAccountGraph(
    userId: Long,
    address: String,
    network: String,
    request: GraphRequest
): GraphResponse {
    // 1. 권한 체크
    val permissions = getEffectiveDataAccessPermissions(userId)
    val hasPermission = permissions.any { permission ->
        CategoryIndexMapping.getNetwork(permission.categoryName) == network
    }

    if (!hasPermission) {
        throw UnauthorizedException("No permission for network: $network")
    }

    // 2. Network → ManagedIndexType 조회
    val categoryName = CategoryIndexMapping.getCategoryByNetwork(network)
        ?: throw IllegalArgumentException("Unknown network: $network")

    val managedTypes = CategoryIndexMapping.getManagedTypes(categoryName)

    // 3. IndexMetadataService로 정확한 인덱스 조회
    val indices = managedTypes.flatMap { managedType ->
        indexMetadataService.findIndicesForQuery(
            network = Network.valueOf(network.uppercase()),
            managedType = managedType,
            from = request.timeFrom,
            to = request.timeTo
        )
    }

    // 4. ES 쿼리 실행
    return elasticsearchClient.buildGraph(
        indices = indices,
        address = address,
        depth = request.depth
    )
}
```

### 5.3 Tag System: Label 데이터 필터링

```kotlin
suspend fun filterTagsByPermission(
    userId: Long,
    tags: List<Tag>
): List<Tag> {
    // 1. 사용자의 Data Access Permission 조회
    val permissions = getEffectiveDataAccessPermissions(userId)

    // 2. Label 타입 (PostgreSQL custom_tags) 권한만 필터링
    val labelPermissions = permissions.filter {
        it.categoryType == CategoryType.LABEL
    }

    // 3. 허용된 Provider + Scope + Category 조합 생성
    val allowedCombinations = labelPermissions
        .map { permission ->
            Triple(permission.providerName, permission.scopeName, permission.categoryName)
        }
        .toSet()

    // 4. 태그 필터링
    return tags.filter { tag ->
        Triple(tag.provider, tag.scope, tag.category) in allowedCombinations
    }
}
```

**시나리오:**
```kotlin
// 사용자 권한: cex-labels, dex-labels
// 태그 목록: [Binance (CEX), Uniswap (DEX), Tornado Cash (MIXER)]
val tags = listOf(
    Tag(provider = "lambda", scope = "risk-intelligence", category = "cex-labels", name = "Binance"),
    Tag(provider = "lambda", scope = "risk-intelligence", category = "dex-labels", name = "Uniswap"),
    Tag(provider = "lambda", scope = "risk-intelligence", category = "mixer-labels", name = "Tornado Cash")
)

val filtered = filterTagsByPermission(userId, tags)
// 결과: [Binance, Uniswap]
// Tornado Cash는 mixer-labels 권한 없어서 필터링됨
```

---

## 6. FAQ

### Q1. CategoryIndexMapping과 IndexMetadataService 중 하나만 사용하면 안 되나요?

**A:** 안 됩니다. 두 시스템은 **서로 다른 목적**을 가지고 있습니다.

- **CategoryIndexMapping만 사용하면**: Wildcard 패턴으로 모든 인덱스를 쿼리 → 성능 저하
- **IndexMetadataService만 사용하면**: Lambda Admin 권한 시스템과 연동 불가 → 권한 제어 불가

### Q2. CategoryIndexMapping은 왜 Enum인가요? DB에 저장하면 안 되나요?

**A:** Enum이 더 적합한 이유:

1. **정적 데이터**: Category → Network 매핑은 거의 변경되지 않음 (새 블록체인 추가 시만)
2. **Lambda Admin과 동기화**: Lambda Admin에서도 동일한 Category 이름 사용 (계약)
3. **성능**: DB 조회 없이 메모리에서 즉시 조회
4. **타입 안전성**: Enum으로 컴파일 타임 검증

DB에 저장하는 것은 `OrganizationDataAccessPermissionEntity`와 `DataAccessPermissionEntity`입니다 (실제 권한 데이터).

### Q3. 새 블록체인(예: Polygon)을 추가하려면 어떻게 하나요?

**A:** CategoryIndexMapping enum에 항목 1개만 추가하면 됩니다.

```kotlin
enum class CategoryIndexMapping(...) {
    ETHEREUM_DATA(...),
    TRON_DATA(...),
    BITCOIN_DATA(...),

    // 새 블록체인 추가
    POLYGON_DATA(
        "polygon-data",
        listOf(
            "polygon_mainnet_blockchain_transfer_action*",
            "polygon_mainnet_blockchain_trade_action*",
            // ...
        ),
        "polygon"
    );
}
```

그 외 작업:
1. Lambda Admin에 `polygon-data` Category 추가 (계약)
2. ES에 Polygon 인덱스 생성
3. IndexMetadata 테이블에 Polygon 인덱스 메타데이터 추가 (Batch가 자동)

### Q4. Category 하나가 여러 네트워크를 포함할 수 있나요?

**A:** 현재는 불가능합니다 (설계 원칙 1: Network 단위 통합).

**이유:**
- Lambda Admin 권한 체계와 매핑 복잡도
- 시간 범위 일관성 유지 (같은 Category 내 모든 인덱스는 동일한 시간 범위)

**대안:**
- 여러 네트워크 권한이 필요하면 여러 Category 부여
- 예: Role에 `ethereum-data` + `tron-data` + `bitcoin-data` 모두 부여

### Q5. IndexMetadataService가 없는 인덱스는 어떻게 처리되나요?

**A:** Wildcard 패턴으로 fallback합니다.

```kotlin
override suspend fun findIndicesForQuery(
    network: Network,
    managedType: ManagedIndexType,
    from: LocalDate?,
    to: LocalDate?
): List<String> {
    // 초기화가 안 되어 있거나 메타데이터가 없으면
    if (!initialized || metadata.isNullOrEmpty()) {
        logger.warn("Falling back to wildcard for network={}, type={}", network, managedType)
        return listOf(buildWildcardPattern(network, managedType))
        // 예: "ethereum_mainnet_blockchain_transfer_action*"
    }

    // ... 정확한 인덱스 반환
}
```

### Q6. Label 데이터 (PostgreSQL)는 어떻게 매핑하나요?

**A:** Label 데이터는 ES 인덱스가 아니므로 CategoryIndexMapping을 사용하지 않습니다.

**대신:**
- `DataAccessPermissionEntity`의 `providerName`, `scopeName`, `categoryName` 직접 사용
- `categoryType = CategoryType.LABEL` 필터링
- PostgreSQL `custom_tags` 테이블 쿼리

```kotlin
val labelPermissions = permissions.filter { it.categoryType == CategoryType.LABEL }

// 허용된 조합: (provider, scope, category)
val allowedCombinations = labelPermissions
    .map { Triple(it.providerName, it.scopeName, it.categoryName) }
    .toSet()

// 태그 필터링
return tags.filter { tag ->
    Triple(tag.provider, tag.scope, tag.category) in allowedCombinations
}
```

---

## 7. 관련 문서

- **PRD**: `docs/PRD/to-do/data-access-permission.md`
- **IndexMetadataService**: `knowledge/storage/elasticsearch/index-level-caching-system.md`
- **ManagedIndexType**: `knowledge/storage/elasticsearch/managed-index-types.md`
- **ES Data Model**: `knowledge/storage/elasticsearch/data-model.md`
