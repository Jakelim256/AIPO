---
title: Tag Enrichment Architecture
akb_type: node
status: active
tags:
  - "type/architecture"
  - "domain/investigation"
---
# Tag Enrichment Architecture

## TL;DR

UnifiedTagEnrichmentService를 중심으로 한 통합 태그 처리 아키텍처입니다.

- **단일 진실 공급원**: 모든 API가 UnifiedTagEnrichmentService 사용
- **확장 로직**: CustomTagExpander가 1개 태그 → 여러 개로 확장
- **중복 제거**: Risk 태그 제외, name+type+provider 기준 중복 제거

## 설계 원칙

### Single Source of Truth
**모든 API가 하나의 서비스를 사용**합니다:
- AutoTrace API
- Search API
- Graph API
- Session API

이전에는 SearchTagExtension과 UnifiedTagEnrichmentService가 분리되어 있었으나, 통합하여 일관성을 확보했습니다.

## UnifiedTagEnrichmentService

### 역할
1. **CustomTag 조회**: PostgreSQL에서 태그 조회
2. **Tag Expansion**: CustomTagExpander를 통한 태그 확장
3. **Deduplication**: 중복 제거 (risk 태그 예외)
4. **Lambda Tag 변환**: 내부 형식 → 응답 형식 변환

### 핵심 메서드

#### 공통 로직

**expandAndDeduplicateTags()**
```kotlin
fun expandAndDeduplicateTags(customTags: List<CustomTag>): List<Map<String, Any>> {
    val expandedTags = customTagExpander.expandCustomTags(customTags)

    // Type별 deduplication
    val riskTags = expandedTags.filter { it["type"] == "risk" }
    val otherTags = expandedTags
        .filter { it["type"] != "risk" }
        .distinctBy { "${it["name"]}_${it["type"]}_${it["provider"]}" }

    return riskTags + otherTags
}
```

**특징:**
- Risk 태그는 여러 개 허용 (Scam, Phishing 등 모두 표시)
- 기타 태그는 name+type+provider 기준으로 중복 제거
- 첫 번째 태그만 유지

**convertToLambdaTags()**
```kotlin
fun convertToLambdaTags(tags: List<Map<String, Any>>): List<Map<String, Any>> {
    return tags.map { tag ->
        mapOf(
            "name" to tag["name"]!!,
            "type" to tag["type"]!!,
            "category" to (tag["category"] ?: ""),
            "description" to (tag["description"] ?: ""),
            "provider" to tag["provider"]!!,
            "score" to (tag["score"] ?: 0.0)
        )
    }
}
```

**특징:**
- 일관된 응답 형식 보장
- 누락된 필드는 기본값 사용

#### API별 Enrichment 메서드

**AutoTrace API: enrichNodes()**
```kotlin
suspend fun enrichNodes(
    nodes: List<Map<String, Any>>,
    sessionId: String
): List<Map<String, Any>> {
    // 1. 모든 주소 추출 (account, from, to)
    val addresses = extractAddresses(nodes)

    // 2. CustomTag 조회 (캐시 사용)
    val customTags = customTagRepository.findAllByTargetIds(addresses)

    // 3. 주소별 태그 그룹핑
    val tagsByAddress = customTags.groupBy { it.targetId }

    // 4. 각 노드에 태그 추가
    return nodes.map { node ->
        val address = extractNodeAddress(node)
        val tags = tagsByAddress[address]?.let {
            convertToLambdaTags(expandAndDeduplicateTags(it))
        } ?: emptyList()

        node + ("tags" to tags)
    }
}
```

**Search API: enrichAccounts() / enrichTransactions()**
```kotlin
suspend fun enrichAccounts(
    accounts: List<Map<String, Any>>
): List<Map<String, Any>> {
    val addresses = accounts.mapNotNull { it["address"] as? String }
    val customTags = customTagRepository.findAllByTargetIds(addresses.toSet())
    val tagsByAddress = customTags.groupBy { it.targetId }

    return accounts.map { account ->
        val address = account["address"] as? String
        val tags = address?.let { tagsByAddress[it] }
            ?.let { convertToLambdaTags(expandAndDeduplicateTags(it)) }
            ?: emptyList()

        account + ("tags" to tags)
    }
}
```

**Graph API: enrichNodes()**
```kotlin
suspend fun enrichNodes(
    nodes: List<GraphNode>
): List<GraphNode> {
    // GraphNode는 data class이므로 copy() 사용
    val addresses = nodes.mapNotNull { extractGraphNodeAddress(it) }
    val customTags = customTagRepository.findAllByTargetIds(addresses.toSet())
    val tagsByAddress = customTags.groupBy { it.targetId }

    return nodes.map { node ->
        val address = extractGraphNodeAddress(node)
        val tags = address?.let { tagsByAddress[it] }
            ?.let { convertToLambdaTags(expandAndDeduplicateTags(it)) }
            ?: emptyList()

        node.copy(tags = tags)
    }
}
```

**Session API: enrichNodes()**
```kotlin
suspend fun enrichNodes(
    nodes: List<Map<String, Any>>,
    sessionId: String
): List<Map<String, Any>> {
    // Session별 캐싱 적용
    val cacheKey = "session:$sessionId:tags"

    return cachedEnrichNodes(cacheKey, nodes)
}
```

## CustomTagExpander

### 역할
하나의 CustomTag를 여러 개의 태그로 확장합니다.

### Expansion Rules

#### 1. Name Tag (nametag)
CEX, DEX, BRIDGE, MIXER 카테고리만:

```kotlin
if (customTag.category in listOf("CEX", "DEX", "BRIDGE", "MIXER")) {
    tags.add(
        mapOf(
            "name" to customTag.name,  // "Binance"
            "type" to "nametag",
            "category" to customTag.category,  // "CEX"
            "description" to (customTag.description ?: ""),
            "provider" to customTag.provider,
            "score" to 0.0
        )
    )
}
```

#### 2. Category Tag (categorytag)
Function category로 변환:

```kotlin
when (customTag.category) {
    "CEX", "DEX", "BRIDGE", "ROUTER", "DEFI", "HIGH_FREQUENCY", "MIXER" -> {
        tags.add(
            mapOf(
                "name" to customTag.category,  // "CEX"
                "type" to "categorytag",
                "category" to "function",
                "description" to getCategoryDescription(customTag.category),
                "provider" to customTag.provider,
                "score" to 0.0
            )
        )
    }
}
```

#### 3. Risk Tag
Chainabuse provider의 RISK 카테고리:

```kotlin
when (customTag.category) {
    "RISK" -> {
        tags.add(
            mapOf(
                "name" to customTag.name,  // "Scam", "Phishing"
                "type" to "risk",
                "category" to "function",
                "description" to customTag.description,
                "provider" to customTag.provider,
                "score" to 0.0
            )
        )
    }
}
```

#### 4. Account Type Tag
EOA/CA 구분:

```kotlin
if (customTag.name == "EOA" || customTag.name == "CA") {
    tags.add(
        mapOf(
            "name" to customTag.name,
            "type" to "accounttag",
            "category" to "attribute",
            "description" to "Account Type",
            "provider" to customTag.provider,
            "score" to 0.0
        )
    )
}
```

### Expansion 예시

**Input:**
```kotlin
CustomTag(
    name = "Binance",
    category = "CEX",
    provider = "lambda",
    description = "Binance Exchange"
)
```

**Output:**
```kotlin
[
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
```

## Deduplication Logic

### Risk 태그 예외 처리
```kotlin
val riskTags = expandedTags.filter { it["type"] == "risk" }
val otherTags = expandedTags
    .filter { it["type"] != "risk" }
    .distinctBy { "${it["name"]}_${it["type"]}_${it["provider"]}" }

return riskTags + otherTags
```

**이유:**
- Risk 태그는 여러 개 표시 필요 (Scam, Phishing, Hack 등)
- 기타 태그는 중복 방지 (동일 주소에 같은 태그 여러 번 표시 X)

### Deduplication Key
```
{name}_{type}_{provider}
```

**예시:**
- `Binance_nametag_lambda`: 유지
- `Binance_nametag_lambda`: 중복 제거
- `Binance_nametag_chainabuse`: 유지 (provider 다름)

## 통합 전/후 비교

### 이전 (분리된 구조)
```
Search API → SearchTagExtension
AutoTrace API → UnifiedTagEnrichmentService
Graph API → UnifiedTagEnrichmentService
```

**문제점:**
- 코드 중복
- 일관성 부족
- 유지보수 어려움

### 현재 (통합 구조)
```
All APIs → UnifiedTagEnrichmentService
```

**장점:**
- 단일 진실 공급원
- 일관된 태그 처리
- 유지보수 용이

## 데이터 흐름

```
API Request
    ↓
Extract Addresses
    ↓
CustomTagRepository.findAllByTargetIds()
    ↓
CustomTagExpander.expandCustomTags()
    ↓
UnifiedTagEnrichmentService.expandAndDeduplicateTags()
    ↓
convertToLambdaTags()
    ↓
API Response (with tags)
```

## 코드 위치

**Service:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/service/UnifiedTagEnrichmentService.kt`

**Expander:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/api/tag/expander/CustomTagExpander.kt`

**Repository:**
- `apps/investigation/api/src/main/kotlin/io/lambda256/clair/investigation/api/repository/CustomTagRepository.kt`

## 참고 문서
- [Tag System README](./tag.md) - Tag System 개요
- [Enrichment Logic](./enrichment-logic.md) - CustomTagExpander 상세
- [Domain Naming Convention](../../domain/naming-convention.md) - EntityTag 정의
