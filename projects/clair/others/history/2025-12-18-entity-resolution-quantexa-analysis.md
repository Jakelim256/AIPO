---
title: Entity Resolution 논의 - Quantexa 분석 기반
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/nexy"
  - "domain/ontology"
---
# Entity Resolution 논의 - Quantexa 분석 기반

## TL;DR

- **배경**: Michael이 Quantexa 아키텍처 분석 공유, CLAIR FrAML 포지셔닝 논의
- **핵심 발견**: Quantexa의 Entity Resolution = 파편화된 데이터를 하나의 Entity로 통합
- **결론**: CLAIR는 이미 KG에 크로스체인/클러스터링 데이터 보유, **태그 데이터 온톨로지화 + 멀티홉 쿼리**로 동일 효과 달성 가능

---

## 1. Quantexa 아키텍처 분석

Michael이 공유한 Quantexa 아키텍처 3단계:

| 단계 | 설명 | CLAIR 대응 |
|------|------|-----------|
| **A. Schema-less 수집** | 다양한 소스 데이터 수집 | Clair Ontology (ETL) |
| **B. Entity Resolution** | 파편화된 데이터를 하나의 Entity로 통합 | **Gap - 핵심 과제** |
| **C. Network/KG 생성** | 관계 그래프 구축 | KG Service (이미 존재) |

### Entity Resolution이란?

여러 소스의 파편화된 데이터를 **하나의 실세계 주체(Entity)**로 통합하는 것:

```
[BTC 주소 A] ─┐
[EVM 주소 B] ─┼─→ [Entity: 동일 소유자]
[Tron 주소 C] ┘
     │
     └─→ [KYC 정보], [Sanction 태그], [CEX 계정]
```

---

## 2. CLAIR 현재 상태

### 2.1 이미 보유한 것 (KG에 존재)

| 데이터 | 상태 | 용도 |
|--------|------|------|
| Bridge 트랜잭션 | KG에 적재 | 크로스체인 주소 연결 |
| BTC 클러스터링 (Co-spend) | KG에 적재 | 동일 소유자 판단 |
| Solana Owner Mapping | KG에 적재 | Token Account → Owner 연결 |
| TransferAction, TradeAction | KG에 적재 | 거래 관계 |

### 2.2 Gap: 태그 데이터

| 데이터 | 현재 위치 | 문제 |
|--------|----------|------|
| Lambda 태그 (CEX, DEX, MIXER) | PostgreSQL custom_tags | KG 밖 (멀티홉 쿼리 불가) |
| Custom 태그 | PostgreSQL custom_tags | KG 밖 |
| Chainabuse (Risk) | 외부 API | KG 밖 |
| KYC/KYB | 없음 | 미연결 |
| Sanction List | PostgreSQL | KG 밖 |

---

## 3. 해결 방안

### 3.1 핵심 아이디어

**"Entity 온톨로지 추가"가 아니라:**

```
현재 온톨로지 구조 그대로 + 태그 온톨로지화 + 멀티홉 쿼리 = Entity처럼 보이는 결과
```

### 3.2 멀티홉 쿼리 예시

태그가 온톨로지로 승급되면:

```
Account A (BTC)
    --[cluster]--> Account B (BTC)
    --[bridge]--> Account C (EVM)
    --[hasTag]--> "CEX: Binance"
    --[linkedTo]--> KYC Record
```

이 전체 경로를 KG에서 쿼리 가능.

### 3.3 Quantexa vs CLAIR 차이점

| Quantexa | CLAIR |
|----------|-------|
| Entity Resolution → **미리 계산해서 저장** (배치) | 멀티홉 쿼리 → **쿼리 타임에 연결** (실시간) |
| Entity 테이블 별도 존재 | Entity는 쿼리 결과로 구성 |
| 배치 업데이트 주기에 의존 | 실시간 최신 데이터 |

---

## 4. 필요한 작업

### Phase 1: 태그 온톨로지화 (필수)

```
PostgreSQL custom_tags → ES BlockchainAccount.entityTag.name
```

📖 상세: [tag-ontology-design.md](../nexy/tag-ontology-design.md)

### Phase 2: 오프체인 데이터 연결 (확장)

```
KYC/KYB → Entity 연결
Travel Rule → Entity 연결
Sanction List → Entity 연결
```

### Phase 3: 멀티홉 쿼리 레이어

```
주소 A 조회
  → 클러스터링 연결 주소들
  → Bridge 연결 타체인 주소들
  → 태그/Sanction 정보
  → (Optional) KYC 정보
```

---

## 5. 결론 (Michael에게 전달할 메시지)

```
@Michael

Quantexa 분석 보니까 핵심은 Entity Resolution이네요.
여러 소스의 파편화된 데이터를 하나의 Entity로 통합해서 조회하는 구조입니다.

현재 KG에 크로스체인(Bridge), 클러스터링(BTC/Solana) 데이터가 이미 있어서
멀티홉 쿼리로 연결하면 비슷한 결과를 얻을 수 있을 것 같은데,

한 가지 필요한 건 태그 데이터의 온톨로지 승급입니다:
- 현재: API enrichment 레이어에서 붙여주는 방식
- 필요: Account --[hasTag]--> Tag 관계가 KG에 존재

이게 되면 "주소 A → 클러스터 → 브릿지 → 태그/Sanction"까지
하나의 쿼리로 탐색 가능해집니다.

설계할 때 같이 논의하면 좋겠습니다.
```

---

## Related Documentation

- [Tag Ontology Design](../nexy/tag-ontology-design.md)
- [FrAML Ontology Spec](../nexy/framl-ontology-spec.md)
- [2-Track Analysis](../nexy/2-track-analysis.md)
- [AML Research by DP Team](../aml-research-by-dp-team.md)

---

*Created: 2025-12-18*
