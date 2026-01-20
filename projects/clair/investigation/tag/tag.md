---
title: Tag System
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/investigation"
related:
  - "../../business/business.md"
---
# Tag System

> 이 Hub는 사람을 위한 TOC입니다.

## TL;DR

**블록체인 주소**와 **엔티티**에 **태그를 부여하고 관리**하는 시스템입니다.

- **UnifiedTagEnrichmentService**: 모든 API (AutoTrace, Search, Graph, Session)가 사용하는 통합 서비스
- **Provider 3종**: lambda (자동 감지), chainabuse (Risk 태그), user (사용자 정의)
- **중복 제거**: Risk 태그 제외, name+type+provider 기준 deduplication

## 개요

Tag System은 모든 API (AutoTrace, Search, Graph, Session)에서 일관된 방식으로 태그를 제공합니다.

## 핵심 개념

### 1. Tag 타입

**EntityTag (온톨로지 기반)**
- Elasticsearch `entity_tag` 인덱스에 저장
- CEX, DEX, MIXER, BRIDGE 등 카테고리
- `isStoppingPoint` 필드로 추적 중단 여부 표시

**CustomTag (사용자/시스템 정의)**
- PostgreSQL `custom_tags` 테이블에 저장
- Lambda provider: 시스템 자동 생성
- Chainabuse provider: Risk 태그
- 사용자 정의 태그

### 2. Tag 카테고리

| Category | Description | Example |
|----------|-------------|---------|
| CEX | Centralized Exchange | Binance, Coinbase |
| DEX | Decentralized Exchange | Uniswap, Sushiswap |
| MIXER | Privacy Mixer | Tornado Cash |
| BRIDGE | Cross-chain Bridge | Allbridge, Hop |
| HIGH_FREQUENCY | High Frequency Trading | MEV bots |
| RISK | Risk-related (chainabuse) | Scam, Phishing |

### 3. Tag 제공 방식

**확장 (Expansion)**
하나의 CustomTag에서 여러 개의 태그를 생성:

```kotlin
// CustomTag: name="Binance", category="CEX", provider="lambda"
// 확장 결과:
[
  {"name": "Binance", "type": "nametag", "category": "CEX"},
  {"name": "CEX", "type": "categorytag", "category": "function"}
]
```

**중복 제거 (Deduplication)**
- **Risk 태그**: 여러 개 허용 (type="risk")
- **기타 태그**: 첫 번째만 유지 (name+type+provider 기준)

## 통합 아키텍처

### UnifiedTagEnrichmentService
모든 API가 사용하는 단일 서비스:

```
AutoTrace, Search, Graph, Session APIs
              ↓
    UnifiedTagEnrichmentService
              ↓
      ┌───────┴────────┐
CustomTagExpander   CustomTagRepository
      ↓                     ↓
  Tag Expansion      Tag Deduplication
      ↓                     ↓
    Final Tags (List<Map<String, Any>>)
```

📖 [Architecture 상세](./architecture.md)

### API별 Enrichment

**AutoTrace API:**
- `enrichNodes()`: Graph nodes에 tags 추가
- TransferAction, TradeAction 노드

**Search API:**
- `enrichAccounts()`: Account 검색 결과
- `enrichTransactions()`: Transaction 검색 결과

**Graph API:**
- `enrichNodes()`: Graph nodes
- Account 및 Action 노드

**Session API:**
- `enrichNodes()`: Session graph nodes
- 세션별 캐싱

📖 [Enrichment Logic 상세](./enrichment-logic.md)

## 데이터 저장

### PostgreSQL: custom_tags
```sql
CREATE TABLE custom_tags (
    tag_id UUID PRIMARY KEY,
    target_id VARCHAR(500) NOT NULL,
    name VARCHAR(255) NOT NULL,
    type VARCHAR(50) NOT NULL,
    category VARCHAR(50),
    provider VARCHAR(50) NOT NULL,
    description TEXT,
    created_at TIMESTAMP,
    deleted_at TIMESTAMP
);
```

### Elasticsearch: entity_tag
```json
{
  "id": "https://clairx.ai/EntityTag/evm.1/0xbinance...",
  "type": "EntityTag",
  "predicates": [
    {"name": "address", "value_keyword": "0xbinance..."},
    {"name": "category", "value_keyword": "CEX"},
    {"name": "isStoppingPoint", "value": true}
  ]
}
```

## Tag Provider

### lambda (시스템 자동)
- HIGH_FREQUENCY: 일일 트랜잭션 > 임계값
- Bytecode Analyzer 연동: DEX, BRIDGE, AGGREGATOR 자동 감지
- 수동 등록: CEX, MIXER 등

### chainabuse (Risk 태그)
- Scam, Phishing, Hack 등
- Chainabuse API 연동
- 여러 개의 risk 태그 허용

### user (사용자 정의)
- 사용자가 직접 등록한 태그
- Workspace별 관리

## 캐싱

### CustomTagCacheService
- Caffeine cache 사용
- Key: Set<String> (target IDs)
- TTL: 1시간
- 전체 캐시 무효화 지원

```kotlin
// 캐시 조회
val tags = customTagCacheService.getOrLoad(targetIds) {
    customTagRepository.findAllByTargetIds(targetIds)
}

// 캐시 무효화
customTagCacheService.invalidateAll()
```

## 문서 구조

```
knowledge/investigation/tag/
├── tag.md (이 문서)
├── architecture.md       # UnifiedTagEnrichmentService 아키텍처
└── enrichment-logic.md   # CustomTagExpander 로직
```

## 코드 위치

**핵심 서비스:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/service/UnifiedTagEnrichmentService.kt`

**Expander:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/expander/CustomTagExpander.kt`

**Repository:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/repository/CustomTagRepository.kt`

**Cache:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/cache/CustomTagCacheService.kt`

## 다음 단계

- UnifiedTagEnrichmentService 아키텍처 상세 → [Architecture](./architecture.md)
- CustomTagExpander 로직 이해 → [Enrichment Logic](./enrichment-logic.md)
- EntityTag, StoppingPoint 정의 확인 → [Domain Naming Convention](../../domain/naming-convention.md)
- Tag와 추적 중단 관계 이해 → [AutoTrace Stopping Points](../autotrace/stopping-points.md)
- 전체 Enrichment 아키텍처 파악 → [Enrichment Architecture](../enrichment/enrichment.md)
- API별 Enrichment 플로우 확인 → [Metadata Enrichment Flow](../enrichment/metadata-enrichment.md)
- Bitcoin Co-spend 클러스터링 이해 → [Bitcoin Clustering](../enrichment/bitcoin-clustering.md)
- Solana Token Account → Owner 매핑 → [Solana Owner Mapping](../enrichment/solana-owner-mapping.md)
