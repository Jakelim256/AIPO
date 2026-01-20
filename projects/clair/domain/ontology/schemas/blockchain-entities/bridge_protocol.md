---
title: bridge_protocol ― *predicates* 필드 가이드
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/blockchain"
  - "domain/ontology"
related:
  - "./blockchain_bridge_withdraw_action.md"
---
# bridge_protocol ― *predicates* 필드 가이드

## TL;DR

BridgeProtocol 인덱스의 predicates[] 필드 상세 가이드입니다.

- **목적**: 크로스체인 브릿지 프로토콜 정의
- **식별**: `identifier` (IRI), `name`
- **주요 브릿지**: Circle CCTP, USDT0, Stargate, Hop

> **Scope**: 이 문서는 `bridge_protocol` 인덱스 내부의 `predicates[]` 배열에만 집중해, 각 항목이 **브릿지 프로토콜 정의**의 어떤 정보를 표현하는지 설명합니다.

---

## 1. 프로토콜 정의

| predicate name | 값 타입 | 의미 | ➡️ on-chain origin |
| -------------- | ------- | ---- | ------------------ |
| `identifier` | keyword | BridgeProtocol의 고유 IRI | 파생 |
| `name` | string | 브릿지 프로토콜 이름 | 프로토콜 명칭 |

---

## 2. 네트워크별 브릿지 프로토콜 분포

> **주의**: 인덱스 이름은 네트워크별로 분리되어 있지만, 실제로는 모두 `graph/common`에 저장되며 네트워크 독립적입니다.
> 각 네트워크 인덱스에는 해당 네트워크에서 사용되는 브릿지만 포함됩니다.

### ethereum_bridge_protocol
- **Circle CCTP**: Circle의 Cross-Chain Transfer Protocol
- **USDT0**: Tether 브릿지

### tron_bridge_protocol
- **USDT0**: Tether 브릿지 (양쪽 네트워크 공통)
- **Meson**: 크로스체인 스왑 프로토콜
- **Allbridge**: 멀티체인 브릿지

---

## 3. 데이터 예시

### Circle CCTP (Ethereum)
```json
{
  "entity_id": "https://clairx.ai/BridgeProtocol/circle-cctp",
  "entity_type": "https://clairx.ai/BridgeProtocol",
  "graph": "https://clairx.ai/graph/common",
  "predicates": [
    { "name": "identifier", "value_keyword": "https://clairx.ai/BridgeProtocol/circle-cctp" },
    { "name": "name", "value_string": "circle-cctp" }
  ]
}
```

### USDT0 (양쪽 네트워크)
```json
{
  "entity_id": "https://clairx.ai/BridgeProtocol/usdt0",
  "entity_type": "https://clairx.ai/BridgeProtocol",
  "graph": "https://clairx.ai/graph/common",
  "predicates": [
    { "name": "identifier", "value_keyword": "https://clairx.ai/BridgeProtocol/usdt0" },
    { "name": "name", "value_string": "usdt0" }
  ]
}
```

### Meson (Tron)
```json
{
  "entity_id": "https://clairx.ai/BridgeProtocol/meson",
  "entity_type": "https://clairx.ai/BridgeProtocol",
  "graph": "https://clairx.ai/graph/common",
  "predicates": [
    { "name": "name", "value_string": "meson" },
    { "name": "identifier", "value_keyword": "https://clairx.ai/BridgeProtocol/meson" }
  ]
}
```

---

## 4. 연결 관계

### BlockchainProtocolDeployment → BridgeProtocol
각 네트워크의 브릿지 프로토콜 배포는 `implements` 필드를 통해 BridgeProtocol을 참조합니다.

**예시**:
- `BlockchainProtocolDeployment/evm.1/circle-cctp/0xbd3fa81...`
    - → implements → `BridgeProtocol/circle-cctp`
- `BlockchainProtocolDeployment/evm.728126428/meson/TKWqpzNu...`
    - → implements → `BridgeProtocol/meson`

---

## 5. 특이사항

### 네트워크 독립성
- 모든 BridgeProtocol은 `graph/common`에 저장
- 네트워크별 인덱스 분리는 사용 편의를 위한 것

---

## 6. 추가 필드 분석

- **entity_type**: 온톨로지 관점에서 해당 엔티티의 타입 (`https://clairx.ai/BridgeProtocol`)
- **entity_id**: identifier와 동일
- **graph**: 항상 `https://clairx.ai/graph/common` (네트워크 독립적)
- **sort_order**: 기본값 `000000000000000000000000000000000000`
- **updated_at**: 데이터 최종 업데이트 시각

---
