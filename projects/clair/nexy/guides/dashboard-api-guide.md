---
title: NEXY Dashboard API Guide
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/nexy"
triggers:
  - "Dashboard Overview API 확인할 때"
  - "KG API 직접 호출 패턴 볼 때"
  - "초기 로드 그래프 데이터 설계할 때"
related:
  - "./frontend-components.md"
  - "../architecture/overview.md"
---
# NEXY Dashboard API Guide

## TL;DR

Dashboard Overview API는 **KG API 직접 호출 방식**을 사용하여 초기 로드 시 그래프 데이터를 제공합니다.
- **목적**: 초기 페이지 로드 시 관계 그래프 탭에 데이터 표시
- **성능**: ~0.5-1초 (KG AI 대비 10배 빠름)
- **구조**: NEXY Backend → KG API → Elasticsearch

## 아키텍처

### 전체 데이터 플로우

```mermaid
sequenceDiagram
    participant Frontend as NEXY Frontend
    participant Backend as NEXY Backend
    participant KG_API as KG API (Port 8003)
    participant ES as Elasticsearch

    Frontend->>Backend: GET /api/v1/dashboard/overview

    par Parallel KPI Calculation
        Backend->>ES: Campaign, Order, Shipment 집계
        ES-->>Backend: KPI 원시 데이터
        Backend->>Backend: KPI 계산 (aROAS, rCAC 등)
    end

    par Parallel Graph Data Query
        Backend->>KG_API: query_top_campaigns()
        KG_API->>ES: SPARQL → Elasticsearch
        ES-->>KG_API: Campaign nodes & edges
        KG_API-->>Backend: {nodes, edges}

        Backend->>KG_API: query_low_stock_products()
        KG_API->>ES: SPARQL → Elasticsearch
        ES-->>KG_API: Product nodes & edges
        KG_API-->>Backend: {nodes, edges}

        Backend->>KG_API: query_delayed_warehouses()
        KG_API->>ES: SPARQL → Elasticsearch
        ES-->>KG_API: Warehouse nodes & edges
        KG_API-->>Backend: {nodes, edges}
    end

    Backend->>Backend: Transform KG API Response<br/>(Node label 추가, Edge 변환)
    Backend-->>Frontend: {kpi, insights, regional, graph_data}
```

### KG API vs KG AI 비교

| 방식 | 사용 시점 | 성능 | 데이터 정확도 | 용도 |
|------|----------|------|---------------|------|
| **KG API 직접 호출** | Dashboard 초기 로드 | ~0.5s | 높음 (미리 정의된 쿼리) | 빠른 조회 |
| **KG AI (Thinking Query AI)** | Chat 질문 응답 | ~5-10s | 매우 높음 (AI 쿼리 최적화) | 복잡한 분석 |

**선택 기준**:
- **Dashboard Overview**: 고정된 쿼리 → KG API 직접 호출 ✅
- **Chat 질문**: 동적 질문 → KG AI 사용 ✅

## Dashboard Service 구조

### 1. 통합 엔드포인트: `/api/v1/dashboard/overview`

**하나의 API 호출로 모든 데이터 반환**:

```python
# dashboard_service.py
async def get_dashboard_overview(
    self,
    start_date: Optional[datetime] = None,
    end_date: Optional[datetime] = None,
    limit: int = 10
) -> Dict[str, Any]:
    """
    통합 대시보드 데이터 조회 (KPI + Insights + Regional + Graph)
    """
    results = await asyncio.gather(
        self.get_kpi_summary(start_date, end_date),
        self.get_insights(start_date, end_date, limit),
        self.get_regional_summary(start_date, end_date),
        self._get_overview_graph_data(),  # ← KG API 직접 호출
        return_exceptions=True
    )

    return {
        "kpi": results[0],
        "insights": results[1],
        "regional_summary": results[2],
        "graph_data": results[3]  # ← 초기 그래프 데이터
    }
```

### 2. KG API Client: `kg_api_client.py`

**미리 정의된 SPARQL 쿼리 실행**:

```python
class KGApiClient:
    def __init__(self, base_url: str = "http://localhost:8003"):
        self.base_url = base_url
        self.timeout = 5.0

    async def query_sparql(
        self,
        select: List[str],
        where: List[Dict[str, str]],
        limit: int = 10
    ) -> Dict[str, Any]:
        """KG API에 SPARQL 쿼리 전송"""
        request_payload = {
            "select": select,
            "where": where,
            "limit": limit,
            "offset": 0
        }

        async with httpx.AsyncClient(timeout=self.timeout) as client:
            response = await client.post(
                f"{self.base_url}/api/v1/knowledge-graph/ontology/query",
                json=request_payload
            )
            return response.json()
```

**예시: Campaign 조회**:

```python
async def query_top_campaigns(self, limit: int = 5) -> Dict[str, Any]:
    """
    상위 성과 캠페인 조회
    """
    return await self.query_sparql(
        select=["?campaign", "?campaignName", "?budget", "?product"],
        where=[
            {
                "subject": "?campaign",
                "predicate": "rdf:type",
                "object": "https://clairx.ai/Campaign"
            },
            {
                "subject": "?campaign",
                "predicate": "schema:name",
                "object": "?campaignName"
            },
            {
                "subject": "?campaign",
                "predicate": "clair:budget",
                "object": "?budget"
            },
            {
                "subject": "?campaign",
                "predicate": "clair:promotedProduct",
                "object": "?product"
            }
        ],
        limit=limit
    )
```

### 3. 응답 변환: KG API → Frontend 형식

**문제**: KG API와 Frontend의 데이터 구조 불일치

**KG API 응답**:
```json
{
  "graph": {
    "nodes": [{
      "id": "https://clairx.ai/Campaign/.korea.advertising/cmp_928376",
      "type": "Campaign",
      "properties": {
        "predicates": [
          {"name": "schema:name", "value_keyword": "설날맞이-대세일-3"}
        ]
      }
      // ❌ label 필드 없음
    }],
    "edges": [{
      "from": "source_id",
      "to": "target_id",
      "relationship": "rdf:type"
      // ❌ source, target, label 형식 아님
    }]
  }
}
```

**Frontend 요구 형식**:
```json
{
  "nodes": [{
    "id": "...",
    "type": "Campaign",
    "label": "설날맞이-대세일-3",  // ✅ 필요
    "properties": {...}
  }],
  "edges": [{
    "source": "...",
    "target": "...",
    "label": "rdf:type",
    "properties": {}
  }]
}
```

**해결 방법**:

```python
# dashboard_service.py
async def _get_overview_graph_data(self) -> Dict[str, Any]:
    """KG API 직접 호출 → 그래프 데이터 조회"""

    # 병렬 쿼리 실행
    results = await asyncio.gather(
        self.kg_api_client.query_top_campaigns(),
        self.kg_api_client.query_low_stock_products(),
        self.kg_api_client.query_delayed_warehouses(),
        return_exceptions=True
    )

    all_nodes = []
    all_edges = []

    for result in results:
        if result.get("graph"):
            graph_data = result["graph"]

            # 1️⃣ Nodes: label 추가
            nodes = graph_data.get("nodes", [])
            for node in nodes:
                if "label" not in node:
                    label = self._extract_label_from_node(node)
                    node["label"] = label

            # 2️⃣ Edges: from/to → source/target 변환
            edges = graph_data.get("edges", [])
            transformed_edges = []
            for edge in edges:
                transformed_edges.append({
                    "source": edge.get("from"),
                    "target": edge.get("to"),
                    "label": edge.get("relationship", ""),
                    "properties": {}
                })

            all_nodes.extend(nodes)
            all_edges.extend(transformed_edges)

    return {"nodes": all_nodes, "edges": all_edges}

def _extract_label_from_node(self, node: Dict[str, Any]) -> str:
    """Node의 predicates에서 label 추출"""
    predicates = node.get("properties", {}).get("predicates", [])

    # 1. schema:name 우선
    for pred in predicates:
        if pred.get("name") == "schema:name":
            return pred.get("value_keyword", "Unknown")

    # 2. schema:sku (Product용)
    for pred in predicates:
        if pred.get("name") == "schema:sku":
            return pred.get("value_keyword", "Unknown")

    # 3. Fallback: node id의 마지막 부분
    node_id = node.get("id", "Unknown")
    if "/" in node_id:
        return node_id.split("/")[-1]
    return node_id
```

## 실제 쿼리 예시

### Elasticsearch 데이터 구조

**Campaign 엔티티**:
```json
{
  "identifier": "https://clairx.ai/Campaign/.korea.advertising/cmp_928376",
  "entity_type": "https://clairx.ai/Campaign",
  "predicates": [
    {"name": "schema:name", "value_keyword": "설날맞이-대세일-3"},
    {"name": "clair:campaignId", "value_keyword": "cmp_928376"},
    {"name": "clair:platform", "value_keyword": "META"},
    {"name": "clair:budget", "value_double": 460000.0},
    {"name": "clair:promotedProduct", "value_uri": "https://clairx.ai/Product/..."}
  ]
}
```

**SPARQL 쿼리 (KG API가 실행)**:
```sparql
SELECT ?campaign ?campaignName ?budget ?product
WHERE {
  ?campaign rdf:type <https://clairx.ai/Campaign> .
  ?campaign schema:name ?campaignName .
  ?campaign clair:budget ?budget .
  ?campaign clair:promotedProduct ?product .
}
LIMIT 5
```

**KG API 응답 (변환 전)**:
```json
{
  "results": {
    "bindings": [...],
    "count": 5
  },
  "graph": {
    "nodes": [
      {
        "id": "https://clairx.ai/Campaign/.korea.advertising/cmp_928376",
        "type": "Campaign",
        "properties": {
          "entityId": "...",
          "variable": "?campaign",
          "predicates": [
            {"name": "schema:name", "value_keyword": "설날맞이-대세일-3"}
          ]
        }
      }
    ],
    "edges": [
      {
        "from": "https://clairx.ai/Campaign/...",
        "to": "https://clairx.ai/Product/...",
        "relationship": "clair:promotedProduct"
      }
    ]
  }
}
```

**Dashboard Service 변환 후 (Frontend로 전송)**:
```json
{
  "nodes": [
    {
      "id": "https://clairx.ai/Campaign/.korea.advertising/cmp_928376",
      "type": "Campaign",
      "label": "설날맞이-대세일-3",  // ← 추가
      "properties": {...}
    }
  ],
  "edges": [
    {
      "source": "https://clairx.ai/Campaign/...",  // ← from 변환
      "target": "https://clairx.ai/Product/...",    // ← to 변환
      "label": "clair:promotedProduct",             // ← relationship 변환
      "properties": {}
    }
  ]
}
```

## 성능 최적화

### Parallel Queries

```python
# 3개 쿼리 병렬 실행 (순차: ~1.5s → 병렬: ~0.5s)
results = await asyncio.gather(
    self.kg_api_client.query_top_campaigns(),      # ~0.5s
    self.kg_api_client.query_low_stock_products(), # ~0.5s
    self.kg_api_client.query_delayed_warehouses(), # ~0.5s
    return_exceptions=True  # 하나 실패해도 전체 중단 안 함
)
```

### Graceful Degradation

```python
# 일부 쿼리 실패 시 Mock 데이터 fallback
if not all_nodes:
    logger.warning("No data from KG API. Using fallback mock data.")
    return await self._get_mock_graph_data()
```

## Known Issues & Solutions

### Issue 1: SPARQL 쿼리에 없는 필드 요청

**문제**:
```python
# ❌ Bad: clair:aROAS 필드가 실제 데이터에 없음
where=[
    {"subject": "?campaign", "predicate": "clair:aROAS", "object": "?aroas"}
]
# Result: 0 results returned
```

**해결**:
```python
# ✅ Good: 실제 존재하는 필드만 요청
where=[
    {"subject": "?campaign", "predicate": "schema:name", "object": "?campaignName"},
    {"subject": "?campaign", "predicate": "clair:budget", "object": "?budget"}
]
```

**교훈**: SPARQL 쿼리 작성 전 Elasticsearch 데이터 구조 확인 필수!

### Issue 2: Node/Edge Validation 에러

**문제**:
```
FastAPI ResponseValidationError: Field required: 'label'
```

**원인**: KG API 응답에 `label` 필드 없음, Frontend Pydantic 모델은 필수 요구

**해결**: `_extract_label_from_node()` 함수로 label 추가 (위 코드 참조)

### Issue 3: Mock 데이터 vs 실제 데이터 혼동

**문제**: 개발 초기 Mock 데이터 사용 중 실제 데이터로 전환 시 혼란

**해결**:
```python
# 로그로 데이터 소스 명시
if not all_nodes:
    logger.warning("No data from KG API. Using fallback mock data.")
    return await self._get_mock_graph_data()
else:
    logger.info(f"Total graph data: {len(all_nodes)} nodes (from KG API)")
```

### Issue 4: `entity_id` vs `identifier` ES 쿼리 오류 (2024-12)

**문제**: 지역별 광고비 조회 시 모든 값이 0으로 반환됨

```python
# ❌ Wrong: identifier는 top-level 필드가 아님
campaigns = es.search(
    index="korea_advertising_campaign",
    body={"query": {...}},
    _source=["identifier"]  # ← 빈 결과 반환!
)
campaign_uris = [hit["_source"]["identifier"] for hit in hits]  # KeyError!
```

**원인**: ES 문서 구조 오해
```json
{
  "entity_id": "https://clairx.ai/Campaign/...",  // ← Top-level (ES 조회용)
  "predicates": [
    {"name": "identifier", "value_keyword": "..."}  // ← Nested (온톨로지 표준)
  ]
}
```

**해결**:
```python
# ✅ Correct: entity_id 사용
campaigns = es.search(
    index="korea_advertising_campaign",
    body={"query": {...}},
    _source=["entity_id"]  # ← 정상 결과 반환
)
campaign_uris = [hit["_source"]["entity_id"] for hit in hits]  # OK
```

**영향 범위**: `_get_region_ad_spend()`, `_get_campaign_ad_spend()` 등 Campaign URI 조회 로직

📖 **상세 문서**: [advertising-ontology-spec.md](./advertising-ontology-spec.md#⚠️-중요-entity_id-vs-identifier-구분)

### Issue 5: InsightResponse 필드 누락

**문제**: Frontend에서 인사이트 카테고리와 영향 받는 캠페인/지역 표시 안 됨

```python
# ❌ Wrong: 필수 필드 누락
class InsightResponse(BaseModel):
    type: str
    title: str
    description: str
    action_text: Optional[str]
    # category, impact_score, affected_* 필드 없음!
```

**해결**: Pydantic 스키마에 누락된 필드 추가

```python
# ✅ Correct: 전체 InsightResponse 스키마
class InsightResponse(BaseModel):
    type: str  # "high", "medium", "low"
    category: Optional[str]  # "campaign", "inventory", "delivery", "region"
    title: str
    description: str
    impact_score: float = 0.0  # 0-1 우선순위 점수
    action_text: Optional[str]
    affected_campaigns: List[str] = []  # 영향 받는 캠페인 ID 목록
    affected_regions: List[str] = []  # 영향 받는 지역 ID 목록
    confidence: float = 0.0  # 0-1 신뢰도 점수
```

**InsightResponse 스키마 설명**:

| 필드 | 타입 | 설명 | 예시 |
|------|------|------|------|
| `type` | str | 인사이트 중요도 | `"high"`, `"medium"`, `"low"` |
| `category` | Optional[str] | 인사이트 분류 | `"campaign"`, `"inventory"`, `"delivery"`, `"region"` |
| `title` | str | 인사이트 제목 | `"경기도 aROAS 저조"` |
| `description` | str | 상세 설명 | `"aROAS 0.20 (광고 효율 매우 낮음)"` |
| `impact_score` | float | 우선순위 점수 (0-1) | `0.8` |
| `action_text` | Optional[str] | 권장 조치 | `"광고 예산 재배분 검토"` |
| `affected_campaigns` | List[str] | 영향 캠페인 | `["cmp_928374", "cmp_192837"]` |
| `affected_regions` | List[str] | 영향 지역 | `["경기도", "인천"]` |
| `confidence` | float | 신뢰도 (0-1) | `0.9` |

## 테스트

### Backend 테스트

```bash
# 1. Dashboard overview API 호출
curl -s "http://localhost:8005/api/v1/dashboard/overview" | jq '{
  node_count: (.graph_data.nodes | length),
  edge_count: (.graph_data.edges | length),
  sample_node: .graph_data.nodes[0] | {id, type, label}
}'

# Expected Output:
# {
#   "node_count": 29,
#   "edge_count": 27,
#   "sample_node": {
#     "id": "https://clairx.ai/Campaign/...",
#     "type": "Campaign",
#     "label": "설날맞이-대세일-3"
#   }
# }
```

### 성능 측정

```bash
# 응답 시간 측정
time curl -s "http://localhost:8005/api/v1/dashboard/overview" > /dev/null

# Expected: ~0.5-1.0s (KG AI 대비 10배 빠름)
```

## 관련 문서

- 📖 [NEXY + KG-AI Architecture](../architecture/overview.md) - 전체 시스템 구조
- 📖 [KG AI Assistant Integration](../architecture/kg-ai-integration/query-routing.md) - 구현 상세
- 📖 [KG API Documentation](../../../apps/knowledge-graph/api/api.md)
- 📖 [Ontology Schema](../../domain/ontology-model.md)
