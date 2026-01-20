---
title: AutoTrace 패턴 감지
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# AutoTrace 패턴 감지

AutoTrace에서 트랜잭션 패턴을 감지하고 분류하는 로직을 설명합니다.

## TL;DR

- **FundMovement 타입 분류**: 트랜잭션을 분석하여 **SWAP_IN/OUT**, **BRIDGE_IN/OUT** 등으로 결정
- **IN/OUT 구분**: 자금 흐름 추적을 위해 "**들어온 자금**"과 "**나간 자금**"을 명확히 분리
- **잔액 처리**: **IN**은 잔액 차감, **OUT**은 새로운 추적 대상으로 큐에 추가

---

## FundMovement 타입 (핵심)

패턴 감지의 최종 목표는 각 TransferAction을 **FundMovement 타입**으로 분류하는 것입니다.

### 전체 타입 목록

| 타입 | 설명 | 잔액 처리 |
|------|------|----------|
| **TRANSFER** | 일반 전송 | 잔액 차감, 수신자로 추적 계속 |
| **SWAP_IN** | 사용자 → DEX로 토큰 전송 | 잔액 차감 |
| **SWAP_OUT** | DEX → 수신자로 토큰 전송 | 새 토큰으로 잔액 추가 |
| **SWAP_INTERMEDIATE** | DEX 내부 전송 (Router ↔ Pool) | 무시 |
| **BRIDGE_IN** | Bridge → 수신자 (Target Chain에서 생성) | 새 체인에서 추적 시작 |
| **BRIDGE_OUT** | 사용자 → Bridge (Source Chain에서 소멸) | 잔액 차감, Cross-chain 추적 |
| **BRIDGE_INTERMEDIATE** | Bridge 관련 동일 TX 내 Transfer | 무시 |
| **WRAP** | Native → Wrapped (ETH → WETH) | 토큰 변환 |
| **UNWRAP** | Wrapped → Native (WETH → ETH) | 토큰 변환 |
| **BURN** | 토큰 소각 (Mixer 등) | 추적 종료 |
| **MINT** | 토큰 생성 | 새 토큰 추적 시작 |

### DEX 스왑 흐름

```
[SWAP_IN]                    [SWAP_INTERMEDIATE]           [SWAP_OUT]
User ──1000 USDT──▶ Router ──1000 USDT──▶ Pool ──0.5 ETH──▶ User
     잔액 차감              (무시)                    새 잔액 추가
```

### Bridge 흐름

```
[Source Chain - Ethereum]                      [Target Chain - Polygon]

User ──100 USDT──▶ Bridge Contract             Bridge Contract ──100 USDT──▶ User
     BRIDGE_OUT                                      BRIDGE_IN
     (잔액 차감)                                     (새 TraceTask)
          │                                              │
          └──────── Cross-chain 추적 생성 ───────────────┘
```

**Bridge 동일 TX 내 다른 Transfer:**
```
[Source Chain TX에서]
User ──100 USDT──▶ Bridge        ← BRIDGE_OUT
Router ──Fee──▶ FeeCollector     ← BRIDGE_INTERMEDIATE (무시)
```

### IN vs OUT의 의미

**IN (프로토콜로 들어감)**
- SWAP_IN: 사용자 자금 → DEX로 들어감
- BRIDGE_IN: Bridge에서 자금 → 사용자에게 들어옴 (Target Chain)

**OUT (프로토콜에서 나감)**
- SWAP_OUT: DEX에서 자금 → 사용자에게 나감
- BRIDGE_OUT: 사용자 자금 → Bridge로 나감 (Source Chain)

**INTERMEDIATE (중간 전송)**
- 프로토콜 내부 전송으로 **추적 대상 아님**
- DEX: Router ↔ Pool 간 전송
- Bridge: 동일 TX 내 수수료 전송 등

---

## 개요

AutoTrace는 트랜잭션을 분석하여 **패턴 타입**을 판별하고, 각 타입에 맞는 핸들러로 처리합니다.

### 패턴 타입 우선순위

트랜잭션 타입은 다음 우선순위로 결정됩니다:

| 우선순위 | 타입 | 설명 |
|---------|------|------|
| 0 | BITCOIN_TRANSFER | Bitcoin UTXO 트랜잭션 |
| 1 | BRIDGE | 크로스체인 브리지 |
| 2 | MIXER | 프라이버시 믹싱 서비스 |
| 3 | DEX_SWAP | DEX 토큰 교환 |
| 4 | WETH_WRAP | ETH ↔ WETH 변환 |
| 5 | SIMPLE_TRANSFER | 단순 전송 (1개 액션) |
| 6 | MULTI_TRANSFER | 다중 전송 (2-4개 액션) |
| 7 | CONTRACT_INTERACTION | 컨트랙트 상호작용 |
| 8 | COMPLEX | 복잡한 트랜잭션 (5개+ 액션) |

---

## DEX 패턴 판단

### 판별 조건 (3단계 우선순위)

| 우선순위 | 조건 | Confidence | 설명 |
|---------|------|------------|------|
| 1 | **TradeAction 존재** | 1.0 | 가장 확실한 DEX 거래 증거 |
| 2 | **DEX/DEFI 태그** | 0.9 | 주소에 DEX 관련 태그가 있음 |
| 3 | **Fiat Value 매칭** | 0.8 | 서로 다른 토큰 간 40% 이내 가치 교환 |

### 1단계: TradeAction 확인

트랜잭션 내 `TradeAction` 타입의 액션이 있으면 **즉시 DEX로 판정** (confidence=1.0)

TradeAction은 Elasticsearch 인덱싱 시점에 DEX 스왑으로 확정된 액션입니다.

### 2단계: DEX 태그 확인

주소에 다음 태그가 있으면 DEX로 판정 (confidence=0.9):
- Category: `DEX`, `DEFI`
- Name에 `swap`, `dex` 포함

태그 소스:
- CustomTag (Lambda 자동 생성 또는 사용자 정의)
- EntityTag (온톨로지 기반)

### 3단계: Fiat Value 매칭

TradeAction도 없고 DEX 태그도 없는 경우, **토큰 교환 패턴**을 분석합니다.

**조건:**
1. TransferAction이 2개 이상
2. 서로 다른 토큰 간 교환
3. 두 토큰의 USD 가치 차이가 **40% 이내**

**판별 공식:**
```
차이 = |보낸 토큰 USD 가치 - 받은 토큰 USD 가치| / 보낸 토큰 USD 가치

DEX 판정: 차이 ≤ 0.4 (40%)
```

**예시:**
- 보낸 토큰: 1000 USDT ($1000)
- 받은 토큰: 0.5 ETH ($950)
- 차이: |1000 - 950| / 1000 = 0.05 (5%) → DEX로 판정

---

## DEX 스왑 패턴 분류

DEX로 판정된 후, **스왑 흐름**을 추가 분석합니다.

### SWAP_IN / SWAP_OUT 판별 조건

**SWAP_IN 조건:**
1. sender가 **controlledAccount** (추적 대상 계정)
2. recipient가 **DEX Router/Pool** (CA)
3. sender의 accountType이 **EOA** (CA가 아님)

**SWAP_OUT 조건:**
1. sender가 **DEX Router/Pool**
2. recipient가 **EOA** 또는 **actualRecipient**
3. recipient의 accountType이 **CA가 아님**

**SWAP_INTERMEDIATE (무시):**
- sender와 recipient 모두 DEX 관련 CA
- Router ↔ Pool, Pool ↔ Pool 등 내부 전송

### 패턴 종류

| 패턴 | 설명 | 흐름 |
|------|------|------|
| BIDIRECTIONAL | 같은 사용자가 보내고 받음 | User → DEX → User |
| UNIDIRECTIONAL | 다른 계정이 받음 | User → DEX → Other |

### BIDIRECTIONAL 판별

**조건:**
1. primarySender가 토큰을 DEX로 전송 (SWAP_IN)
2. 같은 primarySender (또는 제어하는 계정)로 다른 토큰 수신 (SWAP_OUT)
3. 두 토큰의 USD 가치 차이가 **40% 이내**

**예시 (Uniswap 스왑):**
```
User (0xABC...)
    ↓ 1000 USDT (SWAP_IN)
Uniswap Router
    ↓ 0.5 ETH (SWAP_OUT)
User (0xABC...)  ← 같은 주소로 돌아옴 = BIDIRECTIONAL
```

### UNIDIRECTIONAL 판별

**조건:**
1. primarySender가 토큰을 DEX로 전송 (SWAP_IN)
2. primarySender가 아닌 **다른 주소**로 토큰 수신 (SWAP_OUT)
3. 수신자가 EOA 우선 (CA보다 EOA를 actualRecipient로 선택)

**예시 (다른 지갑으로 스왑):**
```
User A (0xABC...)
    ↓ 1000 USDT (SWAP_IN)
Uniswap Router
    ↓ 0.5 ETH (SWAP_OUT)
User B (0xDEF...)  ← 다른 주소로 전송 = UNIDIRECTIONAL
```

### Partial Tracking (부분 추적)

추적 잔액이 전송 금액보다 적으면 **비례 추적**합니다.

**예시:**
- 추적 잔액: 500 USDT
- 실제 전송: 1000 USDT
- 추적 비율: 50%
- SWAP_OUT에도 50% 비율 적용 → 0.25 ETH만 추적

### Solana 특수 처리

Solana는 Token Account 구조가 다르므로 **Owner 기반 제어 계정 집합**을 사용합니다.

**controlledAccountUris:**
- Owner 주소 + 해당 Owner가 소유한 모든 Token Account 주소

이 집합에 포함된 주소라면 같은 사용자로 간주합니다.

---

## Bridge 패턴 판단

### 판별 조건

| 우선순위 | 조건 | Confidence |
|---------|------|------------|
| 1 | **BridgeDepositAction 존재** | 1.0 |
| 2 | **BRIDGE 태그** | 0.8 |

### BRIDGE_IN / BRIDGE_OUT / BRIDGE_INTERMEDIATE 판별

**BRIDGE_OUT 조건 (Source Chain):**
1. BridgeDepositAction 또는 Bridge 태그가 있는 TX
2. sender가 **추적 대상 계정**
3. recipient가 **Bridge 컨트랙트**

**BRIDGE_IN 조건 (Target Chain):**
1. BridgeWithdrawAction 존재
2. sender가 **Bridge 컨트랙트**
3. recipient가 **사용자 EOA**

**BRIDGE_INTERMEDIATE 조건:**
1. Bridge TX 내에서 BRIDGE_OUT/IN이 아닌 Transfer
2. 수수료 전송, 내부 라우팅 등
3. **추적 대상 아님**

### Bridge 감지 시 동작

Bridge로 판정되면 **Stopping Point가 아닌 Cross-chain 추적**을 생성합니다.

1. Source Chain에서 BRIDGE_OUT으로 잔액 차감
2. BridgeDepositAction에서 targetChain, tokenSymbol, amount 추출
3. Target Chain에서 새로운 TraceTask 생성 (비동기)
4. Target Chain에서 BRIDGE_IN으로 추적 계속

---

## Mixer 패턴 판단

### 판별 조건

수신자 주소에 다음 태그가 있으면 Mixer로 판정 (confidence=1.0):
- Category: `MIXER`
- Name에 `TORNADO`, `TUMBLER`, `PRIVACY` 포함

### Mixer 감지 시 동작

1. Mixer 진입 트랜잭션까지 추적
2. Mixer에서 나가는 트랜잭션은 큐에 추가하지 않음
3. Stopping Point로 기록

📖 [Stopping Points 상세](./stopping-points.md)

---

## WETH Wrap/Unwrap 패턴

### 판별 조건

Native Token ↔ Wrapped Native Token 교환을 감지합니다.

**Wrap 패턴:**
- sender가 Native Token을 WETH 컨트랙트로 전송

**Unwrap 패턴:**
- WETH 컨트랙트가 Native Token을 sender로 전송

### 지원 네트워크

| 네트워크 | Native Token | Wrapped Token |
|---------|--------------|---------------|
| Ethereum | ETH | WETH |
| Polygon | MATIC | WMATIC |
| BSC | BNB | WBNB |
| Arbitrum | ETH | WETH |
| Optimism | ETH | WETH |
| Tron | TRX | WTRX |

### WETH Wrap은 DEX가 아님

WETH Wrap은 토큰 교환이지만 **DEX 스왑이 아닌 별도 타입**으로 처리합니다.
- 가치 변동 없음 (1 ETH = 1 WETH)
- 잔액 추적만 필요 (토큰 변환)

---

## Bitcoin Clustering

Bitcoin은 UTXO 모델이므로 **Co-spend Heuristic**을 적용합니다.

### 기본 원리

하나의 트랜잭션에 여러 입력(input)이 사용되면, 해당 주소들은 **같은 소유자**로 추정합니다.

**이유:**
- 트랜잭션 생성 시 각 UTXO에 개인키로 서명 필요
- 여러 입력 = 여러 개인키 보유 = 같은 소유자

### CoinJoin 감지 및 제외

CoinJoin은 여러 사용자가 프라이버시를 위해 트랜잭션을 섞는 기법입니다.
CoinJoin 트랜잭션은 **클러스터링에서 제외**합니다.

**CoinJoin 감지 공식:**
```
target = clamp(출력 수 / 2, 2, 5)

CoinJoin 조건:
  1. 입력 수 > 1
  2. 동일 금액 출력이 target개 이상 존재
```

| 출력 수 | target | CoinJoin 조건 |
|--------|--------|--------------|
| 2~3개 | 2 | 동일 금액 2개 이상 |
| 4~9개 | 2~4 | 동일 금액 2~4개 이상 |
| 10개+ | 5 | 동일 금액 5개 이상 |

### 휴리스틱 분류

| 조건 | 휴리스틱 | 클러스터링 |
|------|---------|-----------|
| CoinJoin 아님 | CO_SPEND | 포함 (certainty=HIGH) |
| CoinJoin 감지 | PARIPASSU | 제외 (비례배분 적용) |

📖 [Bitcoin Clustering 상세](../../blockchain/bitcoin-clustering.md)

---

## 패턴별 핸들러 매핑

| 패턴 타입 | 핸들러 | 처리 방식 |
|----------|--------|----------|
| BITCOIN_TRANSFER | BitcoinTransactionHandler | Pari Passu 비례배분 |
| BRIDGE | BridgeHandler | Cross-chain 추적 생성 |
| MIXER | - | Stopping Point 처리 |
| DEX_SWAP | DexSwapHandler | SWAP_IN/OUT 분리 처리 |
| WETH_WRAP | NormalTransactionHandler | 토큰 변환만 추적 |
| 그 외 | NormalTransactionHandler | 일반 전송 처리 |

---

## 처리 흐름 요약

```
TransactionGroup 입력
       ↓
TransactionPriorityResolver
       ↓
┌──────────────────────────────────────┐
│ Priority 0: Bitcoin? → BITCOIN       │
│ Priority 1: Bridge?  → BRIDGE        │
│ Priority 2: Mixer?   → MIXER         │
│ Priority 3: DEX?     → DEX_SWAP      │
│ Priority 4: WETH?    → WETH_WRAP     │
│ Priority 5: 기본     → SIMPLE/MULTI  │
└──────────────────────────────────────┘
       ↓
해당 Handler로 처리
       ↓
FundMovement 생성
       ↓
FundProcessor에서 잔액 처리
```

---

## 코드 위치

**패턴 감지:**
- `libs/blockchain/.../pattern/DexPatternDetector.kt` - DEX 패턴 감지
- `libs/blockchain/.../pattern/BridgePatternDetector.kt` - Bridge 패턴 감지
- `libs/blockchain/.../pattern/MixerPatternDetector.kt` - Mixer 패턴 감지
- `apps/batch/.../service/TransactionPriorityResolver.kt` - 타입 우선순위 결정

**핸들러:**
- `apps/batch/.../strategy/handler/DexSwapHandler.kt` - DEX 스왑 처리
- `apps/batch/.../strategy/handler/BridgeHandler.kt` - Bridge 처리
- `apps/batch/.../strategy/handler/BitcoinTransactionHandler.kt` - Bitcoin UTXO 처리
- `apps/batch/.../strategy/handler/NormalTransactionHandler.kt` - 일반 전송 처리

**유틸리티:**
- `apps/batch/.../utils/DexDetector.kt` - DEX 주소 감지 (하드코딩 + 태그)

---

## 다음 단계

- 패턴 감지 후 잔액이 어떻게 처리되는지 궁금하다면 → [FIFO Strategy](./fifo-strategy.md)
- 추적이 언제 중단되는지 알고 싶다면 → [Stopping Points](./stopping-points.md)
- 전체 AutoTrace 실행 흐름을 이해하고 싶다면 → [Execution Flow](./execution-flow.md)
- Bitcoin Co-spend 클러스터링 상세를 보려면 → [Bitcoin Clustering](../../blockchain/bitcoin-clustering.md)
- DEX/Bridge 태그 시스템이 궁금하다면 → [Tag System](../tag/architecture.md)
