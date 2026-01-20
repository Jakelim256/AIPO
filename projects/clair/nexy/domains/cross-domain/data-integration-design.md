---
title: NEXY 물류-캠페인 크로스 분석 데이터 설계
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/nexy"
triggers:
  - "물류-캠페인 크로스 분석 설계할 때"
  - "aROAS 계산 로직 확인할 때"
  - "Place/SKU 스키마 통일할 때"
related:
  - "./logistics-ontology-spec.md"
  - "./user-scenarios-by-screen.md"
---
# NEXY 물류-캠페인 크로스 분석 데이터 설계

## TL;DR

- **목적**: 캠페인 효과가 물류(재고/배송)에 미치는 영향을 실시간 분석
- **핵심**: Place/SKU 스키마 통일, 인사이트용 필드 추가
- **Ontology 변경**: 없음 (predicate 기반 구조로 동적 확장)

---

## 1. 데이터 연결 구조

```
Campaign (광고)                     Product (물류)
├── targetRegion ─────────────────→ Place (seoul_gangnam)
├── promotedProduct ──────────────→ Product (SKU-2847)
│                                      └── warehouse → Warehouse
│                                                        └── region → Place
AdSpend (일별 광고 지출)
├── campaign → Campaign
├── aROAS (배송 성공률 가중)
└── deliverySuccessRate (지역별)

Order/Shipment (물류)
├── deliveryLocation → Place
├── cancellationReason
└── returnStatus
```

---

## 2. Place 스키마 통일

### 표준 형식
```
https://clairx.ai/Place/{region}_{district}
```

### 계층 구조
```
Place (region level)
├── entity_id: https://clairx.ai/Place/seoul
├── clair:placeLevel: "region"
├── schema:name: "서울특별시"
└── containedInPlace: null

Place (district level)
├── entity_id: https://clairx.ai/Place/seoul_gangnam
├── clair:placeLevel: "district"
├── schema:name: "강남구"
└── containedInPlace: https://clairx.ai/Place/seoul
```

### 서울 15개 구

| 권역 | 구 코드 | 한글명 | 특성 |
|------|--------|--------|------|
| 강남권 | gangnam | 강남구 | 상권 밀집 |
| 강남권 | seocho | 서초구 | 상권 밀집 |
| 강남권 | songpa | 송파구 | 상권 밀집 |
| 강남권 | gangdong | 강동구 | 주거 |
| 서남권 | yeongdeungpo | 영등포구 | 물류 허브 |
| 서남권 | guro | 구로구 | 물류 허브 |
| 서남권 | gwanak | 관악구 | 주거 |
| 서북권 | mapo | 마포구 | 상권 |
| 서북권 | eunpyeong | 은평구 | 주거 |
| 서북권 | seodaemun | 서대문구 | 주거 |
| 동북권 | gangbuk | 강북구 | 주거 |
| 동북권 | nowon | 노원구 | 인구 1위 |
| 동북권 | dobong | 도봉구 | 주거 |
| 중심권 | jongno | 종로구 | 상권 |
| 중심권 | jung | 중구 | 상권 |

---

## 3. 통합 SKU 목록 (15개)

물류 Product를 Master로 사용:

### ELECTRONICS
| SKU | 상품명 | 가격 |
|-----|--------|------|
| SKU-2847 | 갤럭시 S24 Ultra 256GB | 1,590,000 |
| SKU-1023 | 아이폰 15 Pro 128GB | 1,550,000 |
| SKU-3421 | 맥북 프로 14인치 M3 | 2,690,000 |
| SKU-5672 | 에어팟 Pro 2세대 | 359,000 |
| SKU-8901 | 갤럭시 워치 6 | 359,000 |

### FASHION
| SKU | 상품명 | 가격 |
|-----|--------|------|
| SKU-4201 | 나이키 에어맥스 270 | 189,000 |
| SKU-6543 | 아디다스 울트라부스트 | 219,000 |
| SKU-7821 | 노스페이스 패딩 자켓 | 499,000 |
| SKU-2109 | MLB 모자 | 49,000 |
| SKU-9234 | 리바이스 511 청바지 | 129,000 |

### HOME
| SKU | 상품명 | 가격 |
|-----|--------|------|
| SKU-3087 | 다이슨 V15 무선청소기 | 1,090,000 |
| SKU-5421 | 쿠쿠 전기압력밥솥 10인용 | 459,000 |
| SKU-6709 | LG 스타일러 | 1,990,000 |
| SKU-1287 | 샤오미 공기청정기 4 Pro | 239,000 |
| SKU-8765 | 필립스 에어프라이어 | 189,000 |

---

## 4. 인사이트용 Predicate 추가

### 4.1 재고 위험 예측

**Product에 추가**:
```json
{
  "name": "clair:dailyAverageSales",
  "value_double": 25.0
},
{
  "name": "clair:leadTimeDays",
  "value_double": 7.0
}
```

**AI 추론 로직**:
```
재고 소진 예상일 = available_quantity / daily_average_sales
위험 여부 = 재고 소진 예상일 < lead_time_days
```

### 4.2 배송 영향도

**Shipment에 추가**:
```json
{
  "name": "clair:cancellationReason",
  "value_keyword": "CUSTOMER_REQUEST"
},
{
  "name": "clair:returnStatus",
  "value_keyword": "NONE"
}
```

**취소 사유 종류**:
- `CUSTOMER_REQUEST`: 고객 요청
- `INVENTORY_ISSUE`: 재고 문제
- `CARRIER_ISSUE`: 배송사 문제
- `PAYMENT_ISSUE`: 결제 문제
- `ADDRESS_ISSUE`: 주소 오류

**반품 상태**:
- `NONE`: 반품 없음
- `REQUESTED`: 반품 요청
- `RETURNED`: 반품 완료

### 4.3 aROAS 물류 연계

**AdSpend에 추가**:
```json
{
  "name": "clair:aROAS",
  "value_double": 2.8
},
{
  "name": "clair:deliverySuccessRate",
  "value_double": 0.92
}
```

**aROAS 계산 공식**:
```
aROAS = ROAS × deliverySuccessRate

예시:
- ROAS: 3.0
- 배송 성공률: 92%
- aROAS: 3.0 × 0.92 = 2.76
```

---

## 5. 크로스 분석 시나리오

### 시나리오 1: 재고 위기 예측

```
1. [캠페인 조회] 강남구 타겟 "겨울 패딩 프로모션" 진행 중
2. [예상 효과] expectedSalesIncrease = 2.5 (150% 증가 예상)
3. [현재 재고] SKU-7821 (노스페이스 패딩): 30개
4. [일평균 판매] dailyAverageSales = 10개
5. [캠페인 후 예상] 10 × 2.5 = 25개/일
6. [재고 소진] 30 / 25 = 1.2일 후 소진
7. [리드타임] leadTimeDays = 5일
8. [결론] "SKU-7821 긴급 발주 필요 - 1.2일 후 품절 예상, 리드타임 5일"
```

### 시나리오 2: 배송 영향도 분석

```
1. [캠페인 타겟] 송파구 광고 진행 중
2. [배송 현황] 송파구 최근 7일 배송 데이터 조회
3. [취소율 계산]
   - 전체 배송: 1,200건
   - 취소/실패: 96건 (8%)
   - 취소 사유 분석:
     - CARRIER_ISSUE: 60건 (62.5%)
     - INVENTORY_ISSUE: 24건 (25%)
     - 기타: 12건 (12.5%)
4. [결론] "송파구 배송 취소율 8% - 한진택배 이슈 확인 필요"
```

### 시나리오 3: aROAS 물류 연계

```
1. [캠페인] "블랙프라이데이-페이커" (강남구 타겟)
2. [광고 성과]
   - 광고비: 5,000,000원
   - 전환 매출: 15,000,000원
   - ROAS: 3.0
3. [배송 성과]
   - 강남구 배송 성공률: 94%
4. [aROAS 계산]
   - aROAS = 3.0 × 0.94 = 2.82
5. [비교] 서초구 aROAS 3.2 vs 강남구 2.82
6. [결론] "강남구 배송 성공률 개선 시 aROAS 0.4 상승 가능"
```

---

## 6. ES 쿼리 예시

### 재고 위험 제품 조회

```json
{
  "query": {
    "bool": {
      "must": [
        {"term": {"entity_type": "https://clairx.ai/Product"}},
        {
          "nested": {
            "path": "predicates",
            "query": {
              "bool": {
                "must": [
                  {"term": {"predicates.name": "clair:availableQuantity"}},
                  {"range": {"predicates.value_double": {"lt": 50}}}
                ]
              }
            }
          }
        }
      ]
    }
  }
}
```

### 지역별 배송 취소율

```json
{
  "size": 0,
  "query": {
    "bool": {
      "must": [
        {"term": {"entity_type": "https://clairx.ai/Shipment"}},
        {
          "nested": {
            "path": "predicates",
            "query": {
              "term": {"predicates.value_uri": "https://clairx.ai/Place/seoul_gangnam"}
            }
          }
        }
      ]
    }
  },
  "aggs": {
    "status_breakdown": {
      "nested": {"path": "predicates"},
      "aggs": {
        "by_status": {
          "filter": {"term": {"predicates.name": "clair:shipmentStatus"}},
          "aggs": {
            "statuses": {
              "terms": {"field": "predicates.value_keyword"}
            }
          }
        }
      }
    }
  }
}
```

---

## 7. 데이터 로딩 순서

```
1. Place (region)     → 시/도
2. Place (district)   → 구/군 (containedInPlace → region)
3. Warehouse          → Place 참조
4. Product            → Warehouse 참조
5. Carrier            → 독립
6. Campaign           → Place, Product 참조
7. Order              → Place 참조
8. Shipment           → Order, Carrier 참조
9. AdSpend            → Campaign 참조
```

---

## 8. 수정 파일 목록

| 파일 | 변경 내용 |
|------|----------|
| `ontology-data/collectors/logistics/sample_data_generator.py` | 서울 15구 확장, 인사이트 필드 추가 |
| `ontology-data/scripts/generate_advertising_data.py` | REGIONS/SKUS 통일, aROAS 필드 추가 |
| `ontology-data/transformers/logistics_transformer.py` | 새 predicate 변환 추가 |
| `ontology-data/scripts/load_logistics_data.py` | district_places 로딩 추가 |

---

## Related Documentation

- [NEXY Architecture](./architecture.md)
- [User Scenarios by Screen](./user-scenarios-by-screen.md)
- [Ontology Model](../../domain/ontology-model.md)
