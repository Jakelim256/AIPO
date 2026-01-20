---
title: KG AI Predicate System
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/nexy"
triggers:
  - "known_predicates 목록 볼 때"
  - "value_double vs value_number 확인할 때"
  - "숫자 타입 처리 확인할 때"
related:
  - "./query-routing.md"
  - "./ontology-schema.md"
  - "../../domains/framl/framl-ontology-spec.md"
---
# KG AI Predicate System

## TL;DR

- **Predicates 위치**: `apps/knowledge-graph/ai-assistant/agents/thinking_query_ai.py:260-335`
- **숫자 타입**: `value_double` 또는 `value_long` (NOT `value_number`)
- **총 76개** predicates 등록 (blockchain 6개, advertising 14개, logistics 51개, common 5개)

---

## 1. Known Predicates 관리

### 위치

**파일**: `apps/knowledge-graph/ai-assistant/agents/thinking_query_ai.py`
**라인**: 260-335 (2025-12-10 업데이트)

### 전체 Predicates 목록 (76개)

```python
known_predicates = {
    # Common (5개)
    "rdf:type",
    "identifier",
    "tags",
    "schema:name",
    "schema:status",

    # Blockchain predicates (6개)
    "sender.accountAddress",
    "recipient.accountAddress",
    "sentAmount.amount",
    "network",
    "blockTimestamp",
    "transactionId",

    # Advertising predicates (14개)
    "clair:campaignId",
    "clair:platform",
    "schema:startDate",
    "schema:endDate",
    "clair:budget",
    "clair:targetRegion",
    "clair:targetAgeGroup",
    "clair:campaign",
    "clair:date",
    "clair:spend",           # ← 광고비 (중요!)
    "clair:impressions",
    "clair:clicks",
    "clair:conversions",     # ← 전환 수 (중요!)
    "clair:revenue",

    # Logistics predicates (51개)
    "schema:orderNumber",
    "schema:orderDate",
    "schema:orderStatus",
    "schema:customer",
    "schema:orderDelivery",
    "clair:totalAmount",
    "clair:itemCount",
    "clair:paymentMethod",
    "schema:deliveryLocation",
    "schema:trackingNumber",
    "schema:shipmentStatus",
    "schema:partOfOrder",
    "schema:carrier",
    "clair:carrierName",
    "schema:originAddress",
    "schema:deliveryAddress",
    "clair:dispatchedAt",
    "clair:estimatedDelivery",
    "clair:actualDelivery",
    "clair:deliveryDelay",    # ← 배송 지연 (중요!)
    "schema:sku",
    "schema:category",
    "clair:stockQuantity",     # ← 재고 수량 (중요!)
    "clair:reservedQuantity",
    "clair:availableQuantity", # ← 판매가능 재고 (중요!)
    "clair:reorderPoint",      # ← 재주문 시점 (중요!)
    "clair:price",
    "clair:weight",
    "clair:warehouse",
    "clair:warehouseCode",
    "schema:addressRegion",    # ← 지역 (중요!)
    "clair:capacity",
    "schema:containedInPlace",
    "schema:streetAddress",
    "schema:postalCode",
    "clair:locationName",
    "schema:url",
    "clair:carrierCode",
    "clair:serviceType",
    "clair:averageDeliveryTime",
    "clair:onTimeRate",
    "clair:contactNumber",
}
```

### 업데이트 히스토리

**2025-12-10**: NEXY 도메인 predicates 추가
- 이전: 13개 (blockchain 중심, logistics 3개만)
- 현재: 76개 (advertising 14개, logistics 51개 추가)
- 근본 원인: Query AI가 온톨로지를 몰라서 쿼리 실패

**추가된 핵심 predicates**:
- `clair:spend`, `clair:conversions` (광고 성과)
- `clair:stockQuantity`, `clair:availableQuantity` (재고 관리)
- `clair:deliveryDelay` (배송 지연 분석)
- `schema:addressRegion` (지역별 분석)

---

## 2. 숫자 타입 처리

### 중요: value_double 사용

Elasticsearch에 저장된 숫자 값들은 **`value_double`** 또는 **`value_long`**으로 저장됩니다.

**잘못된 코드**:
```python
val = pred.get("value_number")  # 항상 None!
```

**올바른 코드**:
```python
val = (pred.get("value_double") or
       pred.get("value_long") or
       pred.get("value_number"))  # fallback
```

### 실제 데이터 예시

```json
{
  "predicates": [
    {
      "name": "clair:spend",
      "value_double": 945304.98  // NOT value_number!
    },
    {
      "name": "clair:conversions",
      "value_double": 196.0
    },
    {
      "name": "clair:stockQuantity",
      "value_long": 46  // 정수는 value_long
    }
  ]
}
```

### 영향받는 필드들

**Advertising**:
- `clair:budget`, `clair:spend`, `clair:impressions`, `clair:clicks`
- `clair:conversions`, `clair:revenue`, `clair:ctr`, `clair:cpc`, `clair:roas`

**Logistics**:
- `clair:totalAmount`, `clair:itemCount`, `clair:deliveryDelay`
- `clair:stockQuantity`, `clair:availableQuantity`, `clair:reorderPoint`
- `clair:price`, `clair:weight`, `clair:capacity`
- `clair:averageDeliveryTime`, `clair:onTimeRate`

---

## 3. 트러블슈팅

### 문제: 숫자 값이 모두 N/A

**증상**:
```python
# 값이 항상 None
val = pred.get("value_number")  # None
```

**원인**:
- ES에는 `value_double` 또는 `value_long`으로 저장됨

**해결**:
```python
val = (pred.get("value_double") or
       pred.get("value_long") or
       pred.get("value_number"))
```

---

## 4. 새 도메인 추가 시 체크리스트

- [ ] `thinking_query_ai.py`의 `known_predicates`에 predicates 추가
- [ ] 숫자 타입은 `value_double` 또는 `value_long` 사용 확인
- [ ] KG AI Assistant 재시작 (port 8004)
- [ ] 테스트 쿼리 실행

---

## Related Documentation

- [Query Routing](./query-routing.md) - Query 실행 경로
- [Ontology Schema](./ontology-schema.md) - 온톨로지 스키마 파일
- [FrAML Ontology Spec](../../domains/framl/framl-ontology-spec.md) - FrAML 도메인 스펙

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 2.0 | 2025-12-30 | 문서 구조 리팩토링 - predicate-system 분리 |
| 1.0 | 2025-12-10 | 초기 작성 |
