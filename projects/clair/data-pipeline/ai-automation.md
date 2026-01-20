---
title: AI 자동화 파이프라인
akb_type: node
status: draft
tags:
  - "type/vision"
  - "domain/data-pipeline"
  - "topic/ai-automation"
triggers:
  - "AI 파이프라인 자동화"
  - "데이터 크롤링 자동화"
related:
  - "./data-pipeline.md"
  - "./auto-pipeline.md"
---

# AI 자동화 파이프라인 (🔮 장기 비전)

> **⚠️ 장기 비전 문서**: 이 문서는 향후 AI 기반 자동화의 비전을 설명합니다.
>
> **현재 구현**: [TTL-Based Pipeline Guide](./auto-pipeline.md) 참조

---

## TL;DR

- **상태**: 🔮 장기 비전 (구현 전)
- **목표**: 다양한 데이터를 AI가 자동으로 크롤링 → 분류 → 변환 → 적재
- **현재**: TTL 기반 파이프라인 구축 완료 (Phase 1) - AI 자동화는 Phase 3
- **핵심**: TTL 스키마가 AI의 가이드 역할 (label, comment, domain/range)
- **검증**: SHACL Shape로 AI 생성 데이터 검증

---

## 비전 아키텍처

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                           AI-Powered Pipeline                               │
└─────────────────────────────────────────────────────────────────────────────┘

  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────┐
  │  AI Crawler  │ ──▶ │AI Classifier │ ──▶ │AI Transformer│ ──▶ │ Validator │ ──▶ ES
  └──────────────┘     └──────────────┘     └──────────────┘     └──────────┘
         │                    │                    │                   │
         │                    │                    │                   │
         ▼                    ▼                    ▼                   ▼
  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐     ┌──────────┐
  │  웹/API/PDF  │     │ TTL Classes  │     │TTL Properties│     │  SHACL   │
  │  데이터 수집  │     │ 기반 분류     │     │ 기반 매핑     │     │  검증    │
  └──────────────┘     └──────────────┘     └──────────────┘     └──────────┘
```

---

## Phase 1: AI Crawler

### 역할

웹, API, PDF 등 다양한 소스에서 관련 데이터 자동 수집

### TTL 활용: 데이터 소스 힌트

```turtle
# TTL에 데이터 소스 메타데이터 추가 (향후)
clair:Organization clair:dataSource [
    clair:sourceType "api" ;
    clair:endpoint "https://dart.fss.or.kr/api/..." ;
    clair:fields "corp_name", "bizr_no" ;
    clair:refreshInterval "P1D"  # 1일 주기
] .

clair:CexService clair:dataSource [
    clair:sourceType "web" ;
    clair:url "https://coinmarketcap.com/exchanges/" ;
    clair:selector ".exchange-name"
] .
```

### AI 크롤러 동작

```python
class AICrawler:
    def __init__(self, ttl_parser, llm):
        self.sources = ttl_parser.get_data_sources()
        self.llm = llm

    def crawl(self, entity_class: str):
        source = self.sources.get(entity_class)

        if source["type"] == "api":
            return self.fetch_api(source)
        elif source["type"] == "web":
            # LLM이 웹페이지에서 관련 데이터 추출
            html = self.fetch_html(source["url"])
            return self.llm.extract(html, entity_class)
```

---

## Phase 2: AI Classifier

### 역할

수집된 원천 데이터를 적절한 엔티티 타입으로 분류

### TTL 활용: 의미론적 메타데이터

```turtle
# AI가 이해할 수 있는 설명
clair:CexService a rdfs:Class ;
    rdfs:label "Centralized Exchange Service" ;
    rdfs:comment "A centralized cryptocurrency exchange platform where
                  users trade digital assets through a trusted intermediary." ;
    rdfs:subClassOf clair:BlockchainExchangeService .

clair:Organization a rdfs:Class ;
    rdfs:label "Organization" ;
    rdfs:comment "A company or legal entity that operates business activities." .
```

### AI 분류 동작

```python
class AIClassifier:
    def __init__(self, ttl_parser, llm):
        self.classes = ttl_parser.get_all_classes_with_metadata()
        self.llm = llm

    def classify(self, raw_data: dict) -> str:
        prompt = f"""
        Given these entity types and their descriptions:
        {self.format_classes()}

        Classify this data:
        {raw_data}

        Return the most appropriate entity type URI.
        """
        return self.llm.generate(prompt)
```

### 분류 예시

```
Input: {"회사명": "두나무", "거래소": "업비트", "설립일": "2012-01-01"}

AI 분석:
- "회사명" → Organization 관련
- "거래소" → CexService 관련
- 두나무는 업비트를 운영하는 회사

Output:
- Primary: schema:Organization
- Related: clair:CexService (via clair:operatesExchange)
```

---

## Phase 3: AI Transformer

### 역할

원천 데이터 필드를 TTL 프로퍼티에 매핑하여 JSON Entity 생성

### TTL 활용: 프로퍼티 정의

```turtle
clair:businessNumber a rdf:Property ;
    rdfs:label "business number" ;
    rdfs:comment "Korean business registration number (10 digits)" ;
    schema:domainIncludes schema:Organization ;
    schema:rangeIncludes xsd:keyword .

clair:operatesExchange a rdf:Property ;
    rdfs:label "operates exchange" ;
    rdfs:comment "Links an organization to the exchange service it operates" ;
    schema:domainIncludes schema:Organization ;
    schema:rangeIncludes clair:CexService .
```

### AI 변환 동작

```python
class AITransformer:
    def __init__(self, ttl_parser, llm):
        self.ttl_parser = ttl_parser
        self.llm = llm

    def transform(self, raw_data: dict, entity_class: str) -> dict:
        properties = self.ttl_parser.get_class_properties(entity_class)

        prompt = f"""
        Given TTL schema properties for {entity_class}:
        {self.format_properties(properties)}

        Map this raw data to predicates:
        {raw_data}

        Rules:
        - Use value_keyword for xsd:keyword
        - Use value_string for xsd:string
        - Use value_uri for URI references (clair:*)
        - Generate entity_id following pattern: https://clairx.ai/{entity_class}/...
        """

        return self.llm.generate_json(prompt)
```

### 변환 예시

```
Input:
{
    "회사명": "두나무",
    "사업자번호": "1234567890",
    "운영거래소": "업비트"
}

AI Prompt:
Given TTL schema properties for Organization:
- schema:name (xsd:string): "The name of the organization"
- clair:businessNumber (xsd:keyword): "Korean business registration number"
- clair:operatesExchange (clair:CexService): "Exchange operated by this org"

Map this raw data to predicates...

AI Output:
{
    "entity_id": "https://clairx.ai/Organization/.korea/1234567890",
    "entity_type": "https://clairx.ai/Organization",
    "graph": "https://clairx.ai/graph/kyb/korea",
    "predicates": [
        {"name": "schema:name", "value_keyword": "두나무", "value_string": "두나무"},
        {"name": "clair:businessNumber", "value_keyword": "1234567890"},
        {"name": "clair:operatesExchange", "value_uri": "https://clairx.ai/CexService/Upbit"}
    ]
}
```

---

## Phase 4: SHACL Validator

### 역할

AI가 생성한 엔티티가 스키마 규칙을 준수하는지 검증

### SHACL Shape 정의

```turtle
# clair.shapes.ttl
clair:OrganizationShape a sh:NodeShape ;
    sh:targetClass schema:Organization ;

    # 필수 필드
    sh:property [
        sh:path schema:name ;
        sh:minCount 1 ;
        sh:datatype xsd:string ;
        sh:message "Organization must have a name"
    ] ;

    # 선택 필드 + 타입 검증
    sh:property [
        sh:path clair:operatesExchange ;
        sh:class clair:CexService ;
        sh:message "operatesExchange must reference a CexService"
    ] ;

    # 형식 검증
    sh:property [
        sh:path clair:businessNumber ;
        sh:pattern "^[0-9]{10}$" ;
        sh:message "Business number must be 10 digits"
    ] .
```

### 검증 동작

```python
from pyshacl import validate

class SHACLValidator:
    def __init__(self, shapes_graph):
        self.shapes = shapes_graph

    def validate(self, entity: dict) -> tuple[bool, list]:
        # JSON → RDF 변환 후 검증
        entity_graph = self.json_to_rdf(entity)

        conforms, _, results = validate(
            entity_graph,
            shacl_graph=self.shapes,
            inference='rdfs'
        )

        if not conforms:
            errors = self.parse_validation_errors(results)
            return False, errors

        return True, []
```

### 검증 결과 예시

```
✅ schema:name: Required, present
✅ clair:businessNumber: Valid pattern (10 digits)
✅ clair:operatesExchange: Valid URI, CexService exists
────────────────────────────────────────────────────
Result: VALID → Load to ES

❌ clair:businessNumber: Invalid pattern "123456789" (9 digits)
────────────────────────────────────────────────────
Result: INVALID → Reject or Human Review
```

---

## TTL 보강 포인트

### 현재 충분한 것

| 요소 | 현재 상태 | AI 활용 |
|------|----------|---------|
| 클래스 정의 | `rdfs:label`, `rdfs:comment` | 분류 기준 |
| 프로퍼티 정의 | `domain`, `range` | 매핑 규칙 |
| 계층 구조 | `rdfs:subClassOf` | 상속 추론 |
| 타입 정보 | `xsd:*`, `clair:*` | 값 검증 |

### 보강 필요 항목

```turtle
# 1. 예시 데이터 (Few-shot learning용)
clair:CexService clair:example [
    clair:input "Upbit is a Korean cryptocurrency exchange" ;
    clair:output <https://clairx.ai/CexService/Upbit>
] .

# 2. 동의어/별칭 (Entity Resolution용)
clair:CexService clair:aliases "CEX", "중앙화거래소", "가상자산거래소" .

# 3. 데이터 소스 힌트 (Crawler 가이드)
clair:Organization clair:dataSource [
    clair:sourceType "api" ;
    clair:endpoint "https://dart.fss.or.kr/api/..."
] .

# 4. SHACL Shape 강화
clair:OrganizationShape a sh:NodeShape ;
    sh:property [
        sh:path clair:businessNumber ;
        sh:pattern "^[0-9]{10}$"
    ] .
```

---

## 확장성 평가

```
현재 TTL 기반 아키텍처: 70% 준비됨

✅ 충분한 것:
   • 클래스/프로퍼티 의미론 (AI가 이해 가능)
   • 계층 구조 (분류 기준)
   • 타입 시스템 (값 검증)

⚠️ 보강 필요:
   • Few-shot 예시 데이터
   • 동의어/별칭 사전
   • SHACL Shape 강화
   • 데이터 소스 메타데이터
```

---

## 구현 로드맵

| Phase | 목표 | 기간 |
|-------|------|------|
| **Phase 0** | TTL 보강 (예시, 별칭, SHACL) | - |
| **Phase 1** | AI Classifier 구현 | - |
| **Phase 2** | AI Transformer 구현 | - |
| **Phase 3** | SHACL Validator 통합 | - |
| **Phase 4** | AI Crawler 구현 | - |
| **Phase 5** | 전체 파이프라인 통합 | - |

---

## 현재 구현 단계

AI 자동화는 Phase 3 (장기 비전)입니다.

**현재 완료**:
- ✅ Phase 1: 핵심 파이프라인 구축 (TTL Parser, Transformer, ES Loader)

**다음 단계**:
- 📋 Phase 2: Config 외부화 (JSON 설정 기반)
- 🔮 Phase 3: AI 자동화 (이 문서)

---

## Related Documentation

- [TTL-Based Pipeline Guide](./auto-pipeline.md) - **현재 구현 사용법** (Phase 1)
- [Pipeline Architecture](./pipeline-architecture.md) - 전체 아키텍처 및 구현 단계
- [TTL → JSON 변환](./ttl-to-json.md) - 변환 규칙 상세
- [ES 매핑 생성](./es-mapping-generation.md) - ES 인덱스 전략

---

*마지막 업데이트: 2026-01-09*
