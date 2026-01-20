---
title: Elasticsearch 성능 분석 요약 (Tron vs Ethereum)
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/storage"
---
# Elasticsearch 성능 분석 요약 (Tron vs Ethereum)

## TL;DR

Tron이 Ethereum보다 13배 느린 원인 분석입니다.

- **핵심 원인**: 스캔 샤드 수 차이 (Tron 270개 vs Ethereum 88개)
- **이유**: Ethereum은 우연한 해시 충돌로 Shard 0에 데이터 집중 → Can Match Phase가 61.7% 스킵
- **해결책**: 시간 범위 필터 추가로 스캔 인덱스 95% 감소 가능

## 작성 날짜
2025-01-10

## 분석 대상
- **ES 서버**: PRD ES (접속 정보는 팀 내부에서 공유)
- **Tron 쿼리**: 1.453초
- **Ethereum 쿼리**: 0.109초
- **성능 차이**: 13.3배 (Tron이 느림)

---

## 🎯 핵심 결론

### Tron이 느린 이유

**원인: 스캔 샤드 수 차이 (3.1배)**

| 항목 | Tron | Ethereum | 비율 |
|------|------|----------|------|
| **스캔 샤드 수** | 270개 | 88개 | 3.1배 |
| 인덱스 수 | 54개 | 46개 | 1.2배 |
| 샤드/인덱스 | 5.0개 | 1.9개 | 2.6배 ⭐ |
| 평균 샤드 실행 시간 | 753ms | 53ms | 14.2배 |
| 총 실행 시간 | 203,440ms | 4,677ms | 43.5배 |

### 왜 스캔 샤드 수가 다른가?

**Shard Routing + Can Match Phase의 우연한 조합**

```
Ethereum (88개 샤드만 스캔):
  1. 샤드 라우팅: 주소의 문서들이 우연히 Shard 0에 집중 저장
     → hash(doc_id) % 5 = 0 (우연한 해시 충돌)

  2. Can Match Phase: ES가 "Shard 0에만 데이터 있음" 인식
     → 34개 인덱스에서 Shard 0만 스캔, 나머지 4개 스킵

  3. 결과: 142개 샤드 스킵 (61.7% 절감) ✅

Tron (270개 샤드 모두 스캔):
  1. 샤드 라우팅: 주소의 문서들이 여러 샤드에 분산 저장
     → hash(doc_id) % 5 = 다양한 값

  2. Can Match Phase: ES가 "모든 샤드 확인 필요" 판단
     → 54개 인덱스에서 5개 샤드 모두 스캔

  3. 결과: 스킵 없음 (0% 절감) ❌
```

---

## 📊 Profile API 분석 결과

### 1. 샤드 스캔 수

```bash
# Wildcard 쿼리
tron_mainnet_blockchain_transfer_action*
ethereum_mainnet_blockchain_transfer_action*

# 이론상 스캔 샤드 수
Tron: 54 indices × 5 shards = 270개
Ethereum: 46 indices × 5 shards = 230개

# 실제 스캔 샤드 수 (Profile API 결과)
Tron: 270개 (스킵 없음)
Ethereum: 88개 (142개 스킵!)
```

### 2. Shard ID 분포

```
Tron (완전 균등):
  Shard 0: 54회 (20.0%)
  Shard 1: 54회 (20.0%)
  Shard 2: 54회 (20.0%)
  Shard 3: 54회 (20.0%)
  Shard 4: 54회 (20.0%)
  → 변동계수(CV): 0.0%

Ethereum (Shard 0 집중):
  Shard 0: 46회 (52.3%) ⭐
  Shard 1: 12회 (13.6%)
  Shard 2: 12회 (13.6%)
  Shard 3:  9회 (10.2%)
  Shard 4:  9회 (10.2%)
  → 변동계수(CV): 90.6%
```

### 3. 인덱스별 스캔 패턴

```
Tron:
  5개 샤드 스캔: 54개 인덱스 (100%)
  1개 샤드 스캔: 0개 인덱스

Ethereum:
  5개 샤드 스캔: 9개 인덱스 (20%)
  3개 샤드 스캔: 3개 인덱스
  1개 샤드 스캔: 34개 인덱스 (74%) ⭐
```

**핵심:** Ethereum은 34개 인덱스에서 **Shard 0번만** 스캔!

---

## 🔍 주요 개념 설명

### 0. Profile API

**정의:** 쿼리 실행 계획을 상세히 보여주는 디버깅 도구

**기본 사용법:**
```json
GET /index/_search
{
  "profile": true,  // ⭐ 이 한 줄만 추가!
  "query": {
    "term": {"field": "value"}
  }
}
```

**응답 구조:**
```json
{
  "hits": { ... },          // 일반 검색 결과
  "profile": {              // ⭐ 실행 계획
    "shards": [             // 샤드별 정보
      {
        "id": "[node][index][shard_id]",
        "shard_id": 0,
        "index": "ethereum_mainnet_...",
        "searches": [
          {
            "query": [...],           // 쿼리 실행 트리
            "rewrite_time": 95688,    // 쿼리 재작성 시간 (ns)
            "collector": [...]        // 결과 수집 정보
          }
        ]
      }
    ]
  }
}
```

**Python 예제:**
```python
from es_http_client import ESHttpClient

client = ESHttpClient()

query = {
    "profile": True,  # Profile 활성화
    "query": {
        "nested": {
            "path": "predicates",
            "query": {
                "bool": {
                    "must": [
                        {"term": {"predicates.name": "sender.sameAs"}},
                        {"term": {"predicates.value_keyword": "0x123..."}}
                    ]
                }
            }
        }
    },
    "size": 10
}

result = client.search("ethereum_mainnet_*", query)

# 샤드 스캔 수 확인
shards_scanned = len(result['profile']['shards'])
print(f"Scanned {shards_scanned} shards")

# Shard ID 분포 확인
from collections import Counter
shard_ids = [s['shard_id'] for s in result['profile']['shards']]
print(Counter(shard_ids))
```

**주요 확인 사항:**
- ✅ 스캔된 샤드 수 (`len(profile['shards'])`)
- ✅ Shard ID 분포 (균등 vs 편향)
- ✅ 샤드별 실행 시간
- ✅ 쿼리 트리 구조

**주의사항:**
- ⚠️ 프로덕션에서는 비활성화 (10~30% 오버헤드)
- ⚠️ 디버깅/분석 용도로만 사용

### 1. 샤드 라우팅 (Shard Routing)

**정의:** 문서를 **저장**할 때 어느 샤드에 저장할지 결정

```python
# ES 기본 공식
shard_id = hash(document._id) % number_of_shards

# 예시
doc_id = "tx_abc123_0_-1"
hash(doc_id) = 12345
shard_id = 12345 % 5 = 0
→ Shard 0에 저장
```

**특징:**
- 문서 저장 시 한 번 결정되면 변경 불가
- Custom routing 설정 가능 (`?routing=key`)
- 같은 routing 키는 항상 같은 샤드로

**Clair 설정:**
- ✅ Custom routing 없음 (DP팀 확인)
- ✅ Document ID 기반 기본 라우팅 사용
- ✅ `number_of_shards: 5` (모든 인덱스 동일)

### 2. Can Match Phase

**정의:** 문서를 **검색**할 때 어느 샤드를 스캔할지 미리 판단 (최적화)

```python
# Can Match Phase 동작
for shard in all_shards:
    if has_matching_documents(shard, query):
        scan(shard)  # 스캔 필요
    else:
        skip(shard)  # 스킵 가능 ✅
```

**판단 기준:**
1. **Inverted Index 확인**
   - 특정 Term이 이 샤드에 존재하는가?
   - 예: "predicates.value_keyword: 0x28C6c..." 있는가?

2. **Min/Max 통계**
   - Range 쿼리의 범위와 겹치는가?
   - 날짜, 숫자 필드 범위 확인

3. **보수적 판단**
   - 불확실하면 → 스캔 (결과 누락 방지)
   - 명확히 없으면 → 스킵

**특징:**
- ES 내부 최적화 (사용자 제어 불가)
- 쿼리마다 다르게 동작
- 결과 정확성에는 영향 없음 (성능만 최적화)

### 3. Profile API

**정의:** 쿼리 실행 계획을 상세히 보여주는 디버깅 도구

```json
GET /index/_search
{
  "profile": true,  // ⭐ 활성화
  "query": { ... }
}
```

**제공 정보:**
- 스캔된 샤드 수 및 목록
- 샤드별 실행 시간
- 쿼리 트리 구조
- Inverted Index 사용 패턴

**주의사항:**
- 프로덕션에서는 비활성화 (10~30% 오버헤드)
- 디버깅/분석 용도로만 사용

---

## 💡 왜 Ethereum은 Shard 0에 집중되었나?

### 가설: 우연한 해시 충돌

```python
# Ethereum 주소: 0x28C6c06298d514Db089934071355E5743bf21d60

# 이 주소의 트랜잭션 Document ID들
doc_id_1 = "tx1_0x28C6c..._0_-1"
doc_id_2 = "tx2_0x28C6c..._0_-1"
doc_id_3 = "tx3_0x28C6c..._0_-1"

# 우연히 모두 같은 해시 값 범위로 매핑됨
hash(doc_id_1) % 5 = 0
hash(doc_id_2) % 5 = 0  # 우연!
hash(doc_id_3) % 5 = 0

→ 모든 문서가 Shard 0에 저장됨
→ Can Match Phase가 인식하여 나머지 샤드 스킵
```

### 검증

**DP팀 확인 결과:**
- ✅ Custom routing 설정 없음
- ✅ 샤드 라우팅 로직 별도 구성 없음
- ✅ ES 기본 Document ID 해싱만 사용

**인덱스 설정 확인:**
```json
{
  "number_of_shards": 5,
  "number_of_replicas": 1,
  "routing": {
    "allocation": {"include": {"_tier_preference": "data_content"}}
  }
  // routing_partition_size: 없음
  // _routing required: 없음
}
```

**결론:** 인위적 최적화가 아닌 **우연한 해시 분포의 결과** ⭐

---

## 📈 성능 최적화 방안

### 즉시 적용 가능

**1. 시간 범위 필터 추가**
```json
{
  "query": {
    "bool": {
      "must": [
        // 기존 필터들...
        {
          "range": {
            "blockTimestamp": {
              "gte": "2024-01-01",
              "lte": "2024-12-31"
            }
          }
        }
      ]
    }
  }
}
```

**효과:**
- 스캔 인덱스: 54개 → 최근 1~3개 (95% 감소)
- 스캔 샤드: 270개 → 5~15개 (95% 감소)
- 예상 성능: 1.5초 → 0.05~0.15초 (10~30배 개선)

**2. 대표 레코드 필터 조건부 적용**
- 결과가 많을 때만 traceIndex/logIndex 필터 적용
- 소량 결과는 클라이언트에서 중복 제거

### 중장기 전략

**1. Index Alias 활용**
```bash
# 최근 데이터만 조회하는 alias
PUT /_aliases
{
  "actions": [
    {
      "add": {
        "index": "tron_*_from202411*",
        "alias": "tron_recent"
      }
    }
  ]
}

# 기본 쿼리는 tron_recent 사용
GET /tron_recent/_search
```

**2. Index Lifecycle Management (ILM)**
- 90일 이상: Warm Nodes로 이동
- 1년 이상: Cold Nodes로 이동 또는 삭제

**3. 쿼리 캐싱**
- 자주 조회되는 주소 결과 캐싱 (TTL 5~10분)

---

## 🧪 테스트 재현 방법

### 1. Profile API 테스트 스크립트

```bash
cd ~/clair/clair-service-api-v2/scripts/es-query-tool

python analyze_tron_slowness.py
```

**스크립트 동작:**
1. Tron과 Ethereum에 동일한 쿼리 실행 (profile=true)
2. Profile 결과를 `/tmp/tron_profile.json`, `/tmp/eth_profile.json`에 저장
3. 샤드 스캔 수, 실행 시간 비교

### 2. Profile 데이터 분석

```python
import json

# Profile 로드
with open('/tmp/tron_profile.json') as f:
    tron_profile = json.load(f)

# 샤드 수 확인
tron_shards = len(tron_profile['shards'])
print(f"Tron scanned {tron_shards} shards")

# Shard ID 분포 분석
from collections import Counter
shard_ids = [s['shard_id'] for s in tron_profile['shards']]
print(Counter(shard_ids))
```

---

## 📚 관련 문서

- **Profile API 가이드**: `profile-api-guide.md`
- **샤드 라우팅 vs Can Match**: `shard-routing-vs-can-match.md`
- **샤드 구조 상세**: `shard-and-index-structure.md`
- **인덱스 최적화**: `optimization.md`
- **테스트 스크립트**: `scripts/es-query-tool/analyze_tron_slowness.py`

---

## ✅ 체크리스트

**성능 문제 진단 시:**

- [ ] Profile API로 스캔 샤드 수 확인
- [ ] Shard ID 분포 분석 (균등 vs 편향)
- [ ] 인덱스별 스캔 패턴 확인
- [ ] 샤드별 실행 시간 통계
- [ ] 느린 샤드 Top 10 식별

**최적화 전:**

- [ ] 시간 범위 필터 추가 가능 여부 확인
- [ ] Index Alias로 최근 데이터만 조회 가능 여부
- [ ] 쿼리 조건 단순화 가능 여부
- [ ] 캐싱 적용 가능 여부

---

## 🎓 핵심 교훈

1. **Per-Index vs Total Shards 구분**
   - Per-index 샤드 구조: 동일 (5 Primary + 1 Replica)
   - Total 스캔 샤드: 다름 (270 vs 88)
   - **Wildcard 쿼리 시 이 차이가 성능에 결정적 영향**

2. **샤드 라우팅의 우연성**
   - Custom routing 없어도 해시 충돌로 편향 발생 가능
   - 특정 주소가 특정 샤드에 집중될 수 있음
   - 인위적 최적화가 아님

3. **Can Match Phase의 중요성**
   - 샤드 스킵으로 성능 10배 이상 차이 가능
   - 데이터 분포 패턴에 따라 효율 달라짐
   - ES 자동 최적화 (사용자 제어 불가)

4. **Profile API의 필수성**
   - 추측보다 측정
   - 실제 샤드 스캔 수와 시간 확인
   - 병목 지점 정확히 파악
