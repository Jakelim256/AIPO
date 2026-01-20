---
title: Risk Intelligence Schema
akb_type: node
status: active
tags:
  - "type/ontology"
  - "domain/risk"
  - "domain/framl"
  - "standard/rdfs"
triggers:
  - "EntityTag"
  - "Risk Intelligence"
  - "위험도"
  - "Sanctioned"
  - "AML"
related:
  - "../framl-schema-vocabulary.md"
  - "blockchain-entity.md"
  - "blockchain-action.md"
  - "kyc.md"
---

# Risk Intelligence Schema

위험도 태그 및 AML 분류 스키마 정의

> 📖 **FrAML 전체 온톨로지**: [framl-schema-vocabulary.md](../framl-schema-vocabulary.md)

## TL;DR

- **핵심 Entity**: `clair:EntityTag`
- **위험도 범위**: 0.0 ~ 1.0 (신뢰도 기반)
- **N-hop 전파**: 거리 감쇠 적용
- **출처**: OFAC, Chainalysis, Internal 등

⏱️ 읽기 시간: ~5분

---

## 1. EntityTag (엔티티 태그)

### 정의

```turtle
clair:EntityTag a rdfs:Class ;
    rdfs:label "엔티티 태그" ;
    rdfs:comment "엔티티에 부여되는 위험도 또는 분류 레이블" ;
    rdfs:subClassOf schema:StructuredValue ;
    schema:source <https://clairx.ai/docs/ontology> .
```

### 속성

| 속성 | Range | 설명 |
|------|-------|------|
| `clair:name` | Text | 태그 이름 |
| `clair:confidence` | Number | 신뢰도 (0.0 ~ 1.0) |
| `clair:source` | Text | 출처 (OFAC, Chainalysis 등) |

---

## 2. 태그 값 어휘

| 태그 값 | 기본 위험도 | 카테고리 | 설명 |
|---------|------------|----------|------|
| `Sanctioned` | 1.0 | Critical | OFAC/UN 제재 대상 |
| `PEP` | 0.8 | High | 정치적 노출 인물 |
| `Mixer` | 0.8 | High | Tornado Cash, Wasabi Wallet |
| `Scam` | 0.8 | High | 스캠/피싱 주소 |
| `Gambling` | 0.5 | Medium | 도박 사이트 |
| `DNFBP` | 0.5 | Medium | 특정 비금융 사업 |
| `Exchange` | 0.2 | Low | 중앙화 거래소 |
| `DeFi` | 0.1 | Info | DeFi 프로토콜 |

---

## 3. 사용 예시

```turtle
ba:ethereum:0xABC a clair:BlockchainAccount ;
    clair:accountAddress "0xABC...DEF" ;
    clair:entityTag [
        a clair:EntityTag ;
        clair:name "Sanctioned" ;
        clair:confidence 0.95 ;
        clair:source "OFAC"
    ] ,
    [
        a clair:EntityTag ;
        clair:name "Mixer" ;
        clair:confidence 0.88 ;
        clair:source "Chainalysis"
    ] .
```

---

## 4. 위험도 전파 메커니즘

### N-hop 위험도 계산

```
위험도 = 기본 위험도 × 신뢰도 × 거리 감쇠

거리 감쇠:
- 1-hop: 1.0
- 2-hop: 0.5
- 3-hop: 0.25
- 4-hop+: 0.1
```

### 예시

```
A (Sanctioned, 1.0) → B → C

C의 위험도 = 1.0 × 0.95 (신뢰도) × 0.5 (2-hop) = 0.475
```

---

## Related Documentation

- 📖 [FrAML 온톨로지 전체](../framl-schema-vocabulary.md) - 전체 도메인 개요
- 📖 [Blockchain Entity](blockchain-entity.md) - BlockchainAccount 태그 적용
- 📖 [Blockchain Action](blockchain-action.md) - 자금 흐름 분석
- 📖 [KYC Schema](kyc.md) - Person-Risk 연결

---

*마지막 업데이트: 2026-01-17*
