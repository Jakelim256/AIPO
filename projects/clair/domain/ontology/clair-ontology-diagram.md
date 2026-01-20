---
title: CLAIR Ontology Diagram (전체 조망)
akb_type: node
status: active
tags:
  - "type/diagram"
  - "domain/ontology"
  - "format/mermaid"
triggers:
  - "온톨로지 다이어그램"
  - "전체 구조"
  - "클래스 다이어그램"
  - "Entity Hierarchy"
related:
  - "ontology.md"
  - "framl-schema-vocabulary.md"
  - "ontology-design-philosophy.md"
source: "clair-ontology/ontology/clair/clair-v1.mermaid (원본)"
---

# CLAIR Ontology Diagram (전체 조망)

CLAIR 온톨로지의 전체 구조를 시각적으로 조망하는 다이어그램

## TL;DR

- **목적**: 온톨로지 전체 구조를 한눈에 파악
- **구성**: 3개 도메인 (Entity & Identity, Action & Flow, Risk Intelligence)
- **형식**: Mermaid Class Diagram
- **원본**: `clair-ontology` 레포의 `clair-v1.mermaid` 기반 최신화

---

## 1. 전체 도메인 구조

```mermaid
flowchart TB
    subgraph D1["Domain 1: Entity & Identity"]
        BA[BlockchainAccount]
        SU[ServiceUser]
        ORG[Organization]
        PER[Person/UBO]
        PL[Place]
    end

    subgraph D2["Domain 2: Action & Flow"]
        TA[TransferAction]
        TRA[TradeAction]
        BRA[BridgeAction]
        MIX[MixingAction]
    end

    subgraph D3["Domain 3: Risk Intelligence"]
        ET[EntityTag]
    end

    BA -->|hasOwner| SU
    SU -->|homeLocation| PL
    ORG -->|location| PL
    ORG -->|hasUBO| PER

    TA -->|sender/recipient| BA
    TRA -->|sender/recipient| BA
    BRA -->|sender/recipient| BA

    ET -->|tags| BA
    ET -->|tags| ORG
```

---

## 2. 클래스 계층 구조 (상세)

```mermaid
classDiagram
    direction TB

    %% ========================================
    %% Schema.org Base Classes (재사용)
    %% ========================================
    class Thing {
        <<schema.org>>
    }
    class Action {
        <<schema.org>>
    }
    class Organization {
        <<schema.org>>
        name: Text
        identifier: Text
        location: Place
    }
    class Person {
        <<schema.org>>
        name: Text
        nationality: Text
    }
    class Place {
        <<schema.org>>
        name: Text
        address: Text
        geo: GeoCoordinates
    }

    %% ========================================
    %% Domain 1: Entity & Identity
    %% ========================================
    class BlockchainAccount {
        accountAddress: Address
        network: Network
        accountType: EOA|CA
        balance: BigInteger
    }
    class ServiceUser {
        <<KYC>>
        userId: Text
        name: Text
        kycStatus: Text
        homeLocation: Place
    }
    class CexService {
        name: Text
        operator: Organization
        supportedNetworks: Network[]
    }
    class Ownership {
        <<UBO Tracking>>
        owner: Person
        owned: Organization
        percentage: Decimal
    }

    %% ========================================
    %% Domain 2: Action & Flow
    %% ========================================
    class BlockchainAction {
        <<abstract>>
        transactionHash: Hash
        blockNumber: Integer
        blockTimestamp: DateTime
        network: Network
    }
    class TransferAction {
        sender: BlockchainAccount
        recipient: BlockchainAccount
        amount: BigInteger
        token: DigitalAsset
    }
    class TradeAction {
        sender: BlockchainAccount
        recipient: BlockchainAccount
        sentAmount: BigInteger
        receivedAmount: BigInteger
        exchangeService: DEX
    }
    class BridgeDepositAction {
        sender: BlockchainAccount
        bridgeService: BridgeService
        sourceNetwork: Network
        targetNetwork: Network
    }
    class BridgeWithdrawAction {
        recipient: BlockchainAccount
        bridgeService: BridgeService
        sourceNetwork: Network
        targetNetwork: Network
    }
    class UTXOMoveAction {
        <<Bitcoin>>
        inputs: UTXORecord[]
        outputs: UTXORecord[]
    }

    %% ========================================
    %% Domain 3: Risk Intelligence
    %% ========================================
    class EntityTag {
        taggedEntity: URI
        tagName: Text
        tagCategory: CEX|DEX|MIXER|BRIDGE|SCAM
        confidence: Decimal
        source: Text
    }

    %% ========================================
    %% Digital Assets
    %% ========================================
    class DigitalAsset {
        <<abstract>>
        symbol: Text
        decimals: Integer
    }
    class NativeToken {
        network: Network
    }
    class FungibleToken {
        contractAddress: Address
        totalSupply: BigInteger
    }

    %% ========================================
    %% Services
    %% ========================================
    class BlockchainService {
        <<abstract>>
        name: Text
    }
    class ExchangeService {
        <<abstract>>
    }
    class BridgeService {
        supportedNetworks: Network[]
    }
    class MixerService {
        anonymitySet: Integer
    }

    %% ========================================
    %% Inheritance Relationships
    %% ========================================
    Thing <|-- Organization
    Thing <|-- Person
    Thing <|-- Place
    Thing <|-- BlockchainAccount
    Thing <|-- ServiceUser
    Thing <|-- DigitalAsset
    Thing <|-- BlockchainService

    Action <|-- BlockchainAction
    BlockchainAction <|-- TransferAction
    BlockchainAction <|-- TradeAction
    BlockchainAction <|-- BridgeDepositAction
    BlockchainAction <|-- BridgeWithdrawAction
    BlockchainAction <|-- UTXOMoveAction

    DigitalAsset <|-- NativeToken
    DigitalAsset <|-- FungibleToken

    BlockchainService <|-- ExchangeService
    BlockchainService <|-- BridgeService
    BlockchainService <|-- MixerService
    BlockchainService <|-- CexService

    %% ========================================
    %% Key Relationships (Associations)
    %% ========================================
    BlockchainAccount "1" --> "0..1" ServiceUser : hasOwner
    ServiceUser "1" --> "0..1" Place : homeLocation
    Organization "1" --> "0..1" Place : location
    Ownership "*" --> "1" Person : owner
    Ownership "*" --> "1" Organization : owned

    TransferAction "*" --> "1" BlockchainAccount : sender
    TransferAction "*" --> "1" BlockchainAccount : recipient
    TransferAction "*" --> "1" DigitalAsset : token

    EntityTag "*" --> "1" BlockchainAccount : tags
    EntityTag "*" --> "0..1" Organization : tags
```

---

## 3. 네트워크별 Entity 구현

```mermaid
classDiagram
    direction LR

    class BlockchainAccount {
        <<abstract>>
    }
    class EthereumAccount {
        network: ethereum_mainnet
    }
    class TronAccount {
        network: tron_mainnet
    }
    class BitcoinAddress {
        network: bitcoin_mainnet
        scriptType: P2PKH|P2SH|P2WPKH
    }
    class SolanaAccount {
        network: solana_mainnet
    }

    class TransferAction {
        <<abstract>>
    }
    class EthTransferAction {
        gasUsed: Integer
        gasPrice: BigInteger
    }
    class TronTransferAction {
        energyUsed: Integer
        bandwidthUsed: Integer
    }
    class UTXOMoveAction {
        inputs: UTXORecord[]
        outputs: UTXORecord[]
        fee: BigInteger
    }

    BlockchainAccount <|-- EthereumAccount
    BlockchainAccount <|-- TronAccount
    BlockchainAccount <|-- BitcoinAddress
    BlockchainAccount <|-- SolanaAccount

    TransferAction <|-- EthTransferAction
    TransferAction <|-- TronTransferAction
    TransferAction <|-- UTXOMoveAction
```

---

## 4. Multi-hop 관계 예시

```mermaid
flowchart LR
    subgraph Onchain["온체인"]
        A1[0xABC...]
        A2[0xDEF...]
        A3[0x123...]
    end

    subgraph Offchain["오프체인"]
        U1[홍길동<br/>KYC User]
        O1[ABC Corp<br/>법인]
        P1[서울시 강남구<br/>Place]
        UBO[김철수<br/>UBO 51%]
    end

    subgraph Risk["위험 정보"]
        T1[CEX: Binance]
        T2[MIXER: Tornado]
    end

    A1 -->|1-hop: Transfer| A2
    A2 -->|2-hop: Transfer| A3

    A1 -.->|hasOwner| U1
    U1 -.->|worksFor| O1
    U1 -.->|homeLocation| P1
    O1 -.->|location| P1
    O1 -.->|hasUBO| UBO

    A2 -.->|tagged| T1
    A3 -.->|tagged| T2

    style T2 fill:#ff6b6b
    style A3 fill:#ffcccc
```

**Multi-hop 쿼리 예시**:
- **1-hop**: `0xABC → Transfer → 0xDEF`
- **2-hop**: `0xABC → Transfer → 0xDEF → Transfer → 0x123`
- **Cross-domain**: `0xABC → hasOwner → 홍길동 → worksFor → ABC Corp → hasUBO → 김철수`

---

## 5. ES 인덱스 매핑

| Entity Type | ES Index Pattern | 주요 Predicate |
|-------------|------------------|----------------|
| BlockchainAccount | `{network}_blockchain_account` | accountAddress, accountType, balance |
| TransferAction | `{network}_blockchain_transfer_action_{period}` | sender, recipient, amount |
| TradeAction | `{network}_blockchain_trade_action_{period}` | exchangeService, receivedAmount |
| BridgeAction | `{network}_blockchain_bridge_*_action_{period}` | bridgeService, targetNetwork |
| EntityTag | `dataservice_entity_tag_{YYYYMM}` | tagName, tagCategory, confidence |
| Organization | `dataservice_kyb_korea_organization_{YYYYMM}` | name, registrationNumber |
| ServiceUser | `dataservice_kyc_identity_{YYYYMM}` | userId, kycStatus |
| Place | `dataservice_kyc_place_{YYYYMM}` | address, geo |

---

## 변경 이력

| 날짜 | 변경 내용 |
|------|----------|
| 2026-01-13 | AKB로 이관, 3개 도메인 구조로 재구성 |
| 2025-01-05 | 원본 `clair-v1.mermaid` 생성 |

---

## Related Documentation

- 📖 [Ontology Hub](./ontology.md) - 온톨로지 전체 개요
- 📖 [FrAML Schema Vocabulary](./framl-schema-vocabulary.md) - 상세 스키마 정의
- 📖 [Ontology Design Philosophy](./ontology-design-philosophy.md) - 설계 철학
- 📖 [TTL Schema Management](./ttl-schema-management.md) - TTL 스키마 관리
