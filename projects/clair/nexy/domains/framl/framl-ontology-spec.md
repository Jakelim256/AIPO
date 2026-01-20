---
title: NEXY FrAML 온톨로지 스펙
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/nexy"
  - "domain/ontology"
triggers:
  - "FrAML 온톨로지 스키마 확인할 때"
  - "BlockchainAccount Risk Tag 볼 때"
  - "Smurfing/Fan-out 패턴 predicate 확인할 때"
related:
  - "./framl-scenarios.md"
  - "../../../domain/ontology/framl-schema-vocabulary.md"
  - "../../../domain/ontology/ontology-design-philosophy.md"
---
# NEXY FrAML 온톨로지 스펙

## TL;DR

- **목적**: 블록체인 기반 FrAML(Fraud & AML) 분석을 위한 NEXY 온톨로지
- **핵심**: 기존 blockchain.json에 FrAML용 predicate 및 쿼리 가이드 추가
- **변경 파일**: `prompts/ontologies/blockchain.json`

---

## 1. 엔티티 타입 요약

| Entity Type | 설명 | FrAML 활용 |
|-------------|------|-----------|
| `BlockchainTransferAction` | EVM/Tron 토큰 전송 | Smurfing, Fan-in/out 패턴 |
| `BlockchainTradeAction` | DEX 스왑 | 자금 세탁 추적, Layering |
| `BlockchainBridgeDepositAction` | 브릿지 출금 (출발 체인) | Bridge Hopper 탐지 |
| `BlockchainBridgeWithdrawAction` | 브릿지 입금 (도착 체인) | 크로스체인 추적 |
| `BlockchainAccount` | 지갑 계정 + Risk Tag | 위험 계정 식별 |
| `UTXOMoveAction` | Bitcoin 트랜잭션 | Peeling Chain 탐지 |
| `UTXORecord` / `SpentUTXORecord` | Bitcoin UTXO | 자금 흐름 추적 |

---

## 2. FrAML 핵심 Predicate

### 2.1 BlockchainAccount Risk Tagging

```json
{
  "name": "entityTag.name",
  "description": "Risk 태그 (FrAML 분석용)",
  "value_type": "string",
  "examples": ["Sanctioned", "Mixer", "Exchange", "Scam", "DeFi", "Gambling", "HighRisk"]
}
```

```json
{
  "name": "entityTag.confidence",
  "description": "태그 신뢰도 (0.0-1.0)",
  "value_type": "double"
}
```

```json
{
  "name": "entityTag.source",
  "description": "태그 출처",
  "value_type": "string",
  "examples": ["Chainalysis", "TRM Labs", "Internal", "OFAC"]
}
```

### 2.2 Risk Tag 종류

| Tag | 설명 | 위험도 |
|-----|------|--------|
| `Sanctioned` | OFAC/UN 제재 주소 | Critical |
| `Mixer` | Tornado Cash, Wasabi 등 믹서 | High |
| `Scam` | 스캠/피싱 관련 주소 | High |
| `Gambling` | 도박 사이트 | Medium |
| `HighRisk` | 기타 고위험 | Medium |
| `Exchange` | 중앙화 거래소 | Low |
| `DeFi` | DeFi 프로토콜 | Info |

### 2.3 Transfer 관련 Predicate

| Predicate | 설명 | 활용 |
|-----------|------|------|
| `sender.accountAddress` | 송신자 주소 | Fan-out 분석 |
| `recipient.accountAddress` | 수신자 주소 | Smurfing 탐지 |
| `sentAmount.amount` | 전송 금액 | 소액 분산 탐지 |
| `blockTimestamp` | 블록 타임스탬프 | 시간차 분석 |
| `network` | 블록체인 네트워크 | 체인별 필터링 |

### 2.4 Bridge 관련 Predicate

| Predicate | 설명 | 활용 |
|-----------|------|------|
| `recipient.network` | 목적지 체인 | 크로스체인 추적 |
| `sender.network` | 출발 체인 | 브릿지 경로 분석 |
| `executedBy.name` | 브릿지 프로토콜 | circle-cctp, wormhole 등 |

---

## 3. FrAML 쿼리 패턴 가이드

### 3.1 Smurfing (구조화 입금) 탐지

**패턴**: 여러 소스 → 하나의 목적지로 소액 다수 입금

```
# 접근법
1. BlockchainTransferAction에서 recipient.accountAddress로 그룹핑
2. 동일 목적지로 들어온 sender 수 집계
3. 개별 금액이 임계값 이하인지 확인
4. 짧은 시간(blockTimestamp) 내 집중 여부 분석
```

### 3.2 Fan-out (자금 분산) 탐지

**패턴**: 하나의 소스 → 여러 목적지로 분산 출금

```
# 접근법
1. BlockchainTransferAction에서 sender.accountAddress로 그룹핑
2. 동일 송신자에서 나간 recipient 수 집계
3. Layering 의심 시 2차 홉 추적
```

### 3.3 Mixer 연관 거래 탐지

**패턴**: Mixer 태그 계정과의 입출금

```
# 접근법
1. BlockchainAccount에서 entityTag.name = 'Mixer' 필터
2. 해당 계정이 sender 또는 recipient인 TransferAction 조회
3. Mixer 이전/이후 자금 흐름 추적
```

### 3.4 Bridge Hopper 탐지

**패턴**: 크로스체인 브릿지를 통한 자금 이동

```
# 접근법
1. BridgeDepositAction (출발 체인) 조회
2. recipient.network로 목적지 체인 확인
3. BridgeWithdrawAction (도착 체인)에서 연결
4. 멀티홉 브릿지 경로 재구성
```

### 3.5 Peeling Chain 탐지 (Bitcoin)

**패턴**: UTXO 분리를 통한 자금 세탁

```
# 접근법
1. UTXOMoveAction에서 특정 트랜잭션 시작
2. 출력 UTXO 추적
3. 연속된 분리 패턴 탐지
4. 최종 목적지 식별
```

---

## 4. 네트워크 매핑

| 네트워크 | URI |
|----------|-----|
| Ethereum | `https://clairx.ai/BlockchainNetwork/evm.1` |
| Bitcoin | `https://clairx.ai/BlockchainNetwork/bitcoin.mainnet` |
| Tron | `https://clairx.ai/BlockchainNetwork/evm.728126428` |
| BSC | `https://clairx.ai/BlockchainNetwork/evm.56` |
| Polygon | `https://clairx.ai/BlockchainNetwork/evm.137` |

---

## 5. ES 인덱스 패턴

| Entity Type | Index Pattern |
|-------------|---------------|
| TransferAction | `{network}_mainnet_blockchain_transfer_action*` |
| TradeAction | `{network}_mainnet_blockchain_trade_action*` |
| BridgeDeposit | `{network}_mainnet_blockchain_bridge_deposit_action*` |
| BridgeWithdraw | `{network}_mainnet_blockchain_bridge_withdraw_action*` |
| Account | `{network}_mainnet_blockchain_account_sample` |
| UTXOMoveAction | `bitcoin_mainnet_utxo_move_action*` |

---

## 6. 금액 단위 참고

| 네트워크 | 단위 | 변환 |
|----------|------|------|
| Ethereum | wei | 1 ETH = 10^18 wei |
| Bitcoin | satoshi | 1 BTC = 10^8 satoshi |
| Tron | sun | 1 TRX = 10^6 sun |

---

## 7. 2-Track 인사이트 분류

NEXY는 FrAML 분석 결과를 2가지 Track으로 분류합니다:

| Track | 설명 | source | 활용 |
|-------|------|--------|------|
| **A** | 알려진 위험 (태그 기반) | `tag_based` | ES `entityTag.name` 태그 확인 |
| **B** | AI 패턴 탐지 | `ai_detected` | PatternDetector 행동 패턴 분석 |

**Track 분류 규칙**:
- `entityTag.name` 태그 존재 → Track A (알려진 위험)
- 태그 없음 + 패턴 탐지 → Track B (AI 탐지)

📖 **상세 문서**: [2-Track Analysis System](./2-track-analysis.md)

---

## Related Documentation

- [2-Track 분석 시스템](./2-track-analysis.md) ⭐ **NEW**
- [FrAML 시나리오 테스트](./framl-scenarios.md)
- [NEXY KG AI 아키텍처](../../architecture/overview.md)
- [디버깅 인프라](./debugging-infrastructure.md)
