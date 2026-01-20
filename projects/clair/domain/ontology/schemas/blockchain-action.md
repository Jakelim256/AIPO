---
title: Blockchain Action Schema
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/blockchain"
  - "domain/framl"
  - "standard/rdfs"
triggers:
  - "BlockchainAction"
  - "TransferAction"
  - "TradeAction"
  - "BridgeAction"
related:
  - "../framl-schema-vocabulary.md"
  - "blockchain-entity.md"
  - "risk-intelligence.md"
  - "kyc.md"
---

# Blockchain Action Schema

블록체인 트랜잭션 및 액션 스키마 정의

> 📖 **FrAML 전체 온톨로지**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md)

## TL;DR

- **상위 클래스**: `schema:Action`
- **핵심 타입**: TransferAction, TradeAction, BridgeAction, SmartContractInteraction
- **자금 추적**: sender → recipient, sentAmount, receivedAmount
- **멀티체인**: 크로스체인 브릿지 추적 지원

⏱️ 읽기 시간: ~10분

---

## 1. 타입 계층

```
schema:Action
│
└── clair:BlockchainAction ─────────────────────────── [블록체인 액션]
    │
    ├── clair:DigitalAssetMovement ─────────────────── [자산 이동]
    │   ├── clair:BlockchainTransferAction ─────────── [단순 전송]
    │   ├── clair:BlockchainTradeAction ────────────── [스왑/거래]
    │   ├── clair:BlockchainBridgeDepositAction ────── [브릿지 예치]
    │   └── clair:BlockchainBridgeWithdrawAction ───── [브릿지 출금]
    │
    ├── clair:SmartContractInteraction ─────────────── [컨트랙트 상호작용]
    │   ├── clair:ContractSwapCallAction ───────────── [스왑 호출]
    │   ├── clair:ContractStakeAction ──────────────── [스테이킹]
    │   ├── clair:ContractVoteAction ───────────────── [거버넌스 투표]
    │   └── clair:ContractCustomCallAction ─────────── [기타 호출]
    │
    └── clair:BlockchainMessage ────────────────────── [온체인 메시지]
```

---

## 2. BlockchainAction (기본)

### 공통 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `clair:transaction` | BlockchainTransaction | 소속 트랜잭션 |
| `clair:executedBy` | SmartContract | 실행 컨트랙트 |
| `clair:logIndex` | Integer | 로그 인덱스 |
| `clair:traceIndex` | Integer | 트레이스 인덱스 |
| `clair:network` | BlockchainNetwork | 네트워크 |
| `clair:blockTimestamp` | DateTime | 블록 타임스탬프 |
| `clair:transactionId` | Text | 트랜잭션 해시 |
| `clair:fee` | DigitalMonetaryAmount | 수수료 |

---

## 3. DigitalAssetMovement (자산 이동)

### 구조

```
┌─────────────────────────────────────────────────────────────────┐
│                  clair:DigitalAssetMovement                     │
│            rdfs:subClassOf clair:BlockchainAction               │
├─────────────────────────────────────────────────────────────────┤
│  ┌──────────────────┐  ┌──────────────────┐                    │
│  │ Transfer         │  │ Trade            │                    │
│  │ (단순 전송)       │  │ (스왑/거래)       │                    │
│  │ A → B            │  │ A ↔ B (자산 교환) │                    │
│  └──────────────────┘  └──────────────────┘                    │
│  ┌──────────────────┐  ┌──────────────────┐                    │
│  │ BridgeDeposit    │  │ BridgeWithdraw   │                    │
│  │ (브릿지 예치)     │  │ (브릿지 출금)     │                    │
│  │ Chain A → Lock   │  │ Chain B → Unlock │                    │
│  └──────────────────┘  └──────────────────┘                    │
└─────────────────────────────────────────────────────────────────┘
```

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `schema:sender` | BlockchainAccount | 송신자 |
| `schema:recipient` | BlockchainAccount | 수신자 |
| `clair:sentAmount` | DigitalMonetaryAmount | 전송 금액 |
| `clair:receivedAmount` | DigitalMonetaryAmount | 수신 금액 |

### 액션 유형별 예시

| 유형 | 예시 | sender | recipient | sentAmount | receivedAmount |
|------|------|--------|-----------|------------|----------------|
| **Transfer** | ETH 전송 | `0xAAA` | `0xBBB` | 1 ETH | - |
| **Trade** | USDT→ETH 스왑 | `0xAAA` | `0xAAA` | 1000 USDT | 0.3 ETH |
| **BridgeDeposit** | Wormhole 예치 | `0xAAA` | Bridge | 100 USDT | - |
| **BridgeWithdraw** | Wormhole 출금 | Bridge | `0xAAA` | - | 100 USDT |

### TTL 예시 (TransferAction)

```turtle
action:ethereum:0x123:0 a clair:BlockchainTransferAction ;
    clair:transactionId "0x123..." ;
    clair:network net:ethereum ;
    clair:blockTimestamp "2024-01-01T12:00:00Z"^^xsd:dateTime ;
    schema:sender ba:ethereum:0xAAA ;
    schema:recipient ba:ethereum:0xBBB ;
    clair:sentAmount [
        a clair:DigitalMonetaryAmount ;
        schema:value 1000000000000000000 ;  # 1 ETH in wei
        clair:asset token:eth
    ] .
```

### TTL 예시 (TradeAction)

```turtle
action:ethereum:0x456:0 a clair:BlockchainTradeAction ;
    clair:transactionId "0x456..." ;
    clair:executedBy contract:uniswap-v3-router ;
    schema:sender ba:ethereum:0xAAA ;
    schema:recipient ba:ethereum:0xAAA ;
    clair:sentAmount [
        schema:value 1000000000 ;  # 1000 USDT
        clair:asset token:usdt
    ] ;
    clair:receivedAmount [
        schema:value 300000000000000000 ;  # 0.3 ETH
        clair:asset token:eth
    ] .
```

---

## 4. SmartContractInteraction (컨트랙트 상호작용)

### 액션 유형별 예시

| 유형 | 프로토콜 | 함수 예시 | 설명 |
|------|----------|----------|------|
| **ContractSwapCall** | Uniswap | `exactInput()` | DEX 토큰 스왑 |
| **ContractStake** | Lido | `stake()` | 토큰 스테이킹 |
| **ContractVote** | Compound | `castVote()` | 거버넌스 투표 |
| **ContractCustomCall** | 기타 | 다양 | 분류 외 호출 |

---

## 5. BlockchainMessage (온체인 메시지)

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `clair:messageContent` | Text | 메시지 내용 |
| `clair:messageType` | Text | 메시지 유형 |

### 예시 데이터

| 네트워크 | 유형 | 예시 |
|----------|------|------|
| Bitcoin | OP_RETURN | "Hello World" |
| Solana | Memo | "Transfer to Alice" |
| XRP | Destination Tag | "12345" |

---

## Related Documentation

- 📖 [FrAML 온톨로지 전체](../framl-schema-vocabulary.md) - 전체 도메인 개요
- 📖 [Blockchain Entity](blockchain-entity.md) - BlockchainAccount, Network
- 📖 [Risk Intelligence](risk-intelligence.md) - 위험도 태그
- 📖 [KYC Schema](kyc.md) - 자금 추적과 KYC 연결

---

*마지막 업데이트: 2026-01-17*
