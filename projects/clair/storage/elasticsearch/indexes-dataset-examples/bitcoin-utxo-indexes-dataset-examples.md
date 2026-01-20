---
title: Bitcoin UTXO 인덱스 예시 데이터셋
akb_type: node
status: active
tags:
  - "type/example"
  - "domain/blockchain"
---
# Bitcoin UTXO 인덱스 예시 데이터셋

## TL;DR

Bitcoin UTXO 기반 ES 인덱스의 실제 데이터 예시입니다.

- **UTXOMoveAction**: 트랜잭션 레벨 UTXO 이동 집계
- **UTXORecord**: 개별 UTXO 상태
- **주의**: blockNumber, blockTimestamp는 value_long 타입 (문서와 실제 타입 차이)

본 문서는 Clair 서비스의 Bitcoin UTXO 체인 데이터 모델을 이해하기 위한 예시 데이터를 포함합니다.

**⚠️ 주의**: 이 문서의 예시 데이터는 이해를 돕기 위한 샘플이며, 실제 Elasticsearch에 저장된 데이터와 일부 타입이 다를 수 있습니다.

**실제 필드 타입** (2025년 2월 기준):
- `blockNumber`: `value_long` (문서에서는 value_bigint로 표시)
- `blockTimestamp`: `value_date` (문서에서는 value_bigint로 표시)
- `UTXOCount`, `numberOfAccounts`: `value_long` (문서에서는 value_bigint로 표시)
- 금액 필드 (`sentAmount.value`, `fee.value` 등): `value_bigint` (정확함)

## 1. bitcoin_mainnet_utxo_move_action__20250228

트랜잭션 레벨에서 UTXO 이동을 집계한 액션 데이터입니다.

### 데이터 구조 예시
```json
{
  "_id": "https://clairx.ai/UTXOMoveAction/.bitcoin/880125/2",
  "predicates": [
    {
      "name": "type",
      "value_uri": "https://clairx.ai/UTXOMoveAction"
    },
    {
      "name": "transactionId",
      "value_keyword": "96e3c87c91c6fb86ee8c7d4a23e53e8c4b32febe0a2f48af2b0c10e892e3dbce"
    },
    {
      "name": "blockNumber",
      "value_bigint": {
        "v": 880125,
        "v1": 0,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "blockTimestamp",
      "value_bigint": {
        "v": 1736773044,
        "v1": 0,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount",
      "value_nested": {
        "predicates": [
          {
            "name": "value",
            "value_bigint": {
              "v": 4710376,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "UTXOCount",
            "value_bigint": {
              "v": 1,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "numberOfAccounts",
            "value_bigint": {
              "v": 1,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "fiatEquivalent",
            "value_float": 4605.6046
          }
        ]
      }
    },
    {
      "name": "receivedAmount",
      "value_nested": {
        "predicates": [
          {
            "name": "value",
            "value_bigint": {
              "v": 4610376,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "UTXOCount",
            "value_bigint": {
              "v": 2,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "numberOfAccounts",
            "value_bigint": {
              "v": 2,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "fiatEquivalent",
            "value_float": 4507.824
          }
        ]
      }
    },
    {
      "name": "fee",
      "value_bigint": {
        "v": 100000,
        "v1": 0,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    }
  ]
}
```

### 주요 특징
- **트랜잭션 집계**: 하나의 트랜잭션에서 발생한 모든 UTXO 이동을 집계
- **금액 정보**: `sentAmount`와 `receivedAmount`에 상세 정보 포함
  - `value`: satoshi 단위 금액
  - `UTXOCount`: 관련 UTXO 개수
  - `numberOfAccounts`: 관련 계정 수
  - `fiatEquivalent`: USD 환산 금액
- **수수료**: `fee` 필드에 트랜잭션 수수료 기록

## 2. bitcoin_mainnet_spent_utxo_record__20250228

트랜잭션에서 소비된 개별 UTXO의 상세 기록입니다.

### 데이터 구조 예시
```json
{
  "_id": "https://clairx.ai/SpentUTXORecord/.bitcoin/880125/1/1",
  "predicates": [
    {
      "name": "type",
      "value_uri": "https://clairx.ai/SpentUTXORecord"
    },
    {
      "name": "transactionId",
      "value_keyword": "ac690e4c96e088c63cc8a7a21c21aec7f19e79f388c4fab40c582e6e0cc99bea"
    },
    {
      "name": "owner",
      "value_nested": {
        "predicates": [
          {
            "name": "accountAddress",
            "value_keyword": "bc1qwzm38vmr5ajrnlkwefmfryr0ydyufr5pjrn49"
          },
          {
            "name": "type",
            "value_uri": "https://clairx.ai/Owner"
          }
        ]
      }
    },
    {
      "name": "sentAmount",
      "value_nested": {
        "predicates": [
          {
            "name": "value",
            "value_bigint": {
              "v": 194729735,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "fiatEquivalent",
            "value_float": 190394.16
          }
        ]
      }
    },
    {
      "name": "vinIndex",
      "value_bigint": {
        "v": 1,
        "v1": 0,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "outputUTXORecord",
      "value_nested": {
        "predicates": [
          {
            "name": "transactionId",
            "value_keyword": "c016ad94c7f9e1c88c24fa9f84dd893c623bb9e892bc4d88f8e079ea6bb652c5"
          },
          {
            "name": "voutIndex",
            "value_bigint": {
              "v": 0,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "blockNumber",
            "value_bigint": {
              "v": 877829,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "blockTimestamp",
            "value_bigint": {
              "v": 1735456470,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          }
        ]
      }
    }
  ]
}
```

### 주요 특징
- **UTXO 소비 추적**: 어떤 UTXO가 언제 소비되었는지 기록
- **소유자 정보**: `owner` 필드에 UTXO 소유자 주소
- **원본 UTXO 참조**: `outputUTXORecord`에 원본 UTXO 생성 정보
- **Input 위치**: `vinIndex`로 트랜잭션 input에서의 위치 표시

## 3. bitcoin_mainnet_account_asset_movement__20250228

계정별 자산 이동을 추적하는 데이터입니다. (AccountAssetMovementInTransaction)

### 데이터 구조 예시 1: 수신 (receivedAmount)
```json
{
  "_id": "https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/885628/124/bc1q8jc583ntskn65gx2vdqkfkchvnfnz73dwpdl0p/-1/-1/-1",
  "entity_type": "https://clairx.ai/AccountAssetMovementInTransaction",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/885628/124/bc1q8jc583ntskn65gx2vdqkfkchvnfnz73dwpdl0p/-1/-1/-1"
    },
    {
      "name": "transactionId",
      "value_keyword": "96495255e7fa0b77a0731c59ef6df821d65282f7f5aa74826b7c215d66551962"
    },
    {
      "name": "blockNumber",
      "value_long": 885628
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:09:56.000Z"
    },
    {
      "name": "accountAddress",
      "value_keyword": "bc1q8jc583ntskn65gx2vdqkfkchvnfnz73dwpdl0p"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "25206",
        "v1": 25206,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.asset",
      "value_uri": "https://clairx.ai/NativeToken/.bitcoin"
    },
    {
      "name": "receivedAmount.fiatEquivalent.value",
      "value_double": 21.342214574105473
    },
    {
      "name": "receivedAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    }
  ]
}
```

### 데이터 구조 예시 2: 송신 (sentAmount)
```json
{
  "_id": "https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/885628/187/bc1q47md65fscxttvcnk20ts46qfdnt0gkkkqrq4n9/-1/-1/-1",
  "entity_type": "https://clairx.ai/AccountAssetMovementInTransaction",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "4fc23dcc70c853275b282c5ee0d95a5fea70e09c6d5819f84eaf2858525d8038"
    },
    {
      "name": "blockNumber",
      "value_long": 885628
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T00:09:56.000Z"
    },
    {
      "name": "accountAddress",
      "value_keyword": "bc1q47md65fscxttvcnk20ts46qfdnt0gkkkqrq4n9"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "921177",
        "v1": 921177,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.asset",
      "value_uri": "https://clairx.ai/NativeToken/.bitcoin"
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 779.9713240788207
    },
    {
      "name": "sentAmount.fiatEquivalent.currency",
      "value_keyword": "USD"
    }
  ]
}
```

### 주요 특징
- **Entity Type**: `AccountAssetMovementInTransaction` (AccountAssetMovement가 아님)
- **계정 중심 뷰**: 특정 계정의 자산 변동 추적
- **송수신 구분**: `sentAmount` 또는 `receivedAmount` 중 하나만 존재
- **트랜잭션 연결**: `transactionId`로 원본 트랜잭션 참조
- **Flat 구조**: nested 없이 직접 필드로 저장
  - `sentAmount.value`, `receivedAmount.value`: 금액
  - `sentAmount.asset`, `receivedAmount.asset`: 자산 타입 (Native Bitcoin)
  - `sentAmount.fiatEquivalent.value`: USD 환산
- **주의**: UTXOCount는 이 인덱스에는 없음 (UTXOMoveAction에만 있음)

## 4. bitcoin_mainnet_utxo_record__20250228

생성된 개별 UTXO(Unspent Transaction Output)의 기록입니다.

### 데이터 구조 예시 1: 일반 UTXO
```json
{
  "_id": "https://clairx.ai/UTXORecord/.bitcoin/880125/0/0",
  "predicates": [
    {
      "name": "type",
      "value_uri": "https://clairx.ai/UTXORecord"
    },
    {
      "name": "transactionId",
      "value_keyword": "f02c18e47fb1f32f757c5c77e9fa94013b1e1bb2a0caba0bb69e87f3deebe82e"
    },
    {
      "name": "voutIndex",
      "value_bigint": {
        "v": 0,
        "v1": 0,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "owner",
      "value_nested": {
        "predicates": [
          {
            "name": "accountAddress",
            "value_keyword": "bc1qfmkj7rcl8vzc2vvqrjagx7fuh47qrjvgzpmnz"
          },
          {
            "name": "type",
            "value_uri": "https://clairx.ai/Owner"
          }
        ]
      }
    },
    {
      "name": "sentAmount",
      "value_nested": {
        "predicates": [
          {
            "name": "value",
            "value_bigint": {
              "v": 4274348,
              "v1": 0,
              "v2": 0,
              "v3": 0,
              "v4": 0,
              "v5": 0
            }
          },
          {
            "name": "fiatEquivalent",
            "value_float": 4179.916
          }
        ]
      }
    },
    {
      "name": "scriptPubKey",
      "value_keyword": "00144ee527871f33858531201cba833937bd5e00c88"
    }
  ]
}
```

### 데이터 구조 예시 2: OP_RETURN UTXO
```json
{
  "_id": "https://clairx.ai/UTXORecord/.bitcoin/880125/4/2",
  "predicates": [
    {
      "name": "type",
      "value_uri": "https://clairx.ai/UTXORecord"
    },
    {
      "name": "transactionId",
      "value_keyword": "41e66bb1c4c0a3f1fb7f1e06e8f2e2a018f802f9cb0f7a9e93fae9f983db11f4"
    },
    {
      "name": "voutIndex",
      "value_bigint": {
        "v": 2,
        "v1": 0,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "owner",
      "value_nested": {
        "predicates": [
          {
            "name": "accountAddress",
            "value_keyword": "none"
          },
          {
            "name": "type",
            "value_uri": "https://clairx.ai/Owner"
          }
        ]
      }
    },
    {
      "name": "scriptPubKey",
      "value_keyword": "6a0d43554e5420434c41494d203130"
    }
  ]
}
```

### 주요 특징
- **UTXO 식별**: `transactionId` + `voutIndex` 조합으로 고유 식별
- **소유자 정보**: `owner.accountAddress`에 소유자 주소
- **스크립트**: `scriptPubKey`에 출력 스크립트 저장

## 5. bitcoin_mainnet_blockchain_account

Bitcoin 네트워크의 계정 정보입니다.

### 데이터 구조 예시
```json
{
  "_id": "https://clairx.ai/BlockchainAccount/.bitcoin/bc1qfmkj7rcl8vzc2vvqrjagx7fuh47qrjvgzpmnz",
  "predicates": [
    {
      "name": "type",
      "value_uri": "https://clairx.ai/BlockchainAccount"
    },
    {
      "name": "accountAddress",
      "value_keyword": "bc1qfmkj7rcl8vzc2vvqrjagx7fuh47qrjvgzpmnz"
    },
    {
      "name": "network",
      "value_keyword": ".bitcoin"
    }
  ]
}
```

### 주요 특징
- **계정 메타데이터**: 주소와 네트워크 정보만 저장
- **네트워크 식별**: `.bitcoin` 형식으로 네트워크 표시
- **경량 구조**: 최소한의 정보만 유지

## 데이터 모델 관계도

```
UTXOMoveAction (트랜잭션 집계)
    ├── SpentUTXORecord[] (소비된 UTXO들)
    │   └── outputUTXORecord (원본 UTXO 참조)
    ├── UTXORecord[] (생성된 UTXO들)
    └── AccountAssetMovement[] (계정별 변동)
        └── BlockchainAccount (계정 정보)
```

## 쿼리 예시

### 1. 특정 트랜잭션의 UTXO 이동 조회
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "transactionId"}},
            {"term": {"predicates.value_keyword": "96e3c87c91c6fb86ee8c7d4a23e53e8c4b32febe0a2f48af2b0c10e892e3dbce"}}
          ]
        }
      }
    }
  }
}
```

### 2. 특정 계정의 자산 이동 추적
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "accountAddress"}},
            {"term": {"predicates.value_keyword": "bc1qwzm38vmr5ajrnlkwefmfryr0ydyufr5pjrn49"}}
          ]
        }
      }
    }
  }
}
```

### 3. 특정 블록의 모든 UTXO 생성 조회
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "blockNumber"}},
            {"term": {"predicates.value_bigint.v": 880125}}
          ]
        }
      }
    }
  }
}
```

## 6. High-Account Transaction Example (numberOfAccounts >= 100)

대규모 트랜잭션 예시 - 214개 계정에서 입력, 284개 계정으로 출력

### 6.1 bitcoin_mainnet_utxo_move_action__20250228

**Transaction ID**: edbd5f18b0a45732802d588fb00c6dd608373c20d2f566efb13e39c44198ac7f
- **Sent**: 214 UTXOs from 214 accounts (총 1,818,176,392 satoshi / ~$1,539,471 USD)
- **Received**: 284 UTXOs to 284 accounts (총 1,818,102,792 satoshi / ~$1,539,408 USD)
- **Fee**: 73,600 satoshi (~$62.32 USD)

```json
{
  "entity_id": "https://clairx.ai/UTXOMoveAction/.bitcoin/885660/917",
  "entity_type": "https://clairx.ai/UTXOMoveAction",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "edbd5f18b0a45732802d588fb00c6dd608373c20d2f566efb13e39c44198ac7f"
    },
    {
      "name": "blockNumber",
      "value_long": 885660
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-28T03:35:03.000Z"
    },
    {
      "name": "sentAmount.value",
      "value_bigint": {
        "v": "1818176392",
        "v1": 1818176392,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "sentAmount.UTXOCount",
      "value_long": 214
    },
    {
      "name": "sentAmount.numberOfAccounts",
      "value_long": 214
    },
    {
      "name": "sentAmount.fiatEquivalent.value",
      "value_double": 1539471.185100255
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "1818102792",
        "v1": 1818102792,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "receivedAmount.UTXOCount",
      "value_long": 284
    },
    {
      "name": "receivedAmount.numberOfAccounts",
      "value_long": 284
    },
    {
      "name": "receivedAmount.fiatEquivalent.value",
      "value_double": 1539408.867120701
    },
    {
      "name": "fee.value",
      "value_bigint": {
        "v": "73600",
        "v1": 73600,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    }
  ]
}
```

### 6.2 bitcoin_mainnet_spent_utxo_record__20250228 (샘플)

총 214개의 spent UTXO 중 예시:

```json
{
  "entity_id": "https://clairx.ai/SpentUTXORecord/.bitcoin/885652/1781/5",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "edbd5f18b0a45732802d588fb00c6dd608373c20d2f566efb13e39c44198ac7f"
    },
    {
      "name": "owner.accountAddress",
      "value_keyword": "bc1p9c4czrx8rlkfhh7t53kv83uhds8d7wpzwf64hu9wkz3ckpvgww7s7cgxd9"
    }
  ]
}
```

### 6.3 bitcoin_mainnet_utxo_record__20250228 (샘플)

총 284개의 생성된 UTXO 중 예시:

```json
{
  "entity_id": "https://clairx.ai/UTXORecord/.bitcoin/885660/917/0",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "edbd5f18b0a45732802d588fb00c6dd608373c20d2f566efb13e39c44198ac7f"
    },
    {
      "name": "voutIndex",
      "value_long": 0
    },
    {
      "name": "owner.accountAddress",
      "value_keyword": "bc1pj5um42uzew6t5nzc9uxcph29rlc7t9aagvc5j770d9uqv5e5a53qpyfu5m"
    }
  ]
}
```

### 6.4 bitcoin_mainnet_account_asset_movement__20250228 (샘플)

총 498개의 계정 이동 기록 중 예시:

```json
{
  "entity_id": "https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/885660/917/bc1qffpklgf7vxnm9lly6drsgqwxzlw0ndjh6j5m49/-1/-1/-1",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "edbd5f18b0a45732802d588fb00c6dd608373c20d2f566efb13e39c44198ac7f"
    },
    {
      "name": "accountAddress",
      "value_keyword": "bc1qffpklgf7vxnm9lly6drsgqwxzlw0ndjh6j5m49"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "9565938",
        "v1": 9565938,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    }
  ]
}
```

### 주요 특징
- **대규모 트랜잭션**: 214개 입력, 284개 출력으로 매우 복잡한 트랜잭션
- **높은 금액**: 약 150만 달러 상당의 Bitcoin 이동
- **효율적인 수수료**: 대규모 트랜잭션임에도 상대적으로 낮은 수수료 (0.004%)
- **계정 분산**: 입력보다 많은 출력 계정으로 자금 분산 패턴
- **트래킹 복잡도**: AutoTrace에서 이런 트랜잭션은 많은 추적 경로를 생성
EOF < /dev/null