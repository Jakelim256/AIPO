---
title: Bitcoin Address Clustering (Co-spend Heuristic)
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
---
# Bitcoin Address Clustering (Co-spend Heuristic)

## TL;DR

- **원리**: 같은 TX의 여러 입력 주소 = **같은 소유자** (개인키 보유 필요)
- **정확도**: 일반 TX **85-90%**, CoinJoin 시 **PARIPASSU** 휴리스틱 적용
- **CoinJoin 감지**: `target = clamp(outputCount/2, 2, 5)`, 동일 금액 출력 >= target
- **응답 필드**: `coSpendClusters[]` (Graph API, Session Graph, AutoTrace)
- **계산 시점**: 조회 시 매번 계산 (edges에서 재계산)

## 개요

Bitcoin UTXO 모델에서 하나의 트랜잭션에 여러 입력(input)이 사용되면, 해당 입력 주소들은 **같은 소유자**로 추정할 수 있습니다. 이를 **Co-spend Heuristic** (공동 지출 휴리스틱)이라고 합니다.

### 왜 같은 소유자인가?

```
트랜잭션 생성 시:
1. 여러 UTXO를 입력으로 선택
2. 각 UTXO에 대해 개인키로 서명 필요
3. 서명하려면 해당 개인키를 보유해야 함
4. → 여러 입력 = 여러 개인키 보유 = 같은 소유자
```

### 정확도

- **일반적인 경우**: 85-90% 정확도
- **CoinJoin/Mixer**: CoinJoin 패턴 감지 시 정확도 감소 -> PARIPASSU 휴리스틱 적용

## 구현 현황

### 적용된 API

| API | 클러스터 필드 | 계산 시점 |
|-----|-------------|----------|
| Graph API (Standalone) | `coSpendClusters` | 조회 시 |
| Session Graph API | `coSpendClusters` | 조회 시 |
| Session AutoTrace Result | `coSpendClusters` | 조회 시 |
| Session Graph 조회 | `coSpendClusters` | 조회 시 (TODO) |
| account-movements | `coSpendCluster` | 조회 시 |

### 계산 시점: 조회 시 매번 계산

**이유:**
- Session에는 nodes/edges만 저장됨 (Redis)
- 클러스터 정보는 edges에서 언제든 재계산 가능
- 저장 구조 변경 없이 간단하게 구현

```
세션 그래프 조회
    ↓
Session에서 nodes/edges 불러옴 (Redis)
    ↓
edges 정보로 coSpendClusters 계산
    - transactionId로 그룹화
    - source 주소 수집
    - 2개 이상이면 클러스터
    ↓
응답에 포함
```

## 데이터 구조

### GraphResponse용 (Graph API, Session Graph API)

```kotlin
data class GraphCoSpendCluster(
    val clusterId: String,        // "co_spend_{txId 앞 16자}_{index}"
    val transactionId: String,    // 해당 클러스터가 발견된 트랜잭션 ID
    val memberCount: Int,         // 클러스터 멤버 수
    val members: List<String>,    // 클러스터 멤버 주소 목록
    val heuristic: String,        // CO_SPEND 또는 PARIPASSU
    val certainty: String         // HIGH 또는 LOW
)
```

### AutoTrace용

```kotlin
data class AutoTraceCoSpendCluster(
    val clusterId: String,
    val transactionId: String,
    val memberCount: Int,
    val members: List<String>,
    val heuristic: String,
    val certainty: String
)
```

### account-movements용

```kotlin
data class AccountMovementsClusterInfo(
    val isCluster: Boolean,
    val memberCount: Int,
    val members: List<String>,
    val heuristic: String,
    val certainty: String
)
```

## CoinJoin 감지 공식

### 공식 (권장)

CoinJoin은 여러 사용자가 프라이버시를 위해 트랜잭션을 섞는 기법입니다. **동일 금액 출력 패턴**으로 감지합니다.

```javascript
// CoinJoin 감지 공식
const target = Math.min(Math.max(tx.vout.length / 2, 2), 5)
const isCoinJoin = tx.vin.length > 1 && tx.vout.some(out => countSameValue(out.value) >= target)
```

**공식 해석:**

```
target = clamp(출력수 / 2, 2, 5)

CoinJoin 조건:
  1. 입력 수 > 1
  2. 동일 금액 출력이 target개 이상 존재
```

| 출력 수 | target | CoinJoin 조건 |
|--------|--------|--------------|
| 2~3개 | 2 | 동일 금액 2개 이상 |
| 4~9개 | 2~4 | 동일 금액 2~4개 이상 |
| 10개+ | 5 | 동일 금액 5개 이상 |

### 예시 비교

| 케이스 | 입력 | 출력 | 동일금액 출력 | 판정 |
|--------|------|------|-------------|------|
| 통합 TX | 254 | 1 | 0 | CO_SPEND (일반 TX) |
| CoinJoin | 48 | 47 | 26 | PARIPASSU (CoinJoin) |
| 일반 TX | 3 | 2 | 0 | CO_SPEND (일반 TX) |

### 통합(Consolidation) TX vs CoinJoin

```
통합 TX (클러스터링 대상):
+----------------+       +------------+
| Input1: 0.1 BTC|       |            |
| Input2: 0.2 BTC|------>| Output: 0.29 BTC |
| Input3: 0.05BTC|       | (1개)      |
+----------------+       +------------+
→ 출력 1개, 동일금액 없음 → CO_SPEND

CoinJoin TX (클러스터링 제외):
+----------------+       +------------+
| User1: 0.1 BTC |       | 0.1 BTC    |
| User2: 0.1 BTC |------>| 0.1 BTC    | ← 동일 금액 다수
| User3: 0.1 BTC |       | 0.1 BTC    |
| User4: 0.1 BTC |       | ...        |
+----------------+       +------------+
→ 동일 금액 출력 다수 → PARIPASSU
```

## 휴리스틱 분류

| 조건 | 처리 방식 | 클러스터링 | 응답 전략 |
|------|----------|-----------|----------|
| CoinJoin 아님 | CO_SPEND | `coSpendClusters`에 포함 | 클러스터 단위 표시 |
| CoinJoin 감지 | PARIPASSU | **클러스터 제외** | 비례배분 + Top N |

### 왜 CoinJoin은 클러스터에서 제외하는가?

```
CoinJoin = 여러 사용자가 프라이버시를 위해 TX를 섞는 기법
→ 입력 주소들이 서로 다른 사람
→ 같은 소유자로 클러스터링하면 오탐 (False Positive)
→ 클러스터에서 제외하고, 비례배분 방식으로 응답
```

### Kotlin 구현

```kotlin
/**
 * CoinJoin 감지 공식
 * - target = clamp(outputCount / 2, 2, 5)
 * - CoinJoin if: inputCount > 1 AND 동일금액 출력 >= target
 */
fun isCoinJoin(inputCount: Int, outputAmounts: List<Long>): Boolean {
    if (inputCount <= 1) return false

    val outputCount = outputAmounts.size
    val target = minOf(maxOf(outputCount / 2, 2), 5)

    // 동일 금액 출력 카운트
    val amountCounts = outputAmounts.groupingBy { it }.eachCount()
    return amountCounts.any { (_, count) -> count >= target }
}

// 사용
val isCoinJoinTx = isCoinJoin(inputCount, outputAmounts)

if (isCoinJoinTx) {
    // CoinJoin → 클러스터 제외, PARIPASSU 비례배분 적용
    // Top N개만 응답
} else {
    // 일반 TX → CO_SPEND 클러스터로 묶음
    coSpendClusters.add(...)
}
```

## 핵심 로직

### 클러스터 계산 함수

```kotlin
private fun buildCoSpendClusters(
    edges: List<EdgeDTO>,
    outputAmountsMap: Map<String, List<Long>>  // txId -> output amounts
): List<GraphCoSpendCluster>? {
    // 1. Bitcoin 네트워크 확인
    val hasBitcoinData = edges.any { edge ->
        val network = edge.properties["network"] as? String
        network?.contains("bitcoin", ignoreCase = true) == true
    }
    if (!hasBitcoinData) return null

    // 2. transactionId별 송신자 주소 수집
    val txIdToSenders = mutableMapOf<String, MutableSet<String>>()
    for (edge in edges) {
        val txId = edge.properties["transactionId"] as? String ?: continue
        val sourceAddress = edge.source.substringAfterLast("/")

        // EVM 주소 제외 (0x로 시작)
        if (!sourceAddress.startsWith("0x", ignoreCase = true)) {
            txIdToSenders.getOrPut(txId) { mutableSetOf() }.add(sourceAddress)
        }
    }

    // 3. 2명 이상의 송신자가 있고, CoinJoin이 아닌 트랜잭션만 클러스터링
    val clusters = mutableListOf<GraphCoSpendCluster>()
    var counter = 0

    for ((txId, senders) in txIdToSenders) {
        if (senders.size >= 2) {
            // CoinJoin 감지 공식 적용
            val outputAmounts = outputAmountsMap[txId] ?: emptyList()
            val isCoinJoinTx = isCoinJoin(senders.size, outputAmounts)

            // CoinJoin은 클러스터에서 제외
            if (isCoinJoinTx) {
                continue  // 클러스터에 추가하지 않음
            }

            // CO_SPEND만 클러스터에 추가
            clusters.add(GraphCoSpendCluster(
                clusterId = "co_spend_${txId.take(16)}_${counter++}",
                transactionId = txId,
                memberCount = senders.size,
                members = senders.toList(),
                heuristic = "CO_SPEND",
                certainty = "HIGH"
            ))
        }
    }

    return if (clusters.isEmpty()) null else clusters
}

/**
 * CoinJoin 감지 공식
 * 참조: https://blockstream.info 구현
 *
 * target = clamp(outputCount / 2, 2, 5)
 * CoinJoin if: inputCount > 1 AND 동일금액 출력 >= target
 */
private fun isCoinJoin(inputCount: Int, outputAmounts: List<Long>): Boolean {
    if (inputCount <= 1) return false

    val outputCount = outputAmounts.size
    if (outputCount == 0) return false  // 출력 정보 없으면 일반 TX 취급

    val target = minOf(maxOf(outputCount / 2, 2), 5)

    // 동일 금액 출력 카운트
    val amountCounts = outputAmounts.groupingBy { it }.eachCount()
    return amountCounts.any { (_, count) -> count >= target }
}
```

## 관련 파일

### 핵심 구현

- `SessionHandler.kt`: `enrichWithBitcoinClusters()`, `buildAutoTraceCoSpendClusters()`
- `GraphHandler.kt`: `enrichWithBitcoinClusters()`
- `SearchHandler.kt`: `buildCoSpendClusterInfo()`

### DTO

- `GraphResponse.kt`: `GraphCoSpendCluster`
- `TraceCursorApiResponse.kt`: `AutoTraceCoSpendCluster`
- `AccountMovementsCursorResponse.kt`: `AccountMovementsClusterInfo`

## TODO

- [x] `getSessionGraph()` / `getSessionGraphByCursor()`에 클러스터 계산 추가
- [x] **CoinJoin 감지 공식 적용** (출력 금액 패턴 기반)
  - [x] `SearchHandler.kt` - account-movements API
  - [x] `GraphHandler.kt` - Graph API
  - [x] `SessionHandler.kt` - Session Graph API
  - [x] `BitcoinHeuristics.kt` - AutoTrace Batch
  - [x] `UTXOChainTransactionInfo.kt` - DTO (보수적 기준 적용)
- [ ] 프론트엔드에서 클러스터 시각화 구현
- [ ] (고도화) 세션 레벨 클러스터 병합 (Union-Find)
- [ ] (고도화) AutoTrace 실행 시점 클러스터 저장

## 다음 단계

- 브리지 패턴을 확인하려면 → [Bridge Patterns](./bridge-patterns.md)
- Bitcoin Enrichment 구현을 보려면 → [Bitcoin Clustering Enrichment](../investigation/enrichment/bitcoin-clustering.md)
- Entity ID 체계를 이해하려면 → [Entity ID System](../domain/entity-id-system.md)

## 참고

- [Common-input-ownership heuristic](https://en.bitcoin.it/wiki/Common-input-ownership_heuristic)
- [Blockstream.info CoinJoin Detection](https://blockstream.info)
- Bitcoin Address Clustering 논문들
- [Chainalysis Data Accuracy](https://www.chainalysis.com/blog/chainalysis-data-accuracy/)
