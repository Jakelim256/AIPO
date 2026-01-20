---
title: Logistics Ontology Schema
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
triggers:
  - "물류 온톨로지 스키마 확인할 때"
  - "Order/Shipment/Product 엔티티 설계할 때"
related:
  - "./advertising.md"
  - "./schemas.md"
  - "../../../nexy/domains/marketing/marketing-analysis-guide.md"
---
# Logistics Ontology Schema

NEXY AI 시스템을 위한 물류/배송 데이터 온톨로지 설계입니다.

## TL;DR

- **목적**: 물류 데이터를 Knowledge Graph로 구축, KYC/블록체인과 연결
- **핵심 엔티티**: Order, Shipment, Product, Carrier, Warehouse
- **KYC 연결**: `Order.customer` → `ServiceUser` → `BlockchainAccount`
- **Place 통합**: 기존 `schema:Place` 재사용, 계층 구조 (region/district)
- **미래 확장**: CI값 매칭 → Person-ServiceUser 연결 → 블록체인 지갑 추적

---

## 설계 원칙

### 1. 기존 스키마 재사용

| 스키마 | 재사용 | 확장 |
|--------|--------|------|
| `schema:Place` | ✅ 그대로 사용 | `clair:placeLevel` 추가 |
| `schema:Person` | ✅ ServiceUser 상위 | - |
| `schema:Order` | ✅ 상위 클래스 | 물류 전용 프로퍼티 추가 |
| `schema:ParcelDelivery` | ✅ Shipment 상위 | 인사이트용 프로퍼티 추가 |
| `schema:Product` | ✅ 상위 클래스 | 재고 관리 프로퍼티 추가 |

### 2. KYC-블록체인 연결 설계

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         물류-KYC-블록체인 연결                            │
└─────────────────────────────────────────────────────────────────────────┘

Order (물류 주문)
  ├── schema:customer ──────────────→ ServiceUser (KYC 고객)
  │                                        ├── schema:homeLocation → Place
  │                                        ├── schema:memberOf → Service (거래소)
  │                                        └── clair:hasBlockchainAccount → BlockchainAccount
  │                                                                              ↓
  │                                                                   블록체인 거래 추적 가능!
  └── clair:deliveryLocation ───────→ Place (배송 지역)
                                           │
                                           └── 동일 Place로 KYB(기업)와도 연결

[미래 확장 - CI값 매칭]
Person (실제 사람)
  └── CI값 매칭 → ServiceUser → BlockchainAccount
                       ↓
              물류 주문자의 블록체인 활동 분석 가능
```

### 3. Place 계층 구조

```
Place (region level)
├── entity_id: https://clairx.ai/Place/seoul
├── clair:placeLevel: "region"
├── schema:name: "서울특별시"
└── schema:containedInPlace: null

Place (district level)
├── entity_id: https://clairx.ai/Place/seoul_gangnam
├── clair:placeLevel: "district"
├── schema:name: "강남구"
└── schema:containedInPlace: https://clairx.ai/Place/seoul  ← 상위 연결
```

---

## Entity 정의

### 1. Order (주문)

**Entity Type**: `https://clairx.ai/Order`
**상위 클래스**: `schema:Order`
**Entity ID 패턴**: `https://clairx.ai/Order/.korea.logistics/{order_id}`

| Predicate | Range | 설명 | 출처 |
|-----------|-------|------|------|
| `schema:orderNumber` | xsd:keyword | 주문 번호 | schema.org |
| `schema:orderDate` | xsd:dateTime | 주문 일시 | schema.org |
| `clair:orderStatus` | xsd:keyword | 주문 상태 | clair 확장 |
| `schema:customer` | ServiceUser | **고객 (KYC 연결)** | schema.org |
| `schema:orderDelivery` | Shipment | 배송 연결 | schema.org |
| `clair:deliveryLocation` | Place | **배송 지역 (Place 연결)** | clair 확장 |
| `clair:orderedItem` | Product | 주문 상품 | clair 확장 |
| `clair:totalAmount` | xsd:decimal | 주문 총액 (원) | clair 확장 |
| `clair:itemCount` | xsd:integer | 상품 개수 | clair 확장 |
| `clair:paymentMethod` | xsd:keyword | 결제 수단 | clair 확장 |

**Order Status 값**:
- `PENDING` - 주문 대기
- `PROCESSING` - 처리 중
- `SHIPPED` - 배송 시작
- `DELIVERED` - 배송 완료
- `CANCELLED` - 취소됨

### 2. Shipment (배송)

**Entity Type**: `https://clairx.ai/Shipment`
**상위 클래스**: `schema:ParcelDelivery`
**Entity ID 패턴**: `https://clairx.ai/Shipment/.korea.logistics/{shipment_id}`

| Predicate | Range | 설명 | 출처 |
|-----------|-------|------|------|
| `schema:trackingNumber` | xsd:keyword | 운송장 번호 | schema.org |
| `clair:shipmentStatus` | xsd:keyword | 배송 상태 | clair 확장 |
| `schema:partOfOrder` | Order | 주문 연결 | schema.org |
| `schema:carrier` | Carrier | 운송사 | schema.org |
| `schema:originAddress` | Warehouse | 출발 창고 | schema.org |
| `schema:deliveryAddress` | DeliveryLocation | 배송지 | schema.org |
| `clair:deliveryLocation` | Place | **배송 지역** | clair 확장 |
| `clair:dispatchedAt` | xsd:dateTime | 출고 일시 | clair 확장 |
| `clair:estimatedDelivery` | xsd:dateTime | 예상 배송 | clair 확장 |
| `clair:actualDelivery` | xsd:dateTime | 실제 배송 | clair 확장 |
| `clair:deliveryDelay` | xsd:integer | 지연 시간 (분) | clair 확장 |
| `clair:cancellationReason` | xsd:keyword | 취소 사유 | clair 확장 |
| `clair:returnStatus` | xsd:keyword | 반품 상태 | clair 확장 |

**Shipment Status 값**:
- `PENDING` - 배송 대기
- `IN_TRANSIT` - 배송 중
- `OUT_FOR_DELIVERY` - 배송 출발
- `DELIVERED` - 배송 완료
- `FAILED` - 배송 실패

**Cancellation Reason 값**:
- `CUSTOMER_REQUEST` - 고객 요청
- `INVENTORY_ISSUE` - 재고 문제
- `CARRIER_ISSUE` - 배송사 문제
- `PAYMENT_ISSUE` - 결제 문제
- `ADDRESS_ISSUE` - 주소 오류

### 3. Product (상품)

**Entity Type**: `https://clairx.ai/Product`
**상위 클래스**: `schema:Product`
**Entity ID 패턴**: `https://clairx.ai/Product/.korea.logistics/{sku}`

| Predicate | Range | 설명 | 출처 |
|-----------|-------|------|------|
| `schema:sku` | xsd:keyword | SKU 코드 | schema.org |
| `schema:name` | xsd:string | 상품명 | schema.org |
| `schema:category` | xsd:keyword | 카테고리 | schema.org |
| `clair:stockQuantity` | xsd:integer | 총 재고 | clair 확장 |
| `clair:reservedQuantity` | xsd:integer | 예약 수량 | clair 확장 |
| `clair:availableQuantity` | xsd:integer | 가용 재고 | clair 확장 |
| `clair:reorderPoint` | xsd:integer | 재주문 기준 | clair 확장 |
| `clair:price` | xsd:decimal | 가격 (원) | clair 확장 |
| `clair:dailyAverageSales` | xsd:decimal | 일평균 판매 (인사이트) | clair 확장 |
| `clair:leadTimeDays` | xsd:integer | 리드타임 (인사이트) | clair 확장 |

### 4. Carrier (운송사)

**Entity Type**: `https://clairx.ai/Carrier`
**상위 클래스**: `schema:Organization`
**Entity ID 패턴**: `https://clairx.ai/Carrier/.korea.logistics/{carrier_code}`

| Predicate | Range | 설명 | 출처 |
|-----------|-------|------|------|
| `schema:name` | xsd:string | 운송사명 | schema.org |
| `schema:url` | xsd:anyURI | 웹사이트 | schema.org |
| `clair:carrierCode` | xsd:keyword | 운송사 코드 | clair 확장 |
| `clair:serviceType` | xsd:keyword | 서비스 유형 | clair 확장 |
| `clair:averageDeliveryTime` | xsd:integer | 평균 배송 시간 | clair 확장 |
| `clair:onTimeRate` | xsd:decimal | 정시 배송률 (%) | clair 확장 |

**한국 주요 운송사**:

| 코드 | 이름 | 연락처 |
|------|------|--------|
| `CJ` | CJ대한통운 | 1588-1255 |
| `HANJIN` | 한진택배 | 1588-0011 |
| `LOTTE` | 롯데택배 | 1588-2121 |
| `POST` | 우체국택배 | 1588-1300 |
| `LOGEN` | 로젠택배 | 1588-9988 |

### 5. Warehouse (창고)

**Entity Type**: `https://clairx.ai/Warehouse`
**상위 클래스**: `schema:Place`
**Entity ID 패턴**: `https://clairx.ai/Warehouse/.korea.logistics/{warehouse_id}`

| Predicate | Range | 설명 | 출처 |
|-----------|-------|------|------|
| `schema:name` | xsd:string | 창고명 | schema.org |
| `clair:warehouseCode` | xsd:keyword | 창고 코드 | clair 확장 |
| `clair:region` | Place | 창고 지역 | clair 확장 |
| `clair:capacity` | xsd:integer | 보관 용량 | clair 확장 |

---

## Place 통합 설계

### Entity ID 패턴

```
# Region Level (시/도)
https://clairx.ai/Place/seoul
https://clairx.ai/Place/busan
https://clairx.ai/Place/gyeonggi

# District Level (구/군)
https://clairx.ai/Place/seoul_gangnam
https://clairx.ai/Place/seoul_songpa
https://clairx.ai/Place/busan_haeundae
```

### 서울 15개 구

| 권역 | 코드 | 한글명 | Entity ID |
|------|------|--------|-----------|
| 강남권 | gangnam | 강남구 | `Place/seoul_gangnam` |
| 강남권 | seocho | 서초구 | `Place/seoul_seocho` |
| 강남권 | songpa | 송파구 | `Place/seoul_songpa` |
| 강남권 | gangdong | 강동구 | `Place/seoul_gangdong` |
| 서남권 | yeongdeungpo | 영등포구 | `Place/seoul_yeongdeungpo` |
| 서남권 | guro | 구로구 | `Place/seoul_guro` |
| 서남권 | gwanak | 관악구 | `Place/seoul_gwanak` |
| 서북권 | mapo | 마포구 | `Place/seoul_mapo` |
| 서북권 | eunpyeong | 은평구 | `Place/seoul_eunpyeong` |
| 서북권 | seodaemun | 서대문구 | `Place/seoul_seodaemun` |
| 동북권 | gangbuk | 강북구 | `Place/seoul_gangbuk` |
| 동북권 | nowon | 노원구 | `Place/seoul_nowon` |
| 동북권 | dobong | 도봉구 | `Place/seoul_dobong` |
| 중심권 | jongno | 종로구 | `Place/seoul_jongno` |
| 중심권 | jung | 중구 | `Place/seoul_jung` |

### Place 연결 예시

```json
{
  "entity_id": "https://clairx.ai/Place/seoul_gangnam",
  "entity_type": "https://clairx.ai/Place",
  "predicates": [
    {"name": "identifier", "value_keyword": "https://clairx.ai/Place/seoul_gangnam"},
    {"name": "schema:name", "value_string": "강남구"},
    {"name": "schema:addressRegion", "value_keyword": "seoul"},
    {"name": "schema:addressLocality", "value_keyword": "gangnam"},
    {"name": "clair:placeLevel", "value_keyword": "district"},
    {"name": "schema:containedInPlace", "value_uri": "https://clairx.ai/Place/seoul"}
  ]
}
```

---

## KYC 연결 패턴

### Order → ServiceUser 연결

```json
{
  "entity_id": "https://clairx.ai/Order/.korea.logistics/ORD-20251206-001",
  "entity_type": "https://clairx.ai/Order",
  "predicates": [
    {"name": "schema:orderNumber", "value_keyword": "ORD-20251206-001"},
    {"name": "schema:customer", "value_uri": "https://clairx.ai/ServiceUser/upbit/user001"},
    {"name": "clair:deliveryLocation", "value_uri": "https://clairx.ai/Place/seoul_gangnam"}
  ]
}
```

### ServiceUser의 기존 연결

```json
{
  "entity_id": "https://clairx.ai/ServiceUser/upbit/user001",
  "entity_type": "https://clairx.ai/ServiceUser",
  "predicates": [
    {"name": "schema:name", "value_string": "김민수"},
    {"name": "schema:homeLocation", "value_uri": "https://clairx.ai/Place/seoul_gangnam"},
    {"name": "schema:memberOf", "value_uri": "https://clairx.ai/Service/upbit"},
    {"name": "clair:hasBlockchainAccount", "value_uri": "https://clairx.ai/BlockchainAccount/evm.1/0x742d..."}
  ]
}
```

### 연결 활용 쿼리

```sparql
# "강남구에서 주문한 고객 중 블록체인 거래 이력이 있는 사람"
SELECT ?customer ?order ?blockchainAccount ?transfer
WHERE {
  ?order clair:deliveryLocation <https://clairx.ai/Place/seoul_gangnam> .
  ?order schema:customer ?customer .
  ?customer clair:hasBlockchainAccount ?blockchainAccount .
  ?transfer sender.sameAs ?blockchainAccount .
}
```

---

## 인사이트용 Predicate

### 재고 위험 예측

```
재고 소진 예상일 = availableQuantity / dailyAverageSales
위험 여부 = 재고 소진 예상일 < leadTimeDays
```

| Predicate | 용도 |
|-----------|------|
| `clair:dailyAverageSales` | 일평균 판매량 |
| `clair:leadTimeDays` | 재고 입고 소요일 |
| `clair:availableQuantity` | 가용 재고 |

### aROAS (배송 가중 ROAS)

```
aROAS = ROAS × deliverySuccessRate

예시:
- ROAS: 3.0
- 배송 성공률: 92%
- aROAS: 3.0 × 0.92 = 2.76
```

| Predicate | 용도 |
|-----------|------|
| `clair:aROAS` | 배송 가중 ROAS |
| `clair:deliverySuccessRate` | 지역별 배송 성공률 |

---

## 데이터 로딩 순서

```
1. Place (region)     → 시/도
2. Place (district)   → 구/군 (containedInPlace → region)
3. Carrier            → 운송사 (독립)
4. Warehouse          → 창고 (Place 참조)
5. Product            → 상품 (Warehouse 참조)
6. ServiceUser        → 고객 (Place 참조) - KYC
7. Order              → 주문 (ServiceUser, Place 참조)
8. Shipment           → 배송 (Order, Carrier 참조)
```

---

## ES 인덱스 현황 (2026-01-04)

### PRD ES 적재 완료

```
dataservice_logistics_order_202601        500 docs
dataservice_logistics_shipment_202601     500 docs
dataservice_logistics_product_202601       15 docs
dataservice_logistics_carrier_202601        5 docs
dataservice_logistics_warehouse_202601     14 docs
dataservice_logistics_place_202601         17 docs
────────────────────────────────────────────────
총계: 1,051 entities
```

### 인덱스 네이밍 규칙

```
dataservice_logistics_{entity_type}_{YYYYMM}
```

### 적재 스크립트 위치

```
clair-service-api-v2/ontology-data/data-pipeline/logistics/
└── load_logistics_data.py    # AutoTransformer 기반 적재
```

### entity-transform-config.json

```json
"Order": {
  "entityIdPattern": "Order/{orderId}",
  "graphUriPattern": "https://clairx.ai/graph/logistics/order",
  "keyFields": ["orderId"],
  "fieldMappings": {
    "orderId": "schema:orderNumber",
    "customer": "schema:customer",
    "deliveryLocation": "clair:deliveryLocation"
  }
}
```

---

## 미래 확장: CI값 매칭

### 연결 시나리오

```
[현재]
Order → schema:customer → ServiceUser (upbit 계정)
                              └── clair:hasBlockchainAccount → BlockchainAccount

[미래 - CI값 매칭 후]
Person (실제 사람)
  ├── CI값: "abc123..."
  └── 매칭된 ServiceUser들
       ├── ServiceUser/upbit/user001
       ├── ServiceUser/bithumb/user002
       └── 각각 hasBlockchainAccount → 다수의 지갑

[분석 가능]
물류 주문자 "홍길동"
  → CI 매칭 → 여러 거래소 계정 발견
  → 각 계정의 블록체인 지갑 추적
  → 자금 흐름 분석
```

---

## Related Documentation

**Schema Reference**:
- [KYC Schema](./kyc.md) - ServiceUser 연결
- [Place Entity](./place.md) - 지역 통합
- [KYB Korea](./kyb-korea.md) - 기업 데이터

**Implementation**:
- [NEXY Logistics Spec](../../../nexy/domains/logistics/logistics-ontology-spec.md) - 상세 구현 스펙
- [Data Integration Design](../../../nexy/domains/cross-domain/data-integration-design.md) - 크로스 분석 설계

**Reference**:
- [Entity ID System](../../entity-id-system.md) - Entity ID 체계
- [Ontology Model](../ontology-model.md) - 온톨로지 기본 개념

---

**Last Updated**: 2026-01-04 | **Version**: 1.1 (ES 적재 완료)
