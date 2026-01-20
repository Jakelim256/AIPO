---
title: Clair Ontology Reference
akb_type: node
status: active
tags:
  - "type/schema"
  - "domain/ontology"
---
# Clair Ontology Reference

## TL;DR

- **블록체인**: 9개 Entity Types, 19개 인덱스 (Transfer, Trade, Bridge, Account 등)
- **KYC**: 4개 Entity Types, 5개 인덱스 (ServiceUser, Place, Organization 등)
- **물류**: 6개 Entity Types, 6개 인덱스 (Order, Delivery, Product 등)
- **핵심 구조**: Predicates[] 배열로 속성 저장, entity_id로 연결

⏱️ Reading time: ~5 minutes

**전체 온톨로지 데이터 형태 통합 레퍼런스**

이 문서는 Clair 시스템에서 사용하는 모든 온톨로지 스키마를 한눈에 볼 수 있도록 정리한 레퍼런스입니다.

## 도메인 개요

| 도메인 | 설명 | Entity Types | 인덱스 |
|--------|------|--------------|--------|
| **blockchain** | 블록체인 트랜잭션 및 계정 관련 온톨로지 | 9개 | 19개 |
| **kyc** | KYC/신원 인증 관련 온톨로지 (거래소 사용자, 서비스, 주소, 조직) | 4개 | 5개 |
| **logistics** | 물류 및 배송 관련 온톨로지 (주문, 배송, 상품, 운송사, 배송지) | 6개 | 6개 |

## Entity Type 전체 목록

### 블록체인 트랜잭션 및 계정 관련 온톨로지

**BlockchainTransferAction** (블록체인 전송)
- URI: `https://clairx.ai/BlockchainTransferAction`
- 설명: EVM 및 Tron 체인에서의 토큰 전송 액션
- 인덱스: `ethereum_mainnet_blockchain_transfer_action*`, `tron_mainnet_blockchain_transfer_action*`, `polygon_mainnet_blockchain_transfer_action*`, `bsc_mainnet_blockchain_transfer_action*`

**BlockchainTradeAction** (DEX 스왑)
- URI: `https://clairx.ai/BlockchainTradeAction`
- 설명: 탈중앙화 거래소(DEX)에서의 토큰 스왑 액션
- 인덱스: `ethereum_mainnet_blockchain_trade_action*`, `polygon_mainnet_blockchain_trade_action*`, `bsc_mainnet_blockchain_trade_action*`

**BlockchainBridgeDepositAction** (브릿지 출금 (출발 체인))
- URI: `https://clairx.ai/BlockchainBridgeDepositAction`
- 설명: 크로스체인 브릿지의 출발 체인에서 발생하는 예치 액션
- 인덱스: `ethereum_mainnet_blockchain_bridge_deposit_action*`, `polygon_mainnet_blockchain_bridge_deposit_action*`, `bsc_mainnet_blockchain_bridge_deposit_action*`

**BlockchainBridgeWithdrawAction** (브릿지 입금 (도착 체인))
- URI: `https://clairx.ai/BlockchainBridgeWithdrawAction`
- 설명: 크로스체인 브릿지의 도착 체인에서 발생하는 인출 액션
- 인덱스: `ethereum_mainnet_blockchain_bridge_withdraw_action*`, `polygon_mainnet_blockchain_bridge_withdraw_action*`, `bsc_mainnet_blockchain_bridge_withdraw_action*`

**BlockchainAccount** (블록체인 계정)
- URI: `https://clairx.ai/BlockchainAccount`
- 설명: 블록체인 상의 계정 엔티티 (ServiceUser와 TransferAction 연결)
- 인덱스: `ethereum_mainnet_blockchain_account_sample`, `tron_mainnet_blockchain_account_sample`

**AccountAssetMovementInTransaction** (계정 이동 (Bitcoin))
- URI: `https://clairx.ai/AccountAssetMovementInTransaction`
- 설명: Bitcoin 트랜잭션에서 특정 계정의 자산 이동
- 인덱스: `bitcoin_mainnet_account_asset_movement_in_transaction*`

**UTXOMoveAction** (UTXO 이동 (Bitcoin 트랜잭션))
- URI: `https://clairx.ai/UTXOMoveAction`
- 설명: Bitcoin 트랜잭션 레벨의 UTXO 이동 액션
- 인덱스: `bitcoin_mainnet_utxo_move_action*`

**UTXORecord** (UTXO 레코드 (Bitcoin))
- URI: `https://clairx.ai/UTXORecord`
- 설명: Bitcoin 미사용 출력 (UTXO) 레코드
- 인덱스: `bitcoin_mainnet_utxo_record*`

**SpentUTXORecord** (소비된 UTXO 레코드 (Bitcoin))
- URI: `https://clairx.ai/SpentUTXORecord`
- 설명: Bitcoin 소비된 UTXO 레코드
- 인덱스: `bitcoin_mainnet_spent_utxo_record*`

### KYC/신원 인증 관련 온톨로지 (거래소 사용자, 서비스, 주소, 조직)

**ServiceUser** (거래소 사용자)
- URI: `https://clairx.ai/ServiceUser`
- 설명: 암호화폐 거래소(Upbit, Bithumb 등)의 KYC 인증 사용자
- 인덱스: `service_user_sample`

**Service** (거래소 서비스)
- URI: `https://clairx.ai/Service`
- 설명: 암호화폐 거래소 또는 관련 서비스
- 인덱스: `service_sample`

**Place** (주소/장소)
- URI: `https://clairx.ai/Place`
- 설명: 지역, 주소, 장소 정보 (KYC 및 물류 데이터와 공유)
- 인덱스: `place_sample`, `korea_logistics_place`

**Organization** (조직/회사)
- URI: `https://clairx.ai/Organization`
- 설명: 회사, 단체 등의 조직 정보
- 인덱스: `organization_sample`

### 물류 및 배송 관련 온톨로지 (주문, 배송, 상품, 운송사, 배송지)

**Order** (주문)
- URI: `https://clairx.ai/Order`
- 설명: 사용자의 온라인 주문 정보
- 인덱스: `korea_logistics_order_*`

**Shipment** (배송)
- URI: `https://clairx.ai/Shipment`
- 설명: 주문에 대한 배송 정보
- 인덱스: `korea_logistics_shipment_*`

**Product** (상품)
- URI: `https://clairx.ai/Product`
- 설명: 주문 가능한 상품 정보
- 인덱스: `korea_logistics_product`

**Warehouse** (창고)
- URI: `https://clairx.ai/Warehouse`
- 설명: 물류 창고 정보 (상품 보관 위치, 지역 연결)
- 인덱스: `korea_logistics_warehouse`

**Carrier** (운송사)
- URI: `https://clairx.ai/Carrier`
- 설명: 배송 운송사 정보
- 인덱스: `korea_logistics_carrier`

**DeliveryLocation** (배송지)
- URI: `https://clairx.ai/DeliveryLocation`
- 설명: 사용자별 배송 주소 정보
- 인덱스: `korea_logistics_delivery_location`

## Entity Type 상세 스키마

### 블록체인 트랜잭션 및 계정 관련 온톨로지

#### BlockchainTransferAction (블록체인 전송)

**Entity URI**: `https://clairx.ai/BlockchainTransferAction`

**설명**: EVM 및 Tron 체인에서의 토큰 전송 액션

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `sender.accountAddress` | 송신자 계정 주소 | string | - | `0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb` |
| `recipient.accountAddress` | 수신자 계정 주소 | string | - | `0x1234567890abcdef1234567890abcdef12345678` |
| `sentAmount.amount` | 전송 금액 (wei/satoshi 단위 문자열) | string | - | - |
| `network` | 블록체인 네트워크 | uri | - | `https://clairx.ai/BlockchainNetwork/evm.1`, ... |
| `blockTimestamp` | 블록 타임스탬프 (ISO 8601 문자열) | datetime | - | `2024-01-15T10:30:00Z` |
| `transactionId` | 트랜잭션 해시 | string | - | - |
| `sentAmount.asset.symbol` | 토큰 심볼 | string | - | `ETH`, ... |
| `sentAmount.asset.name` | 토큰 이름 | string | - | `Ethereum`, ... |

**Elasticsearch 인덱스**:

- `ethereum_mainnet_blockchain_transfer_action*`
- `tron_mainnet_blockchain_transfer_action*`
- `polygon_mainnet_blockchain_transfer_action*`
- `bsc_mainnet_blockchain_transfer_action*`

---

#### BlockchainTradeAction (DEX 스왑)

**Entity URI**: `https://clairx.ai/BlockchainTradeAction`

**설명**: 탈중앙화 거래소(DEX)에서의 토큰 스왑 액션

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `sender.accountAddress` | 스왑 실행자 주소 | string | - | - |
| `sentAmount.asset.symbol` | 보낸 토큰 심볼 | string | - | - |
| `receivedAmount.asset.symbol` | 받은 토큰 심볼 | string | - | - |
| `network` | 블록체인 네트워크 | uri | - | - |
| `blockTimestamp` | 블록 타임스탬프 | datetime | - | - |

**Elasticsearch 인덱스**:

- `ethereum_mainnet_blockchain_trade_action*`
- `polygon_mainnet_blockchain_trade_action*`
- `bsc_mainnet_blockchain_trade_action*`

---

#### BlockchainBridgeDepositAction (브릿지 출금 (출발 체인))

**Entity URI**: `https://clairx.ai/BlockchainBridgeDepositAction`

**설명**: 크로스체인 브릿지의 출발 체인에서 발생하는 예치 액션

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `network` | 출발 체인 네트워크 | uri | - | - |
| `sender.accountAddress` | 보내는 주소 (출발 체인) | string | - | - |
| `recipient.network` | 목적지 체인 네트워크 (크로스체인) | uri | - | - |
| `recipient.accountAddress` | 받는 주소 (목적지 체인, 비어있을 수 있음) | string | - | - |
| `sentAmount.asset.symbol` | 브릿지로 보낸 토큰 심볼 | string | - | - |
| `sentAmount.value` | 전송량 | string | - | - |
| `executedBy.name` | 브릿지 프로토콜 이름 | string | - | `circle-cctp`, ... |
| `blockTimestamp` | 블록 타임스탬프 | datetime | - | - |

**Elasticsearch 인덱스**:

- `ethereum_mainnet_blockchain_bridge_deposit_action*`
- `polygon_mainnet_blockchain_bridge_deposit_action*`
- `bsc_mainnet_blockchain_bridge_deposit_action*`

---

#### BlockchainBridgeWithdrawAction (브릿지 입금 (도착 체인))

**Entity URI**: `https://clairx.ai/BlockchainBridgeWithdrawAction`

**설명**: 크로스체인 브릿지의 도착 체인에서 발생하는 인출 액션

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `network` | 도착 체인 네트워크 | uri | - | - |
| `sender.network` | 출발 체인 (bridged.{protocol}.{chainId} 형식) | string | - | - |
| `sender.accountAddress` | 보낸 주소 (출발 체인) | string | - | - |
| `recipient.accountAddress` | 받는 주소 (도착 체인) | string | - | - |
| `receivedAmount.asset.symbol` | 브릿지에서 받은 토큰 심볼 | string | - | - |
| `receivedAmount.value` | 수령량 | string | - | - |
| `executedBy.name` | 브릿지 프로토콜 이름 | string | - | - |
| `blockTimestamp` | 블록 타임스탬프 | datetime | - | - |

**Elasticsearch 인덱스**:

- `ethereum_mainnet_blockchain_bridge_withdraw_action*`
- `polygon_mainnet_blockchain_bridge_withdraw_action*`
- `bsc_mainnet_blockchain_bridge_withdraw_action*`

---

#### BlockchainAccount (블록체인 계정)

**Entity URI**: `https://clairx.ai/BlockchainAccount`

**설명**: 블록체인 상의 계정 엔티티 (ServiceUser와 TransferAction 연결)

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `accountAddress` | 계정 주소 (문자열) | string | - | - |
| `accountType` | 계정 타입 URI | uri | - | `https://clairx.ai/EOA`, ... |
| `network` | 블록체인 네트워크 URI | uri | - | - |
| `firstSeenAt` | 최초 발견 시각 | datetime | - | - |
| `lastSeenAt` | 마지막 발견 시각 | datetime | - | - |

**중요 사항**:

- BlockchainAccount는 ServiceUser와 TransferAction을 연결하는 중간 엔티티
- Entity ID 형식: https://clairx.ai/BlockchainAccount/evm.1/0xabcd...
- sender.sameAs / recipient.sameAs predicate로 TransferAction과 연결

**Elasticsearch 인덱스**:

- `ethereum_mainnet_blockchain_account_sample`
- `tron_mainnet_blockchain_account_sample`

---

#### AccountAssetMovementInTransaction (계정 이동 (Bitcoin))

**Entity URI**: `https://clairx.ai/AccountAssetMovementInTransaction`

**설명**: Bitcoin 트랜잭션에서 특정 계정의 자산 이동

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `accountAddress` | Bitcoin 주소 | string | - | - |
| `network` | 블록체인 네트워크 | uri | - | - |

**Elasticsearch 인덱스**:

- `bitcoin_mainnet_account_asset_movement_in_transaction*`

---

#### UTXOMoveAction (UTXO 이동 (Bitcoin 트랜잭션))

**Entity URI**: `https://clairx.ai/UTXOMoveAction`

**설명**: Bitcoin 트랜잭션 레벨의 UTXO 이동 액션

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `transactionId` | Bitcoin 트랜잭션 해시 | string | - | - |
| `blockTimestamp` | 블록 타임스탬프 | datetime | - | - |

**Elasticsearch 인덱스**:

- `bitcoin_mainnet_utxo_move_action*`

---

#### UTXORecord (UTXO 레코드 (Bitcoin))

**Entity URI**: `https://clairx.ai/UTXORecord`

**설명**: Bitcoin 미사용 출력 (UTXO) 레코드

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `accountAddress` | UTXO 소유 주소 | string | - | - |
| `amount` | UTXO 금액 (satoshi) | string | - | - |

**Elasticsearch 인덱스**:

- `bitcoin_mainnet_utxo_record*`

---

#### SpentUTXORecord (소비된 UTXO 레코드 (Bitcoin))

**Entity URI**: `https://clairx.ai/SpentUTXORecord`

**설명**: Bitcoin 소비된 UTXO 레코드

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `accountAddress` | UTXO를 소비한 주소 | string | - | - |
| `amount` | UTXO 금액 (satoshi) | string | - | - |

**Elasticsearch 인덱스**:

- `bitcoin_mainnet_spent_utxo_record*`

---

### KYC/신원 인증 관련 온톨로지 (거래소 사용자, 서비스, 주소, 조직)

#### ServiceUser (거래소 사용자)

**Entity URI**: `https://clairx.ai/ServiceUser`

**설명**: 암호화폐 거래소(Upbit, Bithumb 등)의 KYC 인증 사용자

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `schema:name` | 사용자 이름 | string | - | `김민수`, ... |
| `clair:userId` | 서비스 계정 ID | string | - | `upbit_user_001`, ... |
| `schema:memberOf` | 소속 서비스 URI | uri | - | `https://clairx.ai/Service/upbit`, ... |
| `clair:hasBlockchainAccount` | 소유한 블록체인 계정 URI (⭐ 핵심: BlockchainAccount와 연결) | uri | - | `https://clairx.ai/BlockchainAccount/evm.1/0xabcd...`, ... |
| `schema:homeLocation` | 주소 URI (Place 엔티티와 연결) | uri | - | `https://clairx.ai/Place/seoul_gangnam`, ... |
| `schema:worksFor` | 직장 URI (Organization 엔티티와 연결) | uri | - | `https://clairx.ai/Organization/tech_corp`, ... |
| `schema:jobTitle` | 직업 URI | uri | - | `https://clairx.ai/JobTitle/software_engineer`, ... |
| `clair:ksicCode` | 직업분류 코드 (한국표준산업분류) | string | - | `620`, ... |

**중요 사항**:

- BlockchainAccount는 ServiceUser와 TransferAction을 연결하는 중간 엔티티
- clair:hasBlockchainAccount를 통해 블록체인 주소와 실명 사용자 연결
- Place 및 Organization은 별도 엔티티로 URI 참조 방식

**Elasticsearch 인덱스**:

- `service_user_sample`

---

#### Service (거래소 서비스)

**Entity URI**: `https://clairx.ai/Service`

**설명**: 암호화폐 거래소 또는 관련 서비스

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `schema:name` | 서비스 이름 | string | - | `업비트`, ... |
| `schema:serviceType` | 서비스 타입 | string | - | `Cryptocurrency Exchange`, ... |
| `schema:provider` | 운영 주체 | string | - | `두나무`, ... |

**Elasticsearch 인덱스**:

- `service_sample`

---

#### Place (주소/장소)

**Entity URI**: `https://clairx.ai/Place`

**설명**: 지역, 주소, 장소 정보 (KYC 및 물류 데이터와 공유)

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `schema:name` | 지역명 | string | - | `서울시 강남구`, ... |
| `schema:addressRegion` | 시/도 | string | - | `서울특별시`, ... |
| `schema:addressLocality` | 구/군 | string | - | `강남구`, ... |

**중요 사항**:

- KYC와 물류 온톨로지에서 공유하는 엔티티
- Entity ID 형식: https://clairx.ai/Place/{region}_{district}
- ServiceUser는 schema:homeLocation으로 참조
- Order/Shipment는 schema:deliveryLocation으로 참조

**Elasticsearch 인덱스**:

- `place_sample`
- `korea_logistics_place`

---

#### Organization (조직/회사)

**Entity URI**: `https://clairx.ai/Organization`

**설명**: 회사, 단체 등의 조직 정보

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `schema:name` | 조직명 | string | - | `테크코프 주식회사`, ... |
| `schema:industry` | 산업 분야 | string | - | `IT`, ... |

**Elasticsearch 인덱스**:

- `organization_sample`

---

### 물류 및 배송 관련 온톨로지 (주문, 배송, 상품, 운송사, 배송지)

#### Order (주문)

**Entity URI**: `https://clairx.ai/Order`

**설명**: 사용자의 온라인 주문 정보

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `identifier` | 엔티티 식별자 | string | - | - |
| `schema:orderNumber` | 주문 번호 | string | - | `ORD-20241115-0001`, ... |
| `schema:orderDate` | 주문 일시 | datetime | - | `2024-11-15T14:30:00Z` |
| `schema:orderStatus` | 주문 상태 | string | - | `PENDING`, ... |
| `schema:customer` | 주문 고객 URI (ServiceUser 연결) | uri | - | `https://clairx.ai/ServiceUser/upbit/user0001` |
| `schema:orderDelivery` | 배송 정보 URI (Shipment 연결) | uri | - | `https://clairx.ai/Shipment/.korea.logistics/SHIP-20241115-0001` |
| `clair:totalAmount` | 총 주문 금액 | number | - | `1590000`, ... |
| `clair:itemCount` | 주문 상품 개수 | number | - | `1`, ... |
| `clair:paymentMethod` | 결제 수단 | string | - | `CARD`, ... |
| `schema:deliveryLocation` | 배송 장소 URI (Place 엔티티 참조) | uri | - | `https://clairx.ai/Place/seoul_gangnam`, ... |
| `clair:orderedItem[{index}]` | 주문 상품 목록 (여러 개 가능, 배열 형식) | uri | - | `https://clairx.ai/Product/.korea.logistics/SKU-2847`, ... |

**중요 사항**:

- ServiceUser (KYC)와 연결하여 고객 신원 파악 가능
- Place 엔티티를 통해 배송 지역 분석 가능
- Shipment 엔티티와 1:1 관계

**Elasticsearch 인덱스**:

- `korea_logistics_order_*`

---

#### Shipment (배송)

**Entity URI**: `https://clairx.ai/Shipment`

**설명**: 주문에 대한 배송 정보

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `identifier` | 엔티티 식별자 | string | - | - |
| `schema:trackingNumber` | 송장 번호 | string | - | `SHIP-20241115-0001` |
| `schema:shipmentStatus` | 배송 상태 | string | - | `PENDING`, ... |
| `schema:partOfOrder` | 소속 주문 URI (Order 연결) | uri | - | `https://clairx.ai/Order/.korea.logistics/ORD-20241115-0001` |
| `schema:carrier` | 운송사 URI (Carrier 연결) | uri | - | `https://clairx.ai/Carrier/.korea.logistics/cj-logistics` |
| `clair:carrierName` | 운송사 이름 (쿼리 편의용) | string | - | `CJ대한통운`, ... |
| `schema:originAddress` | 출발지 URI | uri | - | `https://clairx.ai/Warehouse/seoul-center` |
| `schema:deliveryAddress` | 배송지 URI (DeliveryLocation 연결) | uri | - | `https://clairx.ai/DeliveryLocation/.korea.logistics/seoul-gangnam-user0001` |
| `schema:deliveryLocation` | 배송 장소 URI (Place 엔티티 참조) | uri | - | `https://clairx.ai/Place/seoul_gangnam` |
| `clair:dispatchedAt` | 발송 일시 | datetime | - | `2024-11-15T18:30:00Z` |
| `clair:estimatedDelivery` | 예상 배송 일시 | datetime | - | `2024-11-16T18:30:00Z` |
| `clair:actualDelivery` | 실제 배송 완료 일시 | datetime | - | `2024-11-16T20:15:00Z` |
| `clair:deliveryDelay` | 배송 지연 시간 (분) | number | - | `0`, ... |

**중요 사항**:

- Order와 1:1 관계
- Carrier를 통해 운송사별 배송 성능 분석 가능
- 배송 지연 패턴 분석 가능 (clair:deliveryDelay)

**Elasticsearch 인덱스**:

- `korea_logistics_shipment_*`

---

#### Product (상품)

**Entity URI**: `https://clairx.ai/Product`

**설명**: 주문 가능한 상품 정보

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `identifier` | 엔티티 식별자 | string | - | - |
| `schema:sku` | 상품 SKU 코드 | string | - | `SKU-2847`, ... |
| `schema:name` | 상품명 | string | - | `갤럭시 S24 Ultra 256GB`, ... |
| `schema:category` | 상품 카테고리 | string | - | `ELECTRONICS`, ... |
| `clair:stockQuantity` | 재고 수량 | number | - | `45`, ... |
| `clair:reservedQuantity` | 예약된 재고 수량 | number | - | `12`, ... |
| `clair:availableQuantity` | 판매 가능 수량 | number | - | `33`, ... |
| `clair:reorderPoint` | 재주문 시점 | number | - | `11`, ... |
| `clair:price` | 판매 가격 | number | - | `1590000`, ... |
| `clair:weight` | 상품 무게 (kg) | number | - | `0.234`, ... |
| `clair:warehouse` | 창고 URI (Warehouse 엔티티 참조) | uri | - | `https://clairx.ai/Warehouse/.korea.logistics/SEL-01`, ... |
| `clair:warehouseCode` | 창고 코드 (쿼리 편의용) | string | - | `SEL-01`, ... |
| `schema:addressRegion` | 상품이 위치한 지역 (광역시/도 단위) | string | - | `seoul`, ... |

**중요 사항**:

- 재고 관리 분석 가능 (stockQuantity, availableQuantity)
- 재주문 알림 (reorderPoint 기준)
- 상품 카테고리별 주문 패턴 분석 가능
- schema:addressRegion으로 지역별 재고 현황 파악 가능

**Elasticsearch 인덱스**:

- `korea_logistics_product`

---

#### Warehouse (창고)

**Entity URI**: `https://clairx.ai/Warehouse`

**설명**: 물류 창고 정보 (상품 보관 위치, 지역 연결)

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `identifier` | 엔티티 식별자 | string | - | - |
| `schema:name` | 창고 이름 | string | - | `서울 강남 물류센터`, ... |
| `clair:warehouseCode` | 창고 코드 | string | - | `SEL-01`, ... |
| `clair:capacity` | 창고 수용량 | number | - | `10000`, ... |
| `schema:containedInPlace` | 소속 지역 URI (Place 엔티티 참조) | uri | - | `https://clairx.ai/Place/seoul`, ... |
| `schema:addressRegion` | 창고가 위치한 지역 (광역시/도 단위) | string | - | `seoul`, ... |

**중요 사항**:

- Product와 연결하여 상품별 창고 위치 파악
- Place 엔티티와 연결하여 지역별 창고 현황 분석
- schema:addressRegion으로 지역별 집계 가능

**Elasticsearch 인덱스**:

- `korea_logistics_warehouse`

---

#### Carrier (운송사)

**Entity URI**: `https://clairx.ai/Carrier`

**설명**: 배송 운송사 정보

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `identifier` | 엔티티 식별자 | string | - | - |
| `schema:name` | 운송사 이름 | string | - | `CJ대한통운`, ... |
| `schema:url` | 운송사 웹사이트 | string | - | `https://www.cj-logistics.com` |
| `clair:carrierCode` | 운송사 코드 | string | - | `cj-logistics`, ... |
| `clair:serviceType` | 서비스 타입 | string | - | `EXPRESS`, ... |
| `clair:averageDeliveryTime` | 평균 배송 소요 시간 (시간) | number | - | `24`, ... |
| `clair:onTimeRate` | 정시 배송률 (%) | number | - | `95.5`, ... |
| `clair:contactNumber` | 고객센터 전화번호 | string | - | `1588-1255`, ... |

**중요 사항**:

- 운송사별 성능 비교 가능 (onTimeRate, averageDeliveryTime)
- 배송 지연 패턴 분석에 활용

**Elasticsearch 인덱스**:

- `korea_logistics_carrier`

---

#### DeliveryLocation (배송지)

**Entity URI**: `https://clairx.ai/DeliveryLocation`

**설명**: 사용자별 배송 주소 정보

**Predicates**:

| Predicate | 설명 | 타입 | 필수 | 예시 |
|-----------|------|------|------|------|
| `rdf:type` | 엔티티 타입 | uri | ✅ | - |
| `identifier` | 엔티티 식별자 | string | - | - |
| `schema:streetAddress` | 도로명 주소 | string | - | `gangnam 123`, ... |
| `schema:postalCode` | 우편번호 | string | - | `06000`, ... |
| `clair:locationName` | 주소 분류 | string | - | `아파트`, ... |
| `schema:containedInPlace` | 소속 지역 URI (Place 엔티티 참조) | uri | - | `https://clairx.ai/Place/seoul_gangnam`, ... |

**중요 사항**:

- ServiceUser와 연결 가능 (사용자별 배송지)
- Place를 통해 지역별 배송 패턴 분석 가능

**Elasticsearch 인덱스**:

- `korea_logistics_delivery_location`

---

## 실제 데이터 예시

> **⚠️ ES 필드명 주의**: JSON-LD 표준에서는 `@id`, `@type`을 사용하지만,
> Clair Elasticsearch 구현에서는 `entity_id`, `entity_type` 필드명을 사용합니다.
> ES 쿼리 시 반드시 `entity_id`, `entity_type`으로 검색해야 합니다.

### Blockchain - TransferAction

```json
{
  "entity_id": "https://clairx.ai/BlockchainTransferAction/evm.1/0xabc.../0/-1",
  "entity_type": "https://clairx.ai/BlockchainTransferAction",
  "predicates": [
    {
      "name": "sender.accountAddress",
      "value_keyword": "0x742d35Cc6634C0532925a3b844Bc9e7595f0bEb"
    },
    {
      "name": "recipient.accountAddress",
      "value_keyword": "0x1234567890abcdef1234567890abcdef12345678"
    },
    {
      "name": "sentAmount.amount",
      "value_keyword": "1000000000000000000"
    },
    {
      "name": "network",
      "value_keyword": "https://clairx.ai/BlockchainNetwork/evm.1"
    },
    {
      "name": "blockTimestamp",
      "value_datetime": "2024-11-15T10:30:00Z"
    }
  ]
}
```

### KYC - ServiceUser

```json
{
  "entity_id": "https://clairx.ai/ServiceUser/upbit/user0001",
  "entity_type": "https://clairx.ai/ServiceUser",
  "predicates": [
    {
      "name": "schema:name",
      "value_string": "김민수"
    },
    {
      "name": "clair:userId",
      "value_keyword": "upbit_user_001"
    },
    {
      "name": "schema:memberOf",
      "value_keyword": "https://clairx.ai/Service/upbit"
    },
    {
      "name": "clair:hasBlockchainAccount",
      "value_keyword": "https://clairx.ai/BlockchainAccount/evm.1/0xabcd..."
    },
    {
      "name": "schema:homeLocation",
      "value_keyword": "https://clairx.ai/Place/seoul_gangnam"
    }
  ]
}
```

### Logistics - Order

```json
{
  "entity_id": "https://clairx.ai/Order/.korea.logistics/ORD-20241115-0001",
  "entity_type": "https://clairx.ai/Order",
  "predicates": [
    {
      "name": "schema:orderNumber",
      "value_keyword": "ORD-20241115-0001"
    },
    {
      "name": "schema:orderDate",
      "value_datetime": "2024-11-15T14:30:00Z"
    },
    {
      "name": "schema:orderStatus",
      "value_keyword": "DELIVERED"
    },
    {
      "name": "schema:customer",
      "value_keyword": "https://clairx.ai/ServiceUser/upbit/user0001"
    },
    {
      "name": "schema:deliveryLocation",
      "value_keyword": "https://clairx.ai/Place/seoul_gangnam"
    },
    {
      "name": "clair:totalAmount",
      "value_number": 1590000
    }
  ]
}
```

## Entity 간 관계

```mermaid
graph LR
    %% Blockchain Domain
    TXA["BlockchainTransferAction"]
    BA["BlockchainAccount"]
    
    %% KYC Domain
    SU["ServiceUser"]
    SV["Service"]
    PL["Place"]
    ORG["Organization"]
    
    %% Logistics Domain
    ORD["Order"]
    SHIP["Shipment"]
    PROD["Product"]
    CARR["Carrier"]
    DL["DeliveryLocation"]
    
    %% Relationships
    TXA -->|sender/recipient.sameAs| BA
    SU -->|hasBlockchainAccount| BA
    SU -->|memberOf| SV
    SU -->|homeLocation| PL
    SU -->|worksFor| ORG
    
    ORD -->|customer| SU
    ORD -->|deliveryLocation| PL
    ORD -->|orderDelivery| SHIP
    ORD -->|orderedItem| PROD
    
    SHIP -->|partOfOrder| ORD
    SHIP -->|carrier| CARR
    SHIP -->|deliveryAddress| DL
    SHIP -->|deliveryLocation| PL
    
    DL -->|containedInPlace| PL
    
    %% Styling
    classDef blockchain fill:#e1f5ff,stroke:#01579b
    classDef kyc fill:#f3e5f5,stroke:#4a148c
    classDef logistics fill:#fff3e0,stroke:#e65100
    classDef shared fill:#e8f5e9,stroke:#1b5e20
    
    class TXA,BA blockchain
    class SU,SV,ORG kyc
    class ORD,SHIP,PROD,CARR,DL logistics
    class PL shared
```

### 관계 설명

**도메인 간 연결**:

- `BlockchainAccount`가 블록체인과 KYC를 연결
  - `ServiceUser.hasBlockchainAccount` → `BlockchainAccount`
  - `TransferAction.sender/recipient.sameAs` → `BlockchainAccount`
- `Place`가 KYC와 물류를 연결 (공유 엔티티)
  - `ServiceUser.homeLocation` → `Place`
  - `Order.deliveryLocation` → `Place`
  - `Shipment.deliveryLocation` → `Place`
- `ServiceUser`가 KYC와 물류를 연결
  - `Order.customer` → `ServiceUser`

**통합 쿼리 예시**:

```
김민수 고객의 블록체인 거래와 물류 주문을 모두 조회:
ServiceUser(name=김민수)
  ├─ hasBlockchainAccount → BlockchainAccount
  │   └─ sender/recipient in → BlockchainTransferAction
  └─ customer in ← Order
      └─ orderDelivery → Shipment
```

## Elasticsearch 인덱스 매핑

### 블록체인 트랜잭션 및 계정 관련 온톨로지

| Entity Type | 인덱스 패턴 |
|-------------|-------------|
| BlockchainTransferAction (블록체인 전송) | `ethereum_mainnet_blockchain_transfer_action*` |
| BlockchainTransferAction (블록체인 전송) | `tron_mainnet_blockchain_transfer_action*` |
| BlockchainTransferAction (블록체인 전송) | `polygon_mainnet_blockchain_transfer_action*` |
| BlockchainTransferAction (블록체인 전송) | `bsc_mainnet_blockchain_transfer_action*` |
| BlockchainTradeAction (DEX 스왑) | `ethereum_mainnet_blockchain_trade_action*` |
| BlockchainTradeAction (DEX 스왑) | `polygon_mainnet_blockchain_trade_action*` |
| BlockchainTradeAction (DEX 스왑) | `bsc_mainnet_blockchain_trade_action*` |
| BlockchainBridgeDepositAction (브릿지 출금 (출발 체인)) | `ethereum_mainnet_blockchain_bridge_deposit_action*` |
| BlockchainBridgeDepositAction (브릿지 출금 (출발 체인)) | `polygon_mainnet_blockchain_bridge_deposit_action*` |
| BlockchainBridgeDepositAction (브릿지 출금 (출발 체인)) | `bsc_mainnet_blockchain_bridge_deposit_action*` |
| BlockchainBridgeWithdrawAction (브릿지 입금 (도착 체인)) | `ethereum_mainnet_blockchain_bridge_withdraw_action*` |
| BlockchainBridgeWithdrawAction (브릿지 입금 (도착 체인)) | `polygon_mainnet_blockchain_bridge_withdraw_action*` |
| BlockchainBridgeWithdrawAction (브릿지 입금 (도착 체인)) | `bsc_mainnet_blockchain_bridge_withdraw_action*` |
| BlockchainAccount (블록체인 계정) | `ethereum_mainnet_blockchain_account_sample` |
| BlockchainAccount (블록체인 계정) | `tron_mainnet_blockchain_account_sample` |
| AccountAssetMovementInTransaction (계정 이동 (Bitcoin)) | `bitcoin_mainnet_account_asset_movement_in_transaction*` |
| UTXOMoveAction (UTXO 이동 (Bitcoin 트랜잭션)) | `bitcoin_mainnet_utxo_move_action*` |
| UTXORecord (UTXO 레코드 (Bitcoin)) | `bitcoin_mainnet_utxo_record*` |
| SpentUTXORecord (소비된 UTXO 레코드 (Bitcoin)) | `bitcoin_mainnet_spent_utxo_record*` |

### KYC/신원 인증 관련 온톨로지 (거래소 사용자, 서비스, 주소, 조직)

| Entity Type | 인덱스 패턴 |
|-------------|-------------|
| ServiceUser (거래소 사용자) | `service_user_sample` |
| Service (거래소 서비스) | `service_sample` |
| Place (주소/장소) | `place_sample` |
| Place (주소/장소) | `korea_logistics_place` |
| Organization (조직/회사) | `organization_sample` |

### 물류 및 배송 관련 온톨로지 (주문, 배송, 상품, 운송사, 배송지)

| Entity Type | 인덱스 패턴 |
|-------------|-------------|
| Order (주문) | `korea_logistics_order_*` |
| Shipment (배송) | `korea_logistics_shipment_*` |
| Product (상품) | `korea_logistics_product` |
| Warehouse (창고) | `korea_logistics_warehouse` |
| Carrier (운송사) | `korea_logistics_carrier` |
| DeliveryLocation (배송지) | `korea_logistics_delivery_location` |
