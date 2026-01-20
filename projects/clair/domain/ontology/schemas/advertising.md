---
title: 광고 데이터 온톨로지 스펙 (Advertising Ontology Specification)
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
triggers:
  - "광고 온톨로지 스키마 확인할 때"
  - "Campaign/AdSpend 엔티티 설계할 때"
related:
  - "./logistics.md"
  - "./schemas.md"
  - "../../../nexy/domains/marketing/marketing-analysis-guide.md"
---
# 광고 데이터 온톨로지 스펙 (Advertising Ontology Specification)

## TL;DR

NEXY AI 시스템에서 광고 데이터(Google Ads, Meta Ads, Naver Ads)를 Knowledge Graph로 관리하기 위한 온톨로지 설계입니다.

- **목적**: 광고 캠페인과 물류/주문 데이터를 연결하여 aROAS, rCAC 계산
- **핵심 엔티티**: Campaign, AdGroup, AdCreative, AdSpend
- **활용**: "무진장세일-겨울 캠페인의 aROAS는?", "서울 타겟 광고 중 재고 부족 SKU는?"
- **저장**: Elasticsearch (`korea_advertising_*` 인덱스)

---

## 📌 온톨로지 구조

### Entity ID 체계

```
https://clairx.ai/{EntityType}/.korea.advertising/{id}

예시:
https://clairx.ai/Campaign/.korea.advertising/cmp_928374
https://clairx.ai/AdGroup/.korea.advertising/adg_192837
https://clairx.ai/AdCreative/.korea.advertising/adc_847291
https://clairx.ai/AdSpend/.korea.advertising/spend_20251206_cmp_928374
```

---

## 핵심 엔티티

### 1. Campaign (광고 캠페인)

**Entity ID**: `https://clairx.ai/Campaign/.korea.advertising/{campaign_id}`

**속성 (Predicates):**

| Predicate | Type | 설명 | 예시 |
|-----------|------|------|------|
| `identifier` | keyword | Entity ID | `https://clairx.ai/Campaign/...` |
| `schema:name` | keyword | 캠페인명 | `무진장세일-겨울` |
| `clair:campaignId` | keyword | 캠페인 식별자 | `cmp_928374` |
| `clair:platform` | keyword | 광고 플랫폼 | `GOOGLE/META/NAVER/TIKTOK` |
| `clair:status` | keyword | 캠페인 상태 | `ACTIVE/PAUSED/COMPLETED` |
| `clair:budget` | number | 일 예산 (원) | `500000` |
| `clair:targetRegion` | keyword | 타겟 지역 Entity ID | `https://clairx.ai/Place/seoul_gangnam` |
| `clair:startDate` | datetime | 캠페인 시작일 | `2025-11-01T00:00:00Z` |
| `clair:endDate` | datetime | 캠페인 종료일 | `2025-12-31T23:59:59Z` |
| `clair:promotedProduct` | keyword | 광고 상품 Entity ID | `https://clairx.ai/Product/.korea.logistics/SKU-2847` |

**관계:**
- `clair:targetRegion` → Place (타겟 지역)
- `clair:promotedProduct` → Product (광고 상품)
- `clair:hasAdGroup` → AdGroup (광고 그룹)

---

### 2. AdGroup (광고 그룹)

**Entity ID**: `https://clairx.ai/AdGroup/.korea.advertising/{adgroup_id}`

**속성:**

| Predicate | Type | 설명 | 예시 |
|-----------|------|------|------|
| `identifier` | keyword | Entity ID | `https://clairx.ai/AdGroup/...` |
| `schema:name` | keyword | 광고그룹명 | `겨울-한정-에어팟케이스` |
| `clair:adGroupId` | keyword | 광고그룹 식별자 | `adg_192837` |
| `clair:campaign` | keyword | 소속 캠페인 Entity ID | `https://clairx.ai/Campaign/...` |
| `clair:targetAudience` | keyword | 타겟 오디언스 | `25-34_FEMALE` |
| `clair:bidStrategy` | keyword | 입찰 전략 | `CPC/CPM/CPA` |

**관계:**
- `clair:campaign` → Campaign (소속 캠페인)
- `clair:hasCreative` → AdCreative (광고 소재)

---

### 3. AdCreative (광고 소재)

**Entity ID**: `https://clairx.ai/AdCreative/.korea.advertising/{creative_id}`

**속성:**

| Predicate | Type | 설명 | 예시 |
|-----------|------|------|------|
| `identifier` | keyword | Entity ID | `https://clairx.ai/AdCreative/...` |
| `schema:name` | keyword | 소재명 | `에어팟케이스-블루-할인` |
| `clair:creativeId` | keyword | 소재 식별자 | `adc_847291` |
| `clair:adGroup` | keyword | 소속 광고그룹 Entity ID | `https://clairx.ai/AdGroup/...` |
| `clair:creativeType` | keyword | 소재 유형 | `IMAGE/VIDEO/CAROUSEL` |
| `clair:headline` | text | 광고 제목 | `겨울 한정 에어팟 케이스 50% 할인!` |
| `clair:description` | text | 광고 설명 | `오늘만 특가! 무료배송` |

---

### 4. AdSpend (광고 지출 데이터)

**Entity ID**: `https://clairx.ai/AdSpend/.korea.advertising/spend_{date}_{campaign_id}`

**속성:**

| Predicate | Type | 설명 | 예시 |
|-----------|------|------|------|
| `identifier` | keyword | Entity ID | `https://clairx.ai/AdSpend/...` |
| `clair:campaign` | keyword | 캠페인 Entity ID | `https://clairx.ai/Campaign/...` |
| `clair:date` | datetime | 집계 날짜 | `2025-12-06T00:00:00Z` |
| `clair:spend` | number | 광고비 (원) | `1200000` |
| `clair:impressions` | number | 노출수 | `10000` |
| `clair:clicks` | number | 클릭수 | `1000` |
| `clair:conversions` | number | 전환수 (결제 기준) | `100` |
| `clair:conversionValue` | number | 전환 가치 (매출) | `5000000` |
| `clair:ctr` | number | 클릭률 | `0.1` |
| `clair:cpc` | number | 클릭당 비용 | `1200` |
| `clair:roas` | number | ROAS (전통적) | `4.17` |

**관계:**
- `clair:campaign` → Campaign (소속 캠페인)
- `clair:targetRegion` → Place (타겟 지역)

---

## 광고-물류 연결 구조

### Campaign → Product (광고 상품)

```
Campaign (무진장세일-겨울)
  ↓ clair:promotedProduct
Product (SKU-2847)
  ↓ 재고/배송 데이터
Inventory (재고 25%)
Shipment (ETA +1.2일)
```

### Campaign → Place (타겟 지역)

```
Campaign (서울-강남-타겟)
  ↓ clair:targetRegion
Place (seoul_gangnam)
  ↓ 배송 데이터
Shipment (배송 지연)
DeliveryLocation (강남구)
```

### AdSpend → Order (전환 연결)

```
AdSpend (2025-12-06, cmp_928374)
  ↓ clair:conversions (100건)
Order (ORD-20251206-001)
  ↓ schema:orderDelivery
Shipment (배송 완료 여부)
  → SVA (배송 완료 전환만 인정)
```

---

## aROAS / rCAC 계산 로직

### aROAS (Adjusted ROAS)

```
aROAS = (매출 - 환불) × f(재고, ETA, 지역) / 광고비

f(재고, ETA, 지역) = f_stock × f_eta × f_region

데이터 조회:
1. AdSpend에서 광고비, 전환 가치 조회
2. Order → Shipment에서 배송 완료 여부 확인 (SVA)
3. Product에서 재고율 조회 → f_stock
4. Shipment에서 ETA 지연 조회 → f_eta
5. Place에서 지역 리스크 조회 → f_region
```

### rCAC (Return-adjusted CAC)

```
rCAC = 광고비 / (신규 고객 - 환불 고객)

데이터 조회:
1. AdSpend에서 광고비 조회
2. Order에서 신규 고객 여부 확인 (schema:customer → ServiceUser)
3. Order에서 환불 여부 확인 (schema:orderStatus = REFUNDED)
```

---

## Elasticsearch 인덱스 구조

### 1. `korea_advertising_campaign`

- Campaign 엔티티 저장
- 매핑: 기본 온톨로지 구조 + nested predicates

### 2. `korea_advertising_adspend`

- AdSpend 일별 집계 데이터
- 시계열 데이터로 날짜별 파티셔닝 가능

### 3. `korea_advertising_adgroup`

- AdGroup 엔티티 저장

### 4. `korea_advertising_adcreative`

- AdCreative 엔티티 저장

---

## 샘플 데이터 구조

### ⚠️ 중요: `entity_id` vs `identifier` 구분

**ES 문서 구조**:
```json
{
  "entity_id": "https://clairx.ai/Campaign/...",  // ← Top-level 필드 (ES 조회용)
  "predicates": [
    {"name": "identifier", "value_keyword": "..."}  // ← Nested 필드 (온톨로지 표준)
  ]
}
```

**주의사항**:
- ES 쿼리에서 Campaign URI 추출 시 `entity_id` 사용 (Top-level)
- `identifier`는 predicates 배열 내부에만 존재
- ❌ `_source: ["identifier"]` → 빈 결과 반환
- ✅ `_source: ["entity_id"]` → 정상 결과 반환

**버그 사례** (2024-12):
```python
# ❌ Wrong: identifier는 top-level 필드가 아님
campaigns = es.search(_source=["identifier"])
campaign_uris = [hit["_source"]["identifier"] for hit in hits]  # KeyError!

# ✅ Correct: entity_id 사용
campaigns = es.search(_source=["entity_id"])
campaign_uris = [hit["_source"]["entity_id"] for hit in hits]  # OK
```

---

### Campaign 예시

```json
{
  "entity_id": "https://clairx.ai/Campaign/.korea.advertising/cmp_928374",
  "entity_type": "https://clairx.ai/Campaign",
  "graph": "https://clairx.ai/graph/advertising/korea",
  "predicates": [
    {
      "name": "identifier",
      "value_keyword": "https://clairx.ai/Campaign/.korea.advertising/cmp_928374"
    },
    {
      "name": "schema:name",
      "value_keyword": "무진장세일-겨울"
    },
    {
      "name": "clair:campaignId",
      "value_keyword": "cmp_928374"
    },
    {
      "name": "clair:platform",
      "value_keyword": "GOOGLE"
    },
    {
      "name": "clair:status",
      "value_keyword": "ACTIVE"
    },
    {
      "name": "clair:budget",
      "value_double": 500000.0
    },
    {
      "name": "clair:targetRegion",
      "value_uri": "https://clairx.ai/Place/seoul_gangnam"
    },
    {
      "name": "clair:promotedProduct",
      "value_uri": "https://clairx.ai/Product/.korea.logistics/SKU-2847"
    }
  ]
}
```

### AdSpend 예시

```json
{
  "entity_id": "https://clairx.ai/AdSpend/.korea.advertising/spend_20251206_cmp_928374",
  "entity_type": "https://clairx.ai/AdSpend",
  "graph": "https://clairx.ai/graph/advertising/korea",
  "predicates": [
    {
      "name": "clair:campaign",
      "value_uri": "https://clairx.ai/Campaign/.korea.advertising/cmp_928374"
    },
    {
      "name": "clair:date",
      "value_datetime": "2025-12-06T00:00:00Z"
    },
    {
      "name": "clair:spend",
      "value_double": 1200000.0
    },
    {
      "name": "clair:impressions",
      "value_double": 10000.0
    },
    {
      "name": "clair:clicks",
      "value_double": 1000.0
    },
    {
      "name": "clair:conversions",
      "value_double": 100.0
    },
    {
      "name": "clair:conversionValue",
      "value_double": 5000000.0
    }
  ]
}
```

---

## 다음 단계

1. ✅ 온톨로지 스펙 정의 완료
2. ⏳ Elasticsearch 매핑 생성
3. ⏳ 샘플 데이터 생성 스크립트
4. ⏳ 데이터 색인
5. ⏳ SPARQL 쿼리 작성
6. ⏳ Dashboard API 구현
