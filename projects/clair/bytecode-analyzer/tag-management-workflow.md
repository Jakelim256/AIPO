---
title: Tag Management Workflow
akb_type: node
status: inactive
tags:
  - "type/architecture"
  - "domain/investigation"
triggers:
  - "Bytecode Analyzer 태그 검토 프로세스 확인할 때"
  - "자동 분석 결과 승인 워크플로우 확인할 때"
  - "bytecode-analyzer → Clair DB 동기화 방식 알고 싶을 때"
related:
  - "./bytecode-analyzer.md"
  - "./pattern-modules.md"
  - "../investigation/tag/architecture.md"
prerequisite:
  - "./bytecode-analyzer.md"
---
# Tag Management Workflow

## TL;DR

- **2-stage 워크플로우**: 분석(PENDING) → Dashboard 검토 → Approve/Reject
- **저장 위치**: bytecode-analyzer DB (임시) → Clair custom_tags (영구)
- **신뢰도 기준**: HIGH(≥90%, 자동 승인 가능), MEDIUM(70-89%), LOW(<70%)
- **Dashboard**: http://localhost:3003
- **Provider**: `bytecode-analyzer`

⏱️ Reading time: ~10 minutes

Bytecode Analyzer의 2-stage 태그 관리 워크플로우

## Overview

바이트코드 분석 결과를 즉시 Clair DB에 저장하지 않고, 중간 검토 단계를 거쳐 정확성을 확보하는 시스템입니다.

## Workflow Diagram

```
┌─────────────────┐
│ 1. 바이트코드    │
│    분석 요청     │
└────────┬────────┘
         │
         ▼
┌─────────────────────────────┐
│ 2. Pattern Matching         │
│    - 250+ selectors 비교     │
│    - Confidence score 계산   │
└────────┬────────────────────┘
         │
         ▼
┌─────────────────────────────┐
│ 3. bytecode-analyzer DB     │
│    - analyzed_contracts     │
│    - Status: PENDING        │
└────────┬────────────────────┘
         │
         ▼
┌─────────────────────────────┐
│ 4. React Dashboard          │
│    - 검토자가 결과 확인      │
│    - Approve or Reject      │
└────────┬────────────────────┘
         │
    ┌────┴────┐
    │         │
    ▼         ▼
[Approve]  [Reject]
    │         │
    │         └──> DELETE
    │
    ▼
┌─────────────────────────────┐
│ 5. Clair DB                 │
│    - custom_tags 테이블      │
│    - Provider: bytecode-analyzer │
└─────────────────────────────┘
```

## Stage 1: Analysis & Pending

### 1.1. 분석 요청

**API Endpoint**:
```bash
POST /analyze
{
  "address": "0xE592427A0AEce92De3Edee1F18E0157C05861564",
  "network": "ethereum"
}
```

**처리 과정**:
1. Nodit API로 바이트코드 조회
2. Function selector 추출
3. Pattern matching 수행
4. Confidence score 계산

### 1.2. 결과 저장 (bytecode-analyzer DB)

**테이블**: `analyzed_contracts`

```sql
INSERT INTO analyzed_contracts (
  id,
  address,
  network,
  matched_patterns,
  confidence_score,
  status,
  created_at
) VALUES (
  gen_random_uuid(),
  '0xE592427A0AEce92De3Edee1F18E0157C05861564',
  'ethereum',
  '{
    "primary": "Uniswap V3",
    "category": "DEX",
    "matched_selectors": ["0xc04b8d59", "0xb858183f", ...],
    "additional_patterns": ["Multicall", "Permit2"]
  }',
  0.95,  -- 95% 신뢰도
  'PENDING',
  now()
);
```

### 1.3. Confidence Score 기준

| Score | 상태 | 설명 |
|-------|------|------|
| ≥ 0.9 | HIGH | 5개 이상 핵심 함수 매칭, 자동 승인 가능 |
| 0.7-0.89 | MEDIUM | 3-4개 핵심 함수 매칭, 검토 필요 |
| < 0.7 | LOW | 2개 이하 매칭, 수동 검증 필수 |

## Stage 2: Review & Approval

### 2.1. Dashboard 검토

**접속**: http://localhost:3003

**Pending Tags 화면**:
```
┌────────────────────────────────────────────────────────┐
│ Pending Tags (검토 대기)                                │
├────────────────────────────────────────────────────────┤
│                                                         │
│ Address: 0xE592...d564                                │
│ Network: Ethereum                                      │
│ Detected: Uniswap V3 (DEX)                            │
│ Confidence: 95% ████████████████████░                 │
│                                                         │
│ Matched Functions:                                     │
│  ✓ exactInputSingle (0xc04b8d59)                      │
│  ✓ exactInput (0xb858183f)                            │
│  ✓ exactOutputSingle (0xdb3e2198)                     │
│  ✓ multicall (0xac9650d8)                             │
│  ✓ permit2 (0x30f28b7a)                               │
│                                                         │
│ Additional Patterns: Multicall, Permit2                │
│                                                         │
│ [Approve] [Reject] [View Details]                     │
└────────────────────────────────────────────────────────┘
```

### 2.2. 검토 기준

**승인 (Approve) 조건**:
- ✅ Confidence score ≥ 70%
- ✅ 매칭된 함수가 프로토콜의 핵심 기능 포함
- ✅ 네트워크와 프로토콜이 일치 (예: PancakeSwap은 BSC만)
- ✅ 중복 태그가 없음 (이미 동일 주소에 태그 존재하지 않음)

**거부 (Reject) 조건**:
- ❌ Confidence score < 50%
- ❌ Helper pattern만 매칭 (Multicall만 있는 경우 등)
- ❌ 네트워크 불일치
- ❌ False positive (EOA 또는 일반 컨트랙트)

### 2.3. 승인 처리

**API Endpoint**:
```bash
POST /tags/review
{
  "tag_id": "550e8400-e29b-41d4-a716-446655440000",
  "action": "approve",
  "reviewer_note": "Verified Uniswap V3 SwapRouter"
}
```

**처리 로직**:
```python
def approve_tag(tag_id: str, reviewer_note: str):
    # 1. bytecode-analyzer DB에서 조회
    analyzed = get_analyzed_contract(tag_id)

    # 2. Clair DB의 custom_tags 테이블에 삽입
    insert_custom_tag(
        name=f"{analyzed.matched_patterns['primary']} Contract",
        type="CONTRACT",
        category=analyzed.matched_patterns["category"],
        provider="bytecode-analyzer",
        target_id=analyzed.address,
        network=analyzed.network,
        metadata={
            "confidence_score": analyzed.confidence_score,
            "matched_selectors": analyzed.matched_patterns["matched_selectors"],
            "reviewer_note": reviewer_note
        }
    )

    # 3. bytecode-analyzer DB 상태 업데이트
    update_status(tag_id, status="APPROVED", approved_at=now())
```

### 2.4. Clair DB 저장 형식

**테이블**: `custom_tags`

```sql
INSERT INTO custom_tags (
  id,
  name,
  type,
  category,
  provider,
  target_id,
  network,
  metadata,
  created_at
) VALUES (
  gen_random_uuid(),
  'Uniswap V3 SwapRouter',
  'CONTRACT',
  'DEX',
  'bytecode-analyzer',
  '0xE592427A0AEce92De3Edee1F18E0157C05861564',
  'ethereum',
  '{
    "confidence_score": 0.95,
    "matched_selectors": ["0xc04b8d59", "0xb858183f"],
    "reviewer_note": "Verified Uniswap V3 SwapRouter",
    "approved_at": "2025-01-15T10:30:00Z"
  }',
  now()
);
```

## Batch Operations

### 일괄 승인

여러 태그를 한 번에 승인:

```bash
POST /tags/approve
{
  "tag_ids": [
    "550e8400-e29b-41d4-a716-446655440000",
    "6ba7b810-9dad-11d1-80b4-00c04fd430c8",
    "7c9e6679-7425-40de-944b-e07fc1f90ae7"
  ],
  "batch_note": "Weekly review - All verified DEX contracts"
}
```

### 조건부 자동 승인

High confidence (≥90%) 태그 자동 승인:

```python
def auto_approve_high_confidence():
    """
    Confidence score ≥ 90%인 태그를 자동 승인
    단, 검증 규칙 통과 필요
    """
    pending_tags = get_pending_tags(min_confidence=0.9)

    for tag in pending_tags:
        if validate_tag(tag):
            approve_tag(
                tag_id=tag.id,
                reviewer_note="Auto-approved: High confidence score"
            )
```

## Status Tracking

### 상태 전이

```
PENDING ──┬──> APPROVED ──> (Clair DB에 저장)
          │
          └──> REJECTED ──> (삭제)
```

### 상태별 액션

| 상태 | 설명 | 가능한 액션 |
|------|------|-------------|
| PENDING | 검토 대기 | Approve, Reject, View Details |
| APPROVED | 승인됨 | View in Clair DB, Revert |
| REJECTED | 거부됨 | Delete, Re-analyze |

## Integration with Tag System

승인된 태그는 [Custom Tag System](../investigation/tag/tag.md)과 통합됩니다:

### Tag Enrichment

```kotlin
// UnifiedTagEnrichmentService에서 자동 적용
fun enrichWithTags(address: String): List<Tag> {
    val lambdaTags = getLambdaTags(address)
    val customTags = getCustomTags(address)  // bytecode-analyzer 포함
    val chainabuseTags = getChainabuseTags(address)

    return (lambdaTags + customTags + chainabuseTags)
        .deduplicate()
}
```

### Tag Categories

Bytecode Analyzer가 생성하는 태그 카테고리:

- **DEX**: Uniswap, Sushiswap, PancakeSwap, Curve
- **BRIDGE**: Arbitrum, Hop, Polygon, Stargate
- **AGGREGATOR**: 1inch, 0x, MetaMask, OKX
- **CONTRACT**: 기타 스마트 컨트랙트

## API Reference

### GET /tags/pending

검토 대기 태그 목록 조회

**Query Parameters**:
- `page`: 페이지 번호 (default: 1)
- `size`: 페이지 크기 (default: 20)
- `min_confidence`: 최소 신뢰도 (optional)
- `category`: 카테고리 필터 (optional)

**Response**:
```json
{
  "data": [
    {
      "id": "550e8400-e29b-41d4-a716-446655440000",
      "address": "0xE592427A0AEce92De3Edee1F18E0157C05861564",
      "network": "ethereum",
      "matched_patterns": {
        "primary": "Uniswap V3",
        "category": "DEX",
        "matched_selectors": ["0xc04b8d59", "0xb858183f"]
      },
      "confidence_score": 0.95,
      "status": "PENDING",
      "created_at": "2025-01-15T10:00:00Z"
    }
  ],
  "pagination": {
    "page": 1,
    "size": 20,
    "total": 45
  }
}
```

### POST /tags/review

태그 검토 (승인/거부)

**Request Body**:
```json
{
  "tag_id": "550e8400-e29b-41d4-a716-446655440000",
  "action": "approve",
  "reviewer_note": "Verified via Etherscan"
}
```

**Response**:
```json
{
  "success": true,
  "message": "Tag approved and saved to Clair DB",
  "custom_tag_id": "7c9e6679-7425-40de-944b-e07fc1f90ae7"
}
```

### POST /tags/approve (Batch)

여러 태그 일괄 승인

**Request Body**:
```json
{
  "tag_ids": [
    "550e8400-e29b-41d4-a716-446655440000",
    "6ba7b810-9dad-11d1-80b4-00c04fd430c8"
  ],
  "batch_note": "Weekly review batch"
}
```

## Monitoring & Metrics

### Dashboard Metrics

```
┌─────────────────────────────────────┐
│ Bytecode Analyzer Metrics           │
├─────────────────────────────────────┤
│ Total Analyzed:        1,234        │
│ Pending Review:           45        │
│ Approved (This Week):     89        │
│ Rejected (This Week):     12        │
│                                     │
│ Avg Confidence:         87.5%       │
│ Auto-approval Rate:     45.2%       │
└─────────────────────────────────────┘
```

### Quality Metrics

승인된 태그의 품질 추적:

```sql
-- False positive rate 계산
SELECT
  COUNT(CASE WHEN reverted = true THEN 1 END) * 100.0 / COUNT(*) as false_positive_rate
FROM analyzed_contracts
WHERE status = 'APPROVED'
  AND created_at > now() - interval '30 days';
```

## Related Documentation

- [Bytecode Analyzer Overview](bytecode-analyzer.md)
- [Pattern Modules](pattern-modules.md)
- [Custom Tag System](../investigation/tag/tag.md)
- [Tag Enrichment Architecture](../investigation/tag/architecture.md)
