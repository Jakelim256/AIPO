---
title: blockchain_account ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
---
# blockchain_account ― *predicates* 필드 가이드

## TL;DR

BlockchainAccount 인덱스의 predicates[] 필드 상세 가이드입니다.

- **식별**: `identifier` (고유 URI), `accountAddress` (온체인 주소), `network` (체인 ID)
- **속성**: `accountType` (EOA/CA), `entityTag.name` (레거시 - 현재 별도 인덱스)
- **특수**: 네트워크별 확장 필드 (EVM, Bitcoin, Tron 차이)

> **Scope**: 이 문서는 `{network}_blockchain_account` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **블록체인 계정**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 식별 정보

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `identifier` | keyword | 계정의 고유 URI (ClairX 온톨로지) | 파생 |
| `accountAddress` | keyword | 블록체인 상의 계정 주소 | Account address |
| `network` | URI | 체인 식별자 (예: `…/evm/1` = Ethereum Mainnet) | `chainId` |

## 2. 계정 속성

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `accountType` | keyword URI | 계정 유형: `https://clairx.ai/EOA` 또는 `https://clairx.ai/CA` | 코드 존재 여부 |
| `entityTag.name` | keyword[] | **[LEGACY]** 계정에 적용된 태그 목록 (일부 데이터에 적재되어 있으나 현재는 사용 안 함) | Lambda 태그 시스템 |

> **⚠️ 현재 구조**: Tag 데이터는 별도 `dataservice_account_tag_YYYYMM` 인덱스에서 관리합니다.
> 📖 [EntityTag 온톨로지](./entity_tag.md)

## 3. 네트워크별 특수 필드

### Tron 네트워크 전용
| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `alternativeAddress` | keyword | 16진수 변환 주소 (0x 형식) | Base58 → Hex 변환 |

> **참고**: Tron 계정에도 `entityTag.name` 필드가 포함될 수 있습니다. (일부 데이터에 적재되어 있으나 **현재는 별도 인덱스에서 관리**)

> **주소 형식 차이**
> - **Ethereum**: 0x로 시작하는 40자리 16진수 (예: `0x0bae1c083b1784d4ddff1706de68b64d28669d1c`)
> - **Tron**: T로 시작하는 Base58 형식 (예: `TEVnKquKbT738gGYTGfnkozewSJNvnQrvG`)
    >   - `alternativeAddress`에 16진수 변환값 저장 (예: `0x31a8cca2f88c5b599f2ee0d8537c0bb6f8f42059`)

---

## 4. 데이터 예시

### Ethereum Mainnet (`evm.1`)
```json
{
  "entity_id" : "https://clairx.ai/BlockchainAccount/evm.1/0x0bae1c083b1784d4ddff1706de68b64d28669d1c",
  "graph" : "https://clairx.ai/graph/ethereum/mainnet",
  "predicates" : [
    {
      "name" : "accountAddress",
      "value_keyword" : "0x0bae1c083b1784d4ddff1706de68b64d28669d1c"
    },
    {
      "name" : "accountType",
      "value_keyword" : "https://clairx.ai/EOA"
    },
    {
      "name" : "network",
      "value_uri" : "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name" : "identifier",
      "value_keyword" : "https://clairx.ai/BlockchainAccount/evm.1/0x0bae1c083b1784d4ddff1706de68b64d28669d1c"
    },
    {
      "name": "entityTag.name",
      "value_keyword": [
        "CEX",
        "Safe"
      ]
    }
  ],
  "entity_type" : "https://clairx.ai/BlockchainAccount",
  "sort_order" : "000000000000000000000000000000000000",
  "updated_at" : "2025-07-15T07:40:04.300137+00:00"
}
```

> **⚠️ LEGACY 필드**: `entityTag.name`은 일부 데이터에 적재되어 있으나 현재는 사용하지 않습니다.
> **현재 구조**: Tag 데이터는 별도 `dataservice_account_tag_YYYYMM` 인덱스에서 관리합니다.

### Tron Mainnet (`evm.728126428`)
```json
{
  "entity_id": "https://clairx.ai/BlockchainAccount/evm.728126428/TEVnKquKbT738gGYTGfnkozewSJNvnQrvG",
  "graph": "https://clairx.ai/graph/tron/mainnet",
  "predicates": [
    {
      "name": "alternativeAddress",
      "value_keyword": "0x31a8cca2f88c5b599f2ee0d8537c0bb6f8f42059"
    },
    {
      "name": "accountType",
      "value_keyword": "https://clairx.ai/EOA"
    },
    {
      "name": "accountAddress",
      "value_keyword": "TEVnKquKbT738gGYTGfnkozewSJNvnQrvG"
    },
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/BlockchainAccount/evm.728126428/TEVnKquKbT738gGYTGfnkozewSJNvnQrvG"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name": "entityTag.name",
      "value_keyword": [
        "CEX",
        "Safe"
      ]
    }
  ],
  "entity_type": "https://clairx.ai/BlockchainAccount",
  "sort_order": "000000000000000000000000000000000000",
  "updated_at": "2025-07-04T03:54:48.770735+00:00"
}
```

> **⚠️ LEGACY 필드**: `entityTag.name`은 일부 데이터에 적재되어 있으나 현재는 사용하지 않습니다.
> **현재 구조**: Tag 데이터는 별도 `dataservice_account_tag_YYYYMM` 인덱스에서 관리합니다.

---

## 5. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BlockchainAccount`)
- **entity_id**: predicate 필드의 identifier와 동일
- **graph**: ClairX 온톨로지에서 데이터를 담는 그래프
    - Ethereum: `https://clairx.ai/graph/ethereum/mainnet`
    - Tron: `https://clairx.ai/graph/tron/mainnet`
- **sort_order**: 기본값 `000000000000000000000000000000000000`
- **updated_at**: 데이터 최종 업데이트 시각

---
