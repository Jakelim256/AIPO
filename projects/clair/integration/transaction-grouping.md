---
title: Transaction Grouping - Backend Response & Frontend Processing
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/frontend"
triggers:
  - "_traceMetadata 구조 확인할 때"
  - "DEX/Bridge 그룹핑 로직 볼 때"
  - "Virtual Node 처리 방식 볼 때"
related:
  - "../investigation/autotrace/autotrace.md"
  - "../frontend/frontend.md"
  - "./integration.md"
prerequisite:
  - "../domain/naming-convention.md"
  - "../domain/entity-id-system.md"
---
# Transaction Grouping - Backend Response & Frontend Processing

## TL;DR

백엔드가 AutoTrace 결과에 포함하는 `_traceMetadata` 구조와 프론트엔드 그룹핑 처리 로직을 설명합니다.
- **핵심 필드**: `movementType`, `groupId`, `groupType`, `groupSequence`
- **그룹핑 유형**: DEX Swap, Bridge, Transfer
- **프론트엔드 처리**: Virtual Node 생성, Transaction Redirect

⏱️ Reading time: ~8 minutes

## Overview

AutoTrace API는 트랜잭션에 `_traceMetadata` 필드를 추가하여 복잡한 패턴(DEX Swap, Bridge 등)의 그룹핑 정보를 제공합니다. 프론트엔드는 이 메타데이터를 기반으로 중간 계정들을 숨기고 Virtual Node로 대체하여 그래프를 단순화합니다.

**왜 필요한가?**
- DEX Swap: 여러 토큰 교환 트랜잭션을 하나의 "Swap" 동작으로 표현
- Bridge: 크로스체인 브릿지의 복잡한 입출금 트랜잭션을 단순화
- 가독성: 수십 개의 중간 계정을 숨기고 핵심 흐름만 표시

## Backend Response Structure

### _traceMetadata Fields

```typescript
interface TraceMetadata {
  movementType?: string;     // 트랜잭션의 역할 유형
  groupId?: string;           // 그룹 식별자
  groupType?: string;         // 그룹 유형
  groupSequence?: number;     // 그룹 내 순서
  traceId?: string;          // 전체 trace 식별자
  sequenceNumber?: number;   // 전체 trace 내 순서
}
```

### Why movementType is Needed?

**Problem**: `groupId`만으로는 부족합니다.

DEX Swap이나 Bridge는 여러 트랜잭션으로 구성되는데, 프론트엔드는 다음을 알아야 합니다:
1. **어디서 시작했는가?** (startPoint) → 실제 사용자가 자산을 보낸 곳
2. **어디로 끝났는가?** (endPoint) → 실제 사용자가 자산을 받은 곳
3. **어떤 계정을 숨겨야 하는가?** (intermediate) → DEX Pool, Bridge Contract 등

`movementType`은 각 트랜잭션이 **그룹 내에서 어떤 역할**을 하는지 명시합니다.

**Example - DEX Swap without movementType**:
```json
// 😵 movementType 없이 groupId만 있다면?
[
  { "groupId": "dex-tx1", "source": "UserWallet", "target": "TokenAccount1" },
  { "groupId": "dex-tx1", "source": "TokenAccount1", "target": "DexPool" },
  { "groupId": "dex-tx1", "source": "DexPool", "target": "TokenAccount2" },
  { "groupId": "dex-tx1", "source": "TokenAccount2", "target": "UserWallet" }
]

// ❓ 질문: 어떤 계정을 숨겨야 할까?
// - UserWallet? (source이자 target이므로 헷갈림)
// - TokenAccount1, DexPool, TokenAccount2? (전부 중간인지 알 수 없음)
```

**With movementType**:
```json
// ✅ movementType이 있으면 명확!
[
  { "movementType": "SWAP_IN", "source": "UserWallet", "target": "TokenAccount1" },
  // → UserWallet이 startPoint (SWAP_IN의 source)
  // → TokenAccount1은 intermediate (SWAP_IN의 target이지만 endPoint 아님)

  { "movementType": null, "source": "TokenAccount1", "target": "DexPool" },
  // → 둘 다 intermediate (movementType=null)

  { "movementType": null, "source": "DexPool", "target": "TokenAccount2" },
  // → 둘 다 intermediate

  { "movementType": "SWAP_OUT", "source": "TokenAccount2", "target": "UserWallet" }
  // → UserWallet이 endPoint (SWAP_OUT의 target)
  // → TokenAccount2는 intermediate (SWAP_OUT의 source이지만 startPoint 아님)
]
```

**Result**:
- **startPoint**: `UserWallet` (SWAP_IN의 source)
- **endPoint**: `UserWallet` (SWAP_OUT의 target)
- **Intermediate** (숨김): `TokenAccount1`, `DexPool`, `TokenAccount2`
- **Final Graph**: `UserWallet → VIRTUAL_dex-tx1 → UserWallet`

### movementType Values

| Value | Description | 역할 | 표시 여부 |
|-------|-------------|------|-----------|
| `"SWAP_IN"` | DEX Swap 시작 (자산 송금) | **startPoint 파악용**<br/>이 Tx의 source = 실제 시작점 | ✅ 표시 (sender → Virtual) |
| `"SWAP_OUT"` | DEX Swap 종료 (자산 수령) | **endPoint 파악용**<br/>이 Tx의 target = 실제 종료점 | ✅ 표시 (Virtual → recipient) |
| `"BRIDGE_IN"` | Bridge 입금 (출발 체인) | **출발점 파악용**<br/>이 Tx의 source = 실제 출발점<br/>target = Bridge Contract (숨김) | ✅ 표시 (sender → Virtual) |
| `"BRIDGE_OUT"` | Bridge 출금 (도착 체인) | **도착점 파악용**<br/>이 Tx의 target = 실제 도착점<br/>source = Bridge Contract (숨김) | ✅ 표시 (Virtual → recipient) |
| `null` + `groupType: "dexSwap"` | DEX 중간 트랜잭션 | **중간 과정**<br/>startPoint/endPoint가 아니면 숨김 | ❌ 숨김 (Virtual로 대체) |
| `null` + `groupType: "bridge"` | Bridge 중간 트랜잭션 | **중간 과정**<br/>startPoint/endPoint가 아니면 숨김 | ❌ 숨김 (Virtual로 대체) |

**실제 사용되는 movementType**:
- ✅ `"SWAP_IN"` - DEX Swap 시작
- ✅ `"SWAP_OUT"` - DEX Swap 종료
- ✅ `"BRIDGE_IN"` - Bridge 입금
- ✅ `"BRIDGE_OUT"` - Bridge 출금
- ✅ `null` - 중간 트랜잭션 (groupType으로 DEX/Bridge 구분)

**Frontend의 movementType 활용**:
1. **SWAP_IN/BRIDGE_IN**: `tx.source`를 startPoint 후보로 등록
2. **SWAP_OUT/BRIDGE_OUT**: `tx.target`를 endPoint 후보로 등록
3. **null**: source/target이 startPoint/endPoint가 **아니면** intermediate로 분류
4. Intermediate 계정들은 모두 `VIRTUAL_{groupId}` 노드로 redirect

### groupId Format

백엔드가 생성하는 `groupId` 형식:

```kotlin
// DEX Swap
groupId = "dex-${txHash}"
// 예: "dex-0x1234567890abcdef..."

// Bridge
groupId = "bridge-${txHash}"
// 예: "bridge-0xabcdef1234567890..."

// Transfer (그룹핑 없음)
groupId = "transfer-${txHash}-${index}"
// 예: "transfer-0x9876543210fedcba...-0"
```

### Why groupType is Needed?

**Purpose**: 그룹의 **유형**을 구분하여 프론트엔드에서 다른 스타일/아이콘을 적용합니다.

- `"dexSwap"` → Virtual Node를 Teal 색상 + Swap 아이콘으로 표시
- `"bridge"` → Virtual Node를 Purple 색상 + 네트워크 아이콘으로 표시
- `"transfer"` → 일반 트랜잭션 (그룹핑 없음)

**Backend Usage**: `groupType`으로 그룹을 필터링
```kotlin
// DEX Swap 그룹만 처리
val dexGroups = transactions.filter { it._traceMetadata?.groupType == "dexSwap" }

// Bridge 그룹만 처리
val bridgeGroups = transactions.filter { it._traceMetadata?.groupType == "bridge" }
```

### groupType Values

| Value | Description | Frontend Type | Visual Style |
|-------|-------------|---------------|--------------|
| `"dexSwap"` | DEX Swap 그룹 | `'dexSwap'` | 🔵 Teal + Swap icon |
| `"bridge"` | Bridge 그룹 | `'bridge'` | 🟣 Purple + Network icon |
| `"transfer"` | 일반 전송 (그룹 없음) | `'tx'` | ⚪ Default |

### Why sequenceNumber is Needed?

**Purpose**: 전체 AutoTrace 실행 과정에서 트랜잭션의 **순서**를 표시합니다.

**Use Case**:
1. **Debugging**: 자금 흐름의 시간 순서 파악
2. **UI Display**: Edge 위에 `[1]`, `[2]`, `[3]` 형태로 순서 표시
3. **Analysis**: 패턴 분석 시 순서 정보 활용

**Example**:
```json
[
  { "sequenceNumber": 1, "source": "A", "target": "B" },  // [1] A → B
  { "sequenceNumber": 2, "source": "B", "target": "C" },  // [2] B → C
  { "sequenceNumber": 3, "source": "C", "target": "D" }   // [3] C → D
]
```

**Frontend Display**: Edge 중간에 작은 라벨로 `[1]`, `[2]`, `[3]` 표시
- Bridge edge: 네트워크 아이콘 오른쪽에 표시
- 일반 edge: Edge 중앙에 표시

### Why groupSequence is Needed?

**Purpose**: **그룹 내**에서 트랜잭션의 순서를 명시합니다 (sequenceNumber와 다름).

**Difference**:
- `sequenceNumber`: 전체 AutoTrace에서의 순서 (1, 2, 3, ... 100)
- `groupSequence`: 특정 그룹 내에서의 순서 (1, 2, 3, 4)

**Use Case**:
- 백엔드에서 그룹 내 트랜잭션을 정렬할 때 사용
- 프론트엔드에서는 주로 `sequenceNumber` 사용 (전체 흐름 파악)

**Example**:
```json
{
  "groupId": "dex-tx1",
  "sequenceNumber": 10,    // 전체 AutoTrace에서 10번째
  "groupSequence": 1       // 이 DEX 그룹에서 1번째
}
```

**Current Usage**: 백엔드 내부 정렬용, 프론트엔드에서는 선택적 사용

## Summary: _traceMetadata Fields

| Field | Purpose | Who Uses | Required |
|-------|---------|----------|----------|
| `movementType` | startPoint/endPoint 파악, Intermediate 구분 | Frontend (필수) | ✅ Yes |
| `groupId` | 동일 그룹 트랜잭션 묶기 | Both | ✅ Yes |
| `groupType` | 그룹 유형 (DEX/Bridge/Transfer) | Both | ✅ Yes |
| `groupSequence` | 그룹 내 순서 | Backend (선택) | ⚪ Optional |
| `sequenceNumber` | 전체 trace 순서 | Frontend (선택) | ⚪ Optional |
| `traceId` | Trace 식별자 | Backend | ✅ Yes |

**Key Takeaway**:
- **movementType**, **groupId**, **groupType**은 필수 → 없으면 그룹핑 불가
- **sequenceNumber**는 선택 → 없어도 동작하지만 UI에 순서 표시 안 됨
- **groupSequence**는 백엔드 내부용 → 프론트엔드는 거의 사용 안 함

## DEX Swap Grouping Example

### Backend Response

```json
[
  {
    "entityId": "https://clairx.ai/BlockchainTransferAction/.solana/tx1/0/0",
    "hash": "tx1",
    "source": "UserWallet",
    "target": "TokenAccount1",
    "asset": { "symbol": "SOL", "amount": "1.0" },
    "_traceMetadata": {
      "movementType": "SWAP_IN",
      "groupId": "dex-tx1",
      "groupType": "dexSwap",
      "groupSequence": 1,
      "sequenceNumber": 10
    }
  },
  {
    "entityId": "https://clairx.ai/BlockchainTransferAction/.solana/tx1/1/0",
    "hash": "tx1",
    "source": "TokenAccount1",
    "target": "DexPool",
    "asset": { "symbol": "SOL", "amount": "1.0" },
    "_traceMetadata": {
      "movementType": null,
      "groupId": "dex-tx1",
      "groupType": "dexSwap",
      "groupSequence": 2
    }
  },
  {
    "entityId": "https://clairx.ai/BlockchainTransferAction/.solana/tx1/2/0",
    "hash": "tx1",
    "source": "DexPool",
    "target": "TokenAccount2",
    "asset": { "symbol": "USDC", "amount": "150.0" },
    "_traceMetadata": {
      "movementType": null,
      "groupId": "dex-tx1",
      "groupType": "dexSwap",
      "groupSequence": 3
    }
  },
  {
    "entityId": "https://clairx.ai/BlockchainTransferAction/.solana/tx1/3/0",
    "hash": "tx1",
    "source": "TokenAccount2",
    "target": "UserWallet",
    "asset": { "symbol": "USDC", "amount": "150.0" },
    "_traceMetadata": {
      "movementType": "SWAP_OUT",
      "groupId": "dex-tx1",
      "groupType": "dexSwap",
      "groupSequence": 4,
      "sequenceNumber": 11
    }
  }
]
```

### Frontend Processing Flow

```mermaid
graph LR
    A[UserWallet] -->|SWAP_IN| B[TokenAccount1]
    B -->|Intermediate| C[DexPool]
    C -->|Intermediate| D[TokenAccount2]
    D -->|SWAP_OUT| E[UserWallet]

    style B fill:#ff6b6b
    style C fill:#ff6b6b
    style D fill:#ff6b6b
```

**숨겨지는 계정 (Intermediate)**:
- `TokenAccount1` (SWAP_IN의 target, not endPoint)
- `DexPool` (movementType=null)
- `TokenAccount2` (SWAP_OUT의 source, not startPoint)

**최종 표시**:
```mermaid
graph LR
    A[UserWallet] -->|SWAP_IN| V[Virtual_dex-tx1]
    V -->|SWAP_OUT| E[UserWallet]

    style V fill:#4ecdc4
```

## Bridge Grouping Example

### Backend Response

```json
[
  {
    "entityId": "https://clairx.ai/BlockchainTransferAction/.ethereum/tx2/0/0",
    "hash": "tx2",
    "source": "UserWalletETH",
    "target": "BridgeContractETH",
    "network": "ethereum",
    "_traceMetadata": {
      "movementType": "BRIDGE_IN",
      "groupId": "bridge-tx2",
      "groupType": "bridge",
      "groupSequence": 1,
      "sequenceNumber": 20
    }
  },
  {
    "entityId": "https://clairx.ai/BlockchainTransferAction/.polygon/tx3/0/0",
    "hash": "tx3",
    "source": "BridgeContractPolygon",
    "target": "UserWalletPolygon",
    "network": "polygon",
    "_traceMetadata": {
      "movementType": "BRIDGE_OUT",
      "groupId": "bridge-tx2",
      "groupType": "bridge",
      "groupSequence": 2,
      "sequenceNumber": 21
    }
  }
]
```

### Frontend Processing Flow

```mermaid
graph LR
    A[UserWalletETH<br/>Ethereum] -->|BRIDGE_IN| B[BridgeContractETH]
    B -.Cross-chain.-> C[BridgeContractPolygon]
    C -->|BRIDGE_OUT| D[UserWalletPolygon<br/>Polygon]

    style B fill:#ff6b6b
    style C fill:#ff6b6b
```

**숨겨지는 계정 (Intermediate)**:
- `BridgeContractETH` (BRIDGE_IN의 target)
- `BridgeContractPolygon` (BRIDGE_OUT의 source)

**최종 표시**:
```mermaid
graph LR
    A[UserWalletETH<br/>Ethereum] -->|BRIDGE_IN| V[Virtual_bridge-tx2]
    V -->|BRIDGE_OUT| D[UserWalletPolygon<br/>Polygon]

    style V fill:#9b59b6
```

**Edge 표시**: Bridge edge 중간에 도착 체인 아이콘 표시 (e.g., Polygon 로고)

## Frontend Processing Logic

### 1. Global Token→Owner Mapping (Solana)

Solana 전용: Token Account를 Owner Address로 변환

```typescript
// Step 1: 모든 트랜잭션에서 Token→Owner 매핑 수집
const globalTokenToOwnerMap = new Map<string, string>();

for (const tx of transactions) {
  const cluster = getSolanaCluster(tx.source);
  if (cluster?.isOwner === false) {
    // Token Account → Owner
    globalTokenToOwnerMap.set(tx.source, cluster.ownerAddress);
  }

  const targetCluster = getSolanaCluster(tx.target);
  if (targetCluster?.isOwner === false) {
    globalTokenToOwnerMap.set(tx.target, targetCluster.ownerAddress);
  }
}
```

### 2. DEX Swap Grouping

```typescript
// Step 2-1: groupId로 트랜잭션 그룹화
const dexGroups = new Map<string, Transaction[]>();

for (const tx of transactions) {
  const metadata = tx._traceMetadata;
  if (metadata?.groupType === 'dexSwap') {
    const groupId = metadata.groupId;
    if (!dexGroups.has(groupId)) {
      dexGroups.set(groupId, []);
    }
    dexGroups.get(groupId)?.push(tx);
  }
}

// Step 2-2: 각 그룹의 startPoint, endPoint 파악
for (const [groupId, groupTxs] of dexGroups.entries()) {
  const startPoints = new Set<string>();
  const endPoints = new Set<string>();

  for (const tx of groupTxs) {
    if (tx._traceMetadata?.movementType === 'SWAP_IN') {
      // SWAP_IN의 source = 실제 시작점
      const resolved = globalTokenToOwnerMap.get(tx.source) || tx.source;
      startPoints.add(resolved);
    }
    if (tx._traceMetadata?.movementType === 'SWAP_OUT') {
      // SWAP_OUT의 target = 실제 종료점
      const resolved = globalTokenToOwnerMap.get(tx.target) || tx.target;
      endPoints.add(resolved);
    }
  }

  // Step 2-3: Intermediate 계정 수집
  const intermediateAccounts = new Set<string>();

  for (const tx of groupTxs) {
    const metadata = tx._traceMetadata;

    if (metadata?.movementType === 'SWAP_IN') {
      // SWAP_IN의 target이 endPoint가 아니면 중간 계정
      const resolved = globalTokenToOwnerMap.get(tx.target) || tx.target;
      if (!endPoints.has(resolved)) {
        intermediateAccounts.add(tx.target);
      }
    } else if (metadata?.movementType === 'SWAP_OUT') {
      // SWAP_OUT의 source가 startPoint가 아니면 중간 계정
      const resolved = globalTokenToOwnerMap.get(tx.source) || tx.source;
      if (!startPoints.has(resolved)) {
        intermediateAccounts.add(tx.source);
      }
    } else if (!metadata?.movementType) {
      // movementType=null: 양쪽 모두 체크
      const resolvedSource = globalTokenToOwnerMap.get(tx.source) || tx.source;
      const resolvedTarget = globalTokenToOwnerMap.get(tx.target) || tx.target;

      if (!startPoints.has(resolvedSource)) {
        intermediateAccounts.add(tx.source);
      }
      if (!endPoints.has(resolvedTarget)) {
        intermediateAccounts.add(tx.target);
      }
    }
  }

  // Step 2-4: Virtual Node 생성 및 Redirect 설정
  const virtualNodeId = `VIRTUAL_${groupId}`;

  for (const intermediate of intermediateAccounts) {
    redirectMap.set(intermediate, virtualNodeId);
  }
}
```

### 3. Bridge Grouping

```typescript
// Step 3-1: groupId로 Bridge 트랜잭션 그룹화
const bridgeGroups = new Map<string, Transaction[]>();

for (const tx of transactions) {
  const metadata = tx._traceMetadata;
  if (metadata?.groupType === 'bridge') {
    const groupId = metadata.groupId;
    if (!bridgeGroups.has(groupId)) {
      bridgeGroups.set(groupId, []);
    }
    bridgeGroups.get(groupId)?.push(tx);
  }
}

// Step 3-2: 각 그룹의 startPoint, endPoint 파악
for (const [groupId, groupTxs] of bridgeGroups.entries()) {
  let startPoint = '';
  let endPoint = '';

  for (const tx of groupTxs) {
    if (tx._traceMetadata?.movementType === 'BRIDGE_IN') {
      // BRIDGE_IN의 source = 실제 시작점
      const resolved = globalTokenToOwnerMap.get(tx.source) || tx.source;
      startPoint = resolved;
    }
    if (tx._traceMetadata?.movementType === 'BRIDGE_OUT') {
      // BRIDGE_OUT의 target = 실제 종료점
      const resolved = globalTokenToOwnerMap.get(tx.target) || tx.target;
      endPoint = resolved;
    }
  }

  // Step 3-3: Intermediate 계정 수집
  const bridgeIntermediateAccounts = new Set<string>();

  for (const tx of groupTxs) {
    const metadata = tx._traceMetadata;

    if (metadata?.movementType === 'BRIDGE_IN') {
      // BRIDGE_IN의 target은 항상 중간 계정 (Bridge Contract)
      const resolved = globalTokenToOwnerMap.get(tx.target) || tx.target;
      if (resolved !== endPoint) {
        bridgeIntermediateAccounts.add(tx.target);
      }
    } else if (metadata?.movementType === 'BRIDGE_OUT') {
      // BRIDGE_OUT의 source는 항상 중간 계정 (Bridge Contract)
      const resolved = globalTokenToOwnerMap.get(tx.source) || tx.source;
      if (resolved !== startPoint) {
        bridgeIntermediateAccounts.add(tx.source);
      }
    } else if (!metadata?.movementType && metadata?.groupType === 'bridge') {
      // movementType=null: 양쪽 모두 체크
      const resolvedSource = globalTokenToOwnerMap.get(tx.source) || tx.source;
      const resolvedTarget = globalTokenToOwnerMap.get(tx.target) || tx.target;

      if (resolvedSource !== startPoint) {
        bridgeIntermediateAccounts.add(tx.source);
      }
      if (resolvedTarget !== endPoint) {
        bridgeIntermediateAccounts.add(tx.target);
      }
    }
  }

  // Step 3-4: Virtual Node 생성 및 Redirect 설정
  const virtualNodeId = `VIRTUAL_${groupId}`;

  for (const intermediate of bridgeIntermediateAccounts) {
    redirectMap.set(intermediate, virtualNodeId);
  }
}
```

### 4. Transaction Redirect Application

```typescript
// Step 4: 모든 트랜잭션에 redirect 적용
const redirectedTransactions = transactions.map(tx => {
  let source = tx.source;
  let target = tx.target;

  // Global Token→Owner 매핑 우선 적용
  source = globalTokenToOwnerMap.get(source) || source;
  target = globalTokenToOwnerMap.get(target) || target;

  // DEX/Bridge Intermediate→Virtual 매핑 적용 (groupId 매칭 필요)
  const metadata = tx._traceMetadata;
  if (metadata?.groupId) {
    const groupRedirectMap = groupRedirectMaps.get(metadata.groupId);
    if (groupRedirectMap) {
      source = groupRedirectMap.get(source) || source;
      target = groupRedirectMap.get(target) || target;
    }
  }

  return { ...tx, source, target };
});
```

## Frontend Data Structures

### Overview

프론트엔드는 백엔드 `_traceMetadata`를 기반으로 자체 데이터 구조를 생성하여 Virtual Node 렌더링과 Intermediate 계정 숨김 처리를 수행합니다.

### GroupInfo Interface

각 DEX/Bridge 그룹의 메타데이터를 담는 핵심 자료구조입니다.

```typescript
interface GroupInfo {
  // Virtual Node 정보
  virtualNode: {
    id: string;              // "VIRTUAL_{groupId}"
    name: string;            // "allbridge", "raydium" 등 (executedBy.name)
    type: 'dexSwap' | 'bridge';
    network?: string;        // Bridge의 경우 도착 네트워크 ("evm.1", "solana" 등)
  };

  // 화면에 표시될 노드 목록
  visibleMembers: string[];  // Account entity IDs

  // Intermediate → Virtual Node 매핑
  redirectMap: Map<string, string>;  // AccountId → VirtualNodeId

  // 그룹 식별자
  groupId: string;           // "dex-{txHash}" or "bridge-{txHash}"
}
```

**사용 예시**:
```typescript
const dexGroupInfo: GroupInfo = {
  virtualNode: {
    id: 'VIRTUAL_dex-0x1234...',
    name: 'raydium',
    type: 'dexSwap'
  },
  visibleMembers: [
    'https://clairx.ai/Account/.solana/UserWallet',  // SWAP_IN source
    'https://clairx.ai/Account/.solana/UserWallet'   // SWAP_OUT target (same)
  ],
  redirectMap: new Map([
    ['https://clairx.ai/Account/.solana/TokenAccount1', 'VIRTUAL_dex-0x1234...'],
    ['https://clairx.ai/Account/.solana/DexPool', 'VIRTUAL_dex-0x1234...'],
    ['https://clairx.ai/Account/.solana/TokenAccount2', 'VIRTUAL_dex-0x1234...']
  ]),
  groupId: 'dex-0x1234...'
};
```

### visibleMembers (화면 표시 노드 목록)

**Purpose**: 그룹 내에서 **실제 화면에 표시될 노드**의 목록입니다.

**결정 로직**:
1. **SWAP_IN/BRIDGE_IN**: `tx.source`를 visibleMembers에 추가 (시작점)
2. **SWAP_OUT/BRIDGE_OUT**: `tx.target`를 visibleMembers에 추가 (종료점)
3. **movementType=null**: 추가하지 않음 (중간 트랜잭션)

**DEX Swap 예시**:
```typescript
// 백엔드 트랜잭션
[
  { movementType: "SWAP_IN", source: "UserWallet", target: "TokenAccount1" },
  { movementType: null, source: "TokenAccount1", target: "DexPool" },
  { movementType: null, source: "DexPool", target: "TokenAccount2" },
  { movementType: "SWAP_OUT", source: "TokenAccount2", target: "UserWallet" }
]

// 프론트엔드 visibleMembers
visibleMembers = [
  "UserWallet",  // SWAP_IN의 source
  "UserWallet"   // SWAP_OUT의 target (중복이지만 Set으로 처리)
]

// 최종 화면
UserWallet → VIRTUAL_dex-tx1 → UserWallet
```

**Bridge 예시**:
```typescript
// 백엔드 트랜잭션
[
  { movementType: "BRIDGE_IN", source: "UserWalletETH", target: "BridgeContractETH" },
  { movementType: "BRIDGE_OUT", source: "BridgeContractPolygon", target: "UserWalletPolygon" }
]

// 프론트엔드 visibleMembers
visibleMembers = [
  "UserWalletETH",     // BRIDGE_IN의 source
  "UserWalletPolygon"  // BRIDGE_OUT의 target
]

// 최종 화면
UserWalletETH → VIRTUAL_bridge-tx2 → UserWalletPolygon
```

**Key Point**: visibleMembers는 Virtual Node의 **양 끝**에 연결될 실제 계정들입니다.

### redirectMap (Intermediate → Virtual Node 매핑)

**Purpose**: 중간 계정 ID를 Virtual Node ID로 매핑하여 트랜잭션의 source/target을 변환합니다.

**매핑 규칙**:
- **Intermediate 계정**: `redirectMap`에 추가 → Virtual Node로 redirect
- **Visible 계정**: `redirectMap`에 **없음** → 그대로 유지

**DEX Swap 매핑**:
```typescript
// Intermediate 계정 수집 로직
for (const tx of groupTxs) {
  if (tx._traceMetadata?.movementType === 'SWAP_IN') {
    // SWAP_IN의 target이 endPoint가 아니면 → Intermediate
    if (!endPoints.has(tx.target)) {
      redirectMap.set(tx.target, virtualNodeId);
    }
  } else if (tx._traceMetadata?.movementType === 'SWAP_OUT') {
    // SWAP_OUT의 source가 startPoint가 아니면 → Intermediate
    if (!startPoints.has(tx.source)) {
      redirectMap.set(tx.source, virtualNodeId);
    }
  } else if (!tx._traceMetadata?.movementType) {
    // movementType=null: 양쪽 모두 Intermediate
    if (!startPoints.has(tx.source)) {
      redirectMap.set(tx.source, virtualNodeId);
    }
    if (!endPoints.has(tx.target)) {
      redirectMap.set(tx.target, virtualNodeId);
    }
  }
}
```

**Bridge 매핑**:
```typescript
for (const tx of groupTxs) {
  if (tx._traceMetadata?.movementType === 'BRIDGE_IN') {
    // BRIDGE_IN의 target은 항상 Intermediate (Bridge Contract)
    if (tx.target !== endPoint) {
      redirectMap.set(tx.target, virtualNodeId);
    }
  } else if (tx._traceMetadata?.movementType === 'BRIDGE_OUT') {
    // BRIDGE_OUT의 source는 항상 Intermediate (Bridge Contract)
    if (tx.source !== startPoint) {
      redirectMap.set(tx.source, virtualNodeId);
    }
  }
}
```

**Redirect 적용 예시**:
```typescript
// 원본 트랜잭션
{ source: "TokenAccount1", target: "DexPool" }

// redirectMap 확인
const newSource = redirectMap.get("TokenAccount1") || "TokenAccount1";
// → "VIRTUAL_dex-tx1"

const newTarget = redirectMap.get("DexPool") || "DexPool";
// → "VIRTUAL_dex-tx1"

// 변환 결과
{ source: "VIRTUAL_dex-tx1", target: "VIRTUAL_dex-tx1" }
// ⚠️ Self-loop! → 최종 단계에서 필터링됨
```

### nodesToHide (숨겨질 노드 결정)

**Purpose**: 최종 렌더링에서 **제거할 노드**를 결정합니다.

**결정 로직**:
```typescript
// Step 1: 모든 Intermediate 계정을 nodesToHide에 추가
const nodesToHide = new Set<string>();

for (const [accountId, virtualNodeId] of redirectMap.entries()) {
  nodesToHide.add(accountId);  // Intermediate 계정 숨김
}

// Step 2: visibleMembers는 nodesToHide에서 제외 (이미 추가 안 됨)
// → visibleMembers는 redirectMap에 없기 때문에 자동으로 표시됨
```

**최종 노드 필터링**:
```typescript
// 모든 계정 중 nodesToHide에 없는 것만 렌더링
const finalNodes = accounts.filter(account => {
  return !nodesToHide.has(account.id);
});

// Virtual Node 추가
finalNodes.push(...virtualNodes);
```

**DEX Swap 예시**:
```typescript
// 원본 계정 목록
accounts = [
  "UserWallet",       // SWAP_IN source, SWAP_OUT target
  "TokenAccount1",    // SWAP_IN target → Intermediate
  "DexPool",          // movementType=null → Intermediate
  "TokenAccount2"     // SWAP_OUT source → Intermediate
]

// redirectMap (Intermediate → Virtual)
redirectMap = {
  "TokenAccount1" → "VIRTUAL_dex-tx1",
  "DexPool" → "VIRTUAL_dex-tx1",
  "TokenAccount2" → "VIRTUAL_dex-tx1"
}

// nodesToHide
nodesToHide = ["TokenAccount1", "DexPool", "TokenAccount2"]

// 최종 노드
finalNodes = [
  "UserWallet",              // ✅ 표시
  "VIRTUAL_dex-tx1"          // ✅ Virtual Node 추가
]
```

### SWAP_INTERMEDIATE Recognition

**Issue**: `movementType: "SWAP_INTERMEDIATE"`를 가진 트랜잭션이 Intermediate로 인식되지 않음.

**Root Cause**:
```typescript
// ❌ 기존 로직 (movementType=null만 체크)
const isIntermediate =
  !metadata?.movementType && metadata?.groupType === 'dexSwap';
```

**Fix Applied**:
```typescript
// ✅ 수정 로직 (SWAP_INTERMEDIATE 포함)
const isIntermediate =
  (!metadata?.movementType || metadata?.movementType === 'SWAP_INTERMEDIATE') &&
  metadata?.groupType === 'dexSwap';
```

**Reason**: 백엔드가 명시적으로 `"SWAP_INTERMEDIATE"`를 설정하는 경우가 있음 (null이 아님).

### Virtual Node Entity ID Matching

**Issue**: Virtual Node의 `data.entityId`가 edge의 source/target과 일치하지 않아 summary 정보가 표시되지 않음.

**Root Cause**:
```typescript
// ❌ 기존 코드 (createBridgeNode)
entityId: bridgeContractEntityId  // 짧은 Bridge Contract ID (20 chars)

// Edge는 full Virtual Node ID 사용 (145 chars)
edge.source = "VIRTUAL_bridge-0x1234...{145 chars}"
edge.target = "VIRTUAL_bridge-0x1234...{145 chars}"

// useAddressInfoNode.ts에서 edge 필터링
const nodeId = data.entityId;  // ← 짧은 ID (20 chars)
const filteredEdges = edges.filter(edge =>
  edge.target === nodeId  // ❌ 매칭 실패! (20 chars !== 145 chars)
);
```

**Fix Applied**:
```typescript
// ✅ 수정 코드 (createBridgeNode)
entityId: bridgeNodeId  // ⭐ Virtual Node ID와 동일하게 설정 (145 chars)

// 이제 edge 필터링이 정상 작동
edge.target === nodeId  // ✅ 매칭 성공! (145 chars === 145 chars)
```

**Impact**: Virtual Node의 `data.entityId`는 **edge matching용**이므로 `node.id`와 동일한 값을 가져야 합니다.

### Data Structure Relationship Diagram

```mermaid
graph TB
    subgraph Backend Response
        BT[Transactions with _traceMetadata]
    end

    subgraph Frontend Processing
        BT --> GMF[Global Token→Owner Mapping]
        GMF --> DG[DEX Grouping]
        GMF --> BG[Bridge Grouping]

        DG --> GI1[GroupInfo - DEX]
        BG --> GI2[GroupInfo - Bridge]
    end

    subgraph GroupInfo Structure
        GI1 --> VN1[virtualNode]
        GI1 --> VM1[visibleMembers]
        GI1 --> RM1[redirectMap]

        GI2 --> VN2[virtualNode]
        GI2 --> VM2[visibleMembers]
        GI2 --> RM2[redirectMap]
    end

    subgraph Final Rendering
        VM1 --> FN[Final Nodes]
        VM2 --> FN
        VN1 --> FN
        VN2 --> FN

        RM1 --> NH[nodesToHide]
        RM2 --> NH

        FN --> RF[ReactFlow Graph]
        NH --> RF
    end

    style GI1 fill:#4ecdc4
    style GI2 fill:#9b59b6
    style FN fill:#2ecc71
```

## Data Flow Diagram

### Complete Processing Pipeline

```mermaid
sequenceDiagram
    participant BE as Backend<br/>(AutoTrace)
    participant FE as Frontend
    participant Graph as ReactFlow<br/>Graph

    BE->>FE: Transactions with _traceMetadata

    Note over FE: Step 1: Global Token→Owner Mapping
    FE->>FE: Collect Solana Token→Owner pairs

    Note over FE: Step 2: DEX Swap Grouping
    FE->>FE: Group by groupId (dexSwap)
    FE->>FE: Find startPoints, endPoints
    FE->>FE: Collect intermediate accounts
    FE->>FE: Create Virtual_dex-{txHash} nodes
    FE->>FE: Build GroupInfo (virtualNode, visibleMembers, redirectMap)

    Note over FE: Step 3: Bridge Grouping
    FE->>FE: Group by groupId (bridge)
    FE->>FE: Find startPoint, endPoint
    FE->>FE: Collect intermediate accounts
    FE->>FE: Create Virtual_bridge-{txHash} nodes
    FE->>FE: Build GroupInfo (virtualNode, visibleMembers, redirectMap)

    Note over FE: Step 4: Transaction Redirect
    FE->>FE: Apply Token→Owner mapping
    FE->>FE: Apply redirectMap (Intermediate→Virtual)
    FE->>FE: Build nodesToHide from redirectMap

    Note over FE: Step 5: Final Filtering
    FE->>FE: Filter out nodesToHide
    FE->>FE: Add Virtual Nodes

    FE->>Graph: Render simplified graph
    Graph-->>FE: User sees clean flow
```

## Virtual Node Rendering

### Node Creation

```typescript
interface VirtualNode {
  id: string;                  // "VIRTUAL_dex-{txHash}" or "VIRTUAL_bridge-{txHash}"
  type: 'dexSwap' | 'bridge'; // Frontend edge type
  data: {
    groupId: string;
    groupType: string;
    transactionCount: number;  // 숨겨진 트랜잭션 개수
    totalValue: number;        // 총 금액
  };
}
```

### Visual Representation

**DEX Swap Virtual Node**:
- Background color: Teal (#4ecdc4)
- Icon: Swap icon
- Label: "DEX Swap"

**Bridge Virtual Node**:
- Background color: Purple (#9b59b6)
- Icon: Network logo (도착 체인)
- Label: "Bridge"

## Sequence Number Display

### Edge Labels

```typescript
// Edge에 순서 번호 표시
interface EdgeLabel {
  sequenceNumber: number;  // _traceMetadata.sequenceNumber
  position: 'center';      // Edge 중간
  style: {
    fontSize: 10,
    fill: '#888',
    background: 'white/90'
  };
}
```

**표시 위치**:
- **Bridge Edge**: 네트워크 아이콘 오른쪽에 `[n]` 표시
- **일반 Edge**: 중앙에 `[n]` 표시

## Design Decisions

### Decision 1: Two-Phase Redirect System

**Context**: Solana Token Account와 DEX/Bridge 중간 계정을 모두 숨겨야 함

**Decision**:
1. Global Token→Owner 매핑 (모든 트랜잭션)
2. Group-specific Intermediate→Virtual 매핑 (groupId 매칭)

**Rationale**:
- ✅ Token Account와 Intermediate 계정을 독립적으로 처리
- ✅ DEX/Bridge 간 간섭 방지 (groupId로 격리)
- ✅ 확장 가능 (새로운 그룹 유형 추가 용이)

**Alternatives Considered**:
- Single-phase redirect: Token과 Intermediate를 한 번에 처리
  - ❌ DEX와 Bridge에서 동일한 Token Account를 다르게 처리해야 할 경우 충돌

**Consequences**:
- Positive: 명확한 책임 분리, 디버깅 용이
- Negative: 약간의 성능 오버헤드 (2번 순회)

### Decision 2: Backend-Driven Grouping

**Context**: DEX/Bridge 패턴 감지를 프론트엔드와 백엔드 중 어디서 할 것인가?

**Decision**: 백엔드에서 `_traceMetadata`로 그룹핑 정보 제공

**Rationale**:
- ✅ 프론트엔드 로직 단순화 (패턴 감지 불필요)
- ✅ 일관성: 모든 클라이언트가 동일한 그룹핑 결과
- ✅ 성능: 백엔드에서 한 번만 계산

**Alternatives Considered**:
- Frontend pattern detection: 프론트엔드에서 트랜잭션 패턴 분석
  - ❌ 복잡한 로직, 클라이언트마다 결과 불일치 가능

**Consequences**:
- Positive: 프론트엔드 유지보수 용이, 백엔드 로직 재사용
- Negative: 백엔드 변경 시 프론트엔드도 영향받을 수 있음

## Known Issues & Limitations

### Issue 1: Nested Grouping 미지원

**Impact**: DEX Swap 내에서 또 다른 Bridge가 발생하는 경우 처리 불가

**Workaround**: 현재는 단일 레벨 그룹핑만 지원

**Roadmap**: 중첩 그룹핑 필요 시 `parentGroupId` 필드 추가 예정

### Issue 2: Cross-Group Intermediate 충돌

**Impact**: 하나의 계정이 여러 그룹의 intermediate로 분류되는 경우

**Workaround**: groupId 매칭으로 격리하여 충돌 방지

**Status**: 현재 해결됨 (Two-Phase Redirect System)

## Related Documentation

### Prerequisites
- 📖 [Entity ID System](../domain/entity-id-system.md) - Entity ID 형식 이해
- 📖 [Naming Convention](../domain/naming-convention.md) - Transaction vs Action 용어

### Related Systems
- 📖 [AutoTrace Guide](../investigation/autotrace/autotrace.md) - 백엔드 AutoTrace 시스템
- 📖 [Frontend Architecture](../frontend/frontend.md) - 프론트엔드 아키텍처

### Implementation Guides
- 📖 [Frontend Provider](../frontend/web/trace-map-v2.md) - TraceMapProvider 구현

### Source Code
- 📖 [Backend - FundProcessor](../../apps/batch/src/main/kotlin/io/lambda256/clair/batch/autotrace/processor/FundProcessor.kt) - `_traceMetadata` 생성 로직
- 📖 [Frontend - Provider](../../../lambda-clair-fe/apps/web/components/trace-map-v2/provider.tsx) - 그룹핑 처리 로직

## Glossary

| Term | Definition |
|------|------------|
| movementType | 트랜잭션의 역할 유형 (SWAP_IN, SWAP_OUT, BRIDGE_IN, BRIDGE_OUT 등) |
| groupId | 동일한 그룹에 속한 트랜잭션들을 묶는 식별자 (예: `dex-{txHash}`) |
| groupType | 그룹 유형 (dexSwap, bridge, transfer) |
| Intermediate Account | 그룹 내에서 숨겨지는 중간 계정 (Token Account, DEX Pool, Bridge Contract 등) |
| Virtual Node | 중간 계정들을 대체하는 가상 노드 (UI에만 존재) |
| Token→Owner Mapping | Solana Token Account를 Owner Address로 변환하는 매핑 |
| Two-Phase Redirect | Global Token→Owner 매핑 + Group-specific Intermediate→Virtual 매핑 |

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-12-03 | Initial documentation - DEX Swap, Bridge grouping structure |
