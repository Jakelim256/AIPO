---
title: Bytecode Analyzer
akb_type: hub
status: inactive
tags:
  - "type/hub"
  - "domain/investigation"
triggers:
  - "스마트 컨트랙트 자동 태그 생성할 때"
  - "바이트코드에서 프로토콜 탐지할 때"
  - "DEX/Bridge/Aggregator 패턴 매칭 확인할 때"
related:
  - "./pattern-modules.md"
  - "./tag-management-workflow.md"
  - "../investigation/tag/tag.md"
---
# Bytecode Analyzer

## TL;DR

- **기능**: 스마트 컨트랙트 바이트코드 → 자동 태그 생성 (DEX, Bridge, Aggregator)
- **상태**: ⚠️ 현재 비활성 (프로덕션 미사용)
- **포트**: Backend 8002, Dashboard 3003
- **패턴**: 250+ function selectors, 4개 프로토콜 카테고리
- **워크플로우**: 분석 → PENDING → Dashboard 검토 → Approve → Clair DB

⏱️ Reading time: ~7 minutes

스마트 컨트랙트 바이트코드 분석을 통한 자동 태그 생성 시스템

## Overview

Bytecode Analyzer는 스마트 컨트랙트의 바이트코드를 분석하여 컨트랙트 타입을 자동으로 식별하고, Custom Tag를 생성하는 시스템입니다. Function selectors를 추출하고 패턴 매칭을 통해 DEX, Bridge, Aggregator 등의 프로토콜을 자동 탐지합니다.

## Architecture

```
┌─────────────┐
│  Nodit API  │ ──── 바이트코드 조회
└──────┬──────┘
       │
       ▼
┌─────────────────┐
│ Bytecode Parser │ ──── Function selector 추출
└──────┬──────────┘
       │
       ▼
┌──────────────────┐
│ Pattern Matcher  │ ──── 4개 Pattern Modules
│                  │      - DEX (Uniswap, Sushiswap, PancakeSwap)
│                  │      - Bridge (Arbitrum, Hop, Polygon, Stargate)
│                  │      - Aggregator (1inch, 0x, MetaMask, OKX)
│                  │      - Helper (Verifiers, utilities)
└──────┬───────────┘
       │
       ▼
┌─────────────────┐
│  Tag Manager    │ ──── bytecode-analyzer DB에 임시 저장
└──────┬──────────┘
       │
       ▼ (승인 후)
┌─────────────────┐
│   Clair DB      │ ──── custom_tags 테이블에 영구 저장
└─────────────────┘
```

## System Components

### 1. Bytecode Parser
- Nodit API를 통해 스마트 컨트랙트 바이트코드 조회
- Sourcify API를 사용한 소스 코드 검증
- Function selector (4-byte signature) 추출
- ABI 디코딩 및 함수 목록 생성

### 2. Pattern Matcher
250+ function selectors를 사용한 패턴 매칭 시스템

**지원 프로토콜:**
- **DEX**: Uniswap V2/V3, Sushiswap, PancakeSwap, Curve
- **Bridge**: Arbitrum Bridge, Hop Protocol, Polygon Bridge, Stargate
- **Aggregator**: 1inch, 0x Protocol, MetaMask Swap, OKX DEX
- **Helper**: Multicall, Permit2, Verifier contracts

📖 **상세 문서**: [Pattern Modules](pattern-modules.md)

### 3. Tag Manager
2-stage 태그 관리 워크플로우:

**Stage 1: Analysis**
- 바이트코드 분석 결과를 `bytecode-analyzer` DB에 저장
- 상태: `PENDING` (검토 대기)

**Stage 2: Review & Approval**
- React Dashboard에서 분석 결과 검토
- 승인 시 → Clair `custom_tags` 테이블로 이동
- 거부 시 → 삭제

📖 **상세 문서**: [Tag Management Workflow](tag-management-workflow.md)

## API Endpoints

### Analysis Endpoints
```bash
# 단일 컨트랙트 분석
POST /analyze
{
  "address": "0x1234...",
  "network": "ethereum"
}

# 배치 분석
POST /analyze/batch
{
  "addresses": ["0x1234...", "0x5678..."],
  "network": "ethereum"
}
```

### Tag Management Endpoints
```bash
# 검토 대기 태그 목록
GET /tags/pending?page=1&size=20

# 태그 검토
POST /tags/review
{
  "tag_id": "uuid",
  "action": "approve" | "reject",
  "reviewer_note": "..."
}

# 태그 승인 (Clair DB로 이동)
POST /tags/approve
{
  "tag_ids": ["uuid1", "uuid2"]
}
```

## Database Schema

### bytecode-analyzer DB
```sql
-- 분석 결과 임시 저장 (검토 전)
CREATE TABLE analyzed_contracts (
  id UUID PRIMARY KEY,
  address VARCHAR(42) NOT NULL,
  network VARCHAR(20) NOT NULL,
  matched_patterns JSONB,  -- 매칭된 패턴 목록
  confidence_score DECIMAL,
  status VARCHAR(20),  -- PENDING, APPROVED, REJECTED
  created_at TIMESTAMP
);
```

### Clair DB (승인 후)
```sql
-- 최종 승인된 태그 저장
INSERT INTO custom_tags (
  name,
  type,
  category,
  provider,
  target_id
) VALUES (
  'Uniswap V3 Router',
  'CONTRACT',
  'DEX',
  'bytecode-analyzer',
  '0x1234...'
);
```

## Port Configuration

- **Backend API**: 8002
- **Frontend Dashboard**: 3003
- **Database**: `bytecode-analyzer` (PostgreSQL, 별도 DB)

## Running Services

```bash
# Backend
cd apps/bytecode-analyzer
python run_api.py

# Frontend Dashboard
cd apps/bytecode-analyzer/frontend
npm start
```

📖 **실행 가이드**: [apps/bytecode-analyzer/CLAUDE.md](../../apps/bytecode-analyzer/CLAUDE.md)

## Use Cases

### 1. 자동 프로토콜 탐지
```bash
# 새로운 컨트랙트 주소 발견 시
curl -X POST "http://localhost:8002/analyze" \
  -H "Content-Type: application/json" \
  -d '{
    "address": "0xE592427A0AEce92De3Edee1F18E0157C05861564",
    "network": "ethereum"
  }'

# Response: Uniswap V3 SwapRouter로 식별됨
```

### 2. 배치 분석
```bash
# 여러 컨트랙트를 한 번에 분석
curl -X POST "http://localhost:8002/analyze/batch" \
  -H "Content-Type: application/json" \
  -d '{
    "addresses": [
      "0xE592427A0AEce92De3Edee1F18E0157C05861564",
      "0x7a250d5630B4cF539739dF2C5dAcb4c659F2488D",
      "0x1111111254EEB25477B68fb85Ed929f73A960582"
    ],
    "network": "ethereum"
  }'
```

### 3. Dashboard에서 검토
1. http://localhost:3003 접속
2. "Pending Tags" 탭에서 검토 대기 목록 확인
3. 각 분석 결과의 confidence score, matched patterns 검토
4. "Approve" 또는 "Reject" 선택
5. 승인된 태그는 자동으로 Clair DB의 `custom_tags` 테이블로 이동

## Pattern Matching Strategy

### Confidence Scoring
```python
# 매칭된 selector 수에 따라 신뢰도 계산
if matched_selectors >= 5:
    confidence = "HIGH"
elif matched_selectors >= 3:
    confidence = "MEDIUM"
else:
    confidence = "LOW"
```

### Pattern Priority
1. **Exact Match**: 정확한 function signature 매칭
2. **Partial Match**: 일부 핵심 함수만 매칭
3. **Helper Pattern**: 유틸리티 함수 패턴

## Current Status

### ✅ 완료된 기능
- 250+ function selectors 패턴 데이터베이스
- 4개 프로토콜 카테고리 지원 (DEX, Bridge, Aggregator, Helper)
- 2-stage 태그 관리 워크플로우
- React Dashboard UI

### ⚠️ 현재 사용 안 함
이 시스템은 현재 프로덕션에서 사용되지 않습니다. 향후 재활성화 시 참고용으로 문서 유지.

## Related Documentation

- [Custom Tag System](../investigation/tag/tag.md) - 태그 저장 및 활용
- [Tag Enrichment](../investigation/tag/architecture.md) - UnifiedTagEnrichmentService
- [Pattern Modules](pattern-modules.md) - 프로토콜별 상세 패턴
- [Tag Management Workflow](tag-management-workflow.md) - 2-stage 워크플로우
