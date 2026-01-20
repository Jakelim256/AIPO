---
title: native_token ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
---
# native_token ― *predicates* 필드 가이드

## TL;DR

NativeToken 인덱스의 predicates[] 필드 상세 가이드입니다.

- **대상**: ETH, TRX, BTC, MATIC 등 네트워크 기본 토큰
- **식별**: `identifier` (IRI), `network`
- **메타데이터**: `name`, `symbol`, `decimals` (프로토콜에서 정의)

> **Scope**: 이 문서는 `native_token` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **네이티브 토큰**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 토큰 식별

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `identifier` | keyword | 네이티브 토큰의 고유 IRI | 파생 |
| `network` | URI | 토큰이 속한 블록체인 네트워크 | 네트워크 식별자 |

## 2. 토큰 메타데이터

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `name` | string | 토큰 공식 이름 | 프로토콜 정의 |
| `symbol` | keyword | 토큰 심볼 | 프로토콜 정의 |
| `decimals` | long | 토큰 소수점 자릿수 | 프로토콜 정의 |

---

## 3. 지원되는 네이티브 토큰

### 주요 네트워크
- **Ethereum (`evm.1`)**: ETH (Ether)
- **Tron (`evm.728126428`)**: TRX
- 
> **참고**: 네이티브 토큰은 별도의 컨트랙트 주소가 없으며, 블록체인 프로토콜 자체에 내장되어 있습니다.

---

## 4. 데이터 예시

### Ethereum (ETH)
```json
{
  "entity_id" : "https://clairx.ai/NativeToken/evm.1",
  "graph" : "https://clairx.ai/graph/common",
  "predicates" : [
    {
      "name" : "identifier",
      "value_keyword" : "https://clairx.ai/NativeToken/evm.1"
    },
    {
      "name" : "decimals",
      "value_long" : 18
    },
    {
      "name" : "network",
      "value_uri" : "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name" : "name",
      "value_string" : "Ether"
    },
    {
      "name" : "symbol",
      "value_keyword" : "ETH"
    }
  ],
  "entity_type" : "https://clairx.ai/NativeToken",
  "sort_order" : "000000000000000000000000000000000000",
  "updated_at" : "2025-07-15T11:57:47.222305+00:00"
}
```

### Tron (TRX)
```json
{
  "entity_id" : "https://clairx.ai/NativeToken/evm.728126428",
  "graph" : "https://clairx.ai/graph/common",
  "predicates" : [
    {
      "name" : "decimals",
      "value_long" : 6
    },
    {
      "name" : "network",
      "value_uri" : "https://clairx.ai/BlockchainNetwork/evm.728126428"
    },
    {
      "name" : "identifier",
      "value_keyword" : "https://clairx.ai/NativeToken/evm.728126428"
    },
    {
      "name" : "name",
      "value_string" : "Tron"
    },
    {
      "name" : "symbol",
      "value_keyword" : "TRX"
    }
  ],
  "entity_type" : "https://clairx.ai/NativeToken",
  "sort_order" : "000000000000000000000000000000000000",
  "updated_at" : "2025-07-15T11:57:47.222996+00:00"
}
```

---

## 5. 특징

### 네트워크 독립적 저장
- 모든 네이티브 토큰은 `graph/common`에 저장
- 네트워크별 인덱스가 아닌 단일 인덱스 사용

### FungibleToken과의 차이점
| 구분 | NativeToken | FungibleToken |
| ---- | ----------- | ------------- |
| 저장 위치 | `graph/common` | `graph/{network}/mainnet` |
| 컨트랙트 주소 | 없음 | `contractAccount` 필드 존재 |
| 생성 정보 | 없음 | `publisher`, `dateCreated` 등 |
| 발행량 | 프로토콜 정의 | `totalSupply` 필드 |

---

## 6. 연결 관계

### NativeToken → BlockchainNetwork
- `network` 필드를 통해 블록체인 네트워크와 연결
- 네이티브 토큰은 해당 네트워크의 기본 통화로 사용

---

## 7. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/NativeToken`)
- **entity_id**: identifier와 동일
- **graph**: 항상 `https://clairx.ai/graph/common` (네트워크 독립적)
- **sort_order**: 기본값 `000000000000000000000000000000000000`
- **updated_at**: 데이터 최종 업데이트 시각

---
