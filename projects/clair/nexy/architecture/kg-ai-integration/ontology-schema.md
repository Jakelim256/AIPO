---
title: KG AI Ontology Schema
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/nexy"
triggers:
  - "온톨로지 스키마 파일 확인할 때"
  - "blockchain_documents alias 확인할 때"
  - "ES 인덱스 현황 볼 때"
related:
  - "./query-routing.md"
  - "./predicate-system.md"
  - "../../domains/framl/framl-ontology-spec.md"
---
# KG AI Ontology Schema

## TL;DR

- **스키마 위치**: `apps/knowledge-graph/ai-assistant/prompts/ontologies/`
- **도메인**: blockchain, kyc, logistics, advertising
- **통합 Alias**: `blockchain_documents` (모든 NEXY 인덱스 포함)

---

## 1. 온톨로지 스키마 파일

### 위치

```
apps/knowledge-graph/ai-assistant/prompts/ontologies/
├── blockchain.json      # BlockchainTransferAction, BlockchainAccount
├── kyc.json            # ServiceUser, Organization, Place
├── logistics.json      # Order, Shipment, Product, Warehouse, Carrier
└── advertising.json    # Campaign, AdSpend
```

### advertising.json 구조

```json
{
  "domain": "advertising",
  "entity_types": [
    {
      "uri": "https://clairx.ai/Campaign",
      "name": "Campaign",
      "korean_name": "광고 캠페인",
      "predicates": [
        {
          "name": "clair:spend",
          "description": "일별 광고 지출액 (원)",
          "value_type": "number",
          "examples": [150000, 230000]
        }
      ],
      "index_pattern": "korea_advertising_campaign"
    }
  ]
}
```

### logistics.json 구조

```json
{
  "domain": "logistics",
  "entity_types": [
    {
      "uri": "https://clairx.ai/Order",
      "name": "Order",
      "korean_name": "주문",
      "predicates": [
        {
          "name": "schema:deliveryLocation",
          "description": "배송 장소 URI (Place 엔티티 참조)",
          "value_type": "uri",
          "examples": [
            "https://clairx.ai/Place/seoul_gangnam"
          ]
        }
      ],
      "indexes": ["korea_logistics_order_*"]
    }
  ]
}
```

---

## 2. 로컬 ES 데이터 현황

### 인덱스 목록

```bash
# NEXY 관련 인덱스 조회
ES_URL="https://localhost:9200" \
ES_USER="elastic" \
ES_PASS="elastic" \
python3 scripts/es-query-tool/es_http_client.py indices "korea_*"
```

**결과 (2025-12-10 기준)**:
```
korea_advertising_campaign                               1,100 docs
korea_advertising_adspend                               36,000 docs
korea_logistics_order_20251208                          12,932 docs
korea_logistics_shipment_20251208                       13,488 docs
korea_logistics_product                                    210 docs
korea_logistics_warehouse                                   70 docs
korea_logistics_carrier                                     45 docs
korea_logistics_delivery_location                        1,176 docs
korea_logistics_place                                      382 docs
```

### blockchain_documents Alias

**모든 NEXY 인덱스가 `blockchain_documents` alias에 등록됨**:

```bash
curl -k -u elastic:elastic \
  "https://localhost:9200/_alias/blockchain_documents" | jq
```

KG AI Assistant는 `blockchain_documents` alias를 통해 모든 도메인 데이터를 통합 조회합니다.

---

## 3. 도메인별 Entity Types

### Blockchain

| Entity Type | 설명 | Index Pattern |
|-------------|------|---------------|
| BlockchainTransferAction | EVM/Tron 토큰 전송 | `{network}_mainnet_blockchain_transfer_action*` |
| BlockchainTradeAction | DEX 스왑 | `{network}_mainnet_blockchain_trade_action*` |
| BlockchainBridgeDepositAction | 브릿지 출금 | `{network}_mainnet_blockchain_bridge_deposit_action*` |
| BlockchainBridgeWithdrawAction | 브릿지 입금 | `{network}_mainnet_blockchain_bridge_withdraw_action*` |
| BlockchainAccount | 지갑 계정 | `{network}_mainnet_blockchain_account_sample` |
| UTXOMoveAction | Bitcoin 트랜잭션 | `bitcoin_mainnet_utxo_move_action*` |

### Advertising

| Entity Type | 설명 | Index Pattern |
|-------------|------|---------------|
| Campaign | 광고 캠페인 | `korea_advertising_campaign` |
| AdSpend | 일별 광고 지출 | `korea_advertising_adspend` |

### Logistics

| Entity Type | 설명 | Index Pattern |
|-------------|------|---------------|
| Order | 주문 | `korea_logistics_order_*` |
| Shipment | 배송 | `korea_logistics_shipment_*` |
| Product | 상품 | `korea_logistics_product` |
| Warehouse | 창고 | `korea_logistics_warehouse` |
| Carrier | 배송업체 | `korea_logistics_carrier` |
| DeliveryLocation | 배송지 | `korea_logistics_delivery_location` |
| Place | 장소 | `korea_logistics_place` |

---

## 4. 새 도메인 추가 체크리스트

새로운 온톨로지 도메인 추가 시:

- [ ] `prompts/ontologies/{domain}.json` 파일 생성
- [x] ~~`thinking_query_ai.py`의 `known_predicates`에 predicates 추가~~ → **자동화됨 (2026-01)**
- [x] ~~인덱스를 `blockchain_documents` alias에 등록~~ → **불필요 (KG API subindex 방식)**
- [ ] KG API에 인덱스 등록 (subindex 설정)
- [ ] 숫자 타입은 `value_double` 또는 `value_long` 사용
- [ ] KG AI Assistant 재시작 (port 8004)
- [ ] NEXY Frontend에서 쿼리 테스트

### 인덱스 등록 방식

**KG API Subindex 방식** (현재):
- 각 인덱스를 KG API 설정에 개별 등록
- `blockchain_documents` alias 불필요
- 인덱스별 세밀한 제어 가능

### Dynamic Schema Learning (2026-01)

**ES 적재 후 자동 인식**: Discovery API 기반 동적 스키마 학습으로, 새 도메인 추가 시 predicate 수동 등록 불필요.

```
1. ES에 새 도메인 인덱스 적재
      │
      ▼
2. KG API에 인덱스 등록 (subindex 설정)
      │
      ▼
3. KG API Discovery API가 자동 인식
      │
      ├─ GET /types → 새 Entity Type 반환
      └─ GET /types/{type}/predicates → 새 Predicates 반환
      │
      ▼
4. KG AI Assistant가 스키마 리프레시
      │
      └─ POST /schema/discovery/refresh (또는 서버 재시작)
      │
      ▼
5. NL2SPARQL이 새 predicates로 쿼리 생성 가능
```

**수동 리프레시**:
```bash
curl -X POST http://localhost:8004/schema/discovery/refresh
```

---

## Related Documentation

- [Query Routing](./query-routing.md) - Query 실행 경로
- [Predicate System](./predicate-system.md) - Predicates 관리
- [FrAML Ontology Spec](../../domains/framl/framl-ontology-spec.md) - FrAML 도메인

---

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 2.1 | 2026-01-05 | Dynamic Schema Learning 추가 - 자동 predicate 인식 |
| 2.0 | 2025-12-30 | 문서 구조 리팩토링 - ontology-schema 분리 |
| 1.0 | 2025-12-10 | 초기 작성 |
