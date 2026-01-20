---
title: Nexy 물류 마케팅 분석 가이드
akb_type: node
status: active
tags:
  - "type/guide"
  - "domain/nexy"
  - "domain/marketing"
triggers:
  - "Nexy 마케팅 분석 방법 확인할 때"
  - "aROAS/rCAC 계산 로직 확인할 때"
  - "광고-물류 연결 분석할 때"
related:
  - "../../../domain/ontology/schemas/logistics.md"
  - "../../../domain/ontology/schemas/advertising.md"
  - "../../nexy.md"
---
# Nexy 물류 마케팅 분석 가이드

## TL;DR

Nexy가 **광고(Advertising)**와 **물류(Logistics)** 온톨로지를 통합하여 마케팅 분석을 수행하는 방법입니다.

- **핵심 지표**: aROAS (조정 ROAS), rCAC (조정 CAC)
- **분석 관점**: 광고 성과 + 물류 리스크 통합
- **활용**: "무진장세일 캠페인의 aROAS는?", "배송 지연 지역에 광고 예산 줄여줘"
- **온톨로지 참조**: `domain/ontology/schemas/logistics.md`, `advertising.md`

---

## 온톨로지 참조

> ⚠️ **엔티티 스키마**는 `domain/ontology/schemas/`에서 관리합니다.
> 이 문서는 **Nexy가 어떻게 사용하는지**에 집중합니다.

| 도메인 | 스키마 문서 | 핵심 엔티티 |
|--------|------------|------------|
| 광고 | `schemas/advertising.md` | Campaign, AdGroup, AdSpend, AdCreative |
| 물류 | `schemas/logistics.md` | Order, Shipment, Product, Place, Carrier |

---

## 핵심 분석 지표

### aROAS (Adjusted ROAS)

기존 ROAS에 **물류 리스크**를 반영한 조정 ROAS입니다.

```
aROAS = (매출 - 환불) × f(재고, ETA, 지역) / 광고비

f = f_stock × f_eta × f_region

f_stock = min(1.0, 재고율 / 기준재고율)     # 재고 부족 페널티
f_eta   = max(0.5, 1 - 지연일수 × 0.1)      # 배송 지연 페널티
f_region = 지역별 리스크 계수               # 지역 리스크 페널티
```

**데이터 소스 연결:**
```
Campaign.promotedProduct → Product.availableQuantity → f_stock
Campaign.targetRegion → Shipment.deliveryDelay → f_eta
Campaign.targetRegion → Place 리스크 데이터 → f_region
AdSpend.conversionValue → 매출
Order.orderStatus = REFUNDED → 환불
```

### rCAC (Return-adjusted CAC)

환불을 반영한 실질 고객획득비용입니다.

```
rCAC = 광고비 / (신규 고객 - 환불 고객)
```

**데이터 소스 연결:**
```
AdSpend.spend → 광고비
AdSpend.conversions → Order (신규 전환)
Order.orderStatus = REFUNDED → 환불 고객
Order.customer → ServiceUser (신규 여부 판단)
```

---

## 광고-물류 연결 구조

### 1. Campaign → Product (광고 상품)

```mermaid
graph LR
    A[Campaign<br/>무진장세일-겨울] -->|promotedProduct| B[Product<br/>SKU-2847]
    B -->|재고 데이터| C[Inventory<br/>재고 25%]
    B -->|배송 데이터| D[Shipment<br/>ETA +1.2일]
```

**분석 시나리오:**
- "광고 중인 SKU의 재고 부족 경고"
- "재고 부족 상품 광고 일시 중지 권고"

### 2. Campaign → Place (타겟 지역)

```mermaid
graph LR
    A[Campaign<br/>서울-강남-타겟] -->|targetRegion| B[Place<br/>seoul_gangnam]
    B -->|배송 데이터| C[Shipment<br/>배송 지연]
    B -->|환불 데이터| D[Order<br/>환불율 15%]
```

**분석 시나리오:**
- "배송 지연 지역의 광고 예산 조정"
- "환불율 높은 지역 타겟 제외"

### 3. AdSpend → Order (전환 연결)

```mermaid
graph LR
    A[AdSpend<br/>2025-12-06] -->|conversions| B[Order<br/>100건]
    B -->|orderDelivery| C[Shipment<br/>배송 완료 80건]
    C -->|SVA| D[실질 전환 80건]
```

**분석 시나리오:**
- "배송 완료 기준 실질 전환율 계산 (SVA)"
- "배송 실패 건 제외한 aROAS 계산"

---

## Nexy 쿼리 예시

### 시나리오 1: 캠페인 aROAS 분석

**사용자 질문:**
> "무진장세일 캠페인의 aROAS 알려줘"

**Nexy 쿼리 플로우:**

1. **AdSpend 조회** - 광고비, 매출
```
AdSpend WHERE campaign = "무진장세일"
→ spend, conversionValue, conversions
```

2. **Product 조회** - 재고율 (f_stock)
```
Campaign.promotedProduct → Product
→ availableQuantity, reorderPoint
```

3. **Shipment 조회** - 배송 지연 (f_eta)
```
Order WHERE campaign 전환 → Shipment
→ deliveryDelay 평균
```

4. **aROAS 계산**
```python
f_stock = min(1.0, available / reorder_point)  # 0.8
f_eta = max(0.5, 1 - avg_delay * 0.1)          # 0.9
f_region = 0.95  # 지역 리스크
f = f_stock * f_eta * f_region                  # 0.684

aroas = (매출 - 환불) * f / 광고비
```

### 시나리오 2: 배송 지연 지역 광고 조정

**사용자 질문:**
> "배송 지연이 심한 지역에 광고 예산 줄여줘"

**Nexy 쿼리 플로우:**

1. **Shipment 조회** - 지역별 배송 지연
```
Shipment GROUP BY deliveryLocation
WHERE deliveryDelay > 24시간
→ 지연 지역 목록
```

2. **Campaign 조회** - 해당 지역 타겟 캠페인
```
Campaign WHERE targetRegion IN (지연 지역)
→ 캠페인 목록, 현재 예산
```

3. **예산 조정 제안**
```json
{
  "insights": [{
    "type": "high",
    "category": "region",
    "title": "부산 지역 광고 예산 조정 권고",
    "description": "부산 배송 지연 48시간, 환불율 15%",
    "action_text": "예산 30% 감소 권고"
  }],
  "ux_actions": [{
    "action_type": "adjust_ad_budget",
    "target": "busan",
    "params": {"change_percent": -30}
  }]
}
```

---

## 프롬프트 연결

Nexy Backend의 marketing 모드 프롬프트:

```
prompts/marketing/
├── plan_next_query.yaml       # 광고+물류 연결 쿼리 계획
├── evaluate_satisfaction.yaml # aROAS 계산 가능 여부 평가
└── synthesize_insights.yaml   # 마케팅 인사이트 종합
```

**프롬프트에 포함된 지식:**
- 광고/물류 엔티티 목록
- aROAS/rCAC 계산 공식
- 광고-물류 연결 관계

---

## Elasticsearch 인덱스

| 인덱스 | 엔티티 | 용도 |
|--------|--------|------|
| `korea_advertising_campaign` | Campaign | 캠페인 정보 |
| `korea_advertising_adspend` | AdSpend | 일별 광고 성과 |
| `korea_logistics_order*` | Order | 주문 데이터 |
| `korea_logistics_shipment*` | Shipment | 배송 데이터 |
| `korea_logistics_product` | Product | 재고 데이터 |
| `korea_logistics_place` | Place | 지역 데이터 |

---

## 관련 문서

- 📖 [Nexy Hub](../../nexy.md) - Nexy 프로젝트 진입점
- 📖 [물류 온톨로지 스키마](../../../domain/ontology/schemas/logistics.md)
- 📖 [광고 온톨로지 스키마](../../../domain/ontology/schemas/advertising.md) (예정)
- 📖 [Query Routing](../../architecture/kg-ai-integration/query-routing.md)

---

**작성일**: 2025-01-05
**버전**: 1.0
