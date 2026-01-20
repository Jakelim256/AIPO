---
title: Local Elasticsearch 샘플 데이터 가이드
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/storage"
---
# Local Elasticsearch 샘플 데이터 가이드

## TL;DR

Local ES에 복사된 샘플 데이터 목록과 구조입니다.

- **Ethereum**: 12M 문서 (2025-02-15, 13시간)
- **Tron**: 10.8M 문서 (2025-02-20~21, 1일)
- **Bitcoin**: UTXO 인덱스 포함 (2025-02)

## 개요

이 문서는 Local Elasticsearch에 적재된 샘플 데이터의 구조와 예시를 설명합니다.

**최종 업데이트**: 2025-10-27
**Local ES 주소**: `https://localhost:9200`
**크리덴셜**: `elastic` / `elastic`
**Elasticsearch 버전**: 8.13.4

## 복사된 인덱스 목록

### 1. Transfer Action

| 인덱스 | 문서 수 | 크기 | 날짜 범위 |
|--------|---------|------|----------|
| `ethereum_mainnet_blockchain_transfer_action_sample` | 12,022,767 | 870.3MB | 2025-02-15 (13시간) |
| `tron_mainnet_blockchain_transfer_action_sample` | 10,844,788 | 739.5MB | 2025-02-20 ~ 2025-02-21 (1일) |
| `bitcoin_mainnet_account_asset_movement_sample` | 23,679,714 | 1.5GB | 2025-02-02 ~ 2025-02-07 (6일) |

### 1-1. Bitcoin UTXO Indices (신규 추가: 2025-10-27)

| 인덱스 | 문서 수 | 크기 | 날짜 범위 |
|--------|---------|------|----------|
| `bitcoin_mainnet_utxo_move_action_sample` | 290,000 | 10MB | 2025-02-01 (February 2025) |
| `bitcoin_mainnet_utxo_record_sample` | 168,560 | 7.9MB | 2025-02-01 (February 2025) |
| `bitcoin_mainnet_spent_utxo_record_sample` | 300,000 | 11.7MB | 2025-02-01 (February 2025) |

### 2. Trade Action (DEX Swap)

| 인덱스 | 문서 수 | 크기 | 날짜 범위 |
|--------|---------|------|----------|
| `ethereum_mainnet_blockchain_trade_action__20250127_sample` | 376,534 | 19.9MB | 2025-01-27 (4.5시간) |
| `tron_mainnet_blockchain_trade_action__20240101_sample` | 374,832 | 18.2MB | 2024-01-01 ~ 2024-01-07 (7일) |

### 3. Bridge Deposit Action

| 인덱스 | 문서 수 | 크기 | 날짜 범위 |
|--------|---------|------|----------|
| `ethereum_mainnet_blockchain_bridge_deposit_action__20240101_sample` | 306,681 | 17.8MB | 2024-01-01 ~ 2024-01-13 (13일) |
| `tron_mainnet_blockchain_bridge_deposit_action__20240101_sample` | 299,948 | 15.2MB | 2024-01-01 ~ 2025-10-23 |

### 4. Bridge Withdraw Action

| 인덱스 | 문서 수 | 크기 |
|--------|---------|------|
| `ethereum_mainnet_blockchain_bridge_withdraw_action__20240101_sample` | 303,034 | 17.4MB |
| `tron_mainnet_blockchain_bridge_withdraw_action__20240101_sample` | 299,962 | 15.4MB |

**총 문서 수**: 49,265,820 docs (Bitcoin UTXO indices 포함)
**총 크기**: 3.1 GB

## 데이터 구조

모든 문서는 Clair Ontology 기반 구조를 따릅니다:

```json
{
  "entity_id": "https://clairx.ai/{EntityType}/{network}/{txHash}/{traceIndex}/{logIndex}",
  "entity_type": "https://clairx.ai/{EntityType}",
  "graph": "https://clairx.ai/graph/{chain}/mainnet",
  "predicates": [
    {
      "name": "property_name",
      "value_keyword|value_date|value_long|value_bigint|value_uri": "value"
    }
  ],
  "sort_order": "...",
  "updated_at": "..."
}
```

## 실제 데이터 예시 (2025-10-24 기준)

### 1. Ethereum Transfer Action

**파일**: `local-es-samples/ethereum_transfer_samples.json`

```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0x7af706f4acd405f40481efd951c462b9b446ef45fd388c7e61df859b694bd89c/-1/1097",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "0x7af706f4acd405f40481efd951c462b9b446ef45fd388c7e61df859b694bd89c"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-15T01:57:35.000Z"
    },
    {
      "name": "blockNumber",
      "value_long": 21848702
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "XEN"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x0000000000000000000000000000000000000000"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0xbf70b4be4f0c801aca9523789f4019336be6da8e"
    }
  ]
}
```

### 2. Ethereum Trade Action (Uniswap v3)

**파일**: `local-es-samples/ethereum_trade_samples.json`

```json
{
  "entity_id": "https://clairx.ai/BlockchainTradeAction/evm.1/0x647b885164a36ced7905add9a1a6134f7437ad32078c4ed989b33770d1324b7b/-1/14",
  "entity_type": "https://clairx.ai/BlockchainTradeAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/DexProtocol/uniswap"
    },
    {
      "name": "executedBy.name",
      "value_string": "Uniswap"
    },
    {
      "name": "executedBy.version",
      "value_keyword": "v3"
    },
    {
      "name": "endTime",
      "value_date": "2025-01-27T00:00:11.000Z"
    }
  ]
}
```

### 3. Ethereum Bridge Deposit (Optimism Bridge)

**파일**: `local-es-samples/ethereum_bridge_deposit_samples.json`

```json
{
  "entity_id": "https://clairx.ai/BlockchainBridgeDepositAction/evm.1/0x2718be02dc50b1e8a736705b9e93b97f05f3bd39ae5a7b337f7d1b705ee5d152/-1/186",
  "entity_type": "https://clairx.ai/BlockchainBridgeDepositAction",
  "graph": "https://clairx.ai/graph/ethereum/mainnet",
  "predicates": [
    {
      "name": "executedBy.implements",
      "value_uri": "https://clairx.ai/BridgeProtocol/optimism-bridge"
    },
    {
      "name": "executedBy.name",
      "value_string": "optimism-bridge"
    },
    {
      "name": "endTime",
      "value_date": "2024-01-01T00:05:59.000Z"
    }
  ]
}
```

### 4. Bitcoin Account Asset Movement

**파일**: `local-es-samples/bitcoin_transfer_samples.json`

```json
{
  "entity_id": "https://clairx.ai/AccountAssetMovementInTransaction/.bitcoin/881877/3/1GXinLfijDZfmRJq63X97anux9ZRYK5n79/-1/-1/-1",
  "entity_type": "https://clairx.ai/AccountAssetMovementInTransaction",
  "graph": "https://clairx.ai/graph/bitcoin/mainnet",
  "predicates": [
    {
      "name": "transactionId",
      "value_keyword": "8636293622eb9ec3124d716298071eda53cb48388ce282be1e04e93cd629bbdb"
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-02T00:05:26.000Z"
    },
    {
      "name": "accountAddress",
      "value_keyword": "1GXinLfijDZfmRJq63X97anux9ZRYK5n79"
    },
    {
      "name": "entityTag.name",
      "value_keyword": ["HOT", "Bybit"]
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "3100000",
        "v1": 3100000,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    }
  ]
}
```

### 4-1. Bitcoin UTXO Move Action (신규)

**파일**: `local-es-samples/bitcoin_utxo_move_action_samples.json`

```json
{
  "entity_type": "https://clairx.ai/UTXOMoveAction",
  "graph": "https://clairx.ai/graph/bitcoin/mainnet",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/UTXOMoveAction/.bitcoin/881693/0"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/.bitcoin"
    },
    {
      "name": "transactionId",
      "value_keyword": "a77eb7dfb4a34100d1b0076fbb8c1a598b8766f328fb8d4bec5297c7f8023d45"
    },
    {
      "name": "blockNumber",
      "value_long": 881693
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-01T00:19:32.000Z"
    },
    {
      "name": "transactionIndex",
      "value_long": 0
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "BTC"
    },
    {
      "name": "receivedAmount.value",
      "value_bigint": {
        "v": "6250000000",
        "v1": 1410065408,
        "v2": 1,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    }
  ]
}
```

### 4-2. Bitcoin UTXO Record (신규)

**파일**: `local-es-samples/bitcoin_utxo_record_samples.json`

```json
{
  "entity_type": "https://clairx.ai/UTXORecord",
  "graph": "https://clairx.ai/graph/bitcoin/mainnet",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/UTXORecord/.bitcoin/881877/0/3"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/.bitcoin"
    },
    {
      "name": "transactionId",
      "value_keyword": "0f6ea2f5ee23a24f72efa0f4cfb5e72fa84d97accecd96095e4b6d8bc9ac9b1f"
    },
    {
      "name": "blockNumber",
      "value_long": 881877
    },
    {
      "name": "blockTimestamp",
      "value_date": "2025-02-02T00:05:26.000Z"
    },
    {
      "name": "outputIndex",
      "value_long": 3
    },
    {
      "name": "value",
      "value_bigint": {
        "v": "546",
        "v1": 546,
        "v2": 0,
        "v3": 0,
        "v4": 0,
        "v5": 0
      }
    },
    {
      "name": "accountAddress",
      "value_keyword": "bc1qtest..."
    }
  ]
}
```

### 4-3. Bitcoin Spent UTXO Record (신규)

**파일**: `local-es-samples/bitcoin_spent_utxo_record_samples.json`

```json
{
  "entity_type": "https://clairx.ai/SpentUTXORecord",
  "graph": "https://clairx.ai/graph/bitcoin/mainnet",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/SpentUTXORecord/.bitcoin/835804/1228/1"
    },
    {
      "name": "network",
      "value_uri": "https://clairx.ai/BlockchainNetwork/.bitcoin"
    },
    {
      "name": "spentInTransaction",
      "value_keyword": "transaction_hash..."
    },
    {
      "name": "spentInBlock",
      "value_long": 835804
    },
    {
      "name": "spentTimestamp",
      "value_date": "2025-02-01T..."
    },
    {
      "name": "originalTransactionId",
      "value_keyword": "original_tx_hash..."
    },
    {
      "name": "originalOutputIndex",
      "value_long": 1
    }
  ]
}
```

### 5. Tron Transfer Action

**파일**: `local-es-samples/tron_transfer_samples.json`

Tron Transfer Action 데이터 구조는 Ethereum과 유사하지만 네트워크 ID가 `evm.728126428`입니다.

### 6. Tron Trade Action

**파일**: `local-es-samples/tron_trade_samples.json`

Tron DEX 스왑 데이터가 포함되어 있습니다.

### 7. Bridge Actions (Tron)

**파일**:
- `local-es-samples/tron_bridge_deposit_samples.json`
- `local-es-samples/tron_bridge_withdraw_samples.json`

Cross-chain bridge 데이터가 포함되어 있습니다.

## 주요 Predicate 필드

### 공통 필드
- `identifier`: Entity ID (중복)
- `transactionId`: 트랜잭션 해시
- `blockTimestamp`: 블록 타임스탬프 (ISO 8601)
- `blockNumber`: 블록 번호
- `network`: 네트워크 URI
- `transaction`: 트랜잭션 URI

### Transfer Action 전용
- `traceIndex`: Internal transaction 인덱스 (-1이면 ERC-20)
- `logIndex`: Log 인덱스 (-1이면 Native ETH)
- `sender.accountAddress`: 보내는 주소
- `recipient.accountAddress`: 받는 주소
- `sentAmount.value`: 전송 금액 (BigInt)
- `sentAmount.asset.symbol`: 토큰 심볼
- `sentAmount.asset.decimals`: 토큰 소수점 자릿수
- `sentAmount.fiatEquivalent.value`: USD 환산 금액

### Trade Action 전용
- `executedBy.implements`: DEX 프로토콜 URI (uniswap, sushiswap 등)
- `executedBy.name`: 프로토콜 이름
- `executedBy.version`: 프로토콜 버전 (v2, v3 등)
- `receivedAmount`: 받은 토큰 정보
- `sentAmount`: 보낸 토큰 정보

### Bridge Action 전용
- `executedBy.implements`: Bridge 프로토콜 URI (optimism-bridge 등)
- `executedBy.name`: 브리지 이름
- `sentAmount`: 브리지된 토큰 정보
- `executedBy.contractAccount.accountAddress`: 브리지 컨트랙트 주소

### Bitcoin 전용 (AccountAssetMovementInTransaction)
- `entityTag.name`: 계정 태그 배열 (["HOT", "Bybit"] 등)
- `receivedAmount.value`: 받은 BTC 금액 (BigInt, satoshi 단위)
- `sentAmount.value`: 보낸 BTC 금액 (BigInt, satoshi 단위)
- `receivedAmount.fiatEquivalent.value`: USD 환산 금액

### Bitcoin UTXO 전용 (신규 추가)

**UTXOMoveAction**:
- `transactionIndex`: 트랜잭션 인덱스
- `sentAmount.UTXOCount`: 보낸 UTXO 개수
- `sentAmount.numberOfAccounts`: 보낸 계정 수
- `receivedAmount.UTXOCount`: 받은 UTXO 개수
- `receivedAmount.numberOfAccounts`: 받은 계정 수

**UTXORecord**:
- `outputIndex`: UTXO 출력 인덱스
- `value`: UTXO 값 (BigInt, satoshi 단위)
- `accountAddress`: UTXO 소유 주소
- `scriptPubKey`: 스크립트 공개키

**SpentUTXORecord**:
- `spentInTransaction`: 소비된 트랜잭션 해시
- `spentInBlock`: 소비된 블록 번호
- `spentTimestamp`: 소비 시간
- `originalTransactionId`: 원본 트랜잭션 해시
- `originalOutputIndex`: 원본 출력 인덱스

## Elasticsearch 쿼리 예시

### 1. 샘플 데이터 조회
```bash
# Python 클라이언트 사용 (권장)
cd scripts/es-query-tool
cat > .env << 'EOF'
ES_URL="https://localhost:9200"
ES_USER="elastic"
ES_PASS="elastic"
EOF

python es_http_client.py search "ethereum_mainnet_blockchain_transfer_action_sample" -s 3
python es_http_client.py indices "*sample*"
python es_http_client.py count "bitcoin_mainnet_account_asset_movement_sample"
```

### 2. curl 사용
```bash
# 샘플 3개 조회
curl -k -s -u "elastic:elastic" \
  "https://localhost:9200/ethereum_mainnet_blockchain_transfer_action_sample/_search?size=3&pretty"

# 문서 수 확인
curl -k -s -u "elastic:elastic" \
  "https://localhost:9200/ethereum_mainnet_blockchain_transfer_action_sample/_count"
```

### 3. Nested 쿼리 (특정 트랜잭션 조회)
```bash
curl -k -s -u "elastic:elastic" \
  "https://localhost:9200/ethereum_mainnet_blockchain_transfer_action_sample/_search?pretty" \
  -H "Content-Type: application/json" \
  -d '{
    "query": {
      "nested": {
        "path": "predicates",
        "query": {
          "bool": {
            "must": [
              {"term": {"predicates.name": "transactionId"}},
              {"term": {"predicates.value_keyword": "0x7af706f4acd405f40481efd951c462b9b446ef45fd388c7e61df859b694bd89c"}}
            ]
          }
        }
      }
    }
  }'
```

## Python 클라이언트 사용

```python
from es_http_client import ESHttpClient

# .env 파일 자동 로드 또는 직접 설정
client = ESHttpClient(
    base_url="https://localhost:9200",
    username="elastic",
    password="elastic",
    verify_ssl=False
)

# 샘플 조회
result = client.search(
    index="ethereum_mainnet_blockchain_transfer_action_sample",
    query={
        "size": 10,
        "query": {"match_all": {}}
    }
)

print(f"Total hits: {result['hits']['total']['value']}")
for hit in result['hits']['hits']:
    doc = hit['_source']
    print(f"Entity ID: {doc['entity_id']}")
```

## 데이터 용도

이 Local ES 샘플 데이터는 다음 용도로 사용됩니다:

1. **AutoTrace 테스트**: 모든 액션 타입 (Transfer, Trade, Bridge)이 완비되어 있어 FIFO 전략 테스트 가능
2. **Graph API 개발**: Transaction Graph, Account Graph API 테스트
3. **Tag System 테스트**: Bitcoin Bybit HOT wallet 등 실제 태그 데이터 포함
4. **쿼리 개발**: 실제 프로덕션 데이터 구조 기반 쿼리 개발 및 테스트
5. **성능 테스트**: 대용량 데이터 처리 로직 검증 (총 48M+ 문서)

## 참고 자료

- **전체 JSON 샘플**: `knowledge/storage/elasticsearch/indexes-dataset-examples/local-es-samples/`
- **ES 쿼리 도구**: `scripts/es-query-tool/`
- **인덱스 전략**: `storage/elasticsearch/elasticsearch.md`
- **ES 설정**: `integration_test/docker-compose-local.yml`

## 메모리 및 디스크 설정

**현재 설정 (2GB 메모리로 증설 완료)**:
- 메모리: 2GB (82% 사용, 370MB 여유)
- 디스크: 344GB (50% 사용, 170GB 여유)
- 인덱스 크기: 3.1GB
- 문서 수: 48.5M docs

**증설 방법**:
```bash
# integration_test/.env 파일 수정
MEM_LIMIT=2147483648  # 2GB

# Docker Compose 재시작
cd integration_test
docker-compose -f docker-compose-local.yml down
docker-compose -f docker-compose-local.yml up -d
```

## 주의사항

1. **단일 노드 클러스터**: Local ES는 단일 노드로 실행되므로 status가 `yellow`인 것이 정상입니다.
2. **Replica Shards**: Unassigned replica shards가 있지만 단일 노드 환경에서는 정상입니다.
3. **날짜 범위**: 각 인덱스별로 날짜 범위가 다르므로 테스트 시 주의해야 합니다.
4. **실제 데이터 동기화**: 이 샘플 데이터는 PRD ES와 동일한 매핑을 사용하지만, 데이터 볼륨은 샘플링되어 있습니다.
