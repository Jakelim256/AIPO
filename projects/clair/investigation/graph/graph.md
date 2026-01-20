---
title: Graph API
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/investigation"
---
# Graph API

> 이 Hub는 사람을 위한 TOC입니다.

## TL;DR

**Graph API**는 **블록체인 엔티티 간 관계 그래프**를 조회하는 시스템입니다.

- **Account Graph**: 계정 중심 **트랜잭션 그래프** (direction: in/out/all)
- **Transaction Graph**: 특정 **트랜잭션의 관계 그래프**
- **Session 연동**: Session 기반 API **자동 저장**
- **4개 액션 타입**: Transfer, Trade, BridgeDeposit, BridgeWithdraw **병렬 조회**

## 개요

Graph API는 블록체인 엔티티 간의 관계 그래프를 조회하는 API 시스템입니다. Account와 Transaction을 중심으로 한 네트워크 분석을 지원합니다.

## 주요 기능

### 1. Account Graph
특정 계정의 트랜잭션 그래프를 조회합니다.

```bash
# Standalone API
GET /api/v1/graphs/objects/account/{address}

# Session 기반 API (자동으로 세션에 추가)
GET /api/v1/sessions/{sessionId}/graph/objects/account/{address}
```

**특징:**
- 입금/출금 방향별 필터링 (direction: in/out/all)
- Cursor 기반 pagination (lastSeenId)
- 4개 액션 타입 동시 조회 (Transfer, Trade, BridgeDeposit, BridgeWithdraw)
- 네트워크별 인덱스 최적화

### 2. Transaction Graph
특정 트랜잭션의 모든 액션 그래프를 조회합니다.

```bash
# Standalone API
GET /api/v1/graphs/actions/transaction/{txHash}

# Session 기반 API
GET /api/v1/sessions/{sessionId}/graph/actions/transaction/{txHash}
```

**특징:**
- 발신자/수신자 주소 필터링 (fromAddress/toAddress)
- Direction 자동 추론 (from만 있으면 out, to만 있으면 in)
- SIMPLE/DETAILED representation 지원

## 핵심 개념

### Direction 기반 Pagination

Graph API의 핵심은 **direction과 lastSeenId의 조합**입니다.

| Direction | 의미 | lastSeenId 있을 때 |
|-----------|------|---------------------|
| `out` | 해당 계정이 **전송자** | lastSeenId **이후** 데이터 조회 |
| `in` | 해당 계정이 **수신자** | lastSeenId **이전** 데이터 조회 |
| `all` | 전송자 또는 수신자 | lastSeenId와 다른 모든 데이터 |

**예시:**
```bash
# direction=out: 2024-01-01 이후 전송한 트랜잭션
GET /api/v1/graphs/objects/account/0x123...?direction=out&lastSeenId=1704067200_...

# direction=in: 2025-01-01 이전 받은 트랜잭션
GET /api/v1/graphs/objects/account/0x123...?direction=in&lastSeenId=1735689600_...
```

### Multiple Entity Types

Graph API는 **4개의 액션 타입을 병렬로 조회**합니다:

1. `BlockchainTransferAction` - 토큰 전송
2. `BlockchainTradeAction` - DEX 거래
3. `BlockchainBridgeDepositAction` - 브리지 입금
4. `BlockchainBridgeWithdrawAction` - 브리지 출금

이는 Search API와 동일한 병렬 쿼리 전략입니다.

### Index 최적화

**Network 기반 Index 선택:**
- Ethereum 쿼리 → `ethereum_mainnet_blockchain_*` (Ethereum 인덱스만)
- Tron 쿼리 → `tron_mainnet_blockchain_*` (Tron 인덱스만)
- Bitcoin 쿼리 → `bitcoin_mainnet_*` (Bitcoin 인덱스만)

**lastSeenId 기반 날짜 범위 최적화:**
- `lastSeenId`에서 timestamp 추출
- direction=out: startTime = lastSeenTimestamp (이후 인덱스 선택)
- direction=in: endTime = lastSeenTimestamp (이전 인덱스 선택)

## 성능 특성

### Account Graph API

**최적화 전:**
- 46.5초 (500개 엔티티)
- 모든 네트워크 인덱스 스캔 (Ethereum + Tron + Bitcoin)

**최적화 후:**
- 6.3초 (1,000개 엔티티)
- 네트워크별 인덱스만 스캔 (예: Ethereum만)
- **7배 성능 향상** (실질적으로는 14배)

### Transaction Graph API

**특징:**
- Native ETH 전송: traceIndex ≠ -1, logIndex = -1
- ERC-20 토큰 전송: traceIndex = -1, logIndex ≠ -1
- fromAddress/toAddress 기반 direction 추론

## 문서 목록

| 문서 | 설명 |
|------|------|
| [Pagination and Optimization](./pagination-and-optimization.md) | Pagination 로직 및 성능 최적화 상세 |

## API 사용 예시

### Account Graph - Pagination

```bash
# 1단계: 최초 조회 (최신 10개)
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0x28c6c06298d514db089934071355e5743bf21d60?network=ethereum&direction=out&limit=10&sortOrder=desc" \
  -H "Authorization: Bearer $TOKEN"

# Response에서 마지막 엔티티의 sortOrder 추출
# 예: "000018908900000000370000000000000130"

# 2단계: 다음 페이지 조회 (lastSeenId 사용)
curl -X GET "http://localhost:8000/api/v1/graphs/objects/account/0x28c6c06298d514db089934071355e5743bf21d60?network=ethereum&direction=out&limit=10&sortOrder=desc&lastSeenId=1704067271_000018908900000000370000000000000130" \
  -H "Authorization: Bearer $TOKEN"
```

### Transaction Graph - Address 필터링

```bash
# fromAddress로 필터링 (direction=out 추론)
curl -X GET "http://localhost:8000/api/v1/graphs/actions/transaction/0x71a7941a3e054e1d429e8c7ed16f10ebe19baeafe3a4e58afb894c09881dfec3?network=ethereum&fromAddress=0x28c6c06298d514db089934071355e5743bf21d60&representation=SIMPLE" \
  -H "Authorization: Bearer $TOKEN"

# toAddress로 필터링 (direction=in 추론)
curl -X GET "http://localhost:8000/api/v1/graphs/actions/transaction/0x71a7941a3e054e1d429e8c7ed16f10ebe19baeafe3a4e58afb894c09881dfec3?network=ethereum&toAddress=0xf486b4f02613e9184b184008388c33e9a2aa1b68&representation=SIMPLE" \
  -H "Authorization: Bearer $TOKEN"
```

### Session 기반 조회 (자동으로 세션에 추가)

```bash
# 세션 생성
SESSION_ID=$(curl -X POST "http://localhost:8000/api/v1/sessions" \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{"caseId": null}' | jq -r '.data.sessionId')

# Account Graph 조회 (자동으로 세션에 추가됨)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph/objects/account/0x28c6c06298d514db089934071355e5743bf21d60?network=ethereum&direction=out&limit=10" \
  -H "Authorization: Bearer $TOKEN"

# 세션 그래프 전체 조회 (위에서 조회한 데이터 포함)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/graph?size=50&type=both" \
  -H "Authorization: Bearer $TOKEN"
```

## 구현 위치

- **Service**: `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/graph/GraphServiceImpl.kt`
- **Repository**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/ElasticsearchBlockchainEntityRepository.kt`
- **Index Resolver**: `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/index/`

---

## 다음 단계

- Pagination과 성능 최적화 상세가 필요하다면 → [Pagination and Optimization](./pagination-and-optimization.md)
- Graph 데이터를 세션에 저장하려면 → [Session API](../session/api-usage.md)
- 엔티티 검색 후 Graph를 그리려면 → [Search API](../search/search.md)
- 자동 자금 추적이 필요하다면 → [AutoTrace](../autotrace/autotrace.md)
