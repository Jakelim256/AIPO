---
title: Graph API FundMovement Integration PRD
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/investigation"
---
# Graph API FundMovement Integration PRD

## TL;DR

Graph API에도 AutoTrace와 동일하게 FundMovement 정보 제공 계획입니다.

- **문제**: Graph API 응답에 `_traceMetadata` 없어 Frontend grouping 실패
- **목표**: `movementType`, `groupId`, `groupSequence` 제공
- **영향**: DEX Swap Grouping, Bridge Pairing, Solana Clustering 지원

## 📋 Overview

**목표**: Graph API에서도 AutoTrace와 동일하게 FundMovement 정보를 프론트엔드에 전달하여 DEX Swap Grouping, Bridge Pairing, Solana Clustering이 작동하도록 함.

**현재 문제**:
- Graph API 응답에 `_traceMetadata`가 없음
- Frontend에서 bridge grouping, DEX grouping이 실패함
- Solana owner clustering 정보 없음

**예상 결과**:
- Graph API도 AutoTrace처럼 `_traceMetadata` 포함
- `movementType`, `groupId`, `groupSequence` 제공
- Frontend에서 grouping/clustering 정상 작동

---

## 🎯 Requirements

### Functional Requirements

1. **FundMovement 생성**
   - Entity → FundMovement 변환 로직 구현
   - TransferAction → TRANSFER
   - TradeAction → SWAP_IN, SWAP_OUT, SWAP_INTERMEDIATE
   - BridgeDepositAction → BRIDGE_IN
   - BridgeWithdrawAction → BRIDGE_OUT

2. **Grouping 적용**
   - EdgeGroupingService를 사용한 DEX Swap 그룹핑
   - EdgeGroupingService를 사용한 Bridge 페어링
   - groupId, groupSequence 생성

3. **_traceMetadata 추가**
   - Entity.properties에 `_traceMetadata` 추가
   - 필수 필드: movementType, groupId, groupSequence, groupType
   - 선택 필드: tracking (sentAmount, sentAsset, sentFiatValue)

4. **Solana Owner Clustering**
   - additionalInfo에 solanaOwnerClusters 추가
   - Owner → Token Accounts 매핑 정보 제공

### Non-Functional Requirements

1. **Performance**: 기존 Graph API 성능 유지 (latency < 2s)
2. **Compatibility**: 기존 응답 구조 유지 (하위 호환성)
3. **Reusability**: AutoTrace와 로직 공유 (코드 중복 최소화)

---

## 🏗️ Architecture

### Current Architecture (Graph API)

```
GraphHandler
  ↓
GraphService
  ↓
BlockchainEntityRepository (Elasticsearch 조회)
  ↓
BlockchainTripleFactory (Triple 변환)
  ↓
GraphResponse (Entity + properties) ❌ _traceMetadata 없음
```

### Target Architecture (Graph API + FundMovement)

```
GraphHandler
  ↓
GraphService
  ↓
BlockchainEntityRepository (Elasticsearch 조회)
  ↓
**FundMovementBuilder** (Entity → FundMovement) ⭐ NEW
  ↓
**EdgeGroupingService** (DEX/Bridge 그룹핑) ✅ 이미 공통화됨
  ↓
**MetadataEnricher** (Entity.properties에 _traceMetadata 추가) ⭐ NEW
  ↓
BlockchainTripleFactory (Triple 변환)
  ↓
GraphResponse (Entity + _traceMetadata) ✅
```

---

## 📦 Components

### 1. FundMovementBuilder (libs/blockchain)

**위치**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/domain/service/movement/FundMovementBuilder.kt`

**역할**: Entity를 받아서 적절한 FundMovement 리스트 생성

**인터페이스**:
```kotlin
interface FundMovementBuilder {
    /**
     * Entity를 FundMovement로 변환
     *
     * @param entity Elasticsearch에서 조회한 Entity
     * @return 생성된 FundMovement 리스트 (없으면 빈 리스트)
     */
    fun buildFundMovements(entity: Entity): List<FundMovement>
}
```

**구현**:
```kotlin
class FundMovementBuilderImpl : FundMovementBuilder {
    override fun buildFundMovements(entity: Entity): List<FundMovement> {
        return when {
            entity.type.contains("TransferAction") -> buildTransferMovement(entity)
            entity.type.contains("TradeAction") -> buildTradeMovements(entity)
            entity.type.contains("BridgeDepositAction") -> buildBridgeInMovement(entity)
            entity.type.contains("BridgeWithdrawAction") -> buildBridgeOutMovement(entity)
            else -> emptyList()
        }
    }

    private fun buildTransferMovement(entity: Entity): List<FundMovement> { ... }
    private fun buildTradeMovements(entity: Entity): List<FundMovement> { ... }
    private fun buildBridgeInMovement(entity: Entity): List<FundMovement> { ... }
    private fun buildBridgeOutMovement(entity: Entity): List<FundMovement> { ... }
}
```

**참고**:
- AutoTrace의 Handler 로직에서 FundMovement 생성 부분만 추출
- BalanceManager, FIFO 로직 등은 제외 (Graph API에 불필요)

---

### 2. MetadataEnricher (libs/blockchain)

**위치**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/domain/service/metadata/MetadataEnricher.kt`

**역할**: EdgeGroup 정보를 Entity.properties에 `_traceMetadata`로 추가

**인터페이스**:
```kotlin
interface MetadataEnricher {
    /**
     * Entity에 _traceMetadata 추가
     *
     * @param entity 원본 Entity
     * @param edgeGroupWithSequence EdgeGroupingService 결과
     * @return _traceMetadata가 추가된 Entity
     */
    fun enrichMetadata(
        entity: Entity,
        edgeGroupWithSequence: EdgeGroupWithSequence?
    ): Entity
}
```

**구현**:
```kotlin
class MetadataEnricherImpl : MetadataEnricher {
    override fun enrichMetadata(
        entity: Entity,
        edgeGroupWithSequence: EdgeGroupWithSequence?
    ): Entity {
        if (edgeGroupWithSequence == null) {
            return entity
        }

        val metadata = mapOf(
            "movementType" to edgeGroupWithSequence.movement.movementType.name,
            "groupId" to edgeGroupWithSequence.group.id,
            "groupSequence" to edgeGroupWithSequence.groupSequence,
            "groupType" to edgeGroupWithSequence.group.groupType.name,
            "tracking" to mapOf(
                "sentAmount" to edgeGroupWithSequence.movement.amount.toString(),
                "sentAsset" to edgeGroupWithSequence.movement.assetInfo.symbol,
                "sentFiatValue" to edgeGroupWithSequence.movement.assetInfo.fiatEquivalent?.value
            )
        )

        return entity.copy(
            properties = entity.properties + ("_traceMetadata" to metadata)
        )
    }
}
```

**참고**: AutoTrace의 MetadataEnricher와 동일한 로직

---

### 3. GraphServiceImpl Integration

**수정 위치**: `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/graph/GraphServiceImpl.kt`

**수정 내용**:

#### Before (현재):
```kotlin
// Line ~1100: createTriples()
val allEntities = blockchainEntityRepository.findByPropertyWithFilters(...)

// Triple 변환만 수행
val triples = allEntities.flatMap { entity ->
    when {
        entity.type.contains("TransferAction") -> createTransferTriples(...)
        entity.type.contains("BridgeDepositAction") -> createBridgeDepositTriples(...)
        // ...
    }
}
```

#### After (수정):
```kotlin
// Line ~1100: createTriples()
val allEntities = blockchainEntityRepository.findByPropertyWithFilters(...)

// 1. Entity → FundMovement 변환
val fundMovements = allEntities.flatMap { entity ->
    fundMovementBuilder.buildFundMovements(entity)
}

// 2. EdgeGroupingService로 그룹핑
val edgeGroups = edgeGroupingService.buildGroups(
    movements = fundMovements,
    traceId = "graph-api-${UUID.randomUUID()}"
)

// 3. Entity와 EdgeGroup 매칭 (sourceAction 기준)
val entityToGroupMap = edgeGroups.associateBy { it.movement.sourceAction.id }

// 4. _traceMetadata 추가
val enrichedEntities = allEntities.map { entity ->
    val edgeGroup = entityToGroupMap[entity.id]
    metadataEnricher.enrichMetadata(entity, edgeGroup)
}

// 5. Triple 변환 (기존 로직 유지)
val triples = enrichedEntities.flatMap { entity ->
    when {
        entity.type.contains("TransferAction") -> createTransferTriples(...)
        entity.type.contains("BridgeDepositAction") -> createBridgeDepositTriples(...)
        // ...
    }
}
```

---

### 4. Solana Owner Clustering Support

**수정 위치**: `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/graph/dto/GraphApiResponse.kt`

**추가 필드**:
```kotlin
data class GraphMetadata(
    val count: Int,
    val size: Int,
    val nextCursor: String?,
    val totalCount: Int,
    val additionalInfo: AdditionalInfo
)

data class AdditionalInfo(
    val processedActions: Int,
    val nodeCount: Int,
    val edgeCount: Int,
    val returnedContentCount: Int,
    val solanaOwnerClusters: List<SolanaOwnerCluster> = emptyList() // ⭐ 추가
)

data class SolanaOwnerCluster(
    val ownerAddress: String,
    val tokenAccounts: List<String>
)
```

**추출 로직** (GraphServiceImpl):
```kotlin
// Solana 네트워크인 경우 owner clustering 정보 추출
val solanaOwnerClusters = if (network.normalized() == "solana") {
    extractSolanaOwnerClusters(enrichedEntities)
} else {
    emptyList()
}

private fun extractSolanaOwnerClusters(entities: List<Entity>): List<SolanaOwnerCluster> {
    // Entity에서 owner → token account 관계 추출
    // ...
}
```

---

## 🔄 Data Flow

### Example: Transaction Graph API

**Request**:
```
GET /api/v1/graphs/actions/transaction/3hJGJUJT3DASsdCZcX3i9mpRxVoJdBNTuyh6QXxhwCyb4V2PX7rJJdcKeat58dhduaiLDBCMkNBfgu6rwQLQJv4f?network=solana
```

**Processing**:
1. Elasticsearch에서 Transaction의 모든 Action 조회
2. FundMovementBuilder로 FundMovement 리스트 생성
3. EdgeGroupingService로 그룹핑 (BRIDGE_IN + BRIDGE_OUT 페어링)
4. MetadataEnricher로 각 Entity에 `_traceMetadata` 추가
5. Solana owner clustering 정보 추출 (additionalInfo에 추가)
6. Triple 변환 및 GraphResponse 생성

**Response** (일부):
```json
{
  "content": [
    {
      "type": "edge",
      "data": {
        "id": "https://clairx.ai/BlockchainBridgeDepositAction/.solana/...",
        "type": "bridgeDeposit",
        "properties": {
          "_traceMetadata": {
            "movementType": "BRIDGE_IN",
            "groupId": "bridge-https://clairx.ai/BlockchainBridgeDepositAction/.solana/...",
            "groupSequence": 0,
            "groupType": "bridge",
            "tracking": {
              "sentAmount": "255975.632448",
              "sentAsset": "USDC",
              "sentFiatValue": "255975.63"
            }
          }
        }
      }
    }
  ],
  "metadata": {
    "additionalInfo": {
      "solanaOwnerClusters": [
        {
          "ownerAddress": "2bhVZDJjRLTdJJZWtCC25t3bDY3iXQP7LXY2oQtRJJTA",
          "tokenAccounts": [
            "3g6qs6MkDXXUhZTrrxy1iMCcmo4PSs2RoF3BQkygdpzN"
          ]
        }
      ]
    }
  }
}
```

---

## ✅ Testing Strategy

### Unit Tests

1. **FundMovementBuilder**
   - TransferAction → TRANSFER 변환
   - TradeAction → SWAP_IN/OUT/INTERMEDIATE 변환
   - BridgeDepositAction → BRIDGE_IN 변환
   - BridgeWithdrawAction → BRIDGE_OUT 변환

2. **MetadataEnricher**
   - EdgeGroup → _traceMetadata 변환
   - null 처리 (EdgeGroup 없는 경우)

### Integration Tests

1. **Graph API Transaction Graph**
   - Solana bridge transaction (BRIDGE_IN + BRIDGE_OUT 페어링 확인)
   - Ethereum DEX swap (SWAP_IN + SWAP_OUT 그룹핑 확인)

2. **Graph API Account Graph**
   - Tron bridge withdrawal (BRIDGE_OUT에 _traceMetadata 포함 확인)
   - Bitcoin transfers (clustering 정보 포함 확인)

### Frontend Integration Tests

1. **Bridge Grouping**
   - result_tron.json 응답으로 bridge grouping 정상 작동 확인

2. **DEX Swap Grouping**
   - test.json 응답으로 DEX swap grouping 정상 작동 확인

3. **Solana Clustering**
   - solanaOwnerClusters 정보로 clustering 정상 작동 확인

---

## 📅 Implementation Plan

### Phase 1: 공통 모듈 구현 (libs/blockchain)

**Tasks**:
1. FundMovementBuilder 인터페이스 및 구현체 작성
2. MetadataEnricher 인터페이스 및 구현체 작성
3. Unit tests 작성

**Duration**: 1-2 hours

### Phase 2: Graph API 통합

**Tasks**:
1. GraphServiceImpl에 FundMovementBuilder 주입
2. GraphServiceImpl에 EdgeGroupingService 주입 (이미 있음)
3. GraphServiceImpl에 MetadataEnricher 주입
4. createTriples() 메서드 수정 (위 Architecture 참고)
5. Solana owner clustering 정보 추출 로직 추가
6. GraphApiResponse.additionalInfo에 solanaOwnerClusters 추가

**Duration**: 2-3 hours

### Phase 3: 테스트 및 검증

**Tasks**:
1. Integration tests 작성 및 실행
2. Graph API 실행 후 result_tron.json 확인
3. Frontend에서 bridge grouping 작동 확인
4. Performance 검증 (latency < 2s)

**Duration**: 1-2 hours

**Total**: 4-7 hours

---

## 🚨 Risks & Mitigations

### Risk 1: Performance Degradation
**Description**: FundMovement 생성 및 Grouping 로직 추가로 latency 증가 가능
**Mitigation**:
- EdgeGroupingService는 O(n) 복잡도로 이미 최적화됨
- FundMovementBuilder는 단순 매핑 로직으로 latency 영향 최소
- 필요 시 caching 추가

### Risk 2: Memory Usage Increase
**Description**: FundMovement 객체 생성으로 메모리 사용량 증가
**Mitigation**:
- FundMovement는 경량 객체 (몇 KB)
- Graph API는 보통 10-100개 Entity 반환하므로 메모리 영향 미미

### Risk 3: Backward Compatibility
**Description**: 기존 응답 구조 변경으로 Frontend 호환성 문제
**Mitigation**:
- `_traceMetadata`는 properties에 추가 (기존 필드 유지)
- Frontend는 `_traceMetadata` 없어도 정상 작동 (grouping 안 됨)

---

## 📝 Success Criteria

1. ✅ Graph API 응답에 `_traceMetadata` 포함 (movementType, groupId, groupSequence)
2. ✅ Bridge Deposit/Withdraw가 동일한 groupId로 페어링됨
3. ✅ DEX Swap이 groupId로 그룹핑됨
4. ✅ Solana owner clustering 정보 제공 (additionalInfo.solanaOwnerClusters)
5. ✅ Frontend에서 bridge grouping, DEX grouping, Solana clustering 정상 작동
6. ✅ Graph API latency < 2s 유지
7. ✅ 기존 Graph API 응답 구조 하위 호환성 유지

---

## 📚 References

- **AutoTrace BridgeHandler**: `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/strategy/handler/BridgeHandler.kt`
- **AutoTrace DexSwapHandler**: `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/strategy/handler/DexSwapHandler.kt`
- **EdgeGroupingService**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/domain/service/grouping/EdgeGroupingService.kt`
- **FundMovement Model**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/domain/model/movement/FundMovement.kt`
- **Graph API Knowledge**: `knowledge/investigation/graph/`
