---
title: Elasticsearch Index Structure
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/ontology"
  - "domain/storage"
---
# Clair 온톨로지 기반 블록체인 데이터 인덱스 전체 구조

## TL;DR

- **10개 인덱스**: 네트워크별 7개 + 공통 3개 (bridge_protocol, native_token, entity_tag)
- **Nested Predicates**: 모든 인덱스가 동일한 `predicates` nested 구조 사용
- **BigInt 저장**: 256-bit 정수를 v1~v5 (5개 long)로 분할 저장
- **성능 최적화**: JOIN 회피를 위한 데이터 중복 저장 (accountType, symbol 등)

⏱️ Reading time: ~10 minutes

---

> **Overview**: 이 문서는 Clair 시스템의 10개 인덱스 간의 관계와 전체 데이터 구조를 설명합니다.

---

## 1. 인덱스 분류

### 네트워크별 인덱스 (7개)
각 네트워크마다 별도로 존재하는 인덱스들:
- `{network}_blockchain_account` - 블록체인 계정 정보
- `{network}_blockchain_transfer_action` - 토큰 전송 액션
- `{network}_blockchain_trade_action` - 토큰 교환(스왑) 액션
- `{network}_blockchain_bridge_deposit_action` - 브릿지 입금 액션
- `{network}_blockchain_bridge_withdraw_action` - 브릿지 출금 액션
- `{network}_blockchain_protocol_deployment` - 프로토콜 배포 정보
- `{network}_fungible_token` - 대체 가능 토큰 정보

### 공통 인덱스 (3개)
네트워크 독립적으로 관리되는 인덱스들:
- `bridge_protocol` - 브릿지 프로토콜 정의
- `native_token` - 네이티브 토큰 정보
- `entity_tag` - 엔티티 태그 정의

---

## 2. 지원 네트워크

현재 지원되는 네트워크:
- **Ethereum Mainnet**: `evm.1`
- **Tron Mainnet**: `evm.728126428`

기타 참조되는 네트워크:
- BSC: `evm.56`
- Boba: `evm.56288`
- Cosmos Noble: `cosmos.noble-1`
- Palm: `evm.11297108109`

---

## 3. 핵심 연결 관계

### 3.1 Account ↔ Actions
```
BlockchainAccount
    ↑
    ├── sender (URI)
    └── recipient (URI)
            ↑
    All Action Types
```

**특징**:
- Actions는 sender/recipient URI로 Account 참조
- 성능 최적화를 위해 accountType, entityTag.name 중복 저장
- accountType은 모두 URI 형식: `"https://clairx.ai/EOA"` 또는 `"https://clairx.ai/CA"`

### 3.2 Actions → Tokens
```
Transfer/Trade/Bridge Actions
    ├── sentAmount.asset.sameAs → FungibleToken
    └── receivedAmount.asset.sameAs → FungibleToken
```

**특징**:
- asset.sameAs URI로 토큰 참조
- symbol, decimals 정보 중복 저장 (JOIN 회피)

### 3.3 Actions → Protocol → Bridge
```
Trade/Bridge Actions
    └── executedBy → BlockchainProtocolDeployment
                            └── implements → BridgeProtocol
```

**프로토콜 유형**:
- DEX: Uniswap (ETH), Sunswap (Tron)
- Bridge: Symbiosis, Circle CCTP, Meson, Allbridge 등

### 3.4 Token 관계
```
FungibleToken
    ├── contractAccount → BlockchainAccount
    └── publisher → BlockchainAccount

NativeToken (독립적, graph/common)
```

### 3.5 Tag 시스템
```
EntityTag (태그 정의)
    ↓
BlockchainAccount.entityTag.name[] (태그 적용)
```

---

## 4. 데이터 구조 패턴

### 4.1 Nested Predicates 구조
모든 인덱스는 동일한 구조:
```json
{
  "mappings": {
    "properties": {
      "entity_id": {
        "type": "keyword"
      },
      "entity_type": {
        "type": "keyword"
      },
      "graph": {
        "type": "keyword"
      },
      "sort_order": {
        "type": "keyword"
      },
      "updated_at": {
        "type": "date"
      },
      "predicates": {
        "type": "nested",
        "properties": {
          "name": {
            "type": "keyword"
          },
          "value_keyword": {
            "type": "keyword"
          },
          "value_string": {
            "type": "text"
          },
          "value_long": {
            "type": "long"
          },
          "value_double": {
            "type": "double"
          },
          "value_date": {
            "type": "date"
          },
          "value_uri": {
            "type": "keyword"
          },
          "value_bigint": {
            "properties": {
              "v": {
                "type": "keyword"
              },
              "v1": {
                "type": "long"
              },
              "v2": {
                "type": "long"
              },
              "v3": {
                "type": "long"
              },
              "v4": {
                "type": "long"
              },
              "v5": {
                "type": "long"
              }
            }
          }
        }
      }
    }
  }
}

```

### 4.2 BigInt 저장 방식
256-bit 정수를 5개 조각으로 분할:
```json
"value_bigint": {
  "v": "전체값_문자열",
  "v1": long, "v2": long, "v3": long, "v4": long, "v5": long
}
```

### 4.3 Sort Order
- Account, Protocol, Token: `000000000000000000000000000000000000`
- Actions: `block_number(12) + transaction_index(8) + trace_index(8) + log_index(8)`

---

## 5. 액션별 Amount 필드 규칙

| Action Type | sentAmount | receivedAmount |
| ----------- | ---------- | -------------- |
| Transfer | ✅ | ❌ |
| Trade | ✅ | ✅ |
| Bridge Deposit | ✅ | ❌ |
| Bridge Withdraw | ❌ | ✅ |

각 amount는 다음 구조를 포함:
- `value` (bigint)
- `asset.sameAs` (URI)
- `asset.symbol` (keyword)
- `asset.decimals` (long)
- `fiatEquivalent.value` (double)
- `fiatEquivalent.currency` (keyword)

### Transfer Action의 토큰 유형 식별
- **Native Token**: `traceIndex ≠ -1`, `logIndex = -1`
- **ERC-20/TRC-20**: `traceIndex = -1`, `logIndex ≠ -1`

---

## 6. 크로스체인 특징

### Bridge Deposit
- sender: 현재 체인 계정
- recipient: **다른 체인** 계정
- 예: Ethereum (`evm.1`) → BSC (`evm.56`)

### Bridge Withdraw
- sender: **다른 체인** 계정
- recipient: 현재 체인 계정
- 예: Cosmos (`cosmos.noble-1`) → Ethereum (`evm.1`)

---

## 7. 네트워크별 차이점

### 주소 형식
- **Ethereum**: 0x + 40자리 16진수
- **Tron**: T로 시작하는 Base58 (alternativeAddress에 16진수 저장)

### 토큰 표준 및 유형
- **Ethereum**:
    - Native Token (ETH)
    - ERC-20
- **Tron**:
    - Native Token (TRX)
    - TRC-10 (시스템 토큰)
    - TRC-20 (스마트 컨트랙트 토큰)
---

## 8. 성능 최적화 전략

### 데이터 중복 저장
JOIN 연산을 최소화하기 위해 관련 정보를 액션에 중복 저장:
- Account 정보: accountType, entityTag.name
- Token 정보: symbol, decimals
- 목적: 단일 쿼리로 필요한 모든 정보 획득

### Graph 분리
- 네트워크별: `graph/{network}/mainnet`
- 공통: `graph/common`

---

## 9. 데이터 흐름 예시

### 토큰 전송 추적
1. **TransferAction** 조회
2. sender/recipient로 **Account** 정보 확인 (이미 포함됨)
3. sentAmount.asset로 **Token** 정보 확인 (이미 포함됨)
4. 필요시 상세 정보는 URI로 추가 조회

### DEX 스왑 분석
1. **TradeAction** 조회
2. executedBy로 **ProtocolDeployment** 확인
3. 입출력 토큰 정보는 이미 액션에 포함

### 브릿지 자금 추적
1. **BridgeDepositAction** (출발 체인)
2. recipient 확인 (다른 체인)
3. 해당 체인의 **BridgeWithdrawAction** 조회
4. sender/recipient 매칭으로 연결

---

## 10. 확장성

### 새 네트워크 추가
- 7개 네트워크별 인덱스 생성
- 네트워크 식별자: `evm.{chainId}`
- bridge_protocol에 해당 네트워크 브릿지 추가

### 새 프로토콜 유형
- 현재: DEX, Bridge만 지원
- 향후: Lending, Staking 등 추가 가능

---
