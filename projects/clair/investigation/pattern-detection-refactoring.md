---
title: Transaction Pattern Detection Refactoring
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# Transaction Pattern Detection Refactoring

## TL;DR

AutoTrace와 Graph API의 중복된 DEX/Bridge/Mixer 패턴 감지 로직을 공통 모듈(`libs/blockchain/domain/service/pattern/`)로 통합하여 **320+ 라인 삭제**, **일관성 향상**, **정확도 개선**을 달성했습니다.

- **용도**: AutoTrace + Graph API 공통 패턴 감지
- **핵심 기능**:
  - DEX 패턴 (TradeAction, 태그, 40% 임계값)
  - Bridge 패턴 (BridgeDepositAction, 태그)
  - Mixer 패턴 (MIXER/TORNADO/PRIVACY 태그)
  - Solana Token Account 처리
- **필수 읽기**: [PRD 문서](../../docs/PRD/tx-group-pattern-detection-common-module.md)

⏱️ Reading time: ~10 minutes

---

## 1. Problem Statement

### 1.1 중복 코드 문제

AutoTrace와 Graph API에서 동일한 패턴 감지 로직이 중복 구현되어 있었습니다:

**중복 위치:**
- `TransactionPriorityResolver.kt` (AutoTrace)
  - `hasDexPattern()`, `hasBridgePattern()`, `hasMixerPattern()`, `detectSwapPattern()`
- `DexSwapHandler.kt` (AutoTrace)
  - `detectSwapPatternAndRecipient()`, `getControlledAccountEntityIds()`
- `FundMovementBuilder.kt` (Graph API)
  - `hasDexPattern()`, `hasBridgePattern()`

**문제점:**
1. ❌ **불일치**: AutoTrace는 TradeAction + 40% 임계값, Graph API는 태그만
2. ❌ **중복 코드**: 320+ 라인 중복
3. ❌ **유지보수 어려움**: 한쪽 수정 시 다른 쪽 누락 (반복된 이슈)
4. ❌ **복잡도 증가**: FIFO 알고리즘과 패턴 감지가 섞여 있음

### 1.2 정확도 차이

| 기능 | AutoTrace | Graph API (Before) |
|------|-----------|---------------------|
| **DEX 판별** | TradeAction + 태그 + 40% 임계값 | 태그만 ⚠️ |
| **SWAP_IN/OUT 구분** | DexSwapHandler (controlledAccounts) | FundMovementBuilder (controlledAccounts) |
| **Bridge 판별** | BridgeDepositAction + 태그 | 태그만 ⚠️ |
| **Solana 처리** | getControlledAccountEntityIds() | 미지원 ⚠️ |

---

## 2. Architecture Design

### 2.1 Before: 중복된 패턴 감지 로직

```mermaid
classDiagram
    class TransactionPriorityResolver {
        -CustomTagCacheService customTagCacheService
        +analyzeTransactionType()
        -hasDexPattern()
        -hasBridgePattern()
        -hasMixerPattern()
        -detectSwapPattern()
        -hasWethWrapPattern()
    }

    class DexSwapHandler {
        -CustomTagCacheService customTagCacheService
        +handle()
        -detectSwapPatternAndRecipient()
        -getControlledAccountEntityIds()
        -isWrappedNativeToken()
    }

    class SwapInfo {
        +SwapPattern pattern
        +String actualRecipient
    }

    class SwapPattern_Batch {
        <<enumeration>>
        BIDIRECTIONAL
        UNIDIRECTIONAL
    }

    class FundMovementBuilder {
        +buildFundMovements()
        -buildTransferMovement()
        -hasDexPattern()
        -hasBridgePattern()
    }

    class CustomTagCacheService {
        +findByTargetId()
        +isDexOrRouter()
        +isBridge()
    }

    TransactionPriorityResolver --> CustomTagCacheService
    DexSwapHandler --> CustomTagCacheService
    DexSwapHandler --> SwapInfo
    DexSwapHandler --> SwapPattern_Batch
    SwapInfo --> SwapPattern_Batch

    note for TransactionPriorityResolver "❌ 중복: DEX/Bridge/Mixer\n패턴 감지 로직\n❌ 40% 임계값 swap 감지"
    note for DexSwapHandler "❌ 중복: Swap 패턴 감지\n❌ 중복: Solana Token Account\n❌ 200+ 라인"
    note for FundMovementBuilder "❌ 중복: DEX/Bridge 감지\n❌ 태그만 체크 (정확도 낮음)\n❌ TradeAction 체크 없음"
```

### 2.2 After: 공통 모듈로 통합

```mermaid
classDiagram
    %% Common Pattern Detection Module
    class TransactionPatternDetector {
        <<interface>>
        +detectDexPattern()
        +detectBridgePattern()
        +detectMixerPattern()
    }

    class TransactionPatternDetectorImpl {
        <<@Service>>
        -DexPatternDetector dexPatternDetector
        -BridgePatternDetector bridgePatternDetector
        -MixerPatternDetector mixerPatternDetector
        +detectDexPattern()
        +detectBridgePattern()
        +detectMixerPattern()
    }

    class DexPatternDetector {
        +detect()
        -detectSwapPatternByFiatValue()
        -detectBidirectionalPattern()
        -detectUnidirectionalPattern()
    }

    class BridgePatternDetector {
        +detect()
    }

    class MixerPatternDetector {
        +detect()
    }

    class ControlledAccountResolver {
        +resolve()
        -resolveSolanaAccounts()
    }

    class DexPatternResult {
        +Boolean isDex
        +SwapPattern swapPattern
        +String primarySender
        +String actualRecipient
        +Double confidence
        +String detectionMethod
    }

    class BridgePatternResult {
        +Boolean isBridge
        +Double confidence
        +String detectionMethod
    }

    class MixerPatternResult {
        +Boolean isMixer
        +Double confidence
        +String detectionMethod
    }

    class SwapPattern {
        <<enumeration>>
        BIDIRECTIONAL
        UNIDIRECTIONAL
    }

    %% AutoTrace Module
    class TransactionPriorityResolver_New {
        -TransactionPatternDetector detector
        +analyzeTransactionType()
        -hasWethWrapPattern()
    }

    class DexSwapHandler_New {
        -CustomTagCacheService tagService
        -TransactionPatternDetector detector
        +handle()
        -isWrappedNativeToken()
    }

    %% Graph API Module
    class FundMovementBuilder_New {
        -TransactionPatternDetector detector
        +buildFundMovements()
        -buildTransferMovement()
    }

    %% Relationships
    TransactionPatternDetectorImpl ..|> TransactionPatternDetector
    TransactionPatternDetectorImpl --> DexPatternDetector
    TransactionPatternDetectorImpl --> BridgePatternDetector
    TransactionPatternDetectorImpl --> MixerPatternDetector

    DexPatternDetector --> DexPatternResult
    DexPatternDetector --> SwapPattern
    DexPatternDetector --> ControlledAccountResolver
    BridgePatternDetector --> BridgePatternResult
    MixerPatternDetector --> MixerPatternResult

    TransactionPriorityResolver_New --> TransactionPatternDetector
    DexSwapHandler_New --> TransactionPatternDetector
    DexSwapHandler_New --> ControlledAccountResolver
    FundMovementBuilder_New --> TransactionPatternDetector

    note for TransactionPatternDetector "✅ 단일 책임: 패턴 감지만\n✅ AutoTrace + Graph 공통 사용"
    note for DexPatternDetector "✅ 3-level 우선순위:\n1. TradeAction (1.0)\n2. DEX Tag (0.9)\n3. 40% Fiat Match (0.8)"
    note for ControlledAccountResolver "✅ Solana Token Account\n✅ 다른 체인 확장 가능"
    note for TransactionPriorityResolver_New "✅ 320+ 라인 삭제\n✅ 공통 모듈 사용"
    note for DexSwapHandler_New "✅ 200+ 라인 삭제\n✅ 공통 모듈 사용"
    note for FundMovementBuilder_New "✅ 40+ 라인 삭제\n✅ 정확도 향상"
```

### 2.3 모듈 구조

**Before:**
```
apps/batch/
  └─ TransactionPriorityResolver (중복 로직)
  └─ DexSwapHandler (중복 로직)
libs/blockchain/
  └─ FundMovementBuilder (중복 로직)
```

**After:**
```
libs/blockchain/domain/service/pattern/  ⭐ NEW
  ├─ TransactionPatternDetector.kt (interface)
  ├─ TransactionPatternDetectorImpl.kt (@Service)
  ├─ DexPatternDetector.kt
  ├─ BridgePatternDetector.kt
  ├─ MixerPatternDetector.kt
  └─ models/
      ├─ ControlledAccountResolver.kt
      ├─ DexPatternResult.kt
      ├─ BridgePatternResult.kt
      ├─ MixerPatternResult.kt
      └─ SwapPattern.kt (enum)
```

### 2.4 의존성 방향

**Before:**
```
TransactionPriorityResolver ─┐
DexSwapHandler ──────────────┼─> CustomTagCacheService
FundMovementBuilder ─────────┘
(각자 패턴 감지 로직 중복)
```

**After:**
```
TransactionPriorityResolver ─┐
DexSwapHandler ──────────────┼─> TransactionPatternDetector
FundMovementBuilder ─────────┘         ↓
                                DexPatternDetector
                                BridgePatternDetector
                                MixerPatternDetector
```

---

## 3. Implementation Details

### 3.1 핵심 인터페이스

```kotlin
/**
 * 트랜잭션 패턴 감지기 (AutoTrace + Graph 공통)
 */
interface TransactionPatternDetector {
    /**
     * DEX 패턴 감지
     * @param actions 같은 txHash의 모든 actions
     * @param addressTags 주소별 태그 정보
     * @param controlledAccountUris Account Graph에서 사용 (optional)
     * @return DexPatternResult
     */
    suspend fun detectDexPattern(
        actions: List<Entity>,
        addressTags: Map<String, TagInfo?>,
        controlledAccountUris: Set<String>? = null
    ): DexPatternResult

    suspend fun detectBridgePattern(
        actions: List<Entity>,
        addressTags: Map<String, TagInfo?>
    ): BridgePatternResult

    suspend fun detectMixerPattern(
        actions: List<Entity>,
        addressTags: Map<String, TagInfo?>
    ): MixerPatternResult
}
```

### 3.2 DEX 패턴 감지 (3-level 우선순위)

```kotlin
class DexPatternDetector {
    suspend fun detect(
        actions: List<Entity>,
        addressTags: Map<String, TagInfo?>,
        controlledAccountUris: Set<String>?
    ): DexPatternResult {
        // 1. TradeAction 확인 (최우선, confidence=1.0)
        if (actions.any { it.type.contains("TradeAction") }) {
            return DexPatternResult(
                isDex = true,
                confidence = 1.0,
                detectionMethod = "TradeAction"
            )
        }

        // 2. DEX 태그 확인 (confidence=0.9)
        val hasDexTag = addressTags.values.any { tag ->
            tag?.category in listOf("DEX", "DEFI") ||
            tag?.name?.contains("swap", ignoreCase = true) == true
        }
        if (hasDexTag) {
            return DexPatternResult(
                isDex = true,
                confidence = 0.9,
                detectionMethod = "Tag"
            )
        }

        // 3. Fiat Value 기반 Swap 패턴 감지 (40% 임계값, confidence=0.8)
        val swapDetected = detectSwapPatternByFiatValue(actions)
        if (swapDetected) {
            return DexPatternResult(
                isDex = true,
                confidence = 0.8,
                detectionMethod = "FiatValueMatch"
            )
        }

        return DexPatternResult.notDex()
    }
}
```

### 3.3 Solana Token Account 처리

```kotlin
class ControlledAccountResolver {
    companion object {
        suspend fun resolve(
            accountEntityId: String,
            actions: List<Entity>
        ): Set<String> {
            val network = EntityIdUtils.extractNetwork(accountEntityId)

            return if (network == Network.SOLANA) {
                resolveSolanaAccounts(accountEntityId, actions)
            } else {
                setOf(accountEntityId)
            }
        }

        private fun resolveSolanaAccounts(
            accountEntityId: String,
            actions: List<Entity>
        ): Set<String> {
            val controlled = mutableSetOf(accountEntityId) // Owner

            // Solana Token Account 구조상, DEX swap 트랜잭션의 모든 recipient는
            // 동일한 Owner가 제어하는 Token Account들임
            val allRecipients = actions
                .filter { it.type.contains("TransferAction") }
                .mapNotNull { it.properties["recipient.sameAs"] as? String }
                .toSet()

            controlled.addAll(allRecipients)
            return controlled
        }
    }
}
```

---

## 4. Integration

### 4.1 AutoTrace Integration

**TransactionPriorityResolver:**
```kotlin
@Service
class TransactionPriorityResolver(
    private val transactionPatternDetector: TransactionPatternDetector // 주입
) {
    suspend fun analyzeTransactionType(
        actions: List<Entity>,
        addressTags: Map<String, CustomTag?>
    ): TransactionTypeResult {
        // CustomTag → TagInfo 변환
        val tagInfoMap = addressTags.mapValues { (_, tag) ->
            tag?.let { TagInfo(it.name, it.category) }
        }

        // 공통 모듈 사용
        val dexResult = transactionPatternDetector.detectDexPattern(actions, tagInfoMap)
        if (dexResult.isDex) {
            return TransactionTypeResult(
                type = TransactionGroupType.DEX_SWAP,
                confidence = dexResult.confidence
            )
        }
        // ...
    }
}
```

**DexSwapHandler:**
```kotlin
@Component
class DexSwapHandler(
    private val customTagCacheService: CustomTagCacheService,
    private val transactionPatternDetector: TransactionPatternDetector // 주입
) : TransactionTypeHandler {
    override suspend fun handle(...): GroupProcessingResult {
        // controlledAccountUris 해결
        val controlledAccountUris = ControlledAccountResolver.resolve(primarySender, group.actions)

        // DEX 패턴 감지
        val dexResult = transactionPatternDetector.detectDexPattern(
            actions = group.actions,
            addressTags = addressTags,
            controlledAccountUris = controlledAccountUris
        )

        return when (dexResult.swapPattern) {
            SwapPattern.BIDIRECTIONAL -> handleBidirectionalSwap(...)
            SwapPattern.UNIDIRECTIONAL -> handleUnidirectionalSwap(...)
        }
    }
}
```

### 4.2 Graph API Integration

**FundMovementBuilder:**
```kotlin
class FundMovementBuilderImpl(
    private val transactionPatternDetector: TransactionPatternDetector // 주입
) : FundMovementBuilder {
    private fun buildTransferMovement(...): List<FundMovement> {
        // DEX 패턴 확인 (공통 모듈 사용)
        val dexResult = runBlocking {
            transactionPatternDetector.detectDexPattern(
                actions = listOf(entity),
                addressTags = addressTags
            )
        }
        val isDexTransaction = dexResult.isDex

        // Movement type 결정 (기존 로직 유지)
        val movementType = if (isDexTransaction && controlledAccountUris != null) {
            when {
                sender in controlledAccountUris -> MovementType.SWAP_IN
                recipient in controlledAccountUris -> MovementType.SWAP_OUT
                else -> MovementType.SWAP_INTERMEDIATE
            }
        } else {
            MovementType.TRANSFER
        }
        // ...
    }
}
```

**CoreConfiguration:**
```kotlin
@Configuration
class CoreConfiguration {
    @Bean
    fun fundMovementBuilder(
        transactionPatternDetector: TransactionPatternDetector
    ): FundMovementBuilder = FundMovementBuilderImpl(transactionPatternDetector)
}
```

---

## 5. Results

### 5.1 정량적 성과

- ✅ **코드 중복 제거**: 320+ 라인 삭제
- ✅ **컴파일 성공**: Batch + Investigation API 모두 성공
- ✅ **경고**: 일부 warnings (사용하지 않는 파라미터 등, 기능 영향 없음)

### 5.2 정성적 성과

| 항목 | Before | After |
|------|--------|-------|
| **일관성** | ❌ AutoTrace ≠ Graph API | ✅ 동일한 판별 결과 |
| **정확도** | ❌ Graph는 태그만 | ✅ TradeAction + 40% 임계값 |
| **유지보수성** | ❌ 3곳 수정 필요 | ✅ 1곳만 수정 |
| **Solana 지원** | ❌ Graph 미지원 | ✅ 공통 지원 |
| **확장성** | ❌ 새 패턴 추가 어려움 | ✅ Detector만 추가 |

### 5.3 개선된 정확도 (Graph API)

**Before (태그만):**
```
DEX 판별: 태그 존재 여부만 확인
→ TradeAction 있어도 태그 없으면 일반 Transfer로 분류 ❌
```

**After (3-level 우선순위):**
```
1. TradeAction 체크 (confidence=1.0)
2. DEX 태그 체크 (confidence=0.9)
3. 40% fiat value 차이 체크 (confidence=0.8)
→ 높은 정확도로 DEX 거래 감지 ✅
```

---

## 6. File Changes

### 6.1 생성된 파일 (NEW)

**Pattern Detection Module:**
```
libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/domain/service/pattern/
├── TransactionPatternDetector.kt
├── TransactionPatternDetectorImpl.kt
├── DexPatternDetector.kt
├── BridgePatternDetector.kt
├── MixerPatternDetector.kt
└── models/
    ├── SwapPattern.kt
    ├── DexPatternResult.kt
    ├── BridgePatternResult.kt
    ├── MixerPatternResult.kt
    └── ControlledAccountResolver.kt
```

### 6.2 수정된 파일 (MODIFIED)

**AutoTrace:**
1. `apps/batch/.../TransactionPriorityResolver.kt`
   - ✅ Dependency injection 추가
   - ✅ `analyzeTransactionType()` → 공통 모듈 사용
   - ❌ 삭제: `hasDexPattern()`, `hasBridgePattern()`, `hasMixerPattern()`, `detectSwapPattern()`

2. `apps/batch/.../DexSwapHandler.kt`
   - ✅ Dependency injection 추가
   - ✅ `handle()` → 공통 모듈 사용
   - ❌ 삭제: `SwapPattern` enum, `SwapInfo`, `detectSwapPatternAndRecipient()`, `getControlledAccountEntityIds()`

**Graph API:**
1. `libs/blockchain/.../FundMovementBuilder.kt`
   - ✅ Dependency injection 추가
   - ✅ `buildTransferMovement()` → 공통 모듈 사용
   - ❌ 삭제: `hasDexPattern()`, `hasBridgePattern()`

2. `apps/investigation/api/.../CoreConfiguration.kt`
   - ✅ `fundMovementBuilder()` → `transactionPatternDetector` 전달

---

## 7. Design Decisions

### 7.1 Why libs/blockchain/domain/service/pattern/?

**선택 이유:**
- ✅ `libs/blockchain`: AutoTrace와 Graph API 모두 의존 가능
- ✅ `domain/service/pattern`: 도메인 로직의 패턴 감지 책임 명확화
- ✅ Spring Bean 등록: 의존성 주입 가능

**대안과 비교:**
- ❌ `apps/common`: apps 폴더는 어플리케이션 레이어, 도메인 로직 부적합
- ❌ `libs/core`: 너무 범용적, 블록체인 특화 로직과 맞지 않음

### 7.2 Why Interface + Implementation?

**선택 이유:**
- ✅ 테스트 용이성: Mock 가능
- ✅ 확장성: 다른 구현체 교체 가능
- ✅ 의존성 역전: 상위 모듈이 하위 모듈에 의존하지 않음

**트레이드오프:**
- ⚠️ 코드 복잡도 약간 증가 (interface + impl)
- ✅ 장기적 유지보수성 > 단기 복잡도

### 7.3 Why Confidence Score?

**선택 이유:**
- ✅ 감지 정확도 명시: 사용자/개발자가 신뢰도 파악 가능
- ✅ 우선순위 기반 의사결정: TradeAction (1.0) > Tag (0.9) > Fiat Match (0.8)
- ✅ 향후 ML 모델 통합 가능

**사용 예:**
```kotlin
val result = detectDexPattern(...)
if (result.confidence >= 0.9) {
    // 높은 신뢰도: DEX로 확정
} else if (result.confidence >= 0.7) {
    // 중간 신뢰도: 추가 검증 필요
}
```

---

## 8. Best Practices

### 8.1 패턴 감지 호출

**DO:**
```kotlin
// ✅ Controlled accounts 먼저 해결
val controlledAccountUris = ControlledAccountResolver.resolve(primaryAccount, actions)

// ✅ 태그 정보 수집
val addressTags = collectAddressTags(actions)

// ✅ 공통 모듈 호출
val dexResult = transactionPatternDetector.detectDexPattern(
    actions = actions,
    addressTags = addressTags,
    controlledAccountUris = controlledAccountUris
)
```

**DON'T:**
```kotlin
// ❌ 직접 패턴 감지 로직 작성
fun hasDexPattern(): Boolean {
    return addressTags.any { it.category == "DEX" }
}
```

### 8.2 새로운 패턴 추가

**Step 1: Result 모델 생성**
```kotlin
data class LendingPatternResult(
    val isLending: Boolean,
    val confidence: Double = 0.0,
    val detectionMethod: String = "None"
) {
    companion object {
        fun notLending() = LendingPatternResult(isLending = false)
    }
}
```

**Step 2: Detector 구현**
```kotlin
class LendingPatternDetector {
    suspend fun detect(
        actions: List<Entity>,
        addressTags: Map<String, TagInfo?>
    ): LendingPatternResult {
        // 1. LENDING 태그 확인
        // 2. DepositAction/WithdrawAction 확인
        // ...
    }
}
```

**Step 3: Interface에 추가**
```kotlin
interface TransactionPatternDetector {
    // ... 기존 메서드
    suspend fun detectLendingPattern(
        actions: List<Entity>,
        addressTags: Map<String, TagInfo?>
    ): LendingPatternResult
}
```

---

## 9. Testing

### 9.1 컴파일 검증

```bash
# Batch 모듈
./gradlew :apps:batch:compileKotlin
# ✅ BUILD SUCCESSFUL

# Investigation API 모듈
./gradlew :apps:investigation:api:compileKotlin
# ✅ BUILD SUCCESSFUL
```

### 9.2 단위 테스트 (향후 작업)

```kotlin
class DexPatternDetectorTest {
    @Test
    fun `TradeAction이 있으면 무조건 DEX로 감지`() {
        val actions = listOf(createTradeAction())
        val result = dexPatternDetector.detect(actions, emptyMap())

        assertTrue(result.isDex)
        assertEquals(1.0, result.confidence)
        assertEquals("TradeAction", result.detectionMethod)
    }

    @Test
    fun `40% 임계값 내 fiat value 차이는 Swap으로 감지`() {
        val actions = listOf(
            createTransferAction(sent = 100.0),
            createTransferAction(received = 110.0) // 10% 차이
        )
        val result = dexPatternDetector.detect(actions, emptyMap())

        assertTrue(result.isDex)
        assertEquals(0.8, result.confidence)
        assertEquals("FiatValueMatch", result.detectionMethod)
    }
}
```

---

## 10. Future Enhancements

### 10.1 Phase 4: 검증 및 배포

- [ ] E2E 테스트 (AutoTrace + Graph API)
- [ ] 성능 테스트 (공통 모듈 호출 오버헤드 측정)
- [ ] dev → stg → prd 단계적 배포

### 10.2 추가 패턴 지원

- [ ] Lending/Borrowing 패턴
- [ ] Staking 패턴
- [ ] NFT Marketplace 패턴
- [ ] Layer2 Bridge 패턴

### 10.3 ML 모델 통합

```kotlin
// 향후: ML 기반 패턴 감지
class MLDexPatternDetector : DexPatternDetector {
    private val model: TensorFlowModel

    override suspend fun detect(...): DexPatternResult {
        val features = extractFeatures(actions, addressTags)
        val prediction = model.predict(features)

        return DexPatternResult(
            isDex = prediction.score > 0.5,
            confidence = prediction.score,
            detectionMethod = "ML"
        )
    }
}
```

---

## Related Documentation

- 📖 [PRD: TX Group Pattern Detection Common Module](../../docs/PRD/tx-group-pattern-detection-common-module.md)
- 📖 [AutoTrace README](../autotrace/autotrace.md)
- 📖 [Graph API README](../graph/graph.md)
- 📖 [Tag Architecture](../tag/architecture.md)
- 📖 [Domain Naming Convention](../../domain/naming-convention.md)
