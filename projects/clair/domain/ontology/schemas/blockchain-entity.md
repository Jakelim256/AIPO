---
title: Blockchain Entity Schema
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/blockchain"
  - "domain/framl"
  - "standard/rdfs"
triggers:
  - "BlockchainAccount"
  - "BlockchainNetwork"
  - "DigitalAsset"
  - "SmartContract"
related:
  - "../framl-schema-vocabulary.md"
  - "blockchain-action.md"
  - "kyc.md"
  - "risk-intelligence.md"
---

# Blockchain Entity Schema

블록체인 엔티티 (계정, 네트워크, 자산, 서비스) 스키마 정의

> 📖 **FrAML 전체 온톨로지**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md)

## TL;DR

- **핵심 타입**: BlockchainAccount, BlockchainNetwork, DigitalAsset, BlockchainService
- **상위 클래스**: `clair:BlockchainProduct` (schema:Service 확장)
- **KYC 연결**: allocatedTo/controlledBy → Person
- **멀티체인**: Ethereum, Bitcoin, Tron, Solana 등 지원

⏱️ 읽기 시간: ~15분

---

## 1. 타입 계층

```
schema:Service
│
└── clair:BlockchainProduct ────────────────────────── [블록체인 제품]
    │
    ├── clair:BlockchainAccount ────────────────────── [계정/지갑]
    │   └── accountType: EOA | CA (Enumeration)
    │
    ├── clair:BlockchainNetwork ────────────────────── [네트워크]
    │   └── (ethereum, bitcoin, tron, solana...)
    │
    ├── clair:DigitalAsset ─────────────────────────── [디지털 자산]
    │   ├── clair:NativeToken (ETH, BTC, SOL...)
    │   └── clair:FungibleToken (ERC-20, TRC-20...)
    │
    └── clair:BlockchainService ────────────────────── [서비스]
        ├── clair:BlockchainExchangeService ────────── [거래소]
        │   └── clair:CexService (Binance, Upbit...)
        └── clair:BlockchainProtocol ───────────────── [프로토콜]
            ├── clair:BridgeProtocol (CCTP, Wormhole)
            └── clair:DexProtocol (Uniswap, PancakeSwap)

schema:CreativeWork
│
└── clair:SmartContract ────────────────────────────── [스마트 컨트랙트]
    └── clair:BlockchainProtocolDeployment ─────────── [프로토콜 배포]

schema:MonetaryAmount
│
└── clair:DigitalMonetaryAmount ────────────────────── [디지털 금액]
```

---

## 2. BlockchainAccount (블록체인 계정)

### 정의

```turtle
clair:BlockchainAccount a rdfs:Class ;
    rdfs:label "Blockchain Account" ;
    rdfs:comment "An account or wallet that can hold digital assets and perform blockchain actions." ;
    rdfs:subClassOf clair:BlockchainProduct .

# AccountType (Enumeration)
clair:AccountType rdfs:subClassOf schema:Enumeration .
clair:EOA a clair:AccountType ;
    rdfs:label "Externally Owned Account (EOA)" .
clair:CA a clair:AccountType ;
    rdfs:label "Contract Account (CA)" .
```

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `clair:accountAddress` | Text | 블록체인 주소 (0x...) |
| `clair:alternativeAddress` | Text | 대체 주소 (Tron, Solana 등) |
| `clair:accountType` | AccountType | EOA / CA |
| `clair:network` | BlockchainNetwork | 네트워크 |
| `clair:tagName` | Text[] | 태그 이름 (배열) |
| `clair:entityTag` | EntityTag | 상세 태그 정보 |

### KYC 연결 관계

| 속성 | 대상 | 설명 |
|------|------|------|
| `clair:allocatedTo` | Person | Custodial 할당 (서비스가 PK 보관) |
| `clair:controlledBy` | Person | Non-custodial 제어 (사용자가 PK 보관) |
| `clair:issuedBy` | BlockchainService | 서비스가 생성 |
| `clair:registeredAt` | BlockchainService | 서비스에 등록 |

### 예시 데이터

| 속성 | Ethereum | Bitcoin | Tron |
|------|----------|---------|------|
| **accountAddress** | `0xABC...DEF` | `bc1q...xyz` | `TYDz...abc` |
| **accountType** | `clair:EOA` | `clair:EOA` | `clair:EOA` |
| **network** | `clair:ethereum` | `clair:bitcoin` | `clair:tron` |
| **tagName** | `["Exchange"]` | `["Mixer"]` | `["DeFi"]` |

---

## 3. BlockchainNetwork (블록체인 네트워크)

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `schema:name` | Text | 네트워크 이름 |
| `clair:nativeToken` | NativeToken | 기본 토큰 (ETH, BTC) |
| `clair:chainType` | Text | 플랫폼 유형 (evm, cosmos, solana) |
| `clair:chainIdentifier` | Text | 체인 ID |
| `clair:isKnownNetwork` | Boolean | 인식된 네트워크 여부 |

### 예시 데이터

| 속성 | Ethereum | Bitcoin | Solana |
|------|----------|---------|--------|
| **name** | "Ethereum" | "Bitcoin" | "Solana" |
| **chainType** | "evm" | "utxo" | "solana" |
| **chainIdentifier** | "1" | "btc" | "solana" |
| **nativeToken** | ETH | BTC | SOL |

---

## 4. DigitalAsset (디지털 자산)

### 계층 구조

```
clair:DigitalAsset
├── clair:NativeToken   # 네트워크 기본 토큰 (ETH, BTC, SOL)
└── clair:FungibleToken # 스마트 컨트랙트 토큰 (ERC-20, TRC-20)
```

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `schema:name` | Text | 자산 이름 |
| `clair:symbol` | Text | 심볼 (ETH, USDT) |
| `clair:decimals` | Integer | 소수점 자릿수 |
| `clair:totalSupply` | BigInteger | 총 공급량 |
| `clair:tokenStandard` | Text | 토큰 표준 (ERC-20) |

### 예시 데이터

| 속성 | ETH (Native) | USDT (Fungible) |
|------|--------------|-----------------|
| **name** | "Ether" | "Tether USD" |
| **symbol** | "ETH" | "USDT" |
| **decimals** | 18 | 6 |
| **tokenStandard** | - | "ERC-20" |

---

## 5. BlockchainService (블록체인 서비스)

### 서비스 유형

| 유형 | 예시 | 설명 |
|------|------|------|
| **CexService** | Binance, Upbit, Coinbase | 중앙화 거래소 |
| **BridgeProtocol** | CCTP, Wormhole, Stargate | 크로스체인 브릿지 |
| **DexProtocol** | Uniswap, PancakeSwap, Curve | 탈중앙화 거래소 |

---

## 6. SmartContract (스마트 컨트랙트)

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `schema:publisher` | BlockchainAccount | 배포자 주소 |
| `clair:contractAccount` | BlockchainAccount | 컨트랙트 주소 |
| `clair:network` | BlockchainNetwork | 배포된 네트워크 |
| `clair:blockNumberCreated` | Integer | 생성 블록 번호 |
| `clair:transactionIdCreated` | Text | 생성 트랜잭션 해시 |
| `clair:implements` | BlockchainProtocol | 구현 프로토콜 |

---

## 7. DigitalMonetaryAmount (디지털 금액)

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `schema:value` | Number | 금액 |
| `clair:asset` | DigitalAsset | 디지털 자산 |
| `clair:fiatEquivalent` | MonetaryAmount | 법정화폐 환산 |
| `clair:quotedAt` | DateTime | 환산 시점 |
| `clair:priceSource` | Text | 가격 출처 |

---

## Related Documentation

- 📖 [FrAML 온톨로지 전체](../framl-schema-vocabulary.md) - 전체 도메인 개요
- 📖 [Blockchain Action](blockchain-action.md) - 블록체인 트랜잭션 액션
- 📖 [KYC Schema](kyc.md) - Person-Account 연결
- 📖 [Risk Intelligence](risk-intelligence.md) - EntityTag, 위험도

---

*마지막 업데이트: 2026-01-17*
