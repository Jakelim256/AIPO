---
title: Tag Enrichment Logic
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
---
# Tag Enrichment Logic

## TL;DR

CustomTagExpander의 상세한 확장 로직과 규칙을 설명합니다.

- **Nametag**: CEX, DEX, BRIDGE, MIXER 카테고리만 (프로토콜 이름)
- **Categorytag**: CEX, DEX, BRIDGE, ROUTER, DEFI, HIGH_FREQUENCY, MIXER (기능 분류)
- **Risk**: RISK 카테고리 (chainabuse provider, 여러 개 허용)

## CustomTagExpander 개요

하나의 `CustomTag`를 여러 개의 태그 Map으로 확장하는 컴포넌트입니다.

## 확장 규칙

### 1. Nametag (이름 태그)

**적용 대상:** CEX, DEX, BRIDGE, MIXER 카테고리

**예시:**
```kotlin
// Input
CustomTag(name = "Uniswap", category = "DEX", provider = "lambda")

// Output
{
    "name": "Uniswap",
    "type": "nametag",
    "category": "DEX",
    "description": "",
    "provider": "lambda",
    "score": 0.0
}
```

**용도:** 프로토콜 또는 서비스 이름 표시

### 2. Categorytag (카테고리 태그)

**적용 대상:** CEX, DEX, BRIDGE, ROUTER, DEFI, HIGH_FREQUENCY, MIXER

**예시:**
```kotlin
// Input
CustomTag(name = "Uniswap", category = "DEX", provider = "lambda")

// Output
{
    "name": "DEX",
    "type": "categorytag",
    "category": "function",
    "description": "Decentralized Exchange",
    "provider": "lambda",
    "score": 0.0
}
```

**용도:** 기능적 분류 표시

**Category 설명 매핑:**
```kotlin
private fun getCategoryDescription(category: String): String {
    return when (category) {
        "CEX" -> "Centralized Exchange"
        "DEX" -> "Decentralized Exchange"
        "BRIDGE" -> "Cross-chain Bridge"
        "ROUTER" -> "DEX Router"
        "DEFI" -> "DeFi Protocol"
        "MIXER" -> "Mixer"
        "HIGH_FREQUENCY" -> "High Frequency Account"
        else -> category
    }
}
```

### 3. Risk Tag (위험 태그)

**적용 대상:** RISK 카테고리 (chainabuse provider)

**예시:**
```kotlin
// Input
CustomTag(name = "Scam", category = "RISK", provider = "chainabuse", description = "Known scam address")

// Output
{
    "name": "Scam",
    "type": "risk",
    "category": "function",
    "description": "Known scam address",
    "provider": "chainabuse",
    "score": 0.0
}
```

**특징:**
- 여러 개의 risk 태그 허용 (중복 제거 예외)
- Scam, Phishing, Hack 등 모두 표시

### 4. Account Type Tag (계정 타입 태그)

**적용 대상:** EOA, CA

**예시:**
```kotlin
// Input
CustomTag(name = "EOA", category = "ACCOUNT_TYPE", provider = "lambda")

// Output
{
    "name": "EOA",
    "type": "accounttag",
    "category": "attribute",
    "description": "Account Type",
    "provider": "lambda",
    "score": 0.0
}
```

**용도:** EOA (Externally Owned Account) vs CA (Contract Account) 구분

## 확장 예시

### 예시 1: CEX 태그

**Input:**
```kotlin
CustomTag(
    name = "Binance",
    category = "CEX",
    provider = "lambda",
    description = "Binance Exchange Deposit"
)
```

**Output (2개 태그 생성):**
```kotlin
[
    {
        "name": "Binance",
        "type": "nametag",
        "category": "CEX",
        "description": "Binance Exchange Deposit",
        "provider": "lambda",
        "score": 0.0
    },
    {
        "name": "CEX",
        "type": "categorytag",
        "category": "function",
        "description": "Centralized Exchange",
        "provider": "lambda",
        "score": 0.0
    }
]
```

### 예시 2: Risk 태그

**Input:**
```kotlin
CustomTag(
    name = "Phishing",
    category = "RISK",
    provider = "chainabuse",
    description = "Reported phishing address"
)
```

**Output (1개 태그 생성):**
```kotlin
[
    {
        "name": "Phishing",
        "type": "risk",
        "category": "function",
        "description": "Reported phishing address",
        "provider": "chainabuse",
        "score": 0.0
    }
]
```

### 예시 3: HIGH_FREQUENCY 태그

**Input:**
```kotlin
CustomTag(
    name = "HIGH_FREQUENCY",
    category = "HIGH_FREQUENCY",
    provider = "lambda",
    description = "Auto-detected high frequency account"
)
```

**Output (1개 태그 생성 - nametag 제외):**
```kotlin
[
    {
        "name": "HIGH_FREQUENCY",
        "type": "categorytag",
        "category": "function",
        "description": "High Frequency Account",
        "provider": "lambda",
        "score": 0.0
    }
]
```

**참고:** HIGH_FREQUENCY는 nametag를 생성하지 않음 (CEX, DEX, BRIDGE, MIXER만 nametag 생성)

## 확장 + 중복 제거 플로우

```kotlin
fun expandCustomTags(customTags: List<CustomTag>): List<Map<String, Any>> {
    val expandedTags = mutableListOf<Map<String, Any>>()
    val seenTags = mutableSetOf<String>()

    customTags.forEach { customTag ->
        val tags = expandCustomTag(customTag)  // 1개 → 여러 개로 확장

        tags.forEach { tag ->
            val tagKey = "${tag["name"]}_${tag["type"]}_${tag["provider"]}"

            if (tagKey !in seenTags) {
                seenTags.add(tagKey)
                expandedTags.add(tag)
            }
        }
    }

    return expandedTags
}
```

**중복 제거 키:**
- `{name}_{type}_{provider}`
- 예: `Binance_nametag_lambda`

**중복 제거 예외:**
- Risk 태그는 UnifiedTagEnrichmentService에서 별도 처리

## 실제 사용 예시

### AutoTrace 결과
```json
{
  "nodes": [
    {
      "id": "https://clairx.ai/BlockchainAccount/evm.1/0xbinance...",
      "type": "account",
      "address": "0xbinance...",
      "tags": [
        {
          "name": "Binance",
          "type": "nametag",
          "category": "CEX",
          "description": "Binance Exchange",
          "provider": "lambda",
          "score": 0.0
        },
        {
          "name": "CEX",
          "type": "categorytag",
          "category": "function",
          "description": "Centralized Exchange",
          "provider": "lambda",
          "score": 0.0
        }
      ]
    }
  ]
}
```

### Search API 결과
```json
{
  "accounts": [
    {
      "address": "0xscam...",
      "tags": [
        {
          "name": "Scam",
          "type": "risk",
          "category": "function",
          "description": "Reported scam",
          "provider": "chainabuse",
          "score": 0.0
        },
        {
          "name": "Phishing",
          "type": "risk",
          "category": "function",
          "description": "Phishing attack",
          "provider": "chainabuse",
          "score": 0.0
        }
      ]
    }
  ]
}
```

**참고:** Risk 태그는 여러 개 표시됨

## 코드 위치

**Expander:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/expander/CustomTagExpander.kt`

**Service (중복 제거 포함):**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/service/UnifiedTagEnrichmentService.kt`

## 참고 문서
- [Tag System README](./tag.md) - Tag System 개요
- [Architecture](./architecture.md) - UnifiedTagEnrichmentService 아키텍처
- [Domain Naming Convention](../../domain/naming-convention.md) - Tag 관련 용어
