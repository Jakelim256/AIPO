---
title: 관리 대상 ES 인덱스 타입 정의
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/storage"
---
# 관리 대상 ES 인덱스 타입 정의

## TL;DR

IndexMetadataService에서 관리하는 인덱스 타입 정의입니다.

- **관리 대상**: 228개 중 140개 (61%) - 핵심 블록체인 인덱스
- **제외 대상**: histogram, top100, 메타데이터 인덱스
- **선정 기준**: Investigation API 직접 사용 + 날짜 기반 최적화 필요

## 문서 정보
- **작성일**: 2025-01-11
- **목적**: 메타데이터 시스템에서 관리할 인덱스 타입 명시
- **PRD 기준**: 총 228개 인덱스 중 **140개 관리 대상** (61%)

---

## 1. 개요

### 1.1 배경

**전체 ES 인덱스 분류:**
- **핵심 블록체인 인덱스**: 140개 (관리 대상 ✅)
- **히스토그램/통계 인덱스**: 88개 (관리 제외 ❌)

**관리 대상 선정 기준:**
1. Investigation API에서 직접 사용하는 인덱스
2. 날짜 기반 쿼리 최적화가 필요한 인덱스
3. 사용자 검색 기능과 직결된 인덱스

**관리 제외 대상:**
- Daily histogram 인덱스 (통계용)
- Top 100 인덱스 (분석용)
- 내부 메타데이터 인덱스 (entity_tag, native_token 등)

---

## 2. 관리 대상 인덱스 타입

### 2.1 Transfer Action (토큰 전송)

**패턴**: `{chain}_mainnet_blockchain_transfer_action*`

**특징:**
- 가장 많이 사용되는 인덱스 타입
- 날짜별 파티셔닝 (10~15일 단위)
- 높은 쿼리 빈도

**인덱스 개수:**
- Tron: 47개
- Ethereum: 44개
- **총 91개**

**예시:**
```
tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250701
ethereum_mainnet_blockchain_transfer_action_from20240101to20240115_20240101
```

**사용 사례:**
- 주소별 트랜잭션 검색
- 시간 범위 필터링
- AutoTrace 자금 추적

---

### 2.2 Trade Action (DEX 스왑)

**패턴**: `{chain}_mainnet_blockchain_trade_action*`

**특징:**
- DEX swap 트랜잭션 저장
- 날짜별 파티셔닝
- 중간 수준 쿼리 빈도

**인덱스 개수:**
- Tron: 1개
- Ethereum: 2개
- **총 3개**

**예시:**
```
tron_mainnet_blockchain_trade_action__20240101
ethereum_mainnet_blockchain_trade_action__20250127
```

**사용 사례:**
- DEX swap 패턴 감지
- AutoTrace swap handler

---

### 2.3 Bridge Action (브리지 전송)

**패턴**:
- `{chain}_mainnet_blockchain_bridge_deposit_action*`
- `{chain}_mainnet_blockchain_bridge_withdraw_action*`

**특징:**
- Cross-chain 브리지 트랜잭션
- 단일 인덱스 (파티셔닝 없음)
- 낮은 쿼리 빈도

**인덱스 개수:**
- Deposit: 2개 (Tron, Ethereum)
- Withdraw: 2개 (Tron, Ethereum)
- **총 4개**

**예시:**
```
tron_mainnet_blockchain_bridge_deposit_action__20240101
ethereum_mainnet_blockchain_bridge_withdraw_action__20240101
```

**사용 사례:**
- Cross-chain 자금 추적
- Bridge 패턴 감지

---

### 2.4 Protocol Deployment (컨트랙트 배포)

**패턴**: `{chain}_mainnet_blockchain_protocol_deployment`

**특징:**
- 스마트 컨트랙트 배포 기록
- 단일 인덱스
- 매우 낮은 쿼리 빈도

**인덱스 개수:**
- Tron: 1개
- Ethereum: 1개
- **총 2개**

**예시:**
```
tron_mainnet_blockchain_protocol_deployment
ethereum_mainnet_blockchain_protocol_deployment
```

**사용 사례:**
- 컨트랙트 배포 이력 조회
- 프로토콜 분석

---

### 2.5 Blockchain Account (계정 정보)

**패턴**: `{chain}_mainnet_blockchain_account`

**특징:**
- 계정 기본 정보 저장
- 단일 인덱스
- 중간 수준 쿼리 빈도

**인덱스 개수:**
- Bitcoin: 1개
- Tron: 1개
- Ethereum: 1개
- **총 3개**

**예시:**
```
bitcoin_mainnet_blockchain_account
tron_mainnet_blockchain_account
ethereum_mainnet_blockchain_account
```

**사용 사례:**
- 계정 검색
- 계정 메타데이터 조회

---

### 2.6 Fungible Token (토큰 정보)

**패턴**: `{chain}_mainnet_fungible_token`

**특징:**
- ERC-20, TRC-20 토큰 메타데이터
- 단일 인덱스
- 낮은 쿼리 빈도

**인덱스 개수:**
- Tron: 1개
- Ethereum: 1개
- **총 2개**

**예시:**
```
tron_mainnet_fungible_token
ethereum_mainnet_fungible_token
```

**사용 사례:**
- 토큰 정보 조회
- 토큰 심볼/이름 검색

---

### 2.7 Bitcoin UTXO 인덱스

Bitcoin 전용 UTXO 기반 인덱스 타입

#### 2.7.1 UTXO Move Action

**패턴**: `bitcoin_mainnet_utxo_move_action*`

**특징:**
- 트랜잭션 레벨 UTXO 이동 집계
- 날짜별 파티셔닝
- 높은 쿼리 빈도

**인덱스 개수:** 4개

**예시:**
```
bitcoin_mainnet_utxo_move_action__20250201
bitcoin_mainnet_utxo_move_action__20240101
```

---

#### 2.7.2 Account Asset Movement

**패턴**: `bitcoin_mainnet_account_asset_movement*`

**특징:**
- 계정별 자산 이동 기록
- 날짜별 파티셔닝 (월 단위)
- 매우 높은 쿼리 빈도

**인덱스 개수:** 16개

**예시:**
```
bitcoin_mainnet_account_asset_movement__20250201
bitcoin_mainnet_account_asset_movement__20240101
```

---

#### 2.7.3 Spent UTXO Record

**패턴**: `bitcoin_mainnet_spent_utxo_record*`

**특징:**
- 소비된 UTXO 상세 기록
- 날짜별 파티셔닝 (월 단위)
- 중간 수준 쿼리 빈도

**인덱스 개수:** 14개

**예시:**
```
bitcoin_mainnet_spent_utxo_record__20250201
bitcoin_mainnet_spent_utxo_record__20240101
```

---

#### 2.7.4 UTXO Record

**패턴**: `bitcoin_mainnet_utxo_record*`

**특징:**
- 생성된 UTXO 상세 기록
- 날짜별 파티셔닝 (월 단위)
- 낮은 쿼리 빈도

**인덱스 개수:** 5개

**예시:**
```
bitcoin_mainnet_utxo_record__20250201
bitcoin_mainnet_utxo_record__20240101
```

---

## 3. 관리 제외 인덱스 (88개)

### 3.1 Daily Histogram 인덱스

**용도:** 일별 통계 데이터 (분석용)

**패턴:**
- `{chain}_from_address_daily_histogram*` (17개)
- `{chain}_to_address_daily_histogram*` (17개)
- `{chain}_from_address_to_address_daily_histogram*` (14개)
- `{chain}_from_address_token_address_daily_histogram*` (8개)
- `{chain}_to_address_token_address_daily_histogram*` (9개)

**제외 이유:**
- Investigation API에서 사용하지 않음
- 별도 분석 시스템에서 관리
- 날짜 기반 쿼리 최적화 불필요

---

### 3.2 Top 100 통계 인덱스

**용도:** 상위 100개 엔티티 통계

**패턴:**
- `{chain}_from_address_top_token_100` (2개)
- `{chain}_to_address_top_token_100` (2개)
- `{chain}_from_address_top_counterparty_100` (2개)
- `{chain}_to_address_top_counterparty_100` (2개)

**제외 이유:**
- 단순 통계 인덱스
- 시간 범위 필터링 불필요

---

### 3.3 기타 메타데이터 인덱스

**인덱스:**
- `entity_tag` (1개)
- `native_token` (1개)
- `mirae_asset_kimp*` (2개)

**제외 이유:**
- 내부 메타데이터
- 날짜 파티셔닝 없음
- 쿼리 최적화 불필요

---

## 4. ManagedIndexType Enum 설계

### 4.1 Kotlin Enum 정의

```kotlin
package io.lambda256.clair.blockchain.domain.model.index

/**
 * 메타데이터 시스템에서 관리하는 인덱스 타입.
 *
 * 총 228개 ES 인덱스 중 140개를 관리 대상으로 분류.
 * 히스토그램/통계 인덱스(88개)는 제외.
 */
enum class ManagedIndexType(
    val pattern: String,
    val description: String,
    val isPartitioned: Boolean  // 날짜별 파티셔닝 여부
) {
    // Transfer Actions (가장 많이 사용)
    TRANSFER_ACTION(
        pattern = "blockchain_transfer_action",
        description = "토큰 전송 액션 (91개)",
        isPartitioned = true
    ),

    // Trade Actions (DEX 스왑)
    TRADE_ACTION(
        pattern = "blockchain_trade_action",
        description = "DEX 거래 액션 (3개)",
        isPartitioned = true
    ),

    // Bridge Actions
    BRIDGE_DEPOSIT_ACTION(
        pattern = "blockchain_bridge_deposit_action",
        description = "브리지 입금 액션 (2개)",
        isPartitioned = false
    ),
    BRIDGE_WITHDRAW_ACTION(
        pattern = "blockchain_bridge_withdraw_action",
        description = "브리지 출금 액션 (2개)",
        isPartitioned = false
    ),

    // Protocol & Account
    PROTOCOL_DEPLOYMENT(
        pattern = "blockchain_protocol_deployment",
        description = "프로토콜 배포 (2개)",
        isPartitioned = false
    ),
    BLOCKCHAIN_ACCOUNT(
        pattern = "blockchain_account",
        description = "블록체인 계정 (3개)",
        isPartitioned = false
    ),
    FUNGIBLE_TOKEN(
        pattern = "fungible_token",
        description = "대체 가능 토큰 (2개)",
        isPartitioned = false
    ),

    // Bitcoin UTXO
    UTXO_MOVE_ACTION(
        pattern = "utxo_move_action",
        description = "UTXO 이동 액션 (4개, Bitcoin 전용)",
        isPartitioned = true
    ),
    ACCOUNT_ASSET_MOVEMENT(
        pattern = "account_asset_movement",
        description = "계정 자산 이동 (16개, Bitcoin 전용)",
        isPartitioned = true
    ),
    SPENT_UTXO_RECORD(
        pattern = "spent_utxo_record",
        description = "소비된 UTXO 기록 (14개, Bitcoin 전용)",
        isPartitioned = true
    ),
    UTXO_RECORD(
        pattern = "utxo_record",
        description = "생성된 UTXO 기록 (5개, Bitcoin 전용)",
        isPartitioned = true
    );

    /**
     * 인덱스명이 이 타입에 해당하는지 확인
     */
    fun matches(indexName: String): Boolean {
        return indexName.contains(pattern)
    }

    companion object {
        /**
         * 관리 대상 인덱스인지 확인
         */
        fun isManaged(indexName: String): Boolean {
            // 1. ManagedIndexType에 해당하는지 확인
            if (values().none { it.matches(indexName) }) {
                return false
            }

            // 2. 히스토그램/통계 인덱스 제외
            if (indexName.contains("_histogram") ||
                indexName.contains("_top_token_") ||
                indexName.contains("_top_counterparty_")) {
                return false
            }

            // 3. 기타 제외 대상
            if (indexName in setOf("entity_tag", "native_token") ||
                indexName.contains("mirae_asset")) {
                return false
            }

            return true
        }

        /**
         * 인덱스명으로부터 타입 추론
         */
        fun fromIndexName(indexName: String): ManagedIndexType? {
            if (!isManaged(indexName)) return null
            return values().firstOrNull { it.matches(indexName) }
        }
    }
}
```

### 4.2 사용 예시

```kotlin
// 메타데이터 수집 시 필터링
fun collectAllIndexMetadata(): List<IndexMetadata> {
    val allIndices = elasticsearchClient.cat.indices("*")

    val managedIndices = allIndices.filter { index ->
        ManagedIndexType.isManaged(index.index)
    }

    return managedIndices.map { collectSingleIndexMetadata(it.index) }
}

// 인덱스 타입 확인
val indexName = "tron_mainnet_blockchain_transfer_action_from20250701to20250720_20250701"
val type = ManagedIndexType.fromIndexName(indexName)  // TRANSFER_ACTION

// 히스토그램 제외 확인
val histogramIndex = "tron_mainnet_from_address_daily_histogram_live_20250721"
ManagedIndexType.isManaged(histogramIndex)  // false
```

---

## 5. 기대 효과

### 5.1 저장 공간 절약

**전체 수집 시:**
- 228개 × 평균 200 bytes = 45.6KB

**필터링 후:**
- 140개 × 평균 200 bytes = 28KB
- **절감: 17.6KB (39% 감소)**

### 5.2 쿼리 성능 개선

**필터링 효과:**
- 불필요한 히스토그램 인덱스 88개 제외
- DB 쿼리 속도 향상 (스캔 대상 감소)
- 인덱스 조회 효율 개선

**예상 성능:**
- DB 쿼리: 1~5ms (140개 기준)
- 메모리 사용: <1MB

### 5.3 유지보수 편의성

**명확한 분류:**
- Enum으로 타입 정의 → 가독성 향상
- 새로운 인덱스 타입 추가 시 Enum만 수정
- 히스토그램 인덱스는 별도 시스템에서 관리 가능

**확장성:**
- 새로운 블록체인 추가 시 자동 감지
- 네트워크별 필터링 지원
- 파티셔닝 여부 명시

---

## 6. 참고 문서

### 관련 Knowledge 문서
- [es-index-rules.md](./es-index-rules.md) - 인덱스 명명 규칙
- [elasticsearch.md](./elasticsearch.md) - ES 인덱스 전략
- [data-model.md](./data-model.md) - 데이터 모델

### 관련 설계 문서
- `docs/PRD/to-do/es-query-optimization/elasticsearch-index-metadata-system.md` - 메타데이터 시스템 설계

### 관련 코드
- `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/index/strategy/TransferActionIndexStrategy.kt`
- `libs/blockchain/src/main/kotlin/io/lambda256/clair/blockchain/infra/repository/index/DateBasedIndexResolver.kt`
