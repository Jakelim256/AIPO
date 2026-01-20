---
title: fungible_token ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
related:
  - "./blockchain_transfer_action.md"
---
# fungible_token ― *predicates* 필드 가이드

## TL;DR

FungibleToken 인덱스의 predicates[] 필드 상세 가이드입니다.

- **대상**: ERC-20, TRC-10, TRC-20 등 대체 가능 토큰
- **식별**: `identifier` (IRI), `network`, `contractAccount.*`
- **메타데이터**: `name`, `symbol`, `decimals`, `tokenStandard`

> **Scope**: 이 문서는 `{network}_fungible_token` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **대체 가능 토큰**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 토큰 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `identifier` | keyword | 토큰의 고유 IRI | 파생 |
| `network` | URI | 토큰이 배포된 체인 | `chainId` |
| `contractAccount.sameAs` | URI | 토큰 컨트랙트 계정 참조 | 컨트랙트 주소 |
| `contractAccount.network` | URI | 컨트랙트 계정의 네트워크 | `chainId` |
| `contractAccount.accountAddress` | keyword | 컨트랙트 주소 | 컨트랙트 주소 |
| `contractAccount.accountType` | keyword | 계정 타입 (항상 `https://clairx.ai/CA`) | 파생 |

## 2. 토큰 메타데이터

| predicate name | 값 타입 | 의미                                      | ➡️ on-chain origin |
| -------------- | ------- |-----------------------------------------| ------------------ |
| `name` | string | 토큰 이름 (예: `Uniswap V2`)                 | `name()` call |
| `symbol` | keyword | 토큰 심볼 (예: `UNI-V2`)                     | `symbol()` call |
| `decimals` | long | 토큰 소수점 자릿수                              | `decimals()` call |
| `tokenStandard` | keyword | 토큰 표준 (예: `ERC-20`, `TRC-10`, `TRC-20`) | 네트워크별 표준 |
| `url` | URI | 토큰 웹사이트 (TRC-10 전용) | TRC-10 메타데이터 |
| `description` | string | 토큰 설명 (TRC-10 전용) | TRC-10 메타데이터 |

## 3. 토큰 생성 정보

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `publisher.sameAs` | URI | 토큰 배포자 계정 참조 | Deploy Tx `from` |
| `publisher.network` | URI | 배포자 계정의 네트워크 | `chainId` |
| `publisher.accountAddress` | keyword | 배포자 주소 | Deploy Tx `from` |
| `publisher.accountType` | keyword | 계정 타입 (보통 `https://clairx.ai/EOA`) | 파생 |
| `transactionIdCreated` | keyword | 토큰 생성 트랜잭션 해시/ID | Deploy Tx hash |
| `blockNumberCreated` | long | 토큰 생성 블록 번호 | Deploy block |
| `dateCreated` | date | 토큰 생성 시각 | Deploy timestamp |
| `totalSupply` | **bigint** | 초기 발행량 | `totalSupply()` at creation |

---

## 4. 네트워크별 토큰 표준 및 특징

### Ethereum (`evm.1`)
- **토큰 표준**: `ERC-20`
- **주요 토큰**: WETH, USDC, DAI, 각종 DeFi 토큰
- **컨트랙트 주소**: 0x로 시작하는 40자리 16진수

### Tron (`evm.728126428`)
- **토큰 표준**: `TRC-10`, `TRC-20`
- **주요 토큰**: WTRX, USDT, 각종 Tron 기반 토큰
- **컨트랙트 주소**:
    - TRC-20: T로 시작하는 Base58 주소
    - TRC-10: 숫자 ID (예: `1005047`)
- **TRC-10 특수 필드**: `url`, `description`

---

## 5. 데이터 예시

### Ethereum ERC-20 토큰
```json
{
  "entity_id": "https://clairx.ai/FungibleToken/evm.1/0xc25291353af031c2f23cf37b91611ec334a11857",
  "entity_type": "https://clairx.ai/FungibleToken",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "FungibleToken",
      "value_string": ""
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/FungibleToken/evm.1/0xc25291353af031c2f23cf37b91611ec334a11857"
    },
    {
      "name": "name",
      "value_string": "Uniswap V2"
    },
    {
      "name": "dateCreated",
      "value_date": "2025-02-08T22:50:11+00:00"
    },
    {
      "name": "blockNumberCreated",
      "value_long": 21804884
    },
    {
      "name": "decimals",
      "value_long": 18
    },
    {
      "name": "symbol",
      "value_keyword": "UNI-V2"
    },
    {
      "name": "tokenStandard",
      "value_keyword": "ERC-20"
    },
    {
      "name": "totalSupply",
      "value_bigint": {
        "v": "1000",
        "v1": 1000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "transactionIdCreated",
      "value_keyword": "0xc662a6c562c5c66f0be122bf8b7ae2ebfb7c34ee848af76e49792fd21af47ab1"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xc25291353af031c2f23cf37b91611ec334a11857"
    },
    {
      "name": "contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "contractAccount.accountAddress",
      "value_keyword": "0xc25291353af031c2f23cf37b91611ec334a11857"
    },
    {
      "name": "contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "publisher.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x26c3778cc539a9b0ff78b4925c309563070f65fe"
    },
    {
      "name": "publisher.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "publisher.accountAddress",
      "value_keyword": "0x26c3778cc539a9b0ff78b4925c309563070f65fe"
    },
    {
      "name": "publisher.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    }
  ],
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": "2025-07-17T05:56:27.619860+00:00"
}
```

### Tron TRC-10 토큰
```json
{
  "entity_id": "https://clairx.ai/FungibleToken/evm.728126428/1005047",
  "entity_type": "https://clairx.ai/FungibleToken",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    { 
      "name": "FungibleToken", 
      "value_string": ""
    },
    { 
      "name": "identifier", 
      "value_keyword": "https://clairx.ai/FungibleToken/evm.728126428/1005047"
    },
    { 
      "name": "name", 
      "value_string": "hash8net"
    },
    { 
      "name": "dateCreated", 
      "value_date": "2024-07-11T14:40:15+00:00"
    },
    { 
      "name": "blockNumberCreated", 
      "value_long": 63354602
    },
    { 
      "name": "decimals", 
      "value_long": 6
    },
    { 
      "name": "symbol", 
      "value_keyword": "HASH8NET"
    },
    { 
      "name": "tokenStandard", 
      "value_keyword": "TRC-10"
    },
    { 
      "name": "totalSupply", 
      "value_bigint": { 
        "v": "100000000001000000", 
        "v1": 27942405963072064, 
        "v2": 1, 
        "v3": 0, 
        "v4": 0, 
        "v5": 0
      }
    },
    { 
      "name": "transactionIdCreated", 
      "value_keyword": "327fa6c1890180056d4c134e6bf02e1c88a3bbbe4f9933f8ba2d551f5f3c8fce"
    },
    { 
      "name": "network", 
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    { 
      "name": "contractAccount.sameAs", 
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TJX5zRRv9Ys5sjW2EBMQ7mL8whi27bBo7h"
    },
    { 
      "name": "contractAccount.network", 
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    { 
      "name": "contractAccount.accountAddress", 
      "value_keyword": "TJX5zRRv9Ys5sjW2EBMQ7mL8whi27bBo7h"
    },
    { 
      "name": "contractAccount.accountType", 
      "value_keyword": "https://clairx.ai/CA"
    },
    { 
      "name": "publisher.sameAs", 
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TGmg4vL1Y7mdKKFpxtGfmX21b2b6DiCf9t"
    },
    { 
      "name": "publisher.network", 
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    { 
      "name": "publisher.accountAddress", 
      "value_keyword": "TGmg4vL1Y7mdKKFpxtGfmX21b2b6DiCf9t"
    },
    { 
      "name": "publisher.accountType", 
      "value_keyword": "https://clairx.ai/EOA"
    },
    { 
      "name": "url", 
      "value_uri": "hash8.net"
    },
    { 
      "name": "description", 
      "value_string": "https://hash8.net ~ Get lucky with Hash8! ~ Guess and win with our DEX!"
    }
  ],
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": ""
}
```

### Tron TRC-20 토큰
```json
{
  "entity_id": "https://clairx.ai/FungibleToken/evm.728126428/TAmTH72rRLtVPB2AyUGpz3mc3VmvnL1Pjb",
  "entity_type": "https://clairx.ai/FungibleToken",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "FungibleToken"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/FungibleToken/evm.728126428/TAmTH72rRLtVPB2AyUGpz3mc3VmvnL1Pjb"
    },
    {
      "value_string": "GigaTron",
      "name": "name"
    },
    {
      "name": "dateCreated",
      "value_date": "2024-08-21T05:16:06+00:00"
    },
    {
      "name": "blockNumberCreated",
      "value_long": 64523406
    },
    {
      "name": "decimals",
      "value_long": 18
    },
    {
      "name": "symbol",
      "value_keyword": "GIGATRON"
    },
    {
      "name": "tokenStandard",
      "value_keyword": "TRC-20"
    },
    {
      "name": "totalSupply",
      "value_bigint": {
        "v": "1000000000000000000000000000",
        "v1": 58687794234523650,
        "v2": 13877787807,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "transactionIdCreated",
      "value_keyword": "572b187a73fc93fe36c35f236db4eea9a5a1a361f0ab85c21c608d52b426f910"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "contractAccount.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TAmTH72rRLtVPB2AyUGpz3mc3VmvnL1Pjb"
    },
    {
      "name": "contractAccount.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "contractAccount.accountAddress",
      "value_keyword": "TAmTH72rRLtVPB2AyUGpz3mc3VmvnL1Pjb"
    },
    {
      "name": "contractAccount.accountType",
      "value_keyword": "https://clairx.ai/CA"
    },
    {
      "name": "publisher.sameAs",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TNchrJDcQHhnswpoSMRhYa7Dya4Xyuu5FM"
    },
    {
      "name": "publisher.network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "publisher.accountAddress",
      "value_keyword": "TNchrJDcQHhnswpoSMRhYa7Dya4Xyuu5FM"
    },
    {
      "name": "publisher.accountType",
      "value_keyword": "https://clairx.ai/EOA"
    }
  ],
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": "2025-07-17T07:42:12.472062+00:00"
}
```

---

## 6. 연결 관계

### Actions → FungibleToken
- Transfer/Trade/Bridge Action의 `sentAmount.asset.sameAs`/`receivedAmount.asset.sameAs` → FungibleToken의 `entity_id`
- Actions에는 성능 최적화를 위해 `symbol`, `decimals` 정보가 중복 저장됨

### FungibleToken → BlockchainAccount
- `contractAccount.*` → 토큰 컨트랙트 계정
- `publisher.*` → 토큰 배포자 계정

---

## 7. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/FungibleToken`)
- **entity_id**: identifier와 동일한 값
- **graph**: 네트워크별 그래프
    - Ethereum: `https://clairx.ai/graph/ethereum/mainnet`
    - Tron: `https://clairx.ai/graph/tron/mainnet`
- **sort_order**: 기본값 `000000000000000000000000000000000000`
- **updated_at**: 데이터 최종 업데이트 시각

---
