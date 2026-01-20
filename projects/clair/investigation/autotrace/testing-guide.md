---
title: AutoTrace Testing Guide
akb_type: node
status: active
tags:
  - "type/how-to"
  - "domain/investigation"
---
# AutoTrace Testing Guide

## TL;DR

**AutoTrace 테스트**를 위한 실행 및 검증 가이드입니다.

- **서버 실행**: `local-prd` 프로파일로 **실제 PRD ES 데이터** 사용
- **Network 형식**: 반드시 **전체 URI** (`https://clairx.ai/BlockchainNetwork/evm.1`)
- **결과 분석**: `scripts/analysis/graph_analyzer.py` 사용

## ⚠️ 중요: API 호출 시 주의사항

### Network 필드 형식

AutoTrace API 호출 시 **network 필드는 반드시 전체 URI 형식**을 사용해야 합니다.

**❌ 잘못된 예시:**
```json
"network": "ethereum"
"network": "ETHEREUM"
"network": "solana"
```

**✅ 올바른 예시:**
```json
"network": "https://clairx.ai/BlockchainNetwork/evm.1"          // Ethereum
"network": "https://clairx.ai/BlockchainNetwork/.bitcoin"       // Bitcoin
"network": "https://clairx.ai/BlockchainNetwork/.solana"        // Solana
"network": "https://clairx.ai/BlockchainNetwork/evm.728126428"  // Tron
"network": "https://clairx.ai/BlockchainNetwork/evm.137"        // Polygon
```

**주요 네트워크 URI:**
- Ethereum: `https://clairx.ai/BlockchainNetwork/evm.1`
- Bitcoin: `https://clairx.ai/BlockchainNetwork/.bitcoin`
- Solana: `https://clairx.ai/BlockchainNetwork/.solana`
- Tron: `https://clairx.ai/BlockchainNetwork/evm.728126428`
- Polygon: `https://clairx.ai/BlockchainNetwork/evm.137`

## 서버 실행

### 추천 방법: Alias 사용 (local-prd)

**⚠️ 중요**: `local-prd` 프로파일을 사용하면 **실제 prd ES 데이터**를 사용할 수 있습니다.

**서버 실행 & 종료:**
```bash
# 1. 서버 시작 (백그라운드, 로그는 /tmp에 서비스별로 분리)
bash -c "SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:investigation:api:bootRun > /tmp/investigation-api.log 2>&1 &"
bash -c "SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:batch:bootRun > /tmp/batch-api.log 2>&1 &"

# 2. 서버 준비 확인
curl -s http://localhost:8000/actuator/health

# 3. 서버 종료 (특정 서비스만 종료) ⭐
pkill -f "investigation:api:bootRun"   # Investigation API만 종료
pkill -f "batch:bootRun"               # Batch만 종료
pkill -f "report-generator"            # AI Report Generator만 종료

# ⚠️ 주의: 절대 사용하지 말 것
# pkill -f "bootRun"  # 모든 서비스 종료 - monorepo에서 다른 서비스도 함께 죽으므로 사용 금지, 특정서비스만 종료해야함.
```

**Batch도 필요하면:**
```bash
clair-batch &      # local-prd 프로파일
```

### Alias 정의 (선택사항)

Alias가 설정되지 않은 경우, `~/.zshrc` 또는 `~/.bashrc`에 추가:

```bash
# Investigation API (local-prd 프로파일)
alias clair-api='./gradlew :apps:investigation:api:bootRun --args="--spring.profiles.active=local-prd"'

# Batch (AutoTrace, local-prd 프로파일)
alias clair-batch='./gradlew :apps:batch:bootRun --args="--spring.profiles.active=local-prd"'
```

설정 후:
```bash
source ~/.zshrc  # 또는 source ~/.bashrc
```

### 로그 확인 위치

- **Investigation API**: `apps/investigation/api/logs/api-YYYYMMDD-HHMMSS.log`
- **Batch**: `apps/batch/logs/batch-YYYYMMDD-HHMMSS.log`

## 포트 충돌 해결

포트가 이미 사용 중인 경우:

```bash
# 포트 확인
lsof -i :8000
lsof -i :8001

# 프로세스 종료
kill -9 <PID>
```

## 인증 토큰

### Local 환경 테스트 토큰

local-prd 환경에서 사용 가능한 테스트 토큰:

```
eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIiwic2NvcGUiOiJpbnRlcm5hbCIsInJvbGVJZCI6WzFdLCJpYXQiOjE3MzU2ODk2MDAsImV4cCI6NDEwMjQ0NDgwMCwianRpIjoiMDAwMDAwMDAtMDAwMC0wMDAwLTAwMDAtMDAwMDAwMDAwMDAwIn0.11Qr4eLN1sj6M4V3zlYjOq0wr3L7f02jwyRnp2B5EJ4
```

**환경변수 설정** (권장):
```bash
export TOKEN="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIiwic2NvcGUiOiJpbnRlcm5hbCIsInJvbGVJZCI6WzFdLCJpYXQiOjE3MzU2ODk2MDAsImV4cCI6NDEwMjQ0NDgwMCwianRpIjoiMDAwMDAwMDAtMDAwMC0wMDAwLTAwMDAtMDAwMDAwMDAwMDAwIn0.11Qr4eLN1sj6M4V3zlYjOq0wr3L7f02jwyRnp2B5EJ4"
```

**또는** 실제 사용자 토큰 생성:
```bash
# scripts/test-utils/ 사용
python scripts/test-utils/encrypt_password.py testuser1@example.com test123 http://localhost:8000
```

## EntityId 발견 방법

### Graph API를 통한 EntityId 조회

AutoTrace 시작점은 `entityId`가 필요합니다. 트랜잭션 해시만 알고 있다면 **Graph API**로 조회할 수 있습니다.

```bash
# 트랜잭션 해시로 Graph API 조회
TX_HASH="da6039f45b490cdf22c65c0084cc502f7d7c5af472fe7dfedbb77d4be8839ae3"
NETWORK="tron"

curl -s "http://localhost:8000/api/v1/graphs/actions/transaction/$TX_HASH?network=$NETWORK" \
  -H "Authorization: Bearer $TOKEN" | jq
```

**응답에서 entityId 추출:**
```json
{
  "data": {
    "nodes": [
      {
        "id": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/da6039f45b490cdf22c65c0084cc502f7d7c5af472fe7dfedbb77d4be8839ae3/-1/0",
        "type": "BlockchainTransferAction",
        ...
      }
    ]
  }
}
```

**entityId 구조:**
```
https://clairx.ai/BlockchainTransferAction/{networkId}/{tokenAddress}/{txHash}/{traceIndex}/{logIndex}
```

- `networkId`: `evm.1` (Ethereum), `evm.728126428` (Tron), `.bitcoin`, `.solana`
- `tokenAddress`: 토큰 컨트랙트 주소 (native인 경우 `0x0000...`)
- `txHash`: 트랜잭션 해시
- `traceIndex/logIndex`: 같은 트랜잭션 내 여러 Transfer 구분용 인덱스

### Search API를 통한 EntityId 조회 (대안)

```bash
# 주소 기반 검색
ADDRESS="TDNaLds1A1g6vYRUvzpRdsNzftS4FPduQ5"

curl -s "http://localhost:8000/api/v1/search/transactions/by-address?address=$ADDRESS&network=tron&size=1" \
  -H "Authorization: Bearer $TOKEN" | jq '.data.transactions[0].id'
```

## AutoTrace API 테스트

### 전체 Request 파라미터

AutoTrace API는 다음 파라미터들을 지원합니다:

| 파라미터 | 필수 | 타입 | 설명 |
|---------|------|------|------|
| `startPoints` | ✅ | Array | 시작점 배열 |
| `startPoints[].entityId` | ✅ | String | TransferAction의 전체 URI |
| `startPoints[].network` | ✅ | String | 네트워크 URI |
| `startPoints[].includeInFlow` | ✅ | Boolean | 시작점을 결과에 포함할지 여부 |
| `fundAnalysis` | ✅ | String | `"FIFO"` (현재 유일하게 지원) |
| `defaultNetwork` | - | String | 기본 네트워크 URI |
| `depth` | - | Integer | 최대 추적 깊이 (기본: 1000) |
| `minValue` | - | Number | 최소 추적 금액 (null = 제한 없음) |
| `maxNodes` | - | Integer | 최대 노드 수 (기본: 10000) |
| `utxoDistributionTargets` | - | Integer | Bitcoin UTXO 분배 대상 수 (기본: 5) |
| `validateFundConservation` | - | Boolean | 자금 보존 검증 활성화 (기본: true) |
| `stopPattern` | - | Boolean | 패턴 기반 중단점 활성화 (기본: true) |

### 완전한 AutoTrace 요청 예시

**JSON 파일로 저장하여 실행 (권장):**
```bash
# 1. 요청 JSON 파일 생성
cat > /tmp/autotrace_request.json << 'EOF'
{
  "defaultNetwork": "https://clairx.ai/BlockchainNetwork/evm.728126428",
  "fundAnalysis": "FIFO",
  "depth": 100000,
  "minValue": null,
  "maxNodes": 100,
  "utxoDistributionTargets": 5,
  "startPoints": [
    {
      "entityId": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/da6039f45b490cdf22c65c0084cc502f7d7c5af472fe7dfedbb77d4be8839ae3/-1/0",
      "network": "https://clairx.ai/BlockchainNetwork/evm.728126428",
      "includeInFlow": true
    }
  ],
  "validateFundConservation": true,
  "stopPattern": true
}
EOF

# 2. API 호출
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d @/tmp/autotrace_request.json | jq
```

**또는 인라인으로:**
```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 1000,
    "maxNodes": 100,
    "startPoints": [{
      "entityId": "https://clairx.ai/BlockchainTransferAction/evm.728126428/TR7NHqjeKQxGTCi8q8ZY4pL8otSzgjLj6t/da6039f45b490cdf22c65c0084cc502f7d7c5af472fe7dfedbb77d4be8839ae3/-1/0",
      "network": "https://clairx.ai/BlockchainNetwork/evm.728126428",
      "includeInFlow": true
    }]
  }' | jq
```

### 1. Method-based Trace (FIFO)

현재 **FIFO** 방식만 지원합니다.

```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 1000,
    "minValue": 0,
    "maxNodes": 10000,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xd21d3d50124cb9bce7d156fb33db01f8f9e923af25fe66ac748f18a0d2dcbffa/-1/2",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }' | jq
```

**Response:**
```json
{
  "data": {
    "taskId": "a1eeb742-1bcd-4f0f-ac84-63fd854752a3",
    "status": "PENDING"
  }
}
```

### 2. Custom Trace

더 세밀한 제어가 필요한 경우:

```bash
curl -X POST http://localhost:8000/api/v1/autotrace/custom \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "traversalType": "FORWARD",
    "depth": 100,
    "minValue": 0,
    "maxNodes": 5000,
    "followContracts": false,
    "stopAddresses": [],
    "transitionConditions": [],
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabcd.../0/-1",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }' | jq
```

### 3. 작업 상태 확인

```bash
# Task ID 환경변수 설정
TASK_ID="<your-task-id>"

curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/status" \
  -H "Authorization: Bearer $TOKEN" | jq
```

**Response:**
```json
{
  "data": {
    "taskId": "a1eeb742-1bcd-4f0f-ac84-63fd854752a3",
    "status": "COMPLETED",
    "totalProcessedEntities": 250,
    "totalExpectedEntities": 250,
    "createdAt": "2025-01-15T10:30:00Z",
    "completedAt": "2025-01-15T10:31:30Z"
  }
}
```

### 4. Summary 조회

작업 완료 후 요약 정보:

```bash
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/summary" \
  -H "Authorization: Bearer $TOKEN" | jq
```

### 5. Cursor 기반 결과 조회 (Standalone)

```bash
# 첫 번째 페이지 (노드만)
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/cursor?size=10&type=node" \
  -H "Authorization: Bearer $TOKEN" | jq

# 다음 페이지 (cursor 사용)
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/cursor?size=10&type=node&cursor=<cursor-from-prev-response>" \
  -H "Authorization: Bearer $TOKEN" | jq

# 노드와 엣지 모두
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/cursor?size=10&type=both" \
  -H "Authorization: Bearer $TOKEN" | jq
```

**type 옵션:**
- `node`: 노드만 조회
- `edge`: 엣지만 조회
- `both`: 노드와 엣지 모두 (기본값)

### 6. Session 기반 AutoTrace (자동 추가)

**⚠️ 중요**: 세션을 통해 조회하면 **자동으로 세션에 추가**됩니다.

```bash
# 1. Session 생성
SESSION_RESPONSE=$(curl -X POST http://localhost:8000/api/v1/sessions \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" | jq)

SESSION_ID=$(echo $SESSION_RESPONSE | jq -r '.data.sessionId')
echo "Session ID: $SESSION_ID"

# 2. AutoTrace 실행 (동일)
TRACE_RESPONSE=$(curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 1000,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/...",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }' | jq)

TASK_ID=$(echo $TRACE_RESPONSE | jq -r '.data.taskId')

# 3. 세션을 통한 결과 조회 (자동으로 세션에 추가됨)
curl -X GET "http://localhost:8000/api/v1/sessions/$SESSION_ID/autotrace/$TASK_ID/results?size=50" \
  -H "Authorization: Bearer $TOKEN" | jq

# ✅ 별도로 trackGraphChanges 호출 불필요!
# ✅ 조회된 결과가 Redis 세션에 자동 저장됨
```

### 7. SSE 스트리밍 (실시간 진행 상황)

```bash
curl -X GET "http://localhost:8000/api/v1/autotrace/$TASK_ID/stream" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Accept: text/event-stream"
```

### 8. 작업 취소

```bash
curl -X DELETE "http://localhost:8000/api/v1/autotrace/$TASK_ID" \
  -H "Authorization: Bearer $TOKEN" | jq
```

## 테스트 케이스

### 1. Ethereum DEX Swap

```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 100,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/{dex-swap-tx-hash}/-1/10",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }' | jq
```

**예상 결과**:
- DEX_SWAP 트랜잭션 타입으로 분류
- Input token 차감, Output token 추가
- SWAP_IN, SWAP_OUT FundMovement 생성

### 2. Cross-chain Bridge (Ethereum → Polygon)

```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 100,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/{bridge-deposit-tx}/-1/5",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }' | jq
```

**예상 결과**:
- BRIDGE 트랜잭션 타입으로 분류
- Ethereum에서 BRIDGE_IN (자금 소멸)
- Polygon에서 BRIDGE_OUT (자금 생성) - 별도 TraceTask
- CrossChainTraceRequest 생성

### 3. Mixer (Tornado Cash)

```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 100,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/{mixer-deposit-tx}/0/-1",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }' | jq
```

**예상 결과**:
- MIXER 트랜잭션 타입으로 분류
- Mixer 진입 트랜잭션까지만 추적
- Outgoing transactions 제거
- StoppingPoint 마킹

### 4. Bitcoin UTXO

```bash
curl -X POST http://localhost:8000/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 50,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/.bitcoin/{bitcoin-tx-hash}/{sender}/{recipient}/0",
        "network": "https://clairx.ai/BlockchainNetwork/.bitcoin",
        "includeInFlow": true
      }
    ]
  }' | jq
```

**예상 결과**:
- 가상 BlockchainTransferAction 처리
- N-to-M 트랜잭션 비례 배분
- Sequence 번호로 경로 식별

## 유용한 스크립트

### 결과 분석 도구 (graph_analyzer.py)

AutoTrace 및 Graph API 응답 JSON을 분석하는 Python 스크립트입니다.

**위치**: `scripts/analysis/graph_analyzer.py`

**주요 기능**:
- 전체 요약 분석 (TX별 그룹, 그룹별 TX)
- 특정 트랜잭션 분석 (같은 그룹의 관련 TX 포함)
- GroupId 문제 탐지 (동일 TX가 여러 그룹으로 분리된 경우)
- Bridge 완결성 검증 (BRIDGE_IN 있는데 BRIDGE_OUT 없는 경우 경고)

**사용법**:

```bash
# 1. 전체 분석 (요약 + TX별 그룹 + 그룹별 TX)
python scripts/analysis/graph_analyzer.py /path/to/result.json

# 2. 특정 트랜잭션 분석 (같은 그룹의 다른 TX도 표시)
python scripts/analysis/graph_analyzer.py /path/to/result.json \
  --tx "5NDndY5qq8bLSqmyhFn2smEQ2L7qC6GiPuLqsZE7bZ4NhTE3KjYeVJZPVoD4wetdrZxpM3JLTWeyjwK1PWbCS7EX"

# 3. GroupId 문제만 탐지
python scripts/analysis/graph_analyzer.py /path/to/result.json --check-groupid

# 4. JSON 형식 출력 (다른 도구와 연동 시)
python scripts/analysis/graph_analyzer.py /path/to/result.json --json
```

**결과 저장 후 분석 예시**:

```bash
# 1. AutoTrace 결과를 파일로 저장
curl -s "http://localhost:8000/api/v1/autotrace/$TASK_ID/cursor?size=1000&type=both" \
  -H "Authorization: Bearer $TOKEN" > /tmp/autotrace_result.json

# 2. 결과 분석
python scripts/analysis/graph_analyzer.py /tmp/autotrace_result.json

# 3. 특정 TX 상세 분석 (cross-chain bridge 매칭 확인)
python scripts/analysis/graph_analyzer.py /tmp/autotrace_result.json \
  --tx "0x8a28d0ba6966d0cdba08acfc1c41eb9afaaa37a475cbebca..."
```

**출력 예시 (특정 TX 분석)**:

```
======================================================================
트랜잭션 분석 결과
======================================================================
TX: 5NDndY5qq8bLSqmyhFn2smEQ2L7qC6...M3JLTWeyjwK1PWbCS7EX
총 Edges: 4개
GroupId 수: 1개

──────────────────────────────────────────────────────────────────────
📦 GroupId별 상세
──────────────────────────────────────────────────────────────────────

🏷️  bridge-https://clairx.ai/BlockchainBridgeDepositAction/.solana/5NDndY5q...
   Type: bridge
   Count: 4개
   MovementTypes: ['BRIDGE_INTERMEDIATE', 'BRIDGE_IN']

──────────────────────────────────────────────────────────────────────
🔗 같은 그룹의 관련 트랜잭션 (1개)
──────────────────────────────────────────────────────────────────────

   TX: 0x8a28d0ba6966d0cdba08acfc1c41eb9afaaa37a475cbebca...
   Edges: 1개
   MovementTypes: ['BRIDGE_OUT']
      - BRIDGE_OUT: 0x609c690e8f7d6... → 0xf5282a6c593fd...

✅ 문제 없음
```

**탐지 가능한 문제**:
- `GROUP_SPLIT`: 동일 트랜잭션이 여러 그룹으로 분리됨
- `SEQUENCE_GAP`: groupSequence가 불연속적
- `BRIDGE_INCOMPLETE`: BRIDGE_IN 존재하지만 BRIDGE_OUT 없음 (미완료 bridge)

### 자동 테스트 스크립트 (test-autotrace.sh)

```bash
#!/bin/bash

# 환경변수
TOKEN="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIiwic2NvcGUiOiJpbnRlcm5hbCIsInJvbGVJZCI6WzFdLCJpYXQiOjE3MzU2ODk2MDAsImV4cCI6NDEwMjQ0NDgwMCwianRpIjoiMDAwMDAwMDAtMDAwMC0wMDAwLTAwMDAtMDAwMDAwMDAwMDAwIn0.11Qr4eLN1sj6M4V3zlYjOq0wr3L7f02jwyRnp2B5EJ4"
BASE_URL="http://localhost:8000"

# 서버 시작 확인
echo "=== Checking Server Health ==="
HEALTH=$(curl -s $BASE_URL/actuator/health)
if [ -z "$HEALTH" ]; then
    echo "⚠️  Server not running. Starting server..."
    echo "Run: clair-api &"
    exit 1
fi
echo "✅ Server is running"

# AutoTrace 실행
echo -e "\n=== Starting AutoTrace ==="
RESPONSE=$(curl -s -X POST $BASE_URL/api/v1/autotrace \
  -H "Content-Type: application/json" \
  -H "Authorization: Bearer $TOKEN" \
  -d '{
    "fundAnalysis": "FIFO",
    "depth": 1000,
    "minValue": 0,
    "maxNodes": 10000,
    "startPoints": [
      {
        "entityId": "https://clairx.ai/BlockchainTransferAction/evm.1/0xd21d3d50124cb9bce7d156fb33db01f8f9e923af25fe66ac748f18a0d2dcbffa/-1/2",
        "network": "https://clairx.ai/BlockchainNetwork/evm.1",
        "includeInFlow": true
      }
    ]
  }')

# Task ID 추출
TASK_ID=$(echo $RESPONSE | jq -r '.data.taskId')
echo "Task ID: $TASK_ID"

if [ "$TASK_ID" == "null" ] || [ -z "$TASK_ID" ]; then
    echo "❌ Failed to start AutoTrace"
    echo $RESPONSE | jq
    exit 1
fi

# 상태 확인 (10초 대기)
echo -e "\n⏳ Waiting 10 seconds for processing..."
sleep 10

echo -e "\n=== Task Status ==="
curl -s -X GET "$BASE_URL/api/v1/autotrace/$TASK_ID/status" \
  -H "Authorization: Bearer $TOKEN" | jq

# 첫 10개 노드 조회
echo -e "\n=== First 10 Nodes ==="
NODE_COUNT=$(curl -s -X GET "$BASE_URL/api/v1/autotrace/$TASK_ID/cursor?size=10&type=node" \
  -H "Authorization: Bearer $TOKEN" | jq '.content.nodes | length')
echo "Retrieved $NODE_COUNT nodes"

# Summary 조회
echo -e "\n=== Summary ==="
curl -s -X GET "$BASE_URL/api/v1/autotrace/$TASK_ID/summary" \
  -H "Authorization: Bearer $TOKEN" | jq

echo -e "\n✅ Test completed! Task ID: $TASK_ID"
```

실행:
```bash
chmod +x test-autotrace.sh
./test-autotrace.sh
```

**사전 준비**:
```bash
# 1. 서버 시작 (별도 터미널)
clair-api &

# 2. 서버 준비 확인
curl -s http://localhost:8000/actuator/health

# 3. 스크립트 실행
./test-autotrace.sh
```

## Swagger UI

브라우저에서 접속: http://localhost:8000/webjars/swagger-ui/index.html#

**⚠️ 환경별 Swagger 활성화**:
- `local`, `local-dev`, `local-prd`, `dev`, `stg`: Swagger 활성화 ✅
- `prd`: Swagger 비활성화 ❌

## 문제 해결

### PostgreSQL 연결 오류

- PostgreSQL이 localhost:5432에서 실행 중인지 확인
- 데이터베이터 'clair'가 존재하는지 확인
- 사용자 'clair_admin' / 비밀번호 'clair1234' 확인

```bash
# PostgreSQL 연결 테스트
PGPASSWORD='clair1234' psql -h localhost -p 5432 -U clair_admin -d clair -c "SELECT 1"
```

### Elasticsearch 연결 오류

**local-prd 환경**:
- PRD Elasticsearch 사용 (실제 데이터 있음)
- 네트워크 연결 확인
- 환경 설정: `apps/investigation/api/src/main/resources/application-local-prd.yml`
- ES 접속 정보는 팀 내부에서 공유

### 메모리 부족

```bash
# JVM 메모리 증가
export GRADLE_OPTS="-Xmx2g -Xms1g"

# 또는 직접 지정
./gradlew :apps:investigation:api:bootRun --args='--spring.profiles.active=local-prd' -Xmx2g
```

### Handler 실행 오류

**체크리스트**:
- [ ] TransactionGroup 타입이 올바르게 분류되었는가?
- [ ] sortOrder 기반 액션 정렬이 되어 있는가?
- [ ] FundMovement가 생성되었는가?
- [ ] Initial 트랜잭션 잔액 설정이 작동하는가?
- [ ] DEX Pool 필터링이 작동하는가?

**로그 확인**:
```bash
# Handler 선택 로그
grep "Using handler:" apps/batch/logs/batch-*.log

# FundMovement 생성 로그
grep "FundMovement created:" apps/batch/logs/batch-*.log

# 잔액 변경 로그
grep "Balance update:" apps/batch/logs/batch-*.log
```

## 다음 단계

- AutoTrace 시스템 아키텍처를 이해하려면 → [AutoTrace 개요](./autotrace.md)
- FIFO 전략 상세 로직을 확인하려면 → [FIFO Strategy](./fifo-strategy.md)
- 추적 실행 흐름을 파악하려면 → [Execution Flow](./execution-flow.md)
- 추적 중단 조건을 확인하려면 → [Stopping Points](./stopping-points.md)
