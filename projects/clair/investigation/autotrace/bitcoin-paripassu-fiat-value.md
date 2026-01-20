---
title: Bitcoin AutoTrace Pari Passu와 Fiat Value 계층
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
---
# Bitcoin AutoTrace Pari Passu와 Fiat Value 계층

## TL;DR

Bitcoin UTXO 모델에서 AutoTrace의 3단계 금액 계층입니다.

- **EVM (2단계)**: 원본 금액 → 추적 금액
- **Bitcoin (3단계)**: 원본 금액 → Pari Passu 비율 적용 → 추적 금액
- **핵심**: Pari Passu로 UTXO 공동 소유 비율 반영

Bitcoin UTXO 모델의 특성상 AutoTrace에서는 EVM과 다른 3단계 구조를 가집니다. 이 문서는 각 계층에서 `sentAmount.fiatEquivalent.value`와 `_traceMetadata.tracking.sentFiatValue`가 어떻게 다른 의미를 가지는지 설명합니다.

## 계층 구조 비교

### EVM 체인 (2단계)

```
Level 1: Elasticsearch 원본 (BlockchainTransferAction)
├─ sentAmount.amount: 100 USDT
├─ sentAmount.fiatEquivalent.value: $100
└─ 단일 sender → recipient 전송

Level 2: AutoTrace 추적
├─ _traceMetadata.tracking.sentAmount: 50 USDT (부분 추적)
├─ _traceMetadata.tracking.sentFiatValue: $50
└─ 실제 추적된 금액
```

**특징:**
- Level 1: 원본 트랜잭션 금액과 USD 가치
- Level 2: 실제 추적 금액과 USD 가치 (부분 추적 시 비율 적용)

### Bitcoin 체인 (3단계)

```
Level 1: Elasticsearch 원본 (UTXOMoveAction)
├─ sentAmount.value: 10 BTC (트랜잭션 전체 금액)
├─ sentAmount.numberOfAccounts: 9
├─ sentAmount.fiatEquivalent.value: $1,000,000
└─ N-to-M 트랜잭션 (여러 입력 → 여러 출력)

Level 2: Pari Passu 변환 (BlockchainTransferAction - 가상 엔티티)
├─ pariPassu.allocatedAmount: 1 BTC (특정 edge의 기여도)
├─ pariPassu.contributionRatio: 0.1 (10%)
├─ sentAmount.amount: 1 BTC (Pari Passu 할당량)
├─ sentAmount.fiatEquivalent.value: $100,000 (비율 적용)
└─ 특정 sender → recipient edge

Level 3: AutoTrace 추적
├─ _traceMetadata.tracking.sentAmount: 0.5 BTC (부분 추적)
├─ _traceMetadata.tracking.sentFiatValue: $50,000
└─ 실제 추적된 금액
```

**특징:**
- Level 1: UTXOMoveAction (원본, N-to-M 전체 금액)
- Level 2: **Pari Passu 변환** (특정 edge, 기여도 비율 적용) ⭐
- Level 3: 실제 추적 금액 (부분 추적 시 추가 비율 적용)

## Pari Passu 변환이 필요한 이유

### UTXO 모델의 특성

Bitcoin은 N-to-M 트랜잭션 구조를 가집니다:
- **입력**: 여러 UTXO (여러 주소에서)
- **출력**: 여러 새로운 UTXO (여러 주소로)

예시:
```
Transaction: e9d35ca...
├─ Inputs (1개 주소)
│  └─ bc1qwy9p...: 1.846 BTC
└─ Outputs (9개 주소)
   ├─ 3CPPrSL...: 0.00778 BTC (0.42%)
   ├─ bc1qahew...: 0.15234 BTC (8.25%)
   ├─ 1A1zP1e...: 0.50000 BTC (27.08%)
   └─ ... (6개 더)
```

### EVM 형식으로 변환

AutoTrace는 EVM과 통일된 형식을 제공하기 위해 **각 sender→recipient 쌍**을 별도의 `BlockchainTransferAction`으로 변환합니다:

```
UTXOMoveAction (1개)
  ↓ Pari Passu 변환
BlockchainTransferAction (9개)
  - bc1qwy9p... → 3CPPrSL...: 0.00778 BTC
  - bc1qwy9p... → bc1qahew...: 0.15234 BTC
  - bc1qwy9p... → 1A1zP1e...: 0.50000 BTC
  - ... (6개 더)
```

## Fiat Value의 의미

### Level 1 (UTXOMoveAction)

```json
{
  "sentAmount.value": 184630165,          // satoshi
  "sentAmount.fiatEquivalent.value": 704.21,
  "sentAmount.numberOfAccounts": 1
}
```

**의미**: 트랜잭션 전체 금액의 USD 가치

### Level 2 (BlockchainTransferAction - Pari Passu 변환)

```json
{
  "pariPassu.allocatedAmount": 778987,    // satoshi (0.42%)
  "pariPassu.contributionRatio": 0.004219,
  "sentAmount.amount": 778987,
  "sentAmount.fiatEquivalent.value": 2.96,  // 704.21 × 0.004219
  "originalSentAmount": 184630165
}
```

**의미**: 특정 sender→recipient edge의 기여도에 해당하는 USD 가치
- 원본 금액: 704.21 USD
- Pari Passu 비율: 0.42%
- **할당 금액**: 2.96 USD

### Level 3 (_traceMetadata.tracking)

```json
{
  "_traceMetadata": {
    "tracking": {
      "sentAmount": "0.00389494",         // BTC (50% 부분 추적)
      "sentAsset": "BTC",
      "sentFiatValue": "1.48"             // 2.96 × 0.5
    }
  }
}
```

**의미**: 실제 추적 중인 금액의 USD 가치
- Pari Passu 금액: 2.96 USD
- 부분 추적 비율: 50%
- **추적 금액**: 1.48 USD

## 계층별 비율 적용

### EVM (1단계 비율 적용)

```
원본 금액: $100
  ↓ 부분 추적 비율 (50%)
추적 금액: $50
```

### Bitcoin (2단계 비율 적용)

```
원본 금액: $704.21
  ↓ Pari Passu 비율 (0.42%)
Pari Passu 금액: $2.96
  ↓ 부분 추적 비율 (50%)
추적 금액: $1.48
```

## 구현 위치

### Pari Passu USD 추출

**파일**: `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/strategy/handler/BitcoinTransactionHandler.kt`

**역할**: AccountAssetMovementInTransaction에서 sender 기준으로 Pari Passu USD 계산

```kotlin
// sender.sentFiatEquivalent 기반 비율 계산
val pariPassuUSD = try {
    val senderTotalUSD = sender.sentFiatEquivalent
    val senderTotalAmount = sender.sentAmount ?: 1L

    if (senderTotalUSD != null && senderTotalUSD > 0.0 && senderTotalAmount > 0) {
        // sender가 보낸 전체 USD에서 이 receiver에게 간 비율만큼 계산
        senderTotalUSD * (contributedAmount.toDouble() / senderTotalAmount)
    } else {
        // Fallback: UTXOMoveAction 비율 계산
        val totalInputUSD = (utxoAction.properties["sentAmount.fiatEquivalent.value"] as? Number)?.toDouble() ?: 0.0
        val totalInputAmount = (utxoAction.properties["sentAmount.amount"] as? Number)?.toLong() ?: 1L
        if (totalInputAmount > 0) {
            totalInputUSD * (contributedAmount.toDouble() / totalInputAmount)
        } else {
            0.0
        }
    }
} catch (e: Exception) {
    0.0
}

// metadata에 저장
val pariPassuData = mapOf(
    "allocatedAmount" to contributedAmount,
    "contributionRatio" to pariPassuContributionRatio,
    "pariPassuUSD" to pariPassuUSD  // ← Level 2용
)
```

**중요**:
- receiver의 `receivedFiatEquivalent`는 해당 receiver가 받은 **전체 금액**의 USD
- 특정 sender→receiver edge의 USD는 **sender의 기여도 비율**로 계산해야 함
- 예: sender가 0.26 BTC ($15K) 전송, receiver가 3.22 BTC ($67K) 수신
  - receiver.receivedFiatEquivalent = $67K (잘못된 값)
  - 올바른 계산: $15K × (contributedAmount / 0.26 BTC)

### Pari Passu 변환

**파일**: `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/factory/BitcoinVirtualEntityFactory.kt`

**역할**: FundMovement metadata에서 Pari Passu USD를 추출하여 설정
```kotlin
// metadata에서 Pari Passu USD 추출
val pariPassuUSD = pariPassuData["pariPassuUSD"] as? Double ?: 0.0

// TransferAction에 설정 (Level 2)
properties["sentAmount.fiatEquivalent.value"] = pariPassuUSD
```

### FIFO 추적 USD 계산

**파일**: `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/strategy/handler/BitcoinTransactionHandler.kt`

**역할**: BalanceManager에서 추적 중인 USD를 BTC 비율로 분배
```kotlin
// BalanceManager에서 현재 추적 중인 USD 가져오기
val trackingBalanceUSD = storedAssetInfo.value

// BTC 비율로 USD 분배
val btcRatio = trackingAmount / trackingBalanceBTC
val allocatedUSD = trackingBalanceUSD * btcRatio

// AssetInfo에 설정 (FIFO 추적 USD)
AssetInfoDTO(value = allocatedUSD)
```

### 추적 메타데이터

**파일**: `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/enricher/MetadataEnricher.kt`

**역할**: AssetInfo.value를 _traceMetadata.tracking.sentFiatValue에 설정 (Level 3)
```kotlin
// FundMovement.assetInfo.value는 FIFO 추적 USD
tracking.sentFiatValue = movement.assetInfo.value
```

## EVM과의 일관성

Bitcoin의 3단계 구조는 다음과 같이 EVM과 일관성을 유지합니다:

| 측면 | EVM | Bitcoin |
|-----|-----|---------|
| **원본 금액** | sentAmount.amount | sentAmount.amount (Level 2) |
| **원본 USD** | sentAmount.fiatEquivalent.value | sentAmount.fiatEquivalent.value (Level 2) |
| **추적 금액** | _traceMetadata.tracking.sentAmount | _traceMetadata.tracking.sentAmount |
| **추적 USD** | _traceMetadata.tracking.sentFiatValue | _traceMetadata.tracking.sentFiatValue |

**중요**:
- EVM의 "원본"은 Elasticsearch 원본 (Level 1)
- Bitcoin의 "원본"은 **Pari Passu 변환 후** (Level 2)
- 이렇게 해야 AutoTrace API 응답이 체인 무관하게 일관된 형식을 제공

## 올바른 USD 구조

**TransferAction** (Level 2):
```json
{
  "sentAmount.amount": 3141,  // Pari Passu 할당량
  "sentAmount.fiatEquivalent.value": 0.0119,  // Pari Passu USD (sender 기준 계산)
  "pariPassu.contributionRatio": 0.00421
}
```

**_traceMetadata** (Level 3):
```json
{
  "_traceMetadata": {
    "tracking": {
      "sentAmount": "0.0000314",  // FIFO 추적 금액
      "sentFiatValue": "0.00"     // FIFO 추적 USD (assetInfo.value)
    }
  }
}
```

## 참고 문서

- [FIFO Strategy](./fifo-strategy.md) - 부분 추적 로직
- [Bitcoin UTXO Indexes](../../storage/elasticsearch/indexes-dataset-examples/bitcoin-utxo-indexes-dataset-examples.md) - 원본 데이터 구조
- [Entity ID System](../../domain/entity-id-system.md) - Bitcoin Entity ID 형식
- `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/domain/model/entity/bitcoin/PariPassuCalculator.kt` - Pari Passu 계산 로직
