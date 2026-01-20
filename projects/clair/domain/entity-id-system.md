---
title: Entity ID System
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
  - "domain/ontology"
---
# Entity ID System

Clair 시스템에서 사용하는 블록체인 엔티티 식별 체계입니다.

## TL;DR

- **Entity ID 형식**: `https://clairx.ai/{EntityType}/{network}/{identifier}/{traceIndex}/{logIndex}`
- **체인별 패턴**: **EVM**, **Bitcoin**, **Tron** 각각 다른 형식 사용
- **SubIndex 규칙**: **Native 토큰**은 `traceIndex ≠ -1`, **ERC-20**은 `logIndex ≠ -1`
- **Bitcoin UTXO**: 가상 **BlockchainTransferAction** 생성으로 EVM과 추상화 통일

---

## 개요

모든 블록체인 엔티티는 고유한 URI 형식의 ID를 가집니다:
```
https://clairx.ai/{EntityType}/{network}/{identifier}/{traceIndex}/{logIndex}
```

체인별로 약간씩 다른 형식을 사용합니다.

### ⚠️ 핵심 원칙

**`entity_id`는 모든 연결의 기준점입니다.**

- **ES `_id` = `entity_id`**: 항상 동일해야 함 (URL 형식)
- **관계 참조**: `value_uri`는 다른 엔티티의 `entity_id`를 참조
- **쿼리 바인딩**: SPARQL 쿼리 결과는 `entity_id` 기준으로 바인딩

📖 **상세 설명**: [Ontology Model](./ontology-model.md)

## EVM 체인 (Ethereum, Polygon, Arbitrum 등)

### 기본 형식
```
https://clairx.ai/{EntityType}/{network}/{identifier}/{traceIndex}/{logIndex}
```

### 예시

**TransferAction (Native ETH):**
```
https://clairx.ai/BlockchainTransferAction/evm.1/0x71a7941a3e054e1d429e8c7ed16f10ebe19baeafe3a4e58afb894c09881dfec3/0/-1
```
- EntityType: `BlockchainTransferAction`
- network: `evm.1` (Ethereum Mainnet)
- identifier: 트랜잭션 해시
- traceIndex: `0` (CallTrace)
- logIndex: `-1` (EventLog 아님)

**TransferAction (ERC-20 토큰):**
```
https://clairx.ai/BlockchainTransferAction/evm.1/0x71a7941a3e054e1d429e8c7ed16f10ebe19baeafe3a4e58afb894c09881dfec3/-1/42
```
- traceIndex: `-1` (CallTrace 아님)
- logIndex: `42` (EventLog)

## Tron 체인

### 특수 형식
Tron은 토큰 정보를 Entity ID에 포함합니다:
```
https://clairx.ai/{EntityType}/{network}/{tokenIdentifier}/{txHash}/{traceIndex}/{logIndex}
```

### 예시

**USDT 전송 (TRC-20):**
```
https://clairx.ai/BlockchainTransferAction/evm.728126428/USDT/410cab9c46602ebf609ae91a4bb3ff54c0bf9d36dff65dff4a680006e10fe66a/0/-1
```
- network: `evm.728126428` (Tron Mainnet)
- tokenIdentifier: `USDT`
- txHash: 트랜잭션 해시
- traceIndex: `0`
- logIndex: `-1`

**이유**: Tron은 동일 트랜잭션에서 여러 토큰 전송이 가능하므로 Entity ID에 토큰 정보를 포함해야 유일성 보장

## Bitcoin 체인 (UTXO 모델)

Bitcoin은 UTXO 모델의 특성상 여러 Entity ID 형식을 사용합니다.

### 1. UTXOMoveAction (원본 UTXO 트랜잭션)
```
https://clairx.ai/UTXOMoveAction/.bitcoin/{blockNumber}/{transactionIndex}
```

**예시:**
```
https://clairx.ai/UTXOMoveAction/.bitcoin/885628/1
```
- blockNumber: `885628`
- transactionIndex: `1` (블록 내 트랜잭션 순서)

### 2. AccountAssetMovementInTransaction (계정별 자산 이동)
```
https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/{blockNumber}/{txIndex}/{address}/-1/-1/-1
```

**예시:**
```
https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/885628/187/bc1q47md65fscxttvcnk20ts46qfdnt0gkkkqrq4n9/-1/-1/-1
```
- blockNumber: `885628`
- txIndex: `187`
- address: Bitcoin 주소 (P2PKH/P2SH/Bech32/Taproot)
- 마지막 3개 필드: `-1/-1/-1` (고정)

### 3. BlockchainTransferAction (가상 엔티티)

**목적**: Bitcoin UTXO 모델을 EVM과 동일한 TransferAction 형식으로 추상화

**형식:**
```
https://clairx.ai/BlockchainTransferAction/.bitcoin/{txHash}/{senderAddress}/{recipientAddress}/{sequence}
```

**예시:**
```
https://clairx.ai/BlockchainTransferAction/.bitcoin/410cab9c46602ebf609ae91a4bb3ff54c0bf9d36dff65dff4a680006e10fe66a/bc1qsender.../bc1qrecipient.../0
```

**구성 요소:**
- `txHash`: Bitcoin 트랜잭션 해시 (64자 16진수)
- `senderAddress`: 송신자 Bitcoin 주소
- `recipientAddress`: 수신자 Bitcoin 주소
- `sequence`: 확정적 순서 번호 (0부터 시작, N-to-M 트랜잭션 구분용)

**가상 BlockchainTransferAction의 목적:**
1. Bitcoin UTXO 모델을 EVM과 동일한 형식으로 추상화
2. Cross-chain AutoTrace에서 일관된 데이터 형식 제공
3. Graph API와 AutoTrace 간 일관성 확보
4. N-to-M 트랜잭션의 특정 sender→recipient 경로 식별

**생성 시점:**
- AutoTrace 실행 시 (`BitcoinVirtualEntityFactory`)
- Graph API 호출 시 (`BitcoinTripleFactory`)

**주의**: 이 엔티티는 Elasticsearch에 저장되지 않고, 런타임에 생성됩니다.

## Network ID 체계

### EVM 체인
```
evm.{chainId}
```

**예시:**
- `evm.1`: Ethereum Mainnet
- `evm.137`: Polygon Mainnet
- `evm.42161`: Arbitrum One
- `evm.10`: Optimism
- `evm.728126428`: Tron Mainnet

### Bitcoin
```
.bitcoin
```
- ChainId 없이 `.bitcoin`만 사용

### Bridged Networks (특수 케이스)
```
bridged.{protocol}.{bridgeChainId}
```

**예시:**
- `bridged.allbridge.evm.137`: Allbridge를 통한 Polygon 브리지
- `.unknown/.unknown`: 알 수 없는 소스 체인
- `.solana/{address}`: Cross-ecosystem 브리지 (Solana 등)

## SubIndex 판별

### traceIndex ≠ -1, logIndex = -1
- **CallTrace 기반 이벤트**
- Native token 전송
- 스마트 컨트랙트 내부 호출
- Tron TRX 전송

### traceIndex = -1, logIndex ≠ -1
- **EventLog 기반 이벤트**
- ERC-20/TRC-20 토큰 전송
- 스마트 컨트랙트 이벤트 로그
- Tron TRC-20 전송

## Entity ID 추출 유틸리티

코드에서 Entity ID를 파싱할 때는 `EntityIdUtils`를 사용:

```kotlin
// 주소 추출
val address = EntityIdUtils.extractAddress(entityId)

// 트랜잭션 해시 추출
val txHash = EntityIdUtils.extractTransactionId(entityId)

// Network 추출
val network = EntityIdUtils.extractNetwork(entityId)
```

---

## 다음 단계

- 도메인 용어 정의가 필요하다면 → [Naming Convention](./naming-convention.md)
- 온톨로지 모델 전체 구조를 파악하려면 → [Ontology Model](./ontology-model.md)
- Bitcoin 실제 데이터 예시를 보려면 → [Bitcoin UTXO Indexes Examples](../storage/elasticsearch/indexes-dataset-examples/bitcoin-utxo-indexes-dataset-examples.md)
- Ethereum 실제 데이터 예시를 보려면 → [Ethereum Indexes Examples](../storage/elasticsearch/indexes-dataset-examples/ethereum-indexes-dataset-examples.md)
- Tron 실제 데이터 예시를 보려면 → [Tron Indexes Examples](../storage/elasticsearch/indexes-dataset-examples/tron-indexes-dataset-examples.md)
