---
title: blockchain_protocol_deployment ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
---
# blockchain_protocol_deployment ― *predicates* 필드 가이드

## TL;DR

BlockchainProtocolDeployment 인덱스의 predicates[] 필드 상세 가이드입니다.

- **목적**: DEX 등 프로토콜의 네트워크별 배포 정보
- **식별**: `identifier` (IRI), `name`, `network`, `version`
- **컨트랙트**: `contractAccount` (프로토콜 컨트랙트 주소)

> **Scope**: 이 문서는 `{network}_blockchain_protocol_deployment` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **블록체인 프로토콜 배포**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 프로토콜 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `identifier` | keyword | 프로토콜 배포의 고유 IRI | 파생 |
| `name` | string | 프로토콜 이름 (예: `Uniswap`, `sunswap`, `meson`) | 프로토콜 매핑 |
| `network` | URI | 배포된 체인 식별자 | `chainId` |
| `version` | keyword | 프로토콜 버전 (예: `v3`, `None`) | 프로토콜 버전 |

> **identifier 패턴**: `https://clairx.ai/BlockchainProtocolDeployment/{network}/{protocol_name}/{contract_address}`

## 2. 컨트랙트 정보

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `contractAccount` | URI | 프로토콜 컨트랙트 계정 참조 | 컨트랙트 주소 |

## 3. 프로토콜 구현

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `implements` | URI | 구현하는 프로토콜 타입 참조 | 프로토콜 타입 매핑 |

> **implements URI 패턴**:
> - **DEX 프로토콜**: `https://clairx.ai/DexProtocol/{protocol_name}` (개념적 참조)
> - **Bridge 프로토콜**: `https://clairx.ai/BridgeProtocol/{protocol_name}` (BridgeProtocol 인덱스 참조)

---

## 4. 지원되는 프로토콜 유형 샘플

### DEX 프로토콜
- **Ethereum**: Uniswap V2, Uniswap V3
- **Tron**: Sunswap

### Bridge 프로토콜
- **Ethereum**: Connext, Celer, Symbiosis, Circle CCTP, USDT0
- **Tron**: Allbridge, Meson, USDT0

---

## 5. 데이터 예시

### DEX 프로토콜 (Uniswap)
```json
{
  "entity_id": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/uniswap/0xc48396f068c62e0192c9f2c1caa7e07bbd15dbc7",
  "entity_type": "https://clairx.ai/BlockchainProtocolDeployment",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainProtocolDeployment"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/uniswap/0xc48396f068c62e0192c9f2c1caa7e07bbd15dbc7"
    },
    {
      "value_string": "Uniswap",
      "name": "name"
    },
    {
      "name": "implements",
      "value_uri": "https://clairx.ai/DexProtocol/uniswap"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "contractAccount",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0xc48396f068c62e0192c9f2c1caa7e07bbd15dbc7"
    },
    {
      "name": "version",
      "value_keyword": "v3"
    }
  ],
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": "2025-07-17T06:17:48.001631+00:00"
}
```

### Bridge 프로토콜 (Connext)
```json
{
  "entity_id": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/connext/0x8898b472c54c31894e3b9bb83cea802a5d0e63c6",
  "entity_type": "https://clairx.ai/BlockchainProtocolDeployment",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "BlockchainProtocolDeployment",
      "value_string": ""
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainProtocolDeployment/evm.1/connext/0x8898b472c54c31894e3b9bb83cea802a5d0e63c6"
    },
    {
      "name": "name",
      "value_string": "connext"
    },
    {
      "name": "implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/connext"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "contractAccount",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x8898b472c54c31894e3b9bb83cea802a5d0e63c6"
    },
    {
      "name": "version",
      "value_keyword": "None"
    }
  ],
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": "2025-07-17T06:28:54.846737+00:00"
}
```

### Tron Bridge 프로토콜 (Meson)
```json
{
  "entity_id": "https://clairx.ai/BlockchainProtocolDeployment/evm.728126428/meson/TKWqpzNucNNBMpfaE47F8CLhA8vzfNndH4",
  "entity_type": "https://clairx.ai/BlockchainProtocolDeployment",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "value_string": "",
      "name": "BlockchainProtocolDeployment"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainProtocolDeployment/evm.728126428/meson/TKWqpzNucNNBMpfaE47F8CLhA8vzfNndH4"
    },
    {
      "value_string": "meson",
      "name": "name"
    },
    {
      "name": "implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/meson"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "contractAccount",
      "value_uri": "https://clairx.ai/BlockchainAccount/evm.728126428/TKWqpzNucNNBMpfaE47F8CLhA8vzfNndH4"
    },
    {
      "name": "version",
      "value_keyword": "None"
    }
  ],
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": "2025-07-17T07:49:30.725981+00:00"
}
```

---

## 6. 연결 관계

### Actions → ProtocolDeployment
- Trade Action의 `executedBy` → DEX ProtocolDeployment
- Bridge Action의 `executedBy` → Bridge ProtocolDeployment

### ProtocolDeployment → BridgeProtocol
- Bridge ProtocolDeployment의 `implements` → BridgeProtocol의 `identifier`

---

## 7. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BlockchainProtocolDeployment`)
- **entity_id**: identifier와 동일
- **graph**: 네트워크별 그래프
    - Ethereum: `https://clairx.ai/graph/ethereum/mainnet`
    - Tron: `https://clairx.ai/graph/tron/mainnet`
- **sort_order**: 기본값 `000000000000000000000000000000000000`
- **updated_at**: 데이터 최종 업데이트 시각

---
