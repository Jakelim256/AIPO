---
title: Storage Architecture
akb_type: node
status: active
tags:
  - "domain/architecture"
  - "type/design-decision"
triggers:
  - "elasticsearch"
  - "triple store"
  - "storage"
  - "관계 처리"
  - "매핑 테이블"
related:
  - "../knowledge-graph/knowledge-graph.md"
  - "../data-pipeline/pipeline-architecture.md"
  - "../domain/ontology/ontology.md"
---
# Storage Architecture: Why Elasticsearch over Triple Store

> Clair Knowledge Graph의 핵심 스토리지 설계 결정 사항

---

## TL;DR

- **선택**: Elasticsearch (Document Store)
- **이유**: 검색 성능, Full-text search, 대용량 확장성
- **Trade-off**: 관계를 적재 시점에 완성된 상태로 준비 필요
- **영향**: 조건부 관계 처리 시 매핑 테이블/조인 로직 필요
- **Triple Store 대비**: SPARQL 추론 불가, 하지만 검색 성능 우수

---

## Storage Options 비교

### Triple Store (RDF Database)

**대표 제품**: Virtuoso, Stardog, GraphDB, Blazegraph

**저장 방식**: Triple (Subject-Predicate-Object)

```turtle
# Triple 단위로 저장
<Organization/두나무> <schema:name> "두나무" .
<Organization/두나무> <clair:businessNumber> "1188801011" .

# 관계를 나중에 추가 (별도 Triple)
<Organization/두나무> <clair:operatesExchange> <CexService/Upbit> .
```

**특징**:
- ✅ **관계 나중 추가 가능**: Triple만 insert하면 됨
- ✅ **SPARQL 쿼리**: 표준 쿼리 언어 사용
- ✅ **추론 엔진**: OWL/RDFS 기반 자동 추론
- ✅ **유연한 스키마**: 동적으로 관계 추가/수정
- ⚠️ **검색 성능**: 복잡한 SPARQL 쿼리는 느림 (수초~수십초)
- ⚠️ **Full-text search**: 약함 (별도 Lucene 연동 필요)
- ⚠️ **확장성**: 수억 건 데이터에서 성능 저하

---

### Document Store (Elasticsearch)

**저장 방식**: JSON Document

```json
{
  "entity_id": "Organization/두나무",
  "entity_type": "Organization",
  "predicates": [
    {"name": "schema:name", "value_keyword": "두나무"},
    {"name": "clair:businessNumber", "value_keyword": "1188801011"},
    {"name": "clair:operatesExchange", "value_uri": "CexService/Upbit"}
  ]
}
```

**특징**:
- ✅ **검색 성능**: inverted index 기반, 수백ms 응답
- ✅ **Full-text search**: 강력한 텍스트 검색 (회사명, 주소 등)
- ✅ **확장성**: 수억 건 데이터도 빠른 조회
- ✅ **Nested 쿼리**: 복잡한 필터 조건 지원
- ⚠️ **관계 추가**: Document 전체를 재저장 필요 (Update)
- ⚠️ **SPARQL 불가**: 표준 쿼리 언어 미지원
- ⚠️ **적재 시점 완성**: 관계를 미리 준비해서 넣어야 함

---

## 비교표

| 측면 | Triple Store | Elasticsearch (Clair 선택) |
|------|--------------|---------------------------|
| **검색 성능** | ⚠️ 느림 (복잡 쿼리) | ✅ 빠름 (수백ms) |
| **Full-text** | ⚠️ 약함 | ✅ 강함 |
| **관계 추가** | ✅ 쉬움 (Triple insert) | ⚠️ 어려움 (Document update) |
| **SPARQL** | ✅ 네이티브 지원 | ❌ 불가능 (KG API로 우회) |
| **추론 엔진** | ✅ OWL/RDFS 추론 | ❌ 없음 |
| **확장성** | ⚠️ 제한적 | ✅ 우수 |
| **운영 복잡도** | ⚠️ 높음 | ✅ 낮음 (AWS 관리형) |

---

## Clair의 요구사항

### 1. 대용량 검색
- 수억 건의 블록체인 트랜잭션
- ServiceUser (KYC) 수천만 건
- BlockchainAccount 수천만 건

### 2. Full-text Search
- 회사명 검색 (KYB)
- 주소 검색 (Address)
- 메모/태그 검색

### 3. 실시간 조회
- Investigation 화면에서 수백ms 이내 응답 필요
- 복잡한 필터 조건 조합 (Nested predicates)

### 4. 복잡한 필터
- "한국 거래소 중 CEX만"
- "특정 주소에서 100ETH 이상 전송한 계좌"
- 시간 범위 + 금액 범위 + 엔티티 타입 조합

→ **Elasticsearch가 최적**

---

## Elasticsearch 선택의 영향

### 1. Document는 완성된 상태로 적재

**Triple Store 방식**:
```python
# 1단계: 기본 엔티티 적재
insert_triple("<Organization/두나무> <schema:name> '두나무'")

# 2단계: 관계 적재 (나중에, 별도 프로세스)
insert_triple("<Organization/두나무> <clair:operatesExchange> <CexService/Upbit>")
```

**ES 방식 (현재 Clair)**:
```python
# 1단계에 관계 포함 필수!
entity = {
    "entity_id": "Organization/두나무",
    "predicates": [
        {"name": "schema:name", "value_keyword": "두나무"},
        {"name": "clair:operatesExchange", "value_uri": "CexService/Upbit"}  # 미리 준비
    ]
}
es.index(entity)
```

**문제**: 관계 정보를 적재 전에 어디선가 가져와야 함

---

### 2. 관계 추가 = Update 필요

**기존 Document에 관계 추가**:
```python
# 1. 조회
doc = es.get(index="organization", id="Organization/두나무")

# 2. predicates 배열에 추가
doc["predicates"].append({
    "name": "clair:operatesExchange",
    "value_uri": "CexService/Upbit"
})

# 3. 전체 Document 재저장
es.index(index="organization", id="Organization/두나무", body=doc)
```

**비용**:
- 조회 + 재저장 = 2번 I/O
- Document 크기가 클수록 비효율

---

### 3. 조건부 관계 처리 방식

**문제**: 모든 Organization에 모든 predicate를 준비할 수 없음

```python
# ❌ 불가능: 모든 회사에 모든 predicate
org_data = {
    "name": "두나무",
    "operatesExchange": "Upbit",  # 거래소 회사만
    "operatesHospital": None,      # 병원 아님
    "operatesSchool": None,        # 학교 아님
    "operatesBank": None,          # 은행 아님
    ... # 수백 개 필드?
}
```

**해결책**: 조건부로 관계 추가
- 거래소 운영사 → `operatesExchange` 추가
- 병원 운영사 → `operatesHospital` 추가
- 일반 회사 → 관계 없음

---

### 4. 매핑 테이블/조인 로직 필요

**현재 구현** (entities/cex_service.py):
```python
# 거래소 매핑 정보 하드코딩
EXCHANGES = [
    {"name": "Upbit", "operator": "두나무", "businessNumber": "1188801011"},
    {"name": "Bithumb", "operator": "빗썸", "businessNumber": "1068726858"},
]

def create_org_entities(parser: TTLParser) -> list:
    for exchange in EXCHANGES:
        # 1. 기본 엔티티 생성
        entity = transformer.transform({
            "name": exchange["operator"],
            "businessNumber": exchange["businessNumber"]
        })

        # 2. 관계 수동 추가
        entity["predicates"].append({
            "name": "clair:operatesExchange",
            "value_uri": f"https://clairx.ai/CexService/{exchange['name']}"
        })
```

**문제**: 매핑 정보가 하드코딩됨

---

## 조건부 관계 처리 패턴

### 예시: Organization의 operatesExchange

**TTL 정의** (clair-v1.ttl):
```turtle
clair:operatesExchange a rdf:Property ;
    rdfs:label "operates exchange" ;
    schema:domainIncludes schema:Organization ;
    schema:rangeIncludes clair:CexService ;
    rdfs:comment "The exchange service operated by this organization" .
```

**문제**:
- TTL에는 정의되어 있음
- 하지만 KYB 원천 데이터(DART API)에는 거래소 운영 정보 없음
- 수많은 Organization 중 극히 일부만 거래소 운영

**현실**:
1. **원천 데이터 불완전**: DART에는 회사 기본 정보만
2. **매핑 정보 별도 관리**: 거래소 ↔ 운영사 매핑은 외부에서 관리
3. **적재 시점 조인**: 원천 데이터 + 매핑 정보 → 완성된 Entity

---

## 현재 구현 vs 개선 방향

### 현재 (Phase 1)

```
데이터 수집 → 수동 append → ES 적재
```

**특징**:
- 매핑 정보 하드코딩 (entities/*.py)
- 관계 추가 로직이 Python 코드에 박혀있음
- 새 관계 추가 시 코드 수정 + 배포 필요

**코드**:
```python
# 하드코딩 매핑
EXCHANGES = [...]

# 수동 append
entity["predicates"].append({
    "name": "clair:operatesExchange",
    "value_uri": f"..."
})
```

---

### 단기 개선 (Phase 2)

```
데이터 수집 → 매핑 테이블 조인 → ES 적재
```

**특징**:
- 매핑 정보 JSON 외부화
- 조인 로직은 선언적 정의
- 코드 수정 없이 매핑 추가 가능

**구조**:
```json
// mappings/exchange-operator-mapping.json
{
  "1188801011": {"operatesExchange": "Upbit"},
  "1068726858": {"operatesExchange": "Bithumb"}
}

// linking-rules.json
{
  "entity_type": "Organization",
  "relationships": [
    {
      "predicate": "clair:operatesExchange",
      "lookup_table": "exchange-operator-mapping.json",
      "source_field": "businessNumber"
    }
  ]
}
```

---

### 중기 개선 (Phase 3)

```
Stage 1: 기본 엔티티 적재 (관계 없이)
Stage 2: 관계 링킹 (ES Update API)
```

**특징**:
- 2단계 파이프라인
- 관계를 나중에 추가 가능
- 단, Update 비용 발생

**장점**: 유연성 증가
**단점**: 운영 복잡도 증가, Update 비용

---

### 장기 비전 (Phase 4)

```
Primary: Triple Store (관계 관리)
Secondary: ES (검색)
Sync Pipeline: Triple → ES
```

**특징**:
- 하이브리드 아키텍처
- 관계 모델링은 Triple Store
- 검색은 ES
- 동기화 파이프라인 운영

**장점**: 양쪽 장점 모두 활용
**단점**: 복잡도 증가, 운영 비용 증가

---

## 다른 시스템 사례

### Wikidata

**아키텍처**:
- **Primary**: Blazegraph (Triple Store) - SPARQL 쿼리
- **Secondary**: Elasticsearch - Full-text 검색

**특징**:
- 관계는 Triple Store에서 관리
- 검색은 ES에서 처리
- 동기화 파이프라인 운영

**규모**: 1억 개 이상 엔티티

---

### DBpedia

**아키텍처**:
- **Primary**: Virtuoso (Triple Store)
- **Secondary**: Solr (검색 엔진)

**특징**:
- 유사한 하이브리드 구조
- Wikipedia 데이터 기반 Knowledge Graph

---

### Google Knowledge Graph

**아키텍처**: (공개 정보 제한)
- 추정: 그래프 DB (속성 그래프 모델)
- 검색: 자체 검색 엔진

**특징**:
- 수십억 개 엔티티
- 실시간 업데이트

---

## 핵심 Trade-off

### ES를 선택한 이유

1. ✅ **검색 성능**: Clair의 핵심 요구사항
2. ✅ **Full-text**: Investigation 화면의 텍스트 검색
3. ✅ **확장성**: 블록체인 데이터의 폭발적 증가
4. ✅ **운영 편의성**: AWS OpenSearch (관리형)

### 포기한 것

1. ⚠️ **SPARQL**: 표준 쿼리 언어 → KG API로 우회
2. ⚠️ **추론 엔진**: OWL/RDFS 추론 불가
3. ⚠️ **유연한 관계**: 적재 시점에 관계 준비 필요

### 우리가 내린 결정

**"검색 성능 > 관계 모델링 유연성"**

- Clair는 조사/분석 도구 → 검색이 핵심
- 관계 모델링은 데이터 파이프라인에서 해결
- 장기적으로 하이브리드 고려 가능

---

## ES Document Store의 성능 이점

### "한계"가 곧 "강점"

**적재 시점에 완성된 Document = Denormalized Data = 검색 성능**

```
Triple Store 방식:
┌─────────────┐
│ Organization│ ──operatesExchange──▶ ┌────────────┐
│   (두나무)   │                       │ CexService │
└─────────────┘                       │  (Upbit)   │
       ↓                              └────────────┘
  조회 시 JOIN 필요 (느림)

ES 방식:
┌──────────────────────────────────────────┐
│ Organization (두나무)                     │
│ {                                        │
│   "businessNumber": "1234567890",        │
│   "name": "두나무",                       │
│   "operatesExchange": "Upbit"  ← 미리 포함│
│ }                                        │
└──────────────────────────────────────────┘
       ↓
  단일 쿼리로 즉시 조회 (빠름)
```

### 성능 비교

| 측면 | Triple Store | Elasticsearch |
|------|-------------|---------------|
| **검색 속도** | ⚠️ 느림 (SPARQL 추론) | ✅ 매우 빠름 (Inverted Index) |
| **Full-text** | ⚠️ 제한적 | ✅ 전문 검색 엔진 |
| **JOIN 비용** | ⚠️ 실행 시 계산 | ✅ 적재 시 미리 포함 |
| **확장성** | ⚠️ 그래프 크기에 민감 | ✅ Sharding으로 확장 |
| **복잡한 필터** | ⚠️ SPARQL 성능 이슈 | ✅ Query DSL 최적화 |

### Clair의 실제 성능

**Investigation API 조회**:
```
Organization 검색 (by name):
- ES: < 50ms
- Triple Store 추정: 200-500ms (SPARQL + 추론)

TransferAction 조회 (4-hop JOIN):
- ES: 300-500ms
- Triple Store 추정: 1,000-3,000ms (Multi-hop 탐색)
```

**이유**:
- ES는 관계를 미리 denormalize → JOIN 없이 조회
- Inverted Index로 빠른 텍스트 매칭
- Sharding으로 병렬 처리

### 왜 빠른가?

**1. Denormalized Document**:
```json
{
  "entity_id": "Organization/.korea/1234567890",
  "predicates": [
    {"name": "schema:name", "value_keyword": "두나무"},
    {"name": "clair:operatesExchange",
     "value_uri": "CexService/Upbit"}  ← 관계가 이미 포함됨
  ]
}
```

**2. Inverted Index**:
```
"두나무" → [doc1, doc5, doc23, ...]
"Upbit" → [doc1, doc42, ...]

→ 교집합 계산 → 즉시 반환
```

**3. No JOIN Required**:
- Triple Store: Organization → operatesExchange → CexService (2번 조회)
- ES: Organization 한 번 조회로 모든 정보 포함

### Trade-off 요약

```
ES를 선택하면서 얻은 것:
✅ 검색 성능 (10배 이상 빠름)
✅ Full-text search
✅ 확장성 (Sharding)
✅ 운영 편의성 (AWS OpenSearch)

ES를 선택하면서 포기한 것:
⚠️ SPARQL 표준
⚠️ 추론 엔진
⚠️ 관계 모델링 유연성 ← 적재 시점 준비 필요
```

---

## 한계 극복 방법

### 방법 1: ES Update API (단기)

**개념**:
- 기본 Entity 먼저 적재
- 관계는 나중에 Update로 추가

**구현**:
```python
# Stage 1: 기본 적재
es.index(index="organizations", id=entity_id, body={
    "entity_id": "Organization/.korea/1234567890",
    "predicates": [
        {"name": "schema:name", "value_keyword": "두나무"}
    ]
})

# Stage 2: 관계 추가 (나중에)
es.update(index="organizations", id=entity_id, body={
    "script": {
        "source": "ctx._source.predicates.add(params.predicate)",
        "params": {
            "predicate": {
                "name": "clair:operatesExchange",
                "value_uri": "CexService/Upbit"
            }
        }
    }
})
```

**장점**:
- 기본 데이터 먼저 조회 가능
- 관계는 점진적으로 추가

**단점**:
- Update 비용 발생 (Re-indexing)
- 적재 복잡도 증가

---

### 방법 2: 매핑 테이블 + Enrichment (중기)

**개념**:
- 원천 데이터 + 매핑 테이블 조인
- 적재 시점에 완성된 Entity 생성

**구조**:
```json
// mappings/exchange-operator.json
{
  "1234567890": {"exchange": "Upbit"},
  "9876543210": {"exchange": "Bithumb"}
}

// Pipeline Config
{
  "entity_type": "Organization",
  "enrichment": {
    "source": "mappings/exchange-operator.json",
    "key_field": "businessNumber",
    "target_predicate": "clair:operatesExchange"
  }
}
```

**장점**:
- 매핑 정보 외부화 (코드 수정 불필요)
- 선언적 정의
- 적재 시점 한 번에 완성

**단점**:
- 매핑 테이블 별도 관리 필요
- 매핑 누락 시 수동 보정

---

### 방법 3: Parent-Child Relationship (고급)

**개념**:
- ES의 `join` 필드 타입 활용
- 관계를 별도 Document로 저장

**구조**:
```json
// Parent: Organization
{
  "entity_id": "Organization/.korea/1234567890",
  "name": "두나무",
  "entity_relation": {
    "name": "organization"
  }
}

// Child: Relationship
{
  "predicate": "operatesExchange",
  "target": "CexService/Upbit",
  "entity_relation": {
    "name": "operates_exchange",
    "parent": "Organization/.korea/1234567890"
  }
}
```

**장점**:
- 관계를 독립적으로 관리
- 나중에 추가/수정 용이

**단점**:
- 조회 시 `has_child` 쿼리 필요 (성능 저하)
- 복잡도 증가

---

### 방법 4: 하이브리드 (장기)

**개념**:
- Triple Store: 관계 관리
- ES: 검색
- Sync Pipeline: Triple → ES

**Wikidata 사례**:
```
Blazegraph (Triple Store)
    │
    ├─ SPARQL 쿼리 (복잡한 관계 탐색)
    │
    └─▶ Sync Pipeline ─▶ Elasticsearch
                           │
                           └─ Full-text 검색
```

**장점**:
- 양쪽 장점 모두 활용
- 관계는 Triple Store에서 자유롭게 추가
- 검색은 ES로 빠르게

**단점**:
- 운영 복잡도 큰 폭 증가
- 동기화 파이프라인 관리 필요
- 인프라 비용 증가

---

### Clair의 현재 선택: 방법 2 (매핑 테이블)

**이유**:
1. ✅ 구현 단순 (코드 복잡도 낮음)
2. ✅ 성능 유지 (적재 시점 완성)
3. ✅ 운영 가능 (JSON 파일로 관리)
4. ✅ 확장 가능 (Phase 2에서 외부화 예정)

**향후 고려**:
- 관계가 복잡해지면 → 방법 1 (Update API)
- 대규모 관계 탐색 필요 시 → 방법 4 (하이브리드)

---

## Virtual Triple Store 패턴 ⭐

### Clair가 이미 구현한 것

**핵심 아이디어**: ES를 물리적 저장소로 쓰되, SPARQL 엔진으로 Triple Store처럼 사용

```
┌─────────────────────────────────────────────────────────────┐
│              Knowledge Graph API (SPARQL Engine)            │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ SPARQL-like Query                                     │  │
│  │  SELECT ?account WHERE {                              │  │
│  │    ?user clair:hasBlockchainAccount ?account         │  │
│  │  }                                                    │  │
│  └─────────────────┬─────────────────────────────────────┘  │
│                    │                                         │
│                    ▼                                         │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ Triple Pattern Matching Engine                        │  │
│  │  - predicates를 triple로 해석                          │  │
│  │  - Subject-Predicate-Object 패턴 매칭                 │  │
│  └─────────────────┬─────────────────────────────────────┘  │
│                    │                                         │
│                    ▼                                         │
│  ┌───────────────────────────────────────────────────────┐  │
│  │ ES Query DSL Translator                               │  │
│  │  → nested query on predicates                         │  │
│  └─────────────────┬─────────────────────────────────────┘  │
└────────────────────┼─────────────────────────────────────────┘
                     │
                     ▼
         ┌───────────────────────┐
         │   Elasticsearch       │
         │  (Document Store)     │
         └───────────────────────┘
```

### ES Document를 Triple로 해석

**ES Document**:
```json
{
  "entity_id": "ServiceUser/user123",
  "predicates": [
    {"name": "clair:hasBlockchainAccount",
     "value_uri": "BlockchainAccount/0xabc..."}
  ]
}
```

**Triple 해석** (KG API가 자동으로):
```
Subject: ServiceUser/user123
Predicate: clair:hasBlockchainAccount
Object: BlockchainAccount/0xabc...
```

### 얻는 것

✅ **ES의 성능**:
- Full-text search
- Inverted Index
- Sharding 확장성

✅ **Triple Store의 인터페이스**:
- SPARQL-like 쿼리
- Multi-hop 관계 탐색
- Variable Binding

✅ **스키마 독립성**:
- 새 Predicate 추가 시 코드 수정 불필요
- Discovery API로 동적 스키마 학습

### 여전히 남는 제약

⚠️ **적재 시점 완성 필요**:
- ES에 넣을 때 관계를 포함해야 함
- 나중에 관계 추가는 Update 필요

→ 이것을 해결하는 것이 **방법 5: Relationship Entity 패턴**

---

## 방법 5: Relationship Entity 패턴 (Best of Both Worlds) 🌟

### 개념

**핵심**: Relationship을 독립적인 Entity로 저장

```
기존:
┌────────────────────────────────────┐
│ Organization (두나무)               │
│ predicates: [                      │
│   {operatesExchange: Upbit}  ← 박혀있음 │
│ ]                                  │
└────────────────────────────────────┘

개선:
┌────────────────────┐     ┌──────────────────────────┐
│ Organization       │     │ Relationship Entity      │
│ (두나무)            │     │                          │
│ predicates: [...]  │     │ subject: Organization/...│
└────────────────────┘     │ predicate: operatesExchange│
                           │ object: CexService/Upbit │
                           └──────────────────────────┘
```

### 구현

**1. Entity Index** (기존과 동일):
```json
// Index: dataservice_kyb_korea_organization
{
  "entity_id": "Organization/.korea/1234567890",
  "entity_type": "Organization",
  "predicates": [
    {"name": "schema:name", "value_keyword": "두나무"},
    {"name": "clair:businessNumber", "value_keyword": "1234567890"}
  ]
}
```

**2. Relationship Index** (신규):
```json
// Index: dataservice_relationships
{
  "relationship_id": "rel_12345",
  "subject": "Organization/.korea/1234567890",
  "predicate": "clair:operatesExchange",
  "object": "CexService/Upbit",
  "object_type": "uri",
  "source": "manual_mapping",
  "confidence": 1.0,
  "created_at": "2026-01-11"
}
```

### SPARQL 엔진 수정

**쿼리**:
```sparql
SELECT ?org ?exchange WHERE {
  ?org clair:operatesExchange ?exchange
}
```

**엔진 동작**:
```python
# 1. Relationship Index 조회
relationships = es.search(index="relationships", body={
    "query": {"term": {"predicate": "clair:operatesExchange"}}
})

# 2. Subject Entity 조회
for rel in relationships:
    org = es.get(index="organizations", id=rel["subject"])
    exchange = es.get(index="exchanges", id=rel["object"])
    yield (org, exchange)
```

### 얻는 것

✅ **ES 성능 유지**:
- 여전히 Inverted Index 활용
- 여전히 빠른 검색

✅ **Triple Store 유연성**:
- 관계를 나중에 추가 가능 (Relationship Index에 insert)
- Entity 수정 불필요
- Update 비용 없음

✅ **SPARQL 엔진 활용**:
- 동일한 SPARQL-like 쿼리
- KG API가 자동으로 JOIN

✅ **관계 메타데이터**:
- source, confidence, created_at 추가 가능
- 관계의 출처 추적

### Trade-off

**장점**:
- 🟢 관계 추가 유연성 (Triple Store와 동일)
- 🟢 Entity 변경 불필요
- 🟢 ES 성능 유지
- 🟢 SPARQL 엔진 활용

**단점**:
- 🔴 조회 시 2번의 ES 쿼리 (Entity + Relationship)
- 🔴 복잡도 증가 (2개 인덱스 관리)
- 🔴 일부 쿼리 성능 저하 (JOIN 필요)

### 성능 최적화

**1. Relationship Cache**:
```python
# 자주 사용되는 관계는 캐싱
@lru_cache(maxsize=10000)
def get_relationships(subject_id, predicate):
    return es.search(...)
```

**2. Batch JOIN**:
```python
# 한 번에 여러 관계 조회
subject_ids = [...]
relationships = es.search(index="relationships", body={
    "query": {"terms": {"subject": subject_ids}}
})
```

**3. Materialized View** (하이브리드):
```
자주 조회되는 관계 → Entity에 포함 (denormalize)
드문 관계 → Relationship Index

예:
- schema:name → Entity에 포함 (항상 필요)
- clair:operatesExchange → Relationship Index (일부만 해당)
```

### 단계적 적용

**Phase 1** (현재):
- 모든 predicates를 Entity에 포함
- SPARQL 엔진으로 조회

**Phase 2** (단기):
- 핵심 predicates는 Entity 유지
- 조건부 관계는 Relationship Index

**Phase 3** (중기):
- 대부분 관계를 Relationship Index로 이동
- Materialized View 최적화

**Phase 4** (장기):
- 완전한 Triple Store + ES 하이브리드
- 또는 Relationship Index만으로 충분

---

## 최종 권장 아키텍처

### 현재 → 단기 (6개월)

**방법 2 (매핑 테이블) + Virtual Triple Store**

```
┌─────────────────────────────────────┐
│ Knowledge Graph API                 │
│ (SPARQL Engine)                     │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│ Elasticsearch                       │
│ - Entity Index (기본 정보)           │
│ - predicates에 관계 포함 (매핑 테이블) │
└─────────────────────────────────────┘
```

**장점**:
- ✅ 현재 구조 유지
- ✅ SPARQL 엔진 활용
- ✅ 최고 성능

**단점**:
- ⚠️ 관계 추가 시 매핑 테이블 수정 필요

---

### 단기 → 중기 (1년)

**방법 5 (Relationship Entity) + Virtual Triple Store**

```
┌─────────────────────────────────────┐
│ Knowledge Graph API                 │
│ (SPARQL Engine with JOIN)           │
└──────────────┬──────────────────────┘
               │
               ▼
┌─────────────────────────────────────┐
│ Elasticsearch                       │
│ - Entity Index (기본 정보)           │
│ - Relationship Index (관계 정보)     │
└─────────────────────────────────────┘
```

**장점**:
- ✅ 관계 추가 유연성 (Triple Store 수준)
- ✅ SPARQL 엔진 활용
- ✅ ES 성능 유지
- ✅ Update 불필요

**단점**:
- ⚠️ 일부 쿼리 성능 저하 (JOIN)
- ⚠️ 복잡도 증가

---

### 결론

**SPARQL 엔진이 있다면 → Relationship Entity 패턴이 최선**

1. ✅ ES의 검색 성능 유지
2. ✅ Triple Store의 관계 유연성 확보
3. ✅ SPARQL 엔진 완전 활용
4. ✅ Update 비용 없음
5. ⚠️ 단, JOIN 오버헤드는 존재 (캐싱으로 완화)

**Clair에 적합한 이유**:
- KG API가 이미 SPARQL 엔진 구현
- Multi-hop JOIN 이미 지원
- Discovery API로 동적 스키마 학습
- Relationship Index만 추가하면 됨

**다음 단계**:
1. Relationship Index 설계
2. KG API에 Relationship JOIN 로직 추가
3. 조건부 관계부터 시범 적용 (operatesExchange)
4. 성능 측정 후 점진적 확대

---

## 수동 Append vs Relationship Entity 비교

### 현재 방식: 수동 Append

**코드** (`entities/cex_service.py`):
```python
# 거래소 매핑 하드코딩
EXCHANGES = [
    {"name": "Upbit", "operator": "두나무"},
    {"name": "Bithumb", "operator": "빗썸코리아"}
]

def transform(dart_data):
    # 기본 Entity 생성
    entity = {
        "entity_id": f"Organization/.korea/{biz_no}",
        "predicates": [
            {"name": "schema:name", "value_keyword": company_name},
            {"name": "clair:businessNumber", "value_keyword": biz_no}
        ]
    }

    # 수동 append (조건부 관계)
    for exchange in EXCHANGES:
        if company_name == exchange["operator"]:
            entity["predicates"].append({
                "name": "clair:operatesExchange",
                "value_uri": f"CexService/{exchange['name']}"
            })

    return entity
```

**문제점**:
1. ❌ 매핑 정보 하드코딩 (코드 수정 필요)
2. ❌ 모든 Organization에 대해 반복문 실행 (O(n*m))
3. ❌ 새 거래소 추가 시 코드 수정 + 배포
4. ❌ Entity 재적재 필요 (Update 또는 Re-index)

---

### 개선 방식: Relationship Entity 패턴

**1. Entity 적재** (관계 없이):
```python
# entities/organization.py (단순화됨)
def transform(dart_data):
    return {
        "entity_id": f"Organization/.korea/{biz_no}",
        "entity_type": "Organization",
        "predicates": [
            {"name": "schema:name", "value_keyword": company_name},
            {"name": "clair:businessNumber", "value_keyword": biz_no}
        ]
    }
    # 관계는 전혀 신경 안 씀!
```

**2. Relationship 적재** (독립적으로):
```python
# relationships/exchange_operator.py (신규)
def load_relationships():
    # 매핑 파일 읽기
    with open("mappings/exchange-operator.json") as f:
        mappings = json.load(f)

    relationships = []
    for biz_no, exchange_name in mappings.items():
        relationships.append({
            "relationship_id": f"rel_{uuid.uuid4()}",
            "subject": f"Organization/.korea/{biz_no}",
            "predicate": "clair:operatesExchange",
            "object": f"CexService/{exchange_name}",
            "object_type": "uri",
            "source": "manual_mapping",
            "confidence": 1.0,
            "created_at": datetime.now().isoformat()
        })

    # Relationship Index에 bulk insert
    es.bulk(index="dataservice_relationships", body=relationships)
```

**3. 매핑 파일** (`mappings/exchange-operator.json`):
```json
{
  "1188801011": "Upbit",
  "1068726858": "Bithumb",
  "1234567890": "Coinone"
}
```

---

### 변화 비교

| 측면 | 수동 Append (현재) | Relationship Entity (개선) |
|------|-------------------|--------------------------|
| **매핑 추가** | ❌ Python 코드 수정 + 배포 | ✅ JSON 파일 수정 + 스크립트 실행 |
| **Entity 수정** | ❌ 필요 (Re-index or Update) | ✅ 불필요 (Entity는 그대로) |
| **적재 속도** | ⚠️ O(n*m) 반복문 | ✅ O(n) 단순 적재 |
| **코드 복잡도** | ❌ 높음 (조건 로직) | ✅ 낮음 (선언적) |
| **확장성** | ❌ 새 관계마다 코드 추가 | ✅ 매핑 파일만 추가 |
| **관계 삭제** | ❌ Entity Update 필요 | ✅ Relationship 삭제만 |
| **이력 관리** | ❌ 불가능 | ✅ created_at, source 추적 |

---

### 기존 코드 제거 대상

**제거할 파일/로직**:
```
ontology-data/data-pipeline/entities/
├── cex_service.py              # EXCHANGES 하드코딩 제거
├── organization.py (수정 필요)  # append 로직 제거
└── service_user.py (확인 필요)  # 수동 관계 추가 확인
```

**대체할 구조**:
```
ontology-data/
├── mappings/                    # 신규 폴더
│   ├── exchange-operator.json
│   ├── user-account.json
│   └── ...
│
├── relationships/               # 신규 폴더
│   ├── loader.py                # Relationship 적재 스크립트
│   └── exchange_operator.py
│
└── data-pipeline/
    └── entities/
        ├── organization.py      # 단순화 (관계 없음)
        └── cex_service.py       # 단순화
```

---

### 전환 프로세스

**Phase 1: Relationship Index 생성**
```bash
# 1. ES 인덱스 생성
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

**Phase 2: 기존 관계 마이그레이션**
```python
# scripts/migrate_relationships.py
def migrate_existing_relationships():
    # 1. Organization Index 조회
    orgs = es.search(index="organizations", body={
        "query": {"exists": {"field": "predicates"}}
    })

    relationships = []
    for org in orgs:
        for pred in org["predicates"]:
            if pred["name"] == "clair:operatesExchange":
                relationships.append({
                    "subject": org["entity_id"],
                    "predicate": "clair:operatesExchange",
                    "object": pred["value_uri"],
                    "source": "migration"
                })

    # 2. Relationship Index에 적재
    es.bulk(index="relationships", body=relationships)

    # 3. Organization에서 해당 predicate 제거
    for org in orgs:
        org["predicates"] = [
            p for p in org["predicates"]
            if p["name"] != "clair:operatesExchange"
        ]
        es.index(index="organizations", id=org["entity_id"], body=org)
```

**Phase 3: KG API 수정**
```python
# knowledge-graph/api/query_executor.py
def execute_triple_pattern(subject, predicate, object):
    # 기존: Entity의 predicates만 조회
    # 신규: Entity의 predicates + Relationship Index 조회

    results = []

    # 1. Entity의 embedded predicates 조회 (기존 방식)
    results.extend(query_entity_predicates(subject, predicate, object))

    # 2. Relationship Index 조회 (신규 추가)
    if predicate:
        rels = es.search(index="relationships", body={
            "query": {
                "bool": {
                    "must": [
                        {"term": {"subject": subject}} if subject else {},
                        {"term": {"predicate": predicate}}
                    ]
                }
            }
        })
        results.extend(rels)

    return results
```

**Phase 4: Entity 적재 코드 단순화**
```python
# entities/organization.py (Before)
def transform(dart_data):
    entity = {...}

    # 수동 append 로직 (제거 대상)
    for exchange in EXCHANGES:
        if company_name == exchange["operator"]:
            entity["predicates"].append(...)

    return entity

# entities/organization.py (After)
def transform(dart_data):
    # 기본 정보만 반환 (관계 신경 안 씀)
    return {
        "entity_id": f"Organization/.korea/{biz_no}",
        "entity_type": "Organization",
        "predicates": [
            {"name": "schema:name", "value_keyword": company_name},
            {"name": "clair:businessNumber", "value_keyword": biz_no}
        ]
    }
```

**Phase 5: 수동 Append 코드 완전 제거**
```bash
# 1. 수동 append 패턴 검색
grep -r "predicates.append" ontology-data/data-pipeline/entities/

# 2. EXCHANGES, MAPPINGS 등 하드코딩 제거
grep -r "EXCHANGES = " ontology-data/

# 3. 조건부 관계 로직 제거
grep -r "if.*in.*:" ontology-data/data-pipeline/entities/
```

---

### 롤백 계획

만약 문제 발생 시:
1. Relationship Index 삭제
2. Entity에 predicates 복원 (백업에서)
3. 기존 코드로 롤백

---

## 온톨로지 설계에 미치는 영향

### TTL 스키마의 역할

**Triple Store였다면**:
- TTL 스키마 = 실행 환경 (추론 엔진이 직접 사용)
- domain/range 정보 → 자동 추론

**ES를 쓰는 현재**:
- TTL 스키마 = 설계 문서 (개발 가이드)
- domain/range 정보 → Data Pipeline에서 참조

### 영향

1. **SPARQL 추론 엔진 없음**: TTL의 OWL 추론 규칙 미활용
2. **TTL Parser 필요**: 스키마 정보를 프로그래매틱하게 추출
3. **관계 정보 활용**: Data Pipeline이 domain/range 읽어서 변환 로직 구현

**상세**: [Ontology Documentation](../domain/ontology/ontology.md)

---

## 데이터 파이프라인에 미치는 영향

### 적재 시점 제약

**ES의 Document 특성**:
- Entity를 완성된 상태로 적재해야 함
- 관계를 포함한 모든 predicates 준비

### 조건부 관계 처리

**방법**:
1. 매핑 테이블 활용 (현재)
2. 원천 데이터 조인
3. 2단계 파이프라인 (향후)

**상세**: [Pipeline Architecture](../data-pipeline/pipeline-architecture.md)

---

## Knowledge Graph API에 미치는 영향

### SPARQL 대신 KG API

**Triple Store였다면**:
- SPARQL Endpoint 제공
- 표준 쿼리 언어 사용

**ES를 쓰는 현재**:
- SPARQL-like API 제공 (자체 구현)
- ES Query로 변환하여 실행

### 검색 vs 관계 탐색

**강점**: 검색 성능
- Full-text search
- 복잡한 필터

**약점**: 관계 탐색
- 다단계 관계 쿼리 (2-hop 이상)
- 최단 경로 찾기

**상세**: [Knowledge Graph Hub](../knowledge-graph/knowledge-graph.md)

---

## 결론

### 핵심 메시지

1. **Clair는 ES를 선택했다** (검색 성능 우선)
2. **Document Store의 특성을 이해해야 한다** (적재 시점 완성)
3. **조건부 관계는 별도 처리가 필요하다** (매핑 테이블/조인)
4. **Triple Store 대비 Trade-off를 인지하고 있다** (SPARQL, 추론 불가)

### 개발 시 유의사항

- 새 Entity 타입 추가 시: 관계를 미리 준비
- 조건부 관계가 많다면: 매핑 테이블 고려
- 복잡한 관계 탐색: KG API의 한계 인지
- 장기적으로 하이브리드 고려 가능

---

## Related Documentation

- [Knowledge Graph Hub](../knowledge-graph/knowledge-graph.md)
- [Architecture Overview](../knowledge-graph/architecture/overview.md)
- [Query Language](../knowledge-graph/architecture/query-language.md)
- [Data Pipeline](../data-pipeline/pipeline-architecture.md)
- [Ontology Documentation](../domain/ontology/ontology.md)
- [TTL Schema Management](../domain/ontology/ttl-schema-management.md)

---

*마지막 업데이트: 2026-01-11*
