---
title: AutoTrace System
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/investigation"
related:
  - "../../business/business.md"
---
# AutoTrace System

> 이 Hub는 사람을 위한 TOC입니다. AI는 TL;DR과 "다음 단계"를 통해 필요한 문서로 직접 이동하세요.

## TL;DR

블록체인 자산 추적을 위한 자동화된 트레이싱 시스템입니다.

- **핵심**: FIFO 기반 자금 흐름 추적
- **패턴 감지**: DEX Swap, Bridge, Mixer, WETH Wrap
- **종료 조건**: CEX, MIXER, HIGH_FREQUENCY에서 자동 중단
- **Cross-chain**: 브리지 자동 감지 및 타겟 체인 추적

## 개요

AutoTrace는 FIFO (First-In-First-Out) 전략을 사용하여 블록체인 상의 자금 흐름을 자동으로 추적합니다.

## 핵심 기능

### 1. FIFO 기반 추적
- 선입선출 원칙으로 자금 흐름 추적
- Partial amount 지원
- Balance tracking
- 📖 [FIFO Strategy 상세](./fifo-strategy.md)

### 2. 패턴 감지
자동으로 다음 패턴을 감지하고 처리:
- **DEX Swap**: 토큰 교환 추적
- **Bridge**: 크로스체인 이동 추적
- **Mixer**: 프라이버시 서비스 감지
- **WETH Wrap/Unwrap**: ETH↔WETH 변환
- 📖 [Pattern Detection 상세](./pattern-detection.md)

### 3. Stopping Points
의미 있는 추적이 불가능한 지점에서 자동 중단:
- CEX (중앙화 거래소)
- MIXER (믹싱 서비스)
- HIGH_FREQUENCY (고빈도 거래 계정)
- 📖 [Stopping Points 상세](./stopping-points.md)

### 4. Cross-chain Support
크로스체인 브리지 자동 감지 및 추적:
- BridgeDepositAction 감지
- 타겟 체인에서 WithdrawAction 검색
- 새로운 TraceTask 자동 생성

### 5. Bitcoin UTXO 특수 처리
Bitcoin UTXO 모델을 EVM 형식으로 변환:
- **Pari Passu 비례배분**: N-to-M 트랜잭션을 개별 edge로 분해
- **3단계 구조**: UTXOMoveAction → Pari Passu → AutoTrace
- **가상 TransferAction 생성**: EVM과 통일된 API 응답
- 📖 [Bitcoin Pari Passu & Fiat Value](./bitcoin-paripassu-fiat-value.md)

## 아키텍처

```
User Request
    ↓
Queue System (Priority Queue)
    ↓
FIFO Balance Tracker
    ↓
Pattern Detector (DEX/Bridge/Mixer)
    ↓
Stopping Point Detector
    ↓
Result Storage (PostgreSQL + Elasticsearch)
```

📖 [Execution Flow 상세](./execution-flow.md)

## API Endpoints

AutoTrace API는 **Standalone**과 **Session-based** 두 가지 방식으로 사용할 수 있습니다.

📖 **상세 사용법 (curl 예시, 파라미터 설명)**: [api-usage.md](./api-usage.md)

### Standalone API (즉시 조회, 세션 저장 안 됨)
```bash
# Method-based trace (FIFO)
POST /api/v1/autotrace
{
  "fundAnalysis": "FIFO",
  "depth": 1000,
  "startPoints": [...]
}

# Custom trace
POST /api/v1/autotrace/custom

# Task status
GET /api/v1/autotrace/{taskId}/status

# Summary
GET /api/v1/autotrace/{taskId}/summary

# Cursor-based results
GET /api/v1/autotrace/{taskId}/cursor?size=50&type=both

# SSE streaming
GET /api/v1/autotrace/{taskId}/stream

# Stopping point paths
GET /api/v1/autotrace/{taskId}/stopping-point-paths
```

### Session-based API (자동으로 세션에 추가됨)
```bash
# AutoTrace 결과를 세션에 자동 추가
GET /api/v1/sessions/{sessionId}/autotrace/{taskId}/results?size=50

# ⚠️ 중요:
# - 조회된 nodes/edges가 session.entities에 자동 저장됨 (Redis)
# - 기존 엔티티는 UPDATE, 새 엔티티는 ADD로 추적
# - 최신 properties (tags, _traceMetadata 등) 자동 반영
```

📖 **Standalone vs Session-based 차이점**: [CLAUDE.md - Investigation API Architecture](../../../CLAUDE.md#investigation-api-architecture)

## 데이터 저장

### PostgreSQL
- **trace_tasks**: Task 메타데이터, 상태, summary
- **trace_processed_entities**: 모든 처리된 엔티티 (BFS sequence)
- **trace_stopping_points**: 최종 도착지 정보

### Elasticsearch
- 원본 블록체인 데이터 (변경 없음)
- `ethereum_mainnet_blockchain_transfer_action*`
- `tron_mainnet_blockchain_transfer_action*`
- `bitcoin_mainnet_utxo_move_action*`

## 문서 구조

```
knowledge/investigation/autotrace/
├── autotrace.md (이 문서)
├── fifo-strategy.md                  # FIFO 전략 상세
├── execution-flow.md                 # 실행 흐름과 Queue 시스템
├── pattern-detection.md              # 패턴 감지 (DEX, Bridge, Mixer, Clustering)
├── stopping-points.md                # 추적 중단 조건
├── bitcoin-paripassu-fiat-value.md   # Bitcoin Pari Passu 계층 구조
└── testing-guide.md                  # 테스트 가이드
```

## 코드 위치

**배치 모듈:**
- `apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/`

**API 모듈:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/autotrace/`

**개발 가이드:**
- `apps/batch/knowledge/autotrace_guide.md`

## 테스트

📖 **[Testing Guide](./testing-guide.md)** - AutoTrace 테스트 가이드

**포함 내용:**
- 서버 실행 방법
- API 테스트 (Method-based, Custom, Session 기반)
- 테스트 케이스 (DEX, Bridge, Mixer, Bitcoin)
- 자동 테스트 스크립트
- 문제 해결 가이드

## Handler 개발 가이드

AutoTrace Handler 구현 및 디버깅 가이드:

📖 **[Handler Development Guide](../../../apps/batch/CLAUDE.md)** - apps/batch/ 모듈 전용

**포함 내용:**
- FundMovement 아키텍처
- Handler 작성 체크리스트
- sortOrder 기반 처리
- 일반적인 실수 10가지
- DEX/Bridge/Mixer 처리 상세
- Known Issues & Backlog

## 다음 단계

- 도메인 네이밍 규칙이 필요하다면 → [Domain Naming Convention](../../domain/naming-convention.md)
- Entity ID 체계를 이해하고 싶다면 → [Entity ID System](../../domain/entity-id-system.md)
- Tag 시스템 아키텍처를 알고 싶다면 → [Tag System](../tag/architecture.md)
- Elasticsearch 인덱스 전략이 궁금하다면 → [Elasticsearch Index Strategy](../../storage/elasticsearch/elasticsearch.md)
