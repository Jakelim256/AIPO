---
title: Elasticsearch 인덱스 전략 및 관리
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/storage"
related:
  - "../../business/business.md"
---
# Elasticsearch 인덱스 전략 및 관리

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

## TL;DR

- **blockchain_documents Alias**: 모든 블록체인 인덱스 **통합 접근점**
- **인덱스 패턴**: `{network}_{entity_type}_{backfill}_{starting_date}`
- **Nested 쿼리**: predicates 검색 시 **반드시 nested path 지정**
- **Alias 누락 이슈**: 새 인덱스 생성 시 alias 자동 추가 안 됨 → 수동 확인 필요

## 목차

1. [Alias 기반 인덱스 전략](#alias-기반-인덱스-전략)
2. [네트워크별 인덱스 구조](#네트워크별-인덱스-구조)
3. [인덱스 명명 규칙](#인덱스-명명-규칙)
4. [Multi-Index 검색 패턴](#multi-index-검색-패턴)
5. [Alias 관리 및 트러블슈팅](#alias-관리-및-트러블슈팅)
6. [쿼리 최적화 가이드](#쿼리-최적화-가이드)

---

> **📌 ES 서버 환경 정보**: Elasticsearch 서버 접속 정보 및 환경 설정은 [scripts/es-query-tool/README.md](../../../scripts/es-query-tool/es-query-tool.md#es-연결-정보)를 참조하세요.

---

## Alias 기반 인덱스 전략

### blockchain_documents Alias

**핵심 개념:**
- `blockchain_documents`는 **Alias**(별칭)이며 실제 인덱스가 아님
- 모든 블록체인 관련 물리 인덱스를 포함하는 통합 alias
- 한 번의 쿼리로 모든 네트워크/엔티티 타입 검색 가능

**포함 엔티티:**
- BlockchainAccount (계정)
- BlockchainTransferAction (토큰 전송)
- BlockchainTradeAction (DEX 스왑)
- BlockchainBridgeDepositAction / WithdrawAction (브리지)
- UTXOMoveAction (Bitcoin)
- KYC Identity 데이터
- FungibleToken, NativeToken

**Spring Data Elasticsearch 통합:**
```kotlin
@Document(indexName = "blockchain_documents")
data class BlockchainDocument(...)
```

Application 코드에서는 `blockchain_documents` alias를 통해 검색하므로, 모든 물리 인덱스가 alias에 포함되어야 합니다.

---

## 네트워크별 인덱스 구조

### Ethereum

**계정:**
```
ethereum_mainnet_blockchain_account*
```

**액션:**
```
ethereum_mainnet_blockchain_transfer_action*       # 토큰 전송
ethereum_mainnet_blockchain_trade_action*          # DEX 스왑
ethereum_mainnet_blockchain_bridge_deposit_action* # 브리지 입금
ethereum_mainnet_blockchain_bridge_withdraw_action*# 브리지 출금
```

### Tron

**계정:**
```
tron_mainnet_blockchain_account*
```

**액션:**
```
tron_mainnet_blockchain_transfer_action*
tron_mainnet_blockchain_trade_action*
tron_mainnet_blockchain_bridge_deposit_action*
tron_mainnet_blockchain_bridge_withdraw_action*
```

### Bitcoin (UTXO 모델)

**계정:**
```
bitcoin_mainnet_blockchain_account*
```

**원본 데이터 (Elasticsearch 저장):**
```
bitcoin_mainnet_utxo_move_action*          # UTXO 트랜잭션 이동
bitcoin_mainnet_account_asset_movement*    # 계정별 자산 이동
bitcoin_mainnet_spent_utxo_record*         # 소비된 UTXO 기록
bitcoin_mainnet_utxo_record*               # 생성된 UTXO 기록
```

**가상 엔티티 (런타임 생성):**
- `BlockchainTransferAction`: AutoTrace/Graph API에서 동적 생성
- N-to-M 트랜잭션을 EVM 형식으로 변환
- Elasticsearch에 저장되지 않음

### 공통 인덱스

```
native_token                   # Native token information
ethereum_mainnet_fungible_token*  # ERC-20 tokens
tron_mainnet_fungible_token*      # TRC-20 tokens
```

---

## 인덱스 명명 규칙

### 기본 형식
```
{network}_{environment}_blockchain_{entity_type}*
```

**구성 요소:**
- `{network}`: ethereum, tron, bitcoin, polygon 등
- `{environment}`: mainnet, testnet
- `{entity_type}`: transfer_action, trade_action, account 등
- `*`: 날짜 범위 또는 기타 식별자

### 시간 기반 파티셔닝 패턴

#### 1. Backfill 있는 인덱스 (Ethereum, Tron)
```
ethereum_mainnet_blockchain_transfer_action_from20250201to20250214_20250201
                                            └──────┬──────┘ └───┬───┘
                                         backfill (무시)  starting_date (사용)
```

**특징:**
- `from...to...`: 데이터팀의 backfill 기록 (Investigation API는 무시)
- `_20250201`: starting_date (Investigation API가 사용하는 유일한 날짜)
- **실제 데이터 종료일**: ES 쿼리로 확인 필요
- 자동 alias 추가 지원

#### 2. Backfill 없는 인덱스 (Bitcoin, 또는 일부 Ethereum/Tron)
```
ethereum_mainnet_blockchain_transfer_action__20251028
                                            └┘ └───┬───┘
                                           빈공간  starting_date

bitcoin_mainnet_utxo_move_action__20250201
                                └┘ └───┬───┘
                               빈공간  starting_date
```

**특징:**
- `__`: backfill 작업이 아직 없음 (언더스코어 2개 연속)
- `_20251028`: starting_date (Investigation API가 사용하는 유일한 날짜)
- **실제 데이터 종료일**: ES 쿼리로 확인 필요
- Bitcoin은 현재 모두 이 패턴 (향후 backfill 시 패턴 변경 가능)

---

## Multi-Index 검색 패턴

### 단일 네트워크 검색

**Ethereum 전송 액션 조회:**
```json
{
  "index": "ethereum_mainnet_blockchain_transfer_action*",
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "transactionId"}},
            {"term": {"predicates.value_keyword": "0xabcd..."}}
          ]
        }
      }
    }
  }
}
```

### 다중 네트워크 검색

**전체 EVM 체인 검색:**
```json
{
  "index": [
    "ethereum_mainnet_blockchain_transfer_action*",
    "tron_mainnet_blockchain_transfer_action*"
  ],
  "query": { ... }
}
```

### Wildcard 패턴

**모든 전송 액션:**
```
*_mainnet_blockchain_transfer_action*
```

**특정 네트워크의 모든 액션:**
```
ethereum_mainnet_blockchain_*
```

---

## Alias 관리 및 트러블슈팅

### Known Issues

#### ⚠️ 새 인덱스의 Alias 누락 문제

**증상:**
- API에서 최신 데이터 조회 시 빈 결과 반환
- Elasticsearch에는 데이터 존재
- 특정 날짜 범위의 트랜잭션만 조회 불가

**원인:**
- 새로 생성된 인덱스가 `blockchain_documents` alias에 자동 추가되지 않음
- 특히 일단위 인덱스 (`__YYYYMMDD`) 패턴에서 빈번히 발생

**발견 사례 (2025-10-31):**
```bash
# 문제 인덱스
ethereum_mainnet_blockchain_transfer_action__20251028

# Alias 확인
curl "https://ES_URL/ethereum_mainnet_blockchain_transfer_action__20251028/_alias"
# 결과: { "aliases": {} }  ← 비어있음!

# 다른 일단위 인덱스들은 정상
ethereum_mainnet_blockchain_trade_action__20250127
# 결과: { "aliases": { "blockchain_documents": {} } }  ← 정상
```

### 트러블슈팅 절차

#### 1. Alias 누락 확인

```bash
# 특정 인덱스의 alias 확인
curl -u "$ES_USER:$ES_PASS" "$ES_URL/{index_name}/_alias"

# blockchain_documents alias에 포함된 모든 인덱스 확인
curl -u "$ES_USER:$ES_PASS" "$ES_URL/_alias/blockchain_documents" | jq 'keys'
```

#### 2. 인덱스 패턴으로 검색 테스트

```bash
# ES에 데이터 존재 확인 (alias 우회)
python scripts/es-query-tool/es_http_client.py search \
  "ethereum_mainnet_blockchain_transfer_action*" \
  -q '{
    "query": {
      "nested": {
        "path": "predicates",
        "query": {
          "bool": {
            "must": [
              {"term": {"predicates.name": "transactionId"}},
              {"term": {"predicates.value_keyword": "0x..."}}
            ]
          }
        }
      }
    },
    "size": 1
  }'
```

#### 3. Alias 수동 추가 (관리자 권한 필요)

```bash
# 누락된 인덱스를 blockchain_documents alias에 추가
curl -X POST "$ES_URL/_aliases" \
  -H 'Content-Type: application/json' \
  -d '{
    "actions": [
      {
        "add": {
          "index": "ethereum_mainnet_blockchain_transfer_action__20251028",
          "alias": "blockchain_documents"
        }
      }
    ]
  }'
```

#### 4. 추가 확인

```bash
# Alias 추가 후 재확인
curl -u "$ES_USER:$ES_PASS" \
  "$ES_URL/ethereum_mainnet_blockchain_transfer_action__20251028/_alias"

# API 테스트 (이제 정상 조회되어야 함)
curl "http://localhost:8000/api/v1/sessions/{sessionId}/graph/actions/transaction/0x..." \
  -H "Authorization: Bearer $TOKEN"
```

### Alias 관리 베스트 프랙티스

**1. 인덱스 생성 시 Alias 자동 추가**
- Index Template 사용
- ILM (Index Lifecycle Management) 정책 적용
- CI/CD 파이프라인에 alias 추가 스크립트 포함

**2. 정기적인 Alias 검증**
```bash
# 모든 transfer_action 인덱스 확인
python scripts/es-query-tool/es_http_client.py indices \
  "*_blockchain_transfer_action*" | \
  while read index docs; do
    echo "Checking $index..."
    curl -s "$ES_URL/$index/_alias" | jq -r "keys[]" | grep blockchain_documents || echo "  ❌ Missing alias!"
  done
```

**3. 모니터링 Alert 설정**
- 새 인덱스 생성 감지 시 alias 포함 여부 확인
- Alias 누락 시 Slack/Email 알림

---

## 쿼리 최적화 가이드

### 1. 인덱스 범위 최소화

**Bad:**
```
*_blockchain_*
```

**Good:**
```
ethereum_mainnet_blockchain_transfer_action*
```

### 2. 필수 필터 사용

**⚠️ 중요: predicates.name 필드명 주의**

Elasticsearch 매핑에서 `predicates.name`은 이미 `keyword` 타입입니다.

**❌ 잘못된 쿼리 (실패):**
```json
{
  "term": {
    "predicates.name.keyword": "transactionId"
  }
}
```

**✅ 올바른 쿼리:**
```json
{
  "term": {
    "predicates.name": "transactionId"
  }
}
```

### 3. Nested 쿼리 필수

Predicates 배열은 nested 타입이므로 반드시 nested 쿼리를 사용해야 합니다.

**Wrong:**
```json
{
  "query": {
    "term": {
      "predicates.value_keyword": "0xabcd..."
    }
  }
}
```

**Correct:**
```json
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "transactionId"}},
            {"term": {"predicates.value_keyword": "0xabcd..."}}
          ]
        }
      }
    }
  }
}
```

### 4. 날짜 범위 필터링

**Wrong (nested 없음):**
```json
{
  "range": {
    "predicates.value_date": {
      "gte": "2025-02-01",
      "lt": "2025-03-01"
    }
  }
}
```

**Correct:**
```json
{
  "nested": {
    "path": "predicates",
    "query": {
      "bool": {
        "must": [
          {"term": {"predicates.name": "blockTimestamp"}},
          {
            "range": {
              "predicates.value_date": {
                "gte": "2025-02-01T00:00:00.000Z",
                "lt": "2025-03-01T00:00:00.000Z"
              }
            }
          }
        ]
      }
    }
  }
}
```

### 5. _source 필터링

**Bad:**
```json
{
  "_source": true
}
```

**Good:**
```json
{
  "_source": ["entity_id", "predicates"]
}
```

---

## 코드에서 인덱스 사용

### Kotlin 예시

```kotlin
// 단일 네트워크
val index = "${network.lowercase()}_mainnet_blockchain_transfer_action*"

// 다중 네트워크
val indices = listOf("ethereum", "tron", "polygon")
    .map { "${it}_mainnet_blockchain_transfer_action*" }
    .joinToString(",")

// 쿼리 실행
val result = elasticsearchOperations.search(
    NativeQuery.builder()
        .withQuery(queryConverter.convertToQuery(queryBuilder.build()))
        .build(),
    BlockchainDocument::class.java
)
```

### Python 예시

```python
from es_http_client import ESHttpClient

# 환경변수 자동 로드 (ES_URL, ES_USER, ES_PASS)
client = ESHttpClient()

# Nested 쿼리
result = client.search(
    index="ethereum_mainnet_blockchain_transfer_action*",
    query={
        "query": {
            "nested": {
                "path": "predicates",
                "query": {
                    "bool": {
                        "must": [
                            {"term": {"predicates.name": "transactionId"}},
                            {"term": {"predicates.value_keyword": "0x..."}}
                        ]
                    }
                }
            }
        },
        "size": 10
    }
)
```

---

## 다음 단계

- ES 데이터 구조와 변환 과정을 이해하려면 → [데이터 모델 및 흐름](data-model.md)
- 날짜 기반 인덱스 최적화를 구현하려면 → [인덱스 최적화](optimization.md)
- 네트워크별 실제 데이터 예시를 확인하려면:
  - [Bitcoin UTXO Examples](indexes-dataset-examples/bitcoin-utxo-indexes-dataset-examples.md)
  - [Ethereum Examples](indexes-dataset-examples/ethereum-indexes-dataset-examples.md)
  - [Tron Examples](indexes-dataset-examples/tron-indexes-dataset-examples.md)

---

## 인덱스 관리 도구

### scripts/es-query-tool

```bash
# 인덱스 목록 조회
python scripts/es-query-tool/es_http_client.py indices "ethereum*"

# 문서 수 확인
python scripts/es-query-tool/es_http_client.py count "ethereum_mainnet_blockchain_transfer_action*"

# 샘플 데이터 조회
python scripts/es-query-tool/es_http_client.py search "ethereum*" -s 5

# 특정 쿼리 실행
python scripts/es-query-tool/es_http_client.py search "ethereum*" -s 10 \
  -q '{"query": {"match_all": {}}}'
```

자세한 사용법은 `scripts/es-query-tool/README.md` 참조.
