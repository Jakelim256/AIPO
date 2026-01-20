---
title: Place Domain Schema (Shared)
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/place"
  - "domain/framl"
  - "standard/rdfs"
triggers:
  - "Place Schema"
  - "위치 엔티티"
  - "지역 기반"
  - "PostalAddress"
related:
  - "../framl-schema-vocabulary.md"
  - "kyc.md"
  - "kyb.md"
  - "../../entity-id-system.md"
---

# Place Domain Schema (Shared)

KYC와 KYB를 연결하는 지역 기반 엔티티

> 📖 **FrAML 전체 온톨로지**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md)

## TL;DR

- **목적**: KYC/KYB 데이터의 위치 기반 통합 검색, D3 Geo 시각화
- **계층**: Schema.org 표준 3 Levels (Country → State → City)
- **상세 주소**: PostalAddress (텍스트) + addressSubLocality (Clair 확장)
- **Geo 지원**: schema:geo → GeoCoordinates

⏱️ 읽기 시간: ~10분

---

## 1. Schema.org 매핑 원칙

| Schema.org | 정의 | 한국 | 미국 |
|------------|------|------|------|
| `schema:State` | 1차 행정구역 | **시/도** (17개) | State (50개 + DC) |
| `schema:City` | 2차 행정구역 | **시/군/구** (226개) | City |

```
schema:Place
└── schema:AdministrativeArea
    ├── schema:Country ─── addressCountry
    ├── schema:State ───── addressRegion (1차 행정구역)
    └── schema:City ────── addressLocality (2차 행정구역) + schema:geo
```

---

## 2. 한국 행정구역 매핑

### 2.1 1차 행정구역 → schema:State (17개)

| 유형 | 개수 | 예시 |
|------|------|------|
| 특별시 | 1 | 서울특별시 |
| 광역시 | 6 | 부산, 대구, 인천, 광주, 대전, 울산 |
| 특별자치시 | 1 | 세종특별자치시 |
| 도 | 6 | 경기, 충북, 충남, 전북, 전남, 경북, 경남 |
| 특별자치도 | 3 | 강원, 전북, 제주 |

### 2.2 2차 행정구역 → schema:City (226개)

| 유형 | 예시 | 비고 |
|------|------|------|
| 자치구 | 강남구, 해운대구 | 서울/광역시 하위 |
| 자치시 | 수원시, 성남시, 춘천시 | 도 하위 |
| 군 | 가평군, 양평군 | 도 하위 |

### 2.3 특수 케이스

| 케이스 | State | City | subLocality | 비고 |
|--------|-------|------|-------------|------|
| 세종시 | 세종특별자치시 | *(없음)* | 어진동 | 기초자치단체 없음 |
| 제주시 | 제주특별자치도 | 제주시 | 연동 | 행정시 (실용적 City 매핑) |
| 성남시 분당구 | 경기도 | 성남시 | 분당구 정자동 | 일반구는 subLocality |

---

## 3. Entity-Place 관계

```
┌──────────────┐                      ┌──────────────┐
│    Person    │                      │ Organization │
│    (KYC)     │                      │    (KYB)     │
└──────┬───────┘                      └──────┬───────┘
       │                                     │
       │ schema:homeLocation                 │ schema:location
       ▼                                     ▼
┌──────────────┐                      ┌──────────────┐
│     City     │◄─────────────────────│     City     │
└──────┬───────┘                      └──────────────┘
       │ containedInPlace
       ▼
┌──────────────┐      ┌──────────────┐
│    State     │      │  IPAddress   │ connectedFrom (City level)
└──────┬───────┘      └──────────────┘
       │ containedInPlace
       ▼
┌──────────────┐
│   Country    │
└──────────────┘

Person/Organization → schema:address → PostalAddress (상세 주소 텍스트)
```

---

## 4. PostalAddress 속성 매핑

```
┌─────────────────────────────────────────────────────────────────────────────────┐
│                              schema:PostalAddress                               │
├─────────────────────────────────────────────────────────────────────────────────┤
│  ┌─ Schema.org 표준 ────────────────────────────────────────────────────────┐  │
│  │ schema:addressCountry     # 국가 (KR, US)                                │  │
│  │ schema:addressRegion      # 시/도, State (1차 행정구역)                  │  │
│  │ schema:addressLocality    # 시/군/구, City (2차 행정구역)                │  │
│  │ schema:streetAddress      # 도로명 주소 (텍스트)                         │  │
│  │ schema:postalCode         # 우편번호                                     │  │
│  └──────────────────────────────────────────────────────────────────────────┘  │
│  ┌─ Clair 확장 ─────────────────────────────────────────────────────────────┐  │
│  │ clair:addressSubLocality  # 읍/면/동 + 일반구 (텍스트)                   │  │
│  │                           # (schema.org 표준에 없음)                     │  │
│  └──────────────────────────────────────────────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────────────────────────┘
```

---

## 5. 한국 주소 매핑 예시

| 실제 주소 | State | City | subLocality | streetAddress | postalCode |
|----------|-------|------|-------------|---------------|------------|
| 서울 강남구 역삼동 테헤란로 123 | 서울특별시 | 강남구 | 역삼동 | 테헤란로 123 | 06236 |
| 부산 해운대구 우동 센텀중앙로 79 | 부산광역시 | 해운대구 | 우동 | 센텀중앙로 79 | 48058 |
| 경기 성남시 분당구 정자동 불정로 6 | 경기도 | 성남시 | 분당구 정자동 | 불정로 6 | 13561 |
| 세종 어진동 한누리대로 2130 | 세종특별자치시 | - | 어진동 | 한누리대로 2130 | 30151 |
| 제주 제주시 연동 노형로 88 | 제주특별자치도 | 제주시 | 연동 | 노형로 88 | 63140 |

---

## 6. 미국 주소 매핑 예시

| 실제 주소 | State | City | subLocality | streetAddress | postalCode |
|----------|-------|------|-------------|---------------|------------|
| 1 Apple Park Way, Cupertino, CA | California | Cupertino | - | 1 Apple Park Way | 95014 |
| 350 5th Ave, New York, NY | New York | New York | Manhattan | 350 5th Ave | 10118 |
| 1600 Pennsylvania Ave NW, Washington, DC | District of Columbia | Washington | - | 1600 Pennsylvania Ave NW | 20500 |
| 100 Pine St, San Francisco, CA | California | San Francisco | Financial District | 100 Pine St | 94111 |

---

## 7. TTL 예시

### 7.1 Place Entity (City + Geo)

```turtle
<Place/kr/seoul/gangnam> a schema:City ;
    schema:name "강남구"@ko, "Gangnam-gu"@en ;
    clair:placeCode "kr_seoul_gangnam" ;
    schema:containedInPlace <Place/kr/seoul> ;
    schema:geo [
        a schema:GeoCoordinates ;
        schema:latitude 37.5172 ;
        schema:longitude 127.0473 ;
    ] .

<Place/kr/seoul> a schema:State ;
    schema:name "서울특별시"@ko, "Seoul"@en ;
    clair:placeCode "kr_seoul" ;
    schema:containedInPlace <Place/kr> ;
    schema:geo [
        a schema:GeoCoordinates ;
        schema:latitude 37.5665 ;
        schema:longitude 126.9780 ;
    ] .

<Place/kr> a schema:Country ;
    schema:name "대한민국"@ko, "South Korea"@en ;
    clair:placeCode "kr" .
```

### 7.2 Person + PostalAddress

```turtle
:hong a schema:Person ;
    schema:name "홍길동" ;
    schema:homeLocation <Place/kr/seoul/gangnam> ;  # City Entity 참조
    schema:address [
        a schema:PostalAddress ;
        schema:addressCountry "KR" ;
        schema:addressRegion "서울특별시" ;
        schema:addressLocality "강남구" ;
        clair:addressSubLocality "역삼동" ;
        schema:streetAddress "테헤란로 123" ;
        schema:postalCode "06236" ;
    ] .
```

### 7.3 Corporation + PostalAddress

```turtle
:samsung a schema:Corporation ;
    schema:name "삼성전자" ;
    schema:location <Place/kr/gyeonggi/suwon> ;  # City Entity 참조
    schema:address [
        a schema:PostalAddress ;
        schema:addressCountry "KR" ;
        schema:addressRegion "경기도" ;
        schema:addressLocality "수원시" ;
        clair:addressSubLocality "영통구 이의동" ;
        schema:streetAddress "삼성로 129" ;
        schema:postalCode "16677" ;
    ] .
```

---

## 8. Clair 확장 속성 (TTL 정의)

```turtle
@prefix schema: <https://schema.org/> .
@prefix clair: <https://clairx.ai/> .
@prefix rdf: <http://www.w3.org/1999/02/22-rdf-syntax-ns#> .
@prefix xsd: <http://www.w3.org/2001/XMLSchema#> .

# PostalAddress 확장
clair:addressSubLocality a rdf:Property ;
    rdfs:label "Address Sub-Locality" ;
    rdfs:comment "Sub-locality (읍/면/동, 일반구, neighborhood). Not in schema.org standard." ;
    schema:domainIncludes schema:PostalAddress ;
    schema:rangeIncludes xsd:string ;
    schema:isPartOf <https://clairx.ai> .

# Place 확장
clair:placeCode a rdf:Property ;
    rdfs:label "Place Code" ;
    rdfs:comment "Unique code for the place (e.g., kr_seoul_gangnam)" ;
    schema:domainIncludes schema:Place ;
    schema:rangeIncludes xsd:string ;
    schema:isPartOf <https://clairx.ai> .

clair:zoneType a rdf:Property ;
    rdfs:label "Zone Type" ;
    rdfs:comment "Zone classification (e.g., 강남권, 서북권)" ;
    schema:domainIncludes schema:Place ;
    schema:rangeIncludes xsd:string ;
    schema:isPartOf <https://clairx.ai> .

# IP Address 연결
clair:connectedFrom a rdf:Property ;
    rdfs:label "Connected From" ;
    rdfs:comment "City or State from which IP address connection originates" ;
    schema:domainIncludes clair:IPAddress ;
    schema:rangeIncludes schema:City, schema:State ;
    schema:isPartOf <https://clairx.ai> .
```

---

## 9. Region Codes (한국 17개 시/도)

| 시/도 | Place Code | Entity URI |
|-------|------------|------------|
| 서울특별시 | `kr_seoul` | `Place/kr/seoul` |
| 부산광역시 | `kr_busan` | `Place/kr/busan` |
| 대구광역시 | `kr_daegu` | `Place/kr/daegu` |
| 인천광역시 | `kr_incheon` | `Place/kr/incheon` |
| 광주광역시 | `kr_gwangju` | `Place/kr/gwangju` |
| 대전광역시 | `kr_daejeon` | `Place/kr/daejeon` |
| 울산광역시 | `kr_ulsan` | `Place/kr/ulsan` |
| 세종특별자치시 | `kr_sejong` | `Place/kr/sejong` |
| 경기도 | `kr_gyeonggi` | `Place/kr/gyeonggi` |
| 강원특별자치도 | `kr_gangwon` | `Place/kr/gangwon` |
| 충청북도 | `kr_chungbuk` | `Place/kr/chungbuk` |
| 충청남도 | `kr_chungnam` | `Place/kr/chungnam` |
| 전북특별자치도 | `kr_jeonbuk` | `Place/kr/jeonbuk` |
| 전라남도 | `kr_jeonnam` | `Place/kr/jeonnam` |
| 경상북도 | `kr_gyeongbuk` | `Place/kr/gyeongbuk` |
| 경상남도 | `kr_gyeongnam` | `Place/kr/gyeongnam` |
| 제주특별자치도 | `kr_jeju` | `Place/kr/jeju` |

---

## Related Documentation

- 📖 [FrAML 온톨로지 전체](../framl-schema-vocabulary.md) - 전체 도메인 개요
- 📖 [KYC Schema](kyc.md) - 고객 신원 확인 도메인
- 📖 [KYB Schema](kyb.md) - 기업 실사 도메인
- 📖 [Entity ID System](../../entity-id-system.md) - Entity ID 체계

---

*마지막 업데이트: 2026-01-19*
