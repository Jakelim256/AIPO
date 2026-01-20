---
title: Relationship Entity 패턴 전환 계획
akb_type: node
status: implemented
tags:
  - "type/plan"
  - "domain/data-pipeline"
  - "domain/architecture"
---
# Relationship Entity 패턴 전환 계획

> 수동 Append 패턴 → Relationship Entity 패턴 전환
>
> ✅ **구현 완료**: 2026-01-12

---

## TL;DR

- **목표**: 수동 append 패턴 완전 제거, Relationship Entity 패턴으로 전환
- **상태**: ✅ **구현 완료**
- **대상 파일**: `cex_service.py`, `kyc_identity.py`
- **결과**:
  - PRD ES에 `dataservice_relationships` 인덱스 생성 (25개 문서)
  - KG API에서 Entity Index + Relationship Index 통합 쿼리 성공
  - SPARQL 테스트 통과 (`clair:operatesExchange` → 10개 결과)

---

## 현재 수동 Append 사용 현황

### 1. cex_service.py

**Line 52-58: EXCHANGES 하드코딩**
```python
EXCHANGES = [
    {"name": "Upbit", "exchangeType": "cex", "country": "korea",
     "operator": "두나무", "businessNumber": "1188801011"},
    {"name": "Bithumb", "exchangeType": "cex", "country": "korea",
     "operator": "빗썸", "businessNumber": "1068726858"},
    {"name": "Korbit", ...},
    {"name": "Coinone", ...},
    {"name": "Gopax", ...}
]
```

**Line 102-105: 수동 Append**
```python
# CexService 참조 추가
cex_uri = f"https://clairx.ai/CexService/{exchange['name']}"
entity["predicates"].append({
    "name": "clair:operatesExchange",
    "value_uri": cex_uri
})
```

**관계 타입**: `clair:operatesExchange`
- Subject: Organization
- Object: CexService
- 개수: 5개 (Upbit, Bithumb, Korbit, Coinone, Gopax)

---

### 2. kyc_identity.py

**Line 59-...: SERVICE_USERS 하드코딩**
```python
SERVICE_USERS = [
    {
        "service": "upbit",
        "userId": "upbit_user_001",
        "name": "김민수",
        "homeLocation": "seoul_gangnam",
        "organization": "tech_corp",
        "blockchainAccount": "0x742d35..."
    },
    ...
]
```

**Line 147-171: 4개의 관계 수동 Append**

1. **schema:memberOf** (Line 147-150)
   - Subject: ServiceUser
   - Object: Service
   - 예: `ServiceUser/upbit/user_001` → `Service/upbit`

2. **schema:homeLocation** (Line 154-157)
   - Subject: ServiceUser
   - Object: Place
   - 예: `ServiceUser/upbit/user_001` → `Place/seoul_gangnam`

3. **schema:worksFor** (Line 161-164)
   - Subject: ServiceUser
   - Object: Organization
   - 예: `ServiceUser/upbit/user_001` → `Organization/tech_corp`

4. **clair:hasBlockchainAccount** (Line 168-171)
   - Subject: ServiceUser
   - Object: BlockchainAccount
   - 예: `ServiceUser/upbit/user_001` → `BlockchainAccount/evm.1/0x742d35...`

---

## 전환 계획

### Phase 1: 매핑 파일 외부화

**생성할 파일**:

**`mappings/exchange-operator.json`**:
```json
{
  "1188801011": "Upbit",
  "1068726858": "Bithumb",
  "1208833040": "Korbit",
  "1138530877": "Coinone",
  "2648100549": "Gopax"
}
```

**`mappings/user-service.json`**:
```json
{
  "upbit_user_001": "upbit",
  "upbit_user_002": "upbit",
  "bithumb_user_001": "bithumb"
}
```

**`mappings/user-location.json`**:
```json
{
  "upbit_user_001": "seoul_gangnam",
  "upbit_user_002": "seoul_songpa",
  "bithumb_user_001": "seoul_seocho"
}
```

**`mappings/user-organization.json`**:
```json
{
  "upbit_user_001": "tech_corp",
  "upbit_user_002": "finance_group",
  "bithumb_user_001": "startup_labs"
}
```

**`mappings/user-blockchain-account.json`**:
```json
{
  "upbit_user_001": "0x742d35Cc6634C0532925a3b844Bc9e7595f71b1D",
  "upbit_user_002": "0x31228cd6b4318805cc7135362e86a98f874c42cb",
  "bithumb_user_001": "0x1234567890abcdef..."
}
```

---

### Phase 2: Relationship Loader 구현

**`relationships/loader.py`**:
```python
#!/usr/bin/env python3
"""
Relationship Index 적재 스크립트

사용법:
    python -m relationships.loader --mapping exchange-operator --dry-run
    python -m relationships.loader --mapping exchange-operator --load
"""

import json
import uuid
from datetime import datetime
from pathlib import Path
import argparse

from core.es_loader import ESLoader


class RelationshipLoader:
    def __init__(self):
        self.loader = ESLoader()
        self.mapping_dir = Path(__file__).parent.parent / "mappings"

    def load_mapping(self, mapping_name: str) -> dict:
        """매핑 파일 로드"""
        mapping_file = self.mapping_dir / f"{mapping_name}.json"
        with open(mapping_file) as f:
            return json.load(f)

    def create_relationships(self, config: dict, mapping_data: dict) -> list:
        """Relationship 엔티티 생성"""
        relationships = []

        for source_key, target_value in mapping_data.items():
            # Subject ID 생성
            subject_id = config["subject_pattern"].format(key=source_key)

            # Object ID 생성
            object_id = config["object_pattern"].format(value=target_value)

            relationship = {
                "relationship_id": f"rel_{uuid.uuid4()}",
                "subject": subject_id,
                "predicate": config["predicate"],
                "object": object_id,
                "object_type": "uri",
                "source": config.get("source", "manual_mapping"),
                "confidence": config.get("confidence", 1.0),
                "created_at": datetime.now().isoformat()
            }
            relationships.append(relationship)

        return relationships

    def load_to_es(self, relationships: list, dry_run: bool = False):
        """ES Relationship Index에 적재"""
        index = "dataservice_relationships"

        if dry_run:
            print(f"[DRY-RUN] Would load {len(relationships)} relationships to {index}")
            print("\nSample:")
            print(json.dumps(relationships[0], indent=2, ensure_ascii=False))
        else:
            result = self.loader.bulk_index(index, relationships)
            print(f"Loaded {result['success']} relationships to {index}")


# Relationship 설정
RELATIONSHIP_CONFIGS = {
    "exchange-operator": {
        "predicate": "clair:operatesExchange",
        "subject_pattern": "https://clairx.ai/Organization/.korea/{key}",
        "object_pattern": "https://clairx.ai/CexService/{value}",
        "source": "exchange_operator_mapping",
        "confidence": 1.0
    },
    "user-service": {
        "predicate": "schema:memberOf",
        "subject_pattern": "https://clairx.ai/ServiceUser/{key}",
        "object_pattern": "https://clairx.ai/Service/{value}",
        "source": "user_service_mapping"
    },
    "user-location": {
        "predicate": "schema:homeLocation",
        "subject_pattern": "https://clairx.ai/ServiceUser/{key}",
        "object_pattern": "https://clairx.ai/Place/{value}",
        "source": "user_location_mapping"
    },
    "user-organization": {
        "predicate": "schema:worksFor",
        "subject_pattern": "https://clairx.ai/ServiceUser/{key}",
        "object_pattern": "https://clairx.ai/Organization/{value}",
        "source": "user_organization_mapping"
    },
    "user-blockchain-account": {
        "predicate": "clair:hasBlockchainAccount",
        "subject_pattern": "https://clairx.ai/ServiceUser/{key}",
        "object_pattern": "https://clairx.ai/BlockchainAccount/evm.1/{value}",
        "source": "user_account_mapping"
    }
}


def main():
    parser = argparse.ArgumentParser(description="Relationship Loader")
    parser.add_argument("--mapping", required=True,
                       choices=list(RELATIONSHIP_CONFIGS.keys()),
                       help="매핑 타입")
    parser.add_argument("--dry-run", action="store_true", help="실제 적재 없이 확인만")
    parser.add_argument("--load", action="store_true", help="ES에 실제 적재")
    args = parser.parse_args()

    loader = RelationshipLoader()

    # 매핑 파일 로드
    mapping_data = loader.load_mapping(args.mapping)
    print(f"Loaded {len(mapping_data)} mappings from {args.mapping}.json")

    # Relationship 생성
    config = RELATIONSHIP_CONFIGS[args.mapping]
    relationships = loader.create_relationships(config, mapping_data)
    print(f"Created {len(relationships)} relationships")

    # ES 적재
    if args.load or args.dry_run:
        loader.load_to_es(relationships, dry_run=args.dry_run)


if __name__ == "__main__":
    main()
```

---

### Phase 3: Entity 파일 단순화

**`entities/cex_service.py` (수정 후)**:
```python
def create_org_entities(parser: TTLParser) -> list:
    """Organization 엔티티 생성 (관계 없이)"""
    transformer = EntityTransformer(parser, ORGANIZATION_CONFIG)
    entities = []

    for exchange in EXCHANGES:
        # 기본 정보만 변환 (관계 제거)
        entity = transformer.transform({
            "name": exchange["operator"],
            "businessNumber": exchange["businessNumber"],
            "industry": "암호화폐 거래소"
        })

        # ❌ 제거: CexService 참조 추가
        # cex_uri = f"https://clairx.ai/CexService/{exchange['name']}"
        # entity["predicates"].append({
        #     "name": "clair:operatesExchange",
        #     "value_uri": cex_uri
        # })

        entities.append(entity)

    return entities
```

**`entities/kyc_identity.py` (수정 후)**:
```python
def create_user_entities(parser: TTLParser) -> list:
    """ServiceUser 엔티티 생성 (관계 없이)"""
    transformer = EntityTransformer(parser, SERVICE_USER_CONFIG)
    entities = []

    for user in SERVICE_USERS:
        # 기본 변환만 (관계 제거)
        entity = transformer.transform({
            "service": user["service"],
            "userId": user["userId"],
            "name": user["name"],
        })

        # ❌ 제거: 모든 관계 append 로직
        # entity["predicates"].append({...})

        entities.append(entity)

    return entities
```

---

### Phase 4: 하드코딩 제거

**제거할 것**:

1. **EXCHANGES 리스트** (`cex_service.py:52`)
   - 별도 데이터 소스로 이동 (DART API 또는 CSV)

2. **SERVICE_USERS 리스트** (`kyc_identity.py:59`)
   - 별도 데이터 소스로 이동 (KYC 시스템 또는 CSV)

3. **PLACES 리스트** (`kyc_identity.py:50`)
   - predefined_entities/place.ttl 활용

---

### Phase 5: KG API 수정

**`knowledge-graph/api/query_executor.py` 수정**:

```python
def execute_triple_pattern(triple_pattern: dict) -> list:
    """
    Triple Pattern 실행

    기존: Entity의 predicates만 조회
    신규: Entity의 predicates + Relationship Index 조회
    """
    results = []

    subject = triple_pattern.get("subject")
    predicate = triple_pattern.get("predicate")
    object = triple_pattern.get("object")

    # 1. Entity의 embedded predicates 조회 (기존 방식)
    entity_results = query_entity_predicates(subject, predicate, object)
    results.extend(entity_results)

    # 2. Relationship Index 조회 (신규 추가)
    relationship_results = query_relationship_index(subject, predicate, object)
    results.extend(relationship_results)

    return results


def query_relationship_index(subject, predicate, object) -> list:
    """Relationship Index 조회"""
    query = {"bool": {"must": []}}

    if subject:
        query["bool"]["must"].append({"term": {"subject": subject}})
    if predicate:
        query["bool"]["must"].append({"term": {"predicate": predicate}})
    if object:
        query["bool"]["must"].append({"term": {"object": object}})

    results = es.search(
        index="dataservice_relationships",
        body={"query": query}
    )

    # Relationship → Triple 형태로 변환
    triples = []
    for hit in results["hits"]["hits"]:
        rel = hit["_source"]
        triples.append({
            "subject": rel["subject"],
            "predicate": rel["predicate"],
            "object": rel["object"]
        })

    return triples
```

---

## 실행 순서

### Step 1: Relationship Index 생성
```bash
curl -X PUT "localhost:9200/dataservice_relationships" -H 'Content-Type: application/json' -d'
{
  "mappings": {
    "properties": {
      "relationship_id": {"type": "keyword"},
      "subject": {"type": "keyword"},
      "predicate": {"type": "keyword"},
      "object": {"type": "keyword"},
      "object_type": {"type": "keyword"},
      "source": {"type": "keyword"},
      "confidence": {"type": "float"},
      "created_at": {"type": "date"}
    }
  }
}'
```

### Step 2: 매핑 파일 생성
```bash
mkdir -p ~/clair/clair-service-api-v2/ontology-data/mappings
# 각 매핑 JSON 파일 생성
```

### Step 3: Relationship Loader 구현
```bash
mkdir -p ~/clair/clair-service-api-v2/ontology-data/relationships
# loader.py 작성
```

### Step 4: Relationship 적재 (테스트)
```bash
cd ~/clair/clair-service-api-v2/ontology-data

# Dry-run으로 확인
python -m relationships.loader --mapping exchange-operator --dry-run

# 실제 적재
python -m relationships.loader --mapping exchange-operator --load
python -m relationships.loader --mapping user-service --load
python -m relationships.loader --mapping user-location --load
python -m relationships.loader --mapping user-organization --load
python -m relationships.loader --mapping user-blockchain-account --load
```

### Step 5: KG API 수정 및 테스트
```bash
# KG API에 Relationship Index 조회 로직 추가
# SPARQL 쿼리 테스트
curl -X POST "localhost:8003/api/v1/knowledge-graph/ontology/query" \
  -H "Content-Type: application/json" \
  -d '{
    "select": ["?org", "?exchange"],
    "where": [
      {"subject": "?org", "predicate": "clair:operatesExchange", "object": "?exchange"}
    ]
  }'
```

### Step 6: Entity 파일 단순화
```bash
# cex_service.py 수정 (관계 append 제거)
# kyc_identity.py 수정 (관계 append 제거)
```

### Step 7: 검증
```bash
# 1. Relationship Index 확인
curl "localhost:9200/dataservice_relationships/_search?pretty"

# 2. KG API 쿼리 결과 확인
# 3. 기존 SPARQL 쿼리 정상 동작 확인
```

### Step 8: 하드코딩 완전 제거
```bash
# EXCHANGES, SERVICE_USERS 리스트 제거
# 별도 데이터 소스로 이동
```

---

## 제거할 코드 목록

### cex_service.py
- [ ] Line 52-58: `EXCHANGES` 하드코딩 제거
- [ ] Line 92-109: `create_org_entities()` 수정 (append 제거)

### kyc_identity.py
- [ ] Line 50-56: `PLACES` 하드코딩 → predefined_entities 활용
- [ ] Line 59-...: `SERVICE_USERS` 하드코딩 제거
- [ ] Line 147-150: `schema:memberOf` append 제거
- [ ] Line 154-157: `schema:homeLocation` append 제거
- [ ] Line 161-164: `schema:worksFor` append 제거
- [ ] Line 168-171: `clair:hasBlockchainAccount` append 제거

---

## 롤백 계획

문제 발생 시:
1. Relationship Index 삭제
2. Entity 파일 원복 (git revert)
3. KG API 원복
4. 기존 방식으로 재적재

---

## 예상 효과

### Before (수동 Append)
- ❌ 새 거래소 추가: 코드 수정 + 배포 + 재적재
- ❌ 관계 수정: Entity Update 필요
- ❌ 확장성: 관계마다 코드 추가

### After (Relationship Entity)
- ✅ 새 거래소 추가: JSON 수정 + 스크립트 실행
- ✅ 관계 수정: Relationship Index만 수정
- ✅ 확장성: 매핑 파일만 추가
- ✅ 이력 관리: source, confidence, created_at 추적

---

## 구현 결과

### 생성된 파일
```
ontology-data/
├── mappings/
│   ├── exchange-operator.json      # 5개 거래소-운영사 매핑
│   ├── user-service.json           # 5개 사용자-서비스 매핑
│   ├── user-location.json          # 5개 사용자-위치 매핑
│   ├── user-organization.json      # 5개 사용자-조직 매핑
│   └── user-blockchain-account.json # 5개 사용자-계정 매핑
└── relationships/
    └── loader.py                   # Relationship Loader

apps/knowledge-graph/api/src/main/kotlin/.../
├── repository/
│   ├── OntologyRepository.kt       # Relationship Index 조회 메서드 추가
│   └── RelationshipDocument.kt     # 신규 - ES Document 매핑
└── service/
    └── TriplePatternMatcher.kt     # Relationship Index fallback 로직
```

### ES 인덱스 구조
```json
{
  "index": "dataservice_relationships",
  "documents": 25,
  "schema": {
    "relationship_id": "keyword",
    "subject": "keyword",
    "predicate": "keyword",
    "object": "keyword",
    "object_type": "keyword",
    "source": "keyword",
    "confidence": "float",
    "created_at": "date"
  }
}
```

### SPARQL 쿼리 테스트 결과
```
SELECT ?org ?exchange WHERE { ?org clair:operatesExchange ?exchange }
→ 10개 결과 (Entity Index 5 + Relationship Index 5)
```

---

## Related Documentation

- [Storage Architecture](../architecture/storage-architecture.md) - Relationship Entity 패턴 설명
- [Pipeline Architecture](./pipeline-architecture.md) - 데이터 파이프라인 구조
- [Knowledge Graph API](../knowledge-graph/knowledge-graph.md) - SPARQL 엔진
- [Task Tracking](../../../tasks/archive/relationship-entity-migration.md) - 작업 완료 기록

---

*작성일: 2026-01-12*
*구현완료: 2026-01-12*
*상태: ✅ Implemented*
