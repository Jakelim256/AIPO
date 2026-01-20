---
title: Native SOL vs SPL Token 구별 가이드
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/blockchain"
triggers:
  - "Solana Native SOL과 SPL Token 구별할 때"
  - "ES에서 SOL 주소 타입 판별할 때"
  - "Token Account vs Owner Address 차이 알아볼 때"
related:
  - "../upbit-solana.md"
---

## TL;DR

- **Native SOL**: `sentAmount.asset.sameAs`가 `NativeToken/.solana`, accountAddress가 Owner Address
- **SPL Token**: `sentAmount.asset.sameAs`가 토큰 mint 주소, accountAddress가 Token Account (ATA)
- **핵심 차이**: Native SOL은 Owner lookup 불필요, SPL Token은 Token Account → Owner 매핑 필요
# Native SOL vs SPL Token 구별 가이드

## 개요

Solana 블록체인에서는 Native SOL과 SPL Token의 주소 체계가 다릅니다:
- **Native SOL**: Owner Address 직접 사용
- **SPL Token**: Token Account Address 사용 (Owner Address와 별개)

이 문서는 Elasticsearch에 저장된 Solana 데이터에서 두 가지를 구별하는 방법과 태그 시스템 통합 방안을 설명합니다.

## 1. 데이터 구조 비교

### Native SOL Transfer

```json
{
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "predicates": [
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/NativeToken/.solana"
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "SOL"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "J295PKdqTcpUsDbrpEdxpttM9DiDwwGi4hr1aovL1wVe"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "A9mTBrFPvR1hRDA2hWcLVdgiAkfHBfH4KGTx8fMDBY2z"
    }
  ]
}
```

**핵심 특징**:
- ✅ `sentAmount.asset.sameAs` = `https://clairx.ai/NativeToken/.solana`
- ✅ `sentAmount.asset.symbol` = `"SOL"`
- ✅ **sender/recipient.accountAddress는 Owner Address임** (Token Account 아님!)
- ✅ Owner lookup **불필요**

### SPL Token Transfer

```json
{
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "predicates": [
    {
      "name": "sentAmount.asset.sameAs",
      "value_uri": "https://clairx.ai/FungibleToken/.solana/6T8eD2RZCVAXoEf4ZJ7BfMyn3fNDqdPovXafVThkNsVd"
    },
    {
      "name": "sentAmount.asset.symbol",
      "value_keyword": "TRUMP"
    },
    {
      "name": "sender.accountAddress",
      "value_keyword": "FYMbASWohALirbvHqcrrXCfSQwPpTgLiRcW8tqDa42Zi"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "E2Nx8oUg6rqFy7DN32AqX8dH6cosQrtf8kE2ynenM1ZL"
    }
  ]
}
```

**핵심 특징**:
- ⚠️ `sentAmount.asset.sameAs` = `https://clairx.ai/FungibleToken/.solana/{mint_address}`
- ⚠️ `sentAmount.asset.symbol` = 토큰 심볼 (또는 빈 문자열)
- ⚠️ **sender/recipient.accountAddress는 Token Account Address임** (Owner Address 아님!)
- ⚠️ Owner lookup **필요**

## 2. 구별 로직

### 2.1. Elasticsearch Query Level

```python
# Native SOL 검색
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "sentAmount.asset.sameAs"}},
            {"term": {"predicates.value_uri": "https://clairx.ai/NativeToken/.solana"}}
          ]
        }
      }
    }
  }
}

# SPL Token 검색
{
  "query": {
    "nested": {
      "path": "predicates",
      "query": {
        "bool": {
          "must": [
            {"term": {"predicates.name": "sentAmount.asset.sameAs"}},
            {"wildcard": {"predicates.value_uri": "https://clairx.ai/FungibleToken/.solana/*"}}
          ]
        }
      }
    }
  }
}
```

### 2.2. Application Level (Kotlin)

```kotlin
// predicates에서 asset.sameAs URI 추출
fun isNativeSol(predicates: List<Predicate>): Boolean {
    val assetUri = predicates
        .firstOrNull { it.name == "sentAmount.asset.sameAs" }
        ?.valueUri
        ?: return false

    return assetUri.contains("/NativeToken/.solana")
}

fun isSplToken(predicates: List<Predicate>): Boolean {
    val assetUri = predicates
        .firstOrNull { it.name == "sentAmount.asset.sameAs" }
        ?.valueUri
        ?: return false

    return assetUri.contains("/FungibleToken/.solana/")
}
```

### 2.3. 간단한 구별 규칙

```
sentAmount.asset.sameAs에서:
  - "/NativeToken/.solana" 포함      → Native SOL  → Owner lookup 불필요
  - "/FungibleToken/.solana/" 포함   → SPL Token   → Owner lookup 필요
```

## 3. Upbit Hot Wallet 태그 예시

### 3.1. PostgreSQL custom_tags 테이블

```sql
-- Upbit hot wallet tags (Owner addresses)
INSERT INTO custom_tags (id, name, type, category, provider, target_id, network)
VALUES
  ('uuid-1', 'Upbit Hot Wallet 1', 'ACCOUNT', 'CEX', 'lambda',
   'CmSDvSHdckFBr7MPtLE8vumE6bbRuhiXjxuqNKHBN4qC', '.solana'),
  ('uuid-2', 'Upbit Hot Wallet 2', 'ACCOUNT', 'CEX', 'lambda',
   'ChPVJYpqkKkMACk4KiNWDQbcQNPRVuaE4ZJLP2gcXqLU', '.solana');
```

### 3.2. Tag Matching 시나리오

**Native SOL 전송**:
```
sender.accountAddress = "CmSDvSHdckFBr7MPtLE8vumE6bbRuhiXjxuqNKHBN4qC"
                         ↓
                   Owner Address
                         ↓
          custom_tags.target_id와 직접 매칭
                         ↓
              ✅ "Upbit Hot Wallet 1" 태그
```

**SPL Token 전송**:
```
sender.accountAddress = "ABC123TokenAccount456..."
                         ↓
                   Token Account
                         ↓
            SolanaOwnerService.getOwner()
                         ↓
        Owner = "CmSDvSHdckFBr7MPtLE8vumE6bbRuhiXjxuqNKHBN4qC"
                         ↓
          custom_tags.target_id와 매칭
                         ↓
              ✅ "Upbit Hot Wallet 1" 태그
```

## 4. 참고 자료

### 관련 파일
- ES 온톨로지: `es-solana-ontology-example.json`

### Solana 주소 체계
- **Owner Address**: 지갑 소유자 주소 (사용자가 직접 제어)
- **Token Account (ATA)**: 각 토큰별로 생성되는 계정 주소
  - 구조: `findProgramAddress([ownerPubkey, TOKEN_PROGRAM_ID, mintPubkey])`
  - 토큰마다 별도 ATA 존재
- **Mint Address**: SPL 토큰의 컨트랙트 주소

### Helius API
- RPC endpoint: `https://mainnet.helius-rpc.com/?api-key=4a6cfaee-cfc6-4ec2-a86e-2946512c54c2`
- Method: `getAccountInfo(tokenAccount, {encoding: "jsonParsed"})`
- Response: `result.value.data.parsed.info.owner` = Owner address

## 5. Known Issues

### Wrapped SOL
**문제**: Wrapped SOL (`So11111111111111111111111111111111111111112`)은 Native와 다름
**현황**:
- Native SOL: `NativeToken/.solana` + Owner Address
- Wrapped SOL: `FungibleToken/.solana/So...112` + Token Account → Owner lookup 필요

## 6. 슬랙 대화 요약

**Owen (데이터팀)**:
> "sol native 는 Sol1111111111111111111 이런 주소를가지고 wrapped 는 Sol111111111111112 이런 형태에요"

**Max (데이터팀)**:
> "클레어의 native sol은 Sol111111111111111 아닌 SOL로 넣고 있어요"
> "wrapped는 오웬이 얘기한 것 처럼 토큰 주소가 들어가요"

**결론**:
- Native SOL: 원본의 mint address (`So...111`)를 `"SOL"` 문자열로 변환 → ES에는 `NativeToken/.solana` URI
- Wrapped SOL: 토큰 주소 (`So...112`) 그대로 사용 → ES에는 `FungibleToken/.solana/So...112` URI
- **Native SOL은 이미 Owner Address를 사용하므로 Owner lookup 불필요**
