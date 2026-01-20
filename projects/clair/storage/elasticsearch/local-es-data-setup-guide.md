---
title: Local Elasticsearch 데이터 적재 가이드
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/storage"
---
# Local Elasticsearch 데이터 적재 가이드

## TL;DR

**PRD ES → Local ES**로 샘플 데이터 복사하는 가이드입니다.

- **목적**: 로컬에서 **실제 프로덕션 데이터 구조**로 개발/테스트
- **도구**: **scripts/es-query-tool**의 ESHttpClient
- **필요조건**: Local ES 실행 (localhost:9200), Python 환경

## 개요

이 문서는 PRD Elasticsearch에서 Local Elasticsearch로 샘플 데이터를 복사하는 전체 프로세스를 설명합니다.

**목적**: 로컬 개발 환경에서 실제 프로덕션 데이터 구조를 사용하여 테스트 및 개발 가능

**데이터 소스**: PRD ES (접속 정보는 팀 내부에서 공유)
**데이터 타겟**: Local ES (https://localhost:9200)

---

## 전제 조건

### 1. Local Elasticsearch 설치 및 실행

```bash
# Elasticsearch 9.0 실행 중이어야 함
curl -s "https://localhost:9200" -u elastic:elastic -k
```

### 2. Python 환경

```bash
# scripts/es-query-tool의 ESHttpClient 사용
cd scripts/es-query-tool
python3 -c "from es_http_client import ESHttpClient; print('OK')"
```

---

## 데이터 복사 프로세스

### 1단계: Transfer Action 데이터 복사

**대상 체인**: Bitcoin, Ethereum, Tron
**데이터 양**: 체인당 ~5GB
**스크립트**: `scripts/es-data-copy/copy_blockchain_data.py`

```bash
# 모든 체인 복사 (Bitcoin, Ethereum, Tron)
python scripts/es-data-copy/copy_blockchain_data.py --all --size-gb 5 --target-date 2025-02-28

# 특정 체인만 복사
python scripts/es-data-copy/copy_blockchain_data.py --chain ethereum --size-gb 5 --target-date 2025-02-28
```

**생성되는 인덱스**:
- `bitcoin_mainnet_account_asset_movement_sample`
- `ethereum_mainnet_blockchain_transfer_action_sample`
- `tron_mainnet_blockchain_transfer_action_sample`
- `ethereum_mainnet_blockchain_account_sample` (1.5M+ docs)
- `tron_mainnet_blockchain_account_sample` (6M+ docs)

**중요**: `--target-date` 옵션으로 특정 날짜의 데이터를 복사합니다. 예: `2025-02-28`

---

### 2단계: Trade/Bridge Action 데이터 복사

**대상 데이터**: TradeAction, BridgeDepositAction, BridgeWithdrawAction
**데이터 양**: 각 인덱스당 10,000 docs
**스크립트**: `scripts/es-data-copy/copy_trade_bridge_data.py`

```bash
# 모든 타입 복사
python scripts/es-data-copy/copy_trade_bridge_data.py --type all --chain all --max-docs 10000 --batch-size 500

# 특정 타입만 복사
python scripts/es-data-copy/copy_trade_bridge_data.py --type trade --chain ethereum --max-docs 10000
```

**생성되는 인덱스**:
- `ethereum_mainnet_blockchain_trade_action__20250127_sample`
- `tron_mainnet_blockchain_trade_action__20240101_sample`
- `ethereum_mainnet_blockchain_bridge_deposit_action__20240101_sample`
- `tron_mainnet_blockchain_bridge_deposit_action__20240101_sample`
- `ethereum_mainnet_blockchain_bridge_withdraw_action__20240101_sample`
- `tron_mainnet_blockchain_bridge_withdraw_action__20240101_sample`

---

### 3단계: Entity Tag 데이터 복사

**대상**: `entity_tag` 인덱스
**용도**: 태그 정보 (CEX, DEX, Mixer 등)

```python
python3 << 'EOF'
import sys
from pathlib import Path
sys.path.insert(0, str(Path("scripts/es-query-tool")))

from es_http_client import ESHttpClient

# PRD ES 연결 (크레덴셜은 .env 파일 또는 환경변수에서 로드)
# 📖 scripts/es-query-tool/README.md 참조
import os
prd_client = ESHttpClient(
    base_url=os.getenv("ES_URL"),
    username=os.getenv("ES_USER"),
    password=os.getenv("ES_PASS"),
    verify_ssl=False
)

# Local ES 연결
local_client = ESHttpClient(
    base_url="https://localhost:9200",
    username="elastic",
    password="elastic",
    verify_ssl=False
)

# 1. entity_tag 매핑 복사
print("📋 Fetching mapping from PRD ES...")
mapping_response = prd_client.request("GET", "/entity_tag/_mapping")
mapping = mapping_response["entity_tag"]["mappings"]

# 기존 인덱스 삭제 (있다면)
try:
    local_client.request("DELETE", "/entity_tag")
    print("✅ Deleted existing entity_tag index")
except:
    pass

# 새 인덱스 생성
print("🔨 Creating entity_tag index...")
local_client.request("PUT", "/entity_tag", body={"mappings": mapping})
print("✅ entity_tag index created with PRD mapping")

# 2. 샘플 데이터 복사 (10,000건)
print("\n📊 Copying sample data...")
scroll_query = {
    "size": 500,
    "query": {"match_all": {}},
    "_source": True
}

scroll_response = prd_client.request(
    "POST",
    "/entity_tag/_search?scroll=5m",
    body=scroll_query
)

scroll_id = scroll_response["_scroll_id"]
hits = scroll_response["hits"]["hits"]
total_copied = 0
max_docs = 10000

while hits and total_copied < max_docs:
    bulk_body = []
    for hit in hits:
        if total_copied >= max_docs:
            break
        bulk_body.append({"index": {"_index": "entity_tag", "_id": hit["_id"]}})
        bulk_body.append(hit["_source"])
        total_copied += 1

    if bulk_body:
        local_client.bulk(bulk_body)
        print(f"   Copied: {total_copied} / {max_docs} docs")

    if total_copied < max_docs:
        scroll_response = prd_client.request(
            "POST",
            "/_search/scroll",
            body={"scroll": "5m", "scroll_id": scroll_id}
        )
        scroll_id = scroll_response["_scroll_id"]
        hits = scroll_response["hits"]["hits"]
    else:
        break

# 스크롤 정리
try:
    prd_client.request("DELETE", "/_search/scroll", body={"scroll_id": scroll_id})
except:
    pass

local_client.refresh("entity_tag")
final_count = local_client.count("entity_tag")
print(f"✅ entity_tag copy completed: {final_count} docs")
EOF
```

---

### 4단계: BlockchainAccount 데이터 생성

**중요**: BlockchainAccount는 PRD ES에서 직접 복사하지 않고, **Local ES의 TransferAction에서 추출**합니다.

**이유**:
- PRD ES BlockchainAccount: 2.6B docs (방대한 용량)
- Local ES 방식: TransferAction의 sender/recipient에서 unique 계정만 추출 → ~1.5M docs (99.7% 절감)
- **데이터 일관성**: Local ES의 TransferAction과 1:1 매칭 보장

**스크립트**: `scripts/es-data-copy/extract_blockchain_accounts.py`

```bash
# TransferAction에서 BlockchainAccount 추출
python scripts/es-data-copy/extract_blockchain_accounts.py
```

**동작 방식**:
1. Local ES의 TransferAction 문서를 Scroll API로 순회
2. `sender.accountAddress`와 `recipient.accountAddress` 추출
3. Unique 계정 주소만 수집 (중복 제거)
4. PRD ES의 BlockchainAccount 매핑을 적용하여 인덱스 생성
5. 각 계정에 대해 BlockchainAccount 문서 생성 및 삽입

**생성되는 인덱스**:
- `ethereum_mainnet_blockchain_account_sample`
- `tron_mainnet_blockchain_account_sample`

**예상 결과**:
- Ethereum: ~300K-1.5M accounts (TransferAction 데이터 양에 따라)
- Tron: ~1.2M-6M accounts

---

### 5단계: KYC 데이터 생성 (Knowledge Graph POC용)

**목적**: Knowledge Graph POC를 위한 KYC 샘플 데이터 생성

**스크립트**: `scripts/es-data-copy/generate_kyc_data.py`

```bash
# KYC 샘플 데이터 생성
python scripts/es-data-copy/generate_kyc_data.py
```

**생성되는 엔티티**:
- **ServiceUser**: 50명 (Upbit 30명, Bithumb 20명)
- **Place**: 10개 (서울 주요 구)
- **Organization**: 5개 (IT, 금융, 디자인 등)
- **Service**: 2개 (Upbit, Bithumb)

**주요 기능**:
1. 한국 이름 자동 생성 (20개 성 × 30개 이름)
2. Local ES의 실제 BlockchainAccount와 연결 (랜덤 추출)
3. Clair Ontology 구조 준수 (`entity_id`, `entity_type`, `predicates`)
4. `kyc_identity_sample` 인덱스 생성

**데이터 구조 예시**:
```json
{
  "entity_id": "https://clairx.ai/ServiceUser/upbit/user_001",
  "entity_type": "https://clairx.ai/ServiceUser",
  "graph": "https://clairx.ai/graph/kyc/korea",
  "predicates": [
    {"name": "schema:name", "value_keyword": "김민수"},
    {"name": "clair:userId", "value_keyword": "upbit_user_001"},
    {"name": "schema:homeLocation", "value_uri": "https://clairx.ai/Place/seoul_gangnam"},
    {"name": "schema:worksFor", "value_uri": "https://clairx.ai/Organization/tech_corp"},
    {"name": "schema:memberOf", "value_uri": "https://clairx.ai/Service/upbit"},
    {"name": "clair:hasBlockchainAccount", "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x742d..."}
  ]
}
```

**검증 시나리오 지원**:
- **자전거래 탐지**: 동일 사용자의 여러 계정 간 순환 거래 패턴
- **조직 내부 거래**: 같은 회사 직원 간 블록체인 거래 탐지

---

### 6단계: Elasticsearch Aliases 설정

PRD ES와 동일한 alias 구조를 Local ES에 생성합니다.

```bash
python scripts/es-data-copy/setup_local_es_aliases.py
```

**생성되는 Aliases**:
- `blockchain_documents`: 모든 블록체인 데이터 통합 alias (TransferAction, TradeAction, BridgeAction, **BlockchainAccount** 포함)
- `bitcoin_mainnet_blockchain_transfer_action`
- `ethereum_mainnet_blockchain_transfer_action`
- `tron_mainnet_blockchain_transfer_action`
- `ethereum_mainnet_blockchain_trade_action`
- `tron_mainnet_blockchain_trade_action`
- `ethereum_mainnet_blockchain_account`
- `tron_mainnet_blockchain_account`
- 기타 Bridge 관련 aliases

---

## ⚠️ 중요: _id와 entity_id 필드 규칙

### 핵심 원칙: `_id` = `entity_id` (항상 동일, URL 형식)

**모든 데이터에서 `_id`와 `entity_id`는 동일해야 합니다.**

```json
{
  "_id": "https://clairx.ai/Organization/.korea/6708702507",
  "_source": {
    "entity_id": "https://clairx.ai/Organization/.korea/6708702507"
  }
}
```

### Spring Data ES 매핑

```kotlin
@Document(indexName = "blockchain_documents")
data class BlockchainDocument(
    /**
     * ES 문서 ID (_id)
     * @Id 애노테이션으로 ES의 _id 필드와 매핑
     * entity_id와 항상 동일한 값이어야 함
     */
    @Id
    val documentId: String? = null,

    /**
     * Entity ID (entity_id 필드)
     * 모든 연결의 기준점 - URL 형식 필수
     */
    @Field(type = FieldType.Keyword, name = "entity_id")
    val entityId: String,
    // ...
)
```

**왜 `@Id`와 `entity_id`를 분리했나?**
- Spring Data ES는 `@Id` 필드에 ES `_id` 값을 매핑
- 만약 `@Id`와 `@Field(name = "entity_id")`가 같은 필드에 있으면,
  잘못 적재된 데이터(예: underscore 인코딩된 `_id`)가 `entityId`로 들어올 수 있음
- 분리하면 `entityId`는 항상 `entity_id` 필드에서 읽어 안전

### Bulk API 사용 시

```python
# ✅ 올바른 방법: _id = entity_id
bulk_body.append({"index": {"_index": target_index, "_id": doc["entity_id"]}})
bulk_body.append(doc)

# ❌ 잘못된 방법: underscore 인코딩 (하지 마세요!)
# doc_id = doc["entity_id"].replace("/", "_").replace(":", "_")  # WRONG!
```

### 검증 방법

```bash
# _id와 entity_id가 동일한지 확인
curl -s "https://localhost:9200/blockchain_documents/_search?size=1" -u elastic:elastic -k \
  | jq '{_id: .hits.hits[0]._id, entity_id: .hits.hits[0]._source.entity_id}'

# 결과: 두 값이 동일해야 함
# {
#   "_id": "https://clairx.ai/Organization/.korea/6708702507",
#   "entity_id": "https://clairx.ai/Organization/.korea/6708702507"
# }
```

### ⚠️ 절대 주의사항

**`entity_id`는 모든 연결의 기준점입니다!**
- 온톨로지 관계 (`value_uri`)는 `entity_id` 기준
- SPARQL 쿼리 바인딩은 `entity_id` 기준
- API 응답의 식별자는 `entity_id` 기준
- **`_id`도 `entity_id`와 동일해야 함** (URL 형식)

---

## 스크립트 구조

### 1. copy_blockchain_data.py

**주요 기능**:
- 네트워크별 인덱스 자동 탐색 (Bitcoin, Ethereum, Tron)
- PRD ES에서 매핑 복사 및 Local ES에 인덱스 생성
- Scroll API를 사용한 대용량 데이터 복사
- 목표 크기(GB) 기반 문서 수 계산
- `_id` 보존 (Spring Data Elasticsearch 호환성)

**핵심 코드**:
```python
# Bulk 작업 준비 (_id 필수!)
bulk_ops = []
for hit in hits:
    bulk_ops.append({"index": {"_index": target_index, "_id": hit["_id"]}})
    bulk_ops.append(hit["_source"])
```

### 2. copy_trade_bridge_data.py

**주요 기능**:
- TradeAction, BridgeDepositAction, BridgeWithdrawAction 복사
- 고정된 인덱스명 사용 (날짜 suffix 포함)
- 최대 문서 수 제한 (기본 10,000)
- `_id` 보존

### 3. extract_blockchain_accounts.py

**주요 기능**:
- **Local ES의 TransferAction에서 계정 추출** (PRD ES에서 복사하지 않음)
- sender.accountAddress와 recipient.accountAddress 추출
- Unique 계정만 수집 (중복 제거)
- PRD ES 매핑 적용
- 99.7% 용량 절감 (2.6B docs → ~1.5M docs)

**핵심 코드**:
```python
# Unique 계정 수집
unique_accounts = set()
for hit in hits:
    for pred in hit["_source"]["predicates"]:
        if pred["name"] == "sender.accountAddress":
            unique_accounts.add(pred["value_keyword"].lower())
        elif pred["name"] == "recipient.accountAddress":
            unique_accounts.add(pred["value_keyword"].lower())
```

### 4. generate_kyc_data.py

**주요 기능**:
- **Knowledge Graph POC용 KYC 샘플 데이터 생성**
- Local ES의 실제 BlockchainAccount 랜덤 추출
- ServiceUser, Place, Organization, Service 엔티티 생성
- 한국 이름 자동 생성 (Faker 없이 직접 구현)
- Clair Ontology 구조 준수

**생성 데이터**:
- ServiceUser: 50명 (각 1~3개의 BlockchainAccount 연결)
- Place: 10개 (서울 주요 구)
- Organization: 5개
- Service: 2개 (Upbit, Bithumb)

### 5. setup_local_es_aliases.py

**주요 기능**:
- `*_sample` 패턴 인덱스 자동 탐색
- PRD ES와 동일한 Alias 규칙 적용
- 체인별, 액션별 alias 생성
- `blockchain_documents` 통합 alias 생성

---

## 전체 적재 자동화

모든 단계를 한 번에 실행하려면:

```bash
# 1. Transfer Action 복사 (백그라운드)
python scripts/es-data-copy/copy_blockchain_data.py --all --size-gb 5 --target-date 2025-02-28 &

# 2. Trade/Bridge 복사 (백그라운드)
python scripts/es-data-copy/copy_trade_bridge_data.py --type all --chain all --max-docs 10000 --batch-size 500 &

# 3. Entity Tag 복사 (위의 Python 스크립트 실행)

# 4. BlockchainAccount 추출 (Transfer Action 완료 후)
wait  # Transfer Action 복사 완료 대기
python scripts/es-data-copy/extract_blockchain_accounts.py

# 5. KYC 데이터 생성 (Knowledge Graph POC용, 선택사항)
python scripts/es-data-copy/generate_kyc_data.py

# 6. 모든 작업이 완료되면 Alias 설정
python scripts/es-data-copy/setup_local_es_aliases.py
```

---

## 재적재 (Re-index)

기존 데이터를 삭제하고 다시 적재해야 할 경우:

```python
# 모든 샘플 인덱스 삭제
python3 << 'EOF'
import sys
from pathlib import Path
sys.path.insert(0, str(Path("scripts/es-query-tool")))

from es_http_client import ESHttpClient

local_client = ESHttpClient(
    base_url="https://localhost:9200",
    username="elastic",
    password="elastic",
    verify_ssl=False
)

print("🗑️  Deleting all sample indices...")
indices = local_client.indices("*_sample")

for idx in indices:
    index_name = idx["index"]
    try:
        local_client.request("DELETE", f"/{index_name}")
        print(f"   ✅ Deleted: {index_name}")
    except Exception as e:
        print(f"   ❌ Failed: {index_name}")
EOF

# 그 다음 위의 복사 스크립트 재실행
```

---

## 최종 검증

### 1. 인덱스 목록 확인

```bash
curl -s "https://localhost:9200/_cat/indices/*_sample?v" -u elastic:elastic -k
```

**예상 결과**:
```
health status index                                                               docs.count store.size
green  open   bitcoin_mainnet_account_asset_movement_sample                       1,700,000  1.4gb
green  open   ethereum_mainnet_blockchain_transfer_action_sample                  1,000,000  1.1gb
green  open   tron_mainnet_blockchain_transfer_action_sample                      1,300,000  1.7gb
yellow open   ethereum_mainnet_blockchain_trade_action__20250127_sample           10,000     20mb
yellow open   tron_mainnet_blockchain_trade_action__20240101_sample               10,000     18mb
yellow open   ethereum_mainnet_blockchain_bridge_deposit_action__20240101_sample  10,000     17mb
yellow open   tron_mainnet_blockchain_bridge_deposit_action__20240101_sample      10,000     15mb
yellow open   ethereum_mainnet_blockchain_bridge_withdraw_action__20240101_sample 10,000     17mb
yellow open   tron_mainnet_blockchain_bridge_withdraw_action__20240101_sample     10,000     15mb
yellow open   entity_tag                                                          10,000     500kb
```

### 2. Alias 확인

```bash
# blockchain_documents alias에 포함된 인덱스 확인
curl -sk -u elastic:elastic "https://localhost:9200/*/_alias/blockchain_documents" | python3 -c "import sys, json; data = json.load(sys.stdin); print('\\n'.join(sorted(data.keys())))"
```

**예상 결과** (blockchain_documents alias에 포함된 인덱스):
```
bitcoin_mainnet_account_asset_movement_sample
bitcoin_mainnet_spent_utxo_record_sample
bitcoin_mainnet_utxo_move_action_sample
bitcoin_mainnet_utxo_record_sample
ethereum_mainnet_blockchain_account_sample          ← BlockchainAccount (중요)
ethereum_mainnet_blockchain_transfer_action_sample
ethereum_mainnet_blockchain_trade_action_*
ethereum_mainnet_blockchain_bridge_*
kyc_identity_sample                                  ← ServiceUser, Place, etc.
tron_mainnet_blockchain_account_sample              ← BlockchainAccount (중요)
tron_mainnet_blockchain_transfer_action_sample
...
```

**⚠️ 중요**: KYC 쿼리 동작을 위해 다음 인덱스들이 반드시 `blockchain_documents` alias에 포함되어야 합니다:
- `kyc_identity_sample` (ServiceUser)
- `ethereum_mainnet_blockchain_account_sample` (BlockchainAccount)
- `tron_mainnet_blockchain_account_sample` (BlockchainAccount)
- `*_blockchain_transfer_action_sample` (TransferAction)

### 3. 샘플 데이터 확인

```bash
# Ethereum Transfer Action 샘플 1개 조회
curl -s "https://localhost:9200/ethereum_mainnet_blockchain_transfer_action_sample/_search?size=1&pretty" -u elastic:elastic -k

# ⚠️ 중요: _id와 entity_id가 동일한지 확인
# 둘 다 "https://clairx.ai/..." 형식이어야 함
```

---

## 트러블슈팅

### 1. Connection refused

```bash
# Local ES가 실행 중인지 확인
curl -s "https://localhost:9200" -u elastic:elastic -k
```

### 2. SSL 인증서 오류

```python
# ESHttpClient에서 verify_ssl=False 사용
local_client = ESHttpClient(
    base_url="https://localhost:9200",
    username="elastic",
    password="elastic",
    verify_ssl=False  # ← 이 옵션 필수
)
```

### 3. entityId가 자동 생성 ID로 설정됨

**원인**: Bulk API에서 `_id`를 명시하지 않음

**해결**:
1. 해당 인덱스 삭제
2. `copy_*.py` 스크립트에서 `_id` 설정 확인
3. 재실행

```python
# 이 라인이 있는지 확인
bulk_ops.append({"index": {"_index": target_index, "_id": hit["_id"]}})
```

### 4. 용량 부족

```bash
# 디스크 공간 확인
df -h

# 필요 시 --size-gb 값 조정
python scripts/es-data-copy/copy_blockchain_data.py --all --size-gb 2  # 2GB로 축소
```

---

---

## 다음 단계

- 샘플 데이터 상세 가이드가 필요하면 → [Local ES 샘플 데이터 가이드](./indexes-dataset-examples/local-es-samples/local-es-sample-data-guide.md)
- ES 데이터 저장 구조 파악하려면 → [데이터 모델](./data-model.md)
- 전체 인덱스 전략 확인하려면 → [Elasticsearch 인덱스 전략](./elasticsearch.md)
