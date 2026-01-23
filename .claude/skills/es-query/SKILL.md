---
name: es-query
description: |
  Elasticsearch 쿼리 실행 skill. ES 인덱스 조회, 문서 검색, 카운트 등.
  트리거: "ES 쿼리", "인덱스 조회", "ES에서 검색", "/es-query"
allowed-tools: Bash(python:*), Bash(cd:*), Read
---

# Elasticsearch Query Skill

Clair 프로젝트의 Elasticsearch에 직접 쿼리를 실행합니다.

## 파일 구조

```
/Users/ethan.kang/agentic-knowledge-base-by-seongsu/.claude/skills/es-query/
├── SKILL.md           # 이 파일
├── .env               # PRD ES 크레덴셜 (자동 로드)
└── es_http_client.py  # ES HTTP 클라이언트
```

## 환경

| 환경 | 용도 | 설정 |
|------|------|------|
| **PRD ES** | 프로덕션 데이터 **(기본)** | `https://61.111.3.102:9015` (dara 계정, **HTTPS**) |
| **Local ES** | 로컬 개발용 | `http://localhost:9200` (HTTP) |

## 사용법

### 기본 (PRD ES - .env 파일 자동 로드)

```bash
cd /Users/ethan.kang/agentic-knowledge-base-by-seongsu/.claude/skills/es-query

# 인덱스 목록
python es_http_client.py indices "ethereum*"

# 문서 검색
python es_http_client.py search "ethereum_mainnet_blockchain_transfer_action*" -s 5

# 문서 카운트
python es_http_client.py count "tron_mainnet_blockchain_transfer_action*"
```

### Local ES 사용 시

```bash
cd /Users/ethan.kang/agentic-knowledge-base-by-seongsu/.claude/skills/es-query

ES_URL="http://localhost:9200" \
ES_USER="elastic" \
ES_PASS="elastic" \
python es_http_client.py indices "korea_*"
```

## Python 코드 사용

```python
import sys
sys.path.insert(0, '~/.claude/skills/es-query')
from es_http_client import ESHttpClient

# .env 파일 자동 로드 (PRD ES)
client = ESHttpClient()

# 인덱스 조회
indices = client.indices("ethereum*")
for idx in indices[:10]:
    print(f"{idx['index']}: {idx.get('docs.count', 'N/A')} docs")

# Nested 쿼리 (Clair 온톨로지 구조)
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

## 주요 인덱스 패턴

| 네트워크 | 인덱스 패턴 |
|----------|-------------|
| Ethereum | `ethereum_mainnet_blockchain_transfer_action*` |
| Tron | `tron_mainnet_blockchain_transfer_action*` |
| Bitcoin | `bitcoin_mainnet_utxo_move_action*` |
| Polygon | `polygon_mainnet_blockchain_transfer_action*` |

## 주의사항

- **predicates.name은 이미 keyword 타입** - `.keyword` 붙이지 말 것
  - ❌ `predicates.name.keyword`
  - ✅ `predicates.name`
- **모든 네트워크에서 Nested 쿼리 필수**
- **Bitcoin UTXO도 predicates 구조 사용**

## 관련 문서

- [ES Query Tool README](~/clair/clair-service-api-v2/scripts/es-query-tool/README.md)
- [Elasticsearch Hub](projects/clair/storage/elasticsearch/elasticsearch.md)
