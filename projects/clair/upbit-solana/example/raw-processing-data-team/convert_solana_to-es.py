#!/usr/bin/env python3
"""
Solana 샘플 데이터를 Clair 온톨로지 ES 형식으로 변환하여 로컬 ES에 삽입
"""

import json
import requests
from datetime import datetime

ES_URL = "https://localhost:9200"
ES_USER = "elastic"
ES_PASS = "elastic"
INDEX_NAME = "solana_mainnet_blockchain_transfer_action__20251126"

def convert_timestamp(ts_str):
    """'2025-11-26 23:54:23.000' -> '2025-11-26T23:54:23.000Z'"""
    if not ts_str:
        return None
    try:
        dt = datetime.strptime(ts_str, "%Y-%m-%d %H:%M:%S.%f")
        return dt.strftime("%Y-%m-%dT%H:%M:%S.%f")[:-3] + "Z"
    except:
        return ts_str

def convert_value_to_bigint(value_str):
    """문자열 값을 bigint 형식으로 변환"""
    if not value_str:
        return {"v": "0", "v1": 0, "v2": 0, "v3": 0, "v4": 0, "v5": 0}

    try:
        v = int(value_str)
        # 간단하게 v1에만 값 저장 (실제로는 더 복잡한 분할 로직 필요)
        return {
            "v": str(v),
            "v1": v if v < 2**63 else v % (2**63),
            "v2": 0 if v < 2**63 else (v >> 63) % (2**63),
            "v3": 0,
            "v4": 0,
            "v5": 0
        }
    except:
        return {"v": value_str, "v1": 0, "v2": 0, "v3": 0, "v4": 0, "v5": 0}

def convert_record(record):
    """단일 레코드를 ES 형식으로 변환"""
    tx_hash = record.get("transaction_hash", "")
    trace_index = record.get("trace_index", -1)
    log_index = record.get("log_index", -1)

    from_address = record.get("from_address", "")
    to_address = record.get("to_address", "")
    token_address = record.get("token_address", "")

    block_timestamp = convert_timestamp(record.get("block_timestamp"))
    block_number = record.get("block_number", 0)

    value = record.get("value", "0")
    usd_value = record.get("usd_value")
    symbol = record.get("symbol", "")
    decimals = record.get("decimals")

    from_is_ca = record.get("from_is_ca", "EOA")
    to_is_ca = record.get("to_is_ca", "EOA")

    sort_order = record.get("_sort_order", "")

    # Entity ID 생성
    entity_id = f"https://clairx.ai/BlockchainTransferAction/.solana/{tx_hash}/{trace_index}/{log_index}"

    # Predicates 생성
    predicates = [
        {"name": "identifier", "value_keyword": entity_id},
        {"name": "logIndex", "value_long": log_index},
        {"name": "traceIndex", "value_long": trace_index},
        {"name": "transactionIndex", "value_long": 0},
        {"name": "network", "value_uri": "https://clairx.ai/BlockchainNetwork/.solana"},
        {"name": "blockNumber", "value_long": block_number},
        {"name": "transactionId", "value_keyword": tx_hash},
        {"name": "transaction", "value_uri": f"https://clairx.ai/BlockchainTransaction/.solana/{tx_hash}"},

        # Sender
        {"name": "sender.sameAs", "value_uri": f"https://clairx.ai/BlockchainAccount/.solana/{from_address}"},
        {"name": "sender.network", "value_uri": "https://clairx.ai/BlockchainNetwork/.solana"},
        {"name": "sender.accountAddress", "value_keyword": from_address},
        {"name": "sender.accountType", "value_keyword": f"https://clairx.ai/{'CA' if from_is_ca == 'CA' else 'EOA'}"},

        # Recipient
        {"name": "recipient.sameAs", "value_uri": f"https://clairx.ai/BlockchainAccount/.solana/{to_address}"},
        {"name": "recipient.network", "value_uri": "https://clairx.ai/BlockchainNetwork/.solana"},
        {"name": "recipient.accountAddress", "value_keyword": to_address},
        {"name": "recipient.accountType", "value_keyword": f"https://clairx.ai/{'CA' if to_is_ca == 'CA' else 'EOA'}"},

        # Amount
        {"name": "sentAmount.value", "value_bigint": convert_value_to_bigint(value)},
    ]

    # Timestamp
    if block_timestamp:
        predicates.append({"name": "blockTimestamp", "value_date": block_timestamp})
        predicates.append({"name": "endTime", "value_date": block_timestamp})

    # Token info (토큰 주소가 있는 경우)
    if token_address:
        predicates.append({
            "name": "sentAmount.asset.sameAs",
            "value_uri": f"https://clairx.ai/FungibleToken/.solana/{token_address}"
        })

    if symbol:
        predicates.append({"name": "sentAmount.asset.symbol", "value_keyword": symbol})

    if decimals is not None:
        predicates.append({"name": "sentAmount.asset.decimals", "value_long": decimals})

    # USD value
    if usd_value is not None:
        predicates.append({"name": "sentAmount.fiatEquivalent.value", "value_double": float(usd_value)})
        predicates.append({"name": "sentAmount.fiatEquivalent.currency", "value_keyword": "USD"})

    # ES document
    doc = {
        "entity_id": entity_id,
        "entity_type": "https://clairx.ai/BlockchainTransferAction",
        "graph": "https://clairx.ai/graph/solana/mainnet",
        "predicates": predicates,
        "sort_order": sort_order if sort_order else f"{block_number:015d}{trace_index:06d}{log_index:06d}",
        "updated_at": datetime.utcnow().isoformat() + "Z"
    }

    return entity_id, doc

def main():
    # JSON 파일 읽기
    input_file = "/Users/darakim/Documents/Projects/clair-service-api-v2/clair-solana-sample.json"

    print(f"Reading {input_file}...")
    with open(input_file, 'r') as f:
        records = json.load(f)

    print(f"Found {len(records)} records")

    # 기존 인덱스 삭제 후 재생성
    print(f"\nRecreating index {INDEX_NAME}...")

    # 삭제
    requests.delete(
        f"{ES_URL}/{INDEX_NAME}",
        auth=(ES_USER, ES_PASS),
        verify=False
    )

    # 매핑과 함께 생성
    mapping = {
        "mappings": {
            "properties": {
                "entity_id": {"type": "keyword"},
                "entity_type": {"type": "keyword"},
                "graph": {"type": "keyword"},
                "predicates": {
                    "type": "nested",
                    "properties": {
                        "name": {"type": "keyword"},
                        "value_bigint": {
                            "properties": {
                                "v": {"type": "keyword"},
                                "v1": {"type": "long"},
                                "v2": {"type": "long"},
                                "v3": {"type": "long"},
                                "v4": {"type": "long"},
                                "v5": {"type": "long"}
                            }
                        },
                        "value_date": {"type": "date"},
                        "value_double": {"type": "double"},
                        "value_keyword": {"type": "keyword"},
                        "value_long": {"type": "long"},
                        "value_string": {"type": "text"},
                        "value_uri": {"type": "keyword"}
                    }
                },
                "sort_order": {"type": "keyword"},
                "updated_at": {"type": "date"}
            }
        }
    }

    resp = requests.put(
        f"{ES_URL}/{INDEX_NAME}",
        auth=(ES_USER, ES_PASS),
        json=mapping,
        verify=False
    )
    print(f"Create index: {resp.status_code}")

    # Bulk insert
    print(f"\nInserting {len(records)} documents...")

    bulk_data = []
    for i, record in enumerate(records):
        entity_id, doc = convert_record(record)

        # Bulk action
        action = {"index": {"_index": INDEX_NAME, "_id": entity_id}}
        bulk_data.append(json.dumps(action))
        bulk_data.append(json.dumps(doc))

        # 1000개씩 배치 처리
        if (i + 1) % 1000 == 0:
            bulk_body = '\n'.join(bulk_data) + '\n'
            resp = requests.post(
                f"{ES_URL}/_bulk",
                auth=(ES_USER, ES_PASS),
                headers={"Content-Type": "application/x-ndjson"},
                data=bulk_body,
                verify=False
            )
            result = resp.json()
            errors = result.get("errors", False)
            print(f"  Inserted {i+1} records... (errors: {errors})")
            bulk_data = []

    # 남은 데이터 처리
    if bulk_data:
        bulk_body = '\n'.join(bulk_data) + '\n'
        resp = requests.post(
            f"{ES_URL}/_bulk",
            auth=(ES_USER, ES_PASS),
            headers={"Content-Type": "application/x-ndjson"},
            data=bulk_body,
            verify=False
        )
        result = resp.json()
        errors = result.get("errors", False)
        print(f"  Inserted final batch... (errors: {errors})")

    # 결과 확인
    resp = requests.get(
        f"{ES_URL}/{INDEX_NAME}/_count",
        auth=(ES_USER, ES_PASS),
        verify=False
    )
    count = resp.json().get("count", 0)
    print(f"\nDone! Total documents in index: {count}")

if __name__ == "__main__":
    import urllib3
    urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)
    main()
