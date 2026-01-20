---
title: Domain Naming Convention
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
  - "domain/ontology"
---
# Domain Naming Convention

프로젝트 전반에서 일관된 용어 사용을 위한 도메인 모델 규약입니다.

## TL;DR

- **Transaction vs TransactionGroup**: "의도" vs "실제 결과"
- **Action 타입**: TransferAction, TradeAction, BridgeAction 등
- **SubIndex**: traceIndex + logIndex로 토큰 유형 구분
- **태그 시스템**: CEX, DEX, MIXER, BRIDGE, HIGH_FREQUENCY, RISK

⏱️ Reading time: ~5 minutes

---

## 핵심 도메인 모델

### Transaction
블록체인 거래 원본 데이터 (사용자의 "의도")
- 사용자가 서명하고 브로드캐스트한 원본 거래
- Block number, timestamp, gas fee 등 메타데이터 포함

### TransactionGroup (TxGroup)
트랜잭션 실행 시 발생한 모든 활동의 분석 결과
- **구성 요소**:
  - Transaction 메타데이터 (블록 번호, 타임스탬프, 수수료)
  - 해당 트랜잭션의 모든 Action들
  - 트랜잭션 타입 (NORMAL, DEX_SWAP, BRIDGE, MIXER, WETH_WRAP)
- **의미**: Transaction은 "의도", TransactionGroup은 "실제 결과"

### Action
TransactionGroup 내 개별 블록체인 이벤트/동작

**Action 타입:**
- `TransferAction`: 토큰 전송 (Native, ERC-20, TRC-20, TRC-10)
- `TradeAction`: DEX 스왑 액션
- `BridgeDepositAction`/`BridgeWithdrawAction`: 브리지 입출금
- `ProtocolDeploymentAction`: 프로토콜 배포

### SubIndex
트랜잭션 내 액션 위치를 나타내는 인덱스 (Trace Index + Log Index)

**SubIndex 타입:**
- **CallTrace 기반** (`traceIndex ≠ -1`, `logIndex = -1`):
  - Native token 전송
  - 스마트 컨트랙트 내부 호출

- **EventLog 기반** (`traceIndex = -1`, `logIndex ≠ -1`):
  - ERC-20/TRC-20 토큰 전송
  - 스마트 컨트랙트 이벤트

### TraceTask
자산추적 작업의 최상위 단위
- UUID로 식별
- PostgreSQL `trace_tasks` 테이블에 저장
- 상태: PENDING, PROCESSING, COMPLETED, FAILED

### FundMovement
실제 자금 이동 정보
- FIFO 전략에 따라 추적된 자금 흐름
- Partial amount 지원

### TraceMetadata
각 Action에 추가되는 추적 관련 메타데이터

**메타데이터 필드:**
- `depth`: 추적 깊이 (시작점으로부터의 거리)
- `parentTransactionId`: 부모 트랜잭션 ID
- `sourceAccount`: 추적 시작 계정
- `sequence`: BFS 순서 번호
- `partialAmount`: 부분 추적 금액

## 태그 시스템

### EntityTag
블록체인 주소/계정에 부여되는 태그

**카테고리:**
- `CEX`: Centralized Exchange (중앙화 거래소)
- `DEX`: Decentralized Exchange (탈중앙화 거래소)
- `MIXER`: Privacy Mixer (믹싱 서비스)
- `BRIDGE`: Cross-chain Bridge (크로스체인 브리지)
- `HIGH_FREQUENCY`: High Frequency Account (고빈도 거래 계정)
- `RISK`: Risk-related tags (위험 태그 - chainabuse)

### StoppingPoint
추적 중단 지점

**중단 조건:**
- CEX 입금 주소 도달
- MIXER 진입 (outgoing transactions 제거)
- DEX LP Pool (선택적)

### isStoppingPoint
특정 주소를 중단점으로 마킹하는 필드
- EntityTag에 설정
- AutoTrace에서 이 필드를 기준으로 추적 중단 여부 결정

## 관련 문서
- [Entity ID System](./entity-id-system.md) - Entity ID 체계 상세
- [AutoTrace Execution Flow](../investigation/autotrace/execution-flow.md) - 도메인 모델의 실제 사용
