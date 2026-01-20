---
title: AutoTrace Stopping Points
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# AutoTrace Stopping Points

## TL;DR

**AutoTrace Stopping Point** - 자금 추적을 중단하는 조건과 처리 방식

- **CEX**: 중앙화 거래소 입금 → 내부 지갑 이동으로 **온체인 추적 불가**
- **MIXER**: Tornado Cash 등 프라이버시 서비스 → **자금 출처 추적 불가**
- **HIGH_FREQUENCY**: 고빈도 거래 주소 (HFT, MEV bot) → **분석 복잡도 과다**
- **BRIDGE**: Stopping이 아닌 **Cross-chain 추적 생성** (특수 케이스)

## Stopping Point 개념

**Stopping Point**: 자금 추적을 중단하는 특정 주소나 프로토콜

**목적:**
- 더 이상 의미 있는 추적이 불가능한 지점
- 프라이버시 보호 서비스 (Mixer)
- 대규모 거래소 (CEX)

## Stopping Point 타입

### 1. CEX (Centralized Exchange)

**특징:**
- 중앙화 거래소 입금 주소
- 내부 지갑 시스템으로 자금이 이동
- 더 이상 온체인 추적 불가능

**예시:**
- Binance
- Coinbase
- Kraken
- Upbit

**처리 방식:**
```kotlin
if (recipientTag.category == "CEX") {
    stopTracking()
    markAsStoppingPoint(type = "CEX", address = recipient)
}
```

**태그 확인:**
- EntityTag에서 `category = "CEX"` 확인
- 또는 CustomTag에서 `category = "CEX"` 확인

### 2. MIXER

**특징:**
- 프라이버시 믹싱 서비스
- 자금 출처 추적 불가능
- Outgoing transactions 제거

**예시:**
- Tornado Cash
- Aztec Protocol
- Railgun

**처리 방식:**
```kotlin
if (recipientTag.category == "MIXER") {
    // 믹서 진입 트랜잭션까지만 추적
    trackUntilMixer()

    // 믹서에서 나가는 트랜잭션은 큐에 추가하지 않음
    removeOutgoingTransactions()

    markAsStoppingPoint(type = "MIXER", address = recipient)
}
```

**중요**: 믹서 진입까지는 추적하지만, 믹서에서 나가는 자금은 추적하지 않음

### 3. BRIDGE (특수 케이스)

**특징:**
- 크로스체인 브리지
- 다른 체인으로 자금 이동
- Stopping이 아닌 **Cross-chain 추적 생성**

**예시:**
- Allbridge
- Hop Protocol
- Stargate
- Polygon Bridge

**처리 방식:**
```kotlin
if (action is BridgeDepositAction) {
    // Stopping이 아닌 새로운 추적 생성
    createCrossChainTraceRequest(
        targetChain = action.targetChain,
        tokenSymbol = action.token,
        amount = action.amount
    )

    // 현재 체인에서는 추적 종료
    stopCurrentChainTracking()
}
```

### 4. HIGH_FREQUENCY

**특징:**
- 고빈도 거래 계정 (HFT, MEV bot 등)
- 너무 많은 트랜잭션으로 추적 비효율
- 사용자 설정으로 커스터마이징 가능

**자동 감지:**
- 일일 트랜잭션 수 > 임계값 (예: 1000)
- Lambda provider가 자동 태그 부여

**사용자 설정:**
```json
{
  "stop_pattern": {
    "include_high_frequency": true,
    "threshold": 500
  }
}
```

**처리 방식:**
```kotlin
if (recipientTag.category == "HIGH_FREQUENCY" &&
    request.stopPattern.includeHighFrequency) {
    stopTracking()
    markAsStoppingPoint(type = "HIGH_FREQUENCY", address = recipient)
}
```

### 5. DEX LP Pool (선택적)

**특징:**
- DEX Liquidity Pool
- 자금이 풀에 예치되어 추적 복잡
- 기본적으로 추적하지만, 옵션으로 중단 가능

**예시:**
- Uniswap V2/V3 Pool
- Sushiswap Pool
- PancakeSwap Pool

**처리 방식:**
```kotlin
if (recipientTag.category == "DEX" &&
    recipientTag.type == "POOL" &&
    request.stopPattern.excludeLiquidityPools) {
    stopTracking()
    markAsStoppingPoint(type = "LIQUIDITY_POOL", address = recipient)
}
```

## Stopping Point 판별 로직

### 1. EntityTag 확인
```kotlin
val entityTags = entityTagRepository.findByAddress(address)
val isStoppingPoint = entityTags.any { it.isStoppingPoint == true }
```

### 2. CustomTag 확인
```kotlin
val customTags = customTagRepository.findByTargetId(address)
val cexTag = customTags.find { it.category == "CEX" }
val mixerTag = customTags.find { it.category == "MIXER" }
```

### 3. 우선순위
1. CustomTag (사용자 정의 또는 Lambda 자동 생성)
2. EntityTag (온톨로지 기반)
3. 동적 감지 (HIGH_FREQUENCY)

## Stopping Point 저장

### PostgreSQL: trace_stopping_points
```sql
CREATE TABLE trace_stopping_points (
    id UUID PRIMARY KEY,
    task_id UUID NOT NULL,
    address VARCHAR(255) NOT NULL,
    stopping_point_type VARCHAR(50) NOT NULL,
    token_symbol VARCHAR(20),
    amount DECIMAL(78, 18),
    depth INT,
    transaction_id VARCHAR(255),
    created_at TIMESTAMP
);
```

### API 조회
```bash
GET /api/v1/sessions/{sessionId}/autotrace/{taskId}/stopping-points

Response:
{
  "stoppingPoints": [
    {
      "address": "0xbinance...",
      "type": "CEX",
      "tag": "Binance",
      "amount": "1000.5",
      "tokenSymbol": "USDT",
      "depth": 5
    }
  ]
}
```

## 예외 케이스

### WETH Wrapping은 Stopping이 아님
```kotlin
if (action.type == "WETH_WRAP") {
    // Stopping이 아닌 계속 추적
    continueTracking()
}
```

### DEX Swap은 Token 전환
```kotlin
if (txGroup.type == "DEX_SWAP") {
    // 기존 token 추적 종료
    // 새로운 token 추적 시작
    switchTokenTracking(from = inputToken, to = outputToken)
}
```

## 사용자 커스터마이징

### stop_pattern 파라미터
```json
{
  "stop_pattern": {
    "include_cex": true,
    "include_mixer": true,
    "include_high_frequency": true,
    "exclude_liquidity_pools": false,
    "custom_addresses": [
      "0xCustomStoppingAddress..."
    ]
  }
}
```

## 코드 위치

**Stopping Point 판별:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/service/StoppingPointDetector.kt`

**저장:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/repository/TraceStoppingPointRepository.kt`

## 다음 단계

- Stopping Point가 전체 실행 흐름에서 어떻게 적용되는지 → [Execution Flow](./execution-flow.md)
- FIFO 전략에서 Stopping Point 처리 방식 → [FIFO Strategy](./fifo-strategy.md)
- EntityTag/CustomTag 시스템 아키텍처 → [Tag System](../tag/architecture.md)
- StoppingPoint 용어 정의 및 네이밍 규칙 → [Domain Naming Convention](../../domain/naming-convention.md)
