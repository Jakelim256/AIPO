---
title: CertiK SkyInsights API 연동 분석
akb_type: node
status: draft
tags:
  - type/analysis
  - domain/business
  - domain/partnership
  - topic/label-data
triggers:
  - "CertiK 연동"
  - "SkyInsights API"
  - "라벨 데이터 파트너십"
related:
  - "business.md"
  - "../investigation/tag/tag.md"
  - "../domain/ontology/framl-schema-vocabulary.md"
---

# CertiK SkyInsights API 연동 분석

CertiK SkyInsights API 연동 가능성 및 캐시 구조 분석

> **문서 상태**: Draft - Test API Key 수령 후 검증 필요

## TL;DR

- **목적**: CertiK 라벨 데이터를 Investigation/FrAML에 활용
- **아키텍처**: **Lambda Admin Data Proxy Layer**
  - **Phase 1 (내재화 전)**: Service Cache → Data Proxy → CertiK API → Provider Storage 저장 + 원본 반환
  - **Phase 2 (비동기)**: Provider Storage → 분석/마트화 → Tag Mart → Pipeline → Service Tag DB 업데이트
  - **Phase 3 (내재화 후)**: Service Cache → Service Tag DB (외부 API 호출 불필요!)
- **캐시**: 서비스(CLAIR/LES) 책임 (Caffeine) / Data Proxy는 캐싱 없음
- **CertiK API**: `/kya/labels`, `/kya/risk`, `/kyt/risk` (300M+ 주소, 20+ 체인)
- **핵심 매칭**: CEX, DEX, Bridge, Mixer, Bot(MEV), Hack, Scam, Sanction(OFAC/Lazarus) → **공식 문서 확인**
- **검증 체크리스트** (섹션 8.2):
  - [1] 기존 작동 확인 - 우리 데이터와 동일하게 되는가?
  - [2] 추가 가치 확인 - 우리가 못하던 것이 되는가? (Lazarus, Risk Score 등)
  - [3] 기술적 확인 - Rate Limit, 응답 속도
  - → 판단 매트릭스로 구매 가치 결정

---

## 1. 배경

### 1.1 논의 경과 (Slack)

| 날짜 | 내용 |
|------|------|
| 1/7 | Rim: CertiK과 APAC/국내 패키지 판매 + AML 솔루션 지원 논의 시작 |
| 1/8 | Jake: Label Data Lists 초안 작성 (우리가 필요한 라벨 정리) |
| 1/14 | CertiK: 주기적 데이터 테이블 제공보다 **API 기반 조회 모델** 제안 |
| 1/16 | CertiK: **Lazarus 그룹** 라벨 DB 보유, add-on 가능 제안 |
| 1/16 | rei: API 캐시 → DB 저장 구조 검토 요청 |

### 1.2 rei 요청사항

```
CertiK의 API 결과를 "캐시" 형태로 우리 db에 저장하는 구조로 검토해주세요.
저장한 데이터는 캐시 뿐 아니라 우리가 알고리즘을 만들고 검증하거나 학습에 활용하면 좋겠습니다.
```

**요구사항 정리**:
1. in-memory cache + DB 형태의 2차 캐시
2. 캐시 데이터를 알고리즘 검증/학습에 활용
3. "Systematically retrieve" 하지 않음 (ToS 준수)

---

## 2. CertiK SkyInsights API 분석

> **소스**: https://www.certik.com/products/skyinsights/documentation#api-endpoints

### 2.1 API 기본 정보

| 항목 | 값 |
|------|-----|
| **Base URL** | `https://api.skyinsights.certik.com/v4` |
| **인증 방식** | `X-API-Key` + `X-API-Secret` 헤더 |
| **응답 형식** | JSON (`code`, `message`, `data`) |

### 2.2 엔드포인트 목록

| 엔드포인트 | 용도 | 필수 파라미터 |
|-----------|------|--------------|
| `GET /kya/labels` | 주소 라벨링 (entity + behavior) | `address` |
| `GET /kya/risk` | 주소 위험 점수 (0-5) | `chain`, `address` |
| `GET /kya/screening` | 위험 상대방 거래 검색 | `chain`, `address` |
| `GET /kyt/risk` | 거래 위험 평가 | `chain`, `txnHash` |

### 2.3 API 응답 형식 (공식 문서 기준)

#### `/kya/labels` - 주소 라벨 조회

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "chain": "btc",
    "address": "bc1q8yja3gw33ngd8aunmfr4hj820adc9nlsv0syvz",
    "entity_id": "KuCoin",
    "labels": [
      {
        "chain": "btc",
        "address": "...",
        "category": "Cefi",
        "sub_category": "CEX",
        "label": "KuCoin Hot Wallet"
      }
    ]
  }
}
```

**라벨 구조**:
- `category`: 대분류 (Cefi, Hack, Sanction, Mixer 등)
- `sub_category`: 중분류 (CEX, Contract Exploit, OFAC 등)
- `label`: 상세 라벨 (KuCoin Hot Wallet 등)

#### `/kya/risk` - 주소 위험도 평가

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "chain": "eth",
    "address": "0x0621160a25a17b7735ce7641fce5d24798c0a039",
    "risk_level": "High",
    "risk_score": 5,
    "risk_reasons": ["label: Hack/Contract Exploit"]
  }
}
```

**위험도 필드**:
- `risk_level`: High, Medium, Low, None
- `risk_score`: 0-5 범위
- `risk_reasons`: 위험 사유 배열 (라벨 기반)

#### `/kyt/risk` - 거래 위험도 평가

```json
{
  "code": 200,
  "message": "success",
  "data": {
    "chain": "eth",
    "txn_hash": "0xb0e50563...",
    "risk_level": "High",
    "risk_score": 5,
    "risk_reasons": ["label: Mixer/Contract Mixer", "label: Sanction/OFAC"]
  }
}
```

### 2.4 지원 체인 (공식 문서)

```
btc, bch, ltc, sol, eth, polygon, op, arb, avax, bsc, ftm, tron,
base, blast, scroll, linea, sonic, kaia, world_chain, unichain, polygon_zkevm
```

**우리 지원 체인과 비교**:

| 우리 체인 | CertiK 지원 |
|----------|------------|
| Ethereum | ✅ eth |
| Tron | ✅ tron |
| Bitcoin | ✅ btc |
| Polygon | ✅ polygon |
| Solana | ✅ sol |

### 2.5 에러 코드

| 코드 | 의미 |
|------|------|
| 200 | 성공 |
| 400 | 잘못된 요청 |
| 401 | 인증 실패 |
| 402 | 결제 필요 |
| 403 | 접근 거부 |
| 429 | API 속도 제한 |
| 500 | 내부 서버 오류 |

### 2.6 커버리지 통계

- **300M+** 라벨링된 주소
- **20+** 지원 체인
- **6** Entity 카테고리
- **6** Behavior 카테고리

### 2.7 확인 필요 사항

| 항목 | 상태 | 비고 |
|------|------|------|
| Bulk 조회 API | ❌ 없음 | 개별 조회만 지원 |
| Rate Limit 상세 | ❓ 미확인 | 429 오류 존재, 정확한 limit 미공개 |
| 라벨 전체 taxonomy | ✅ 확인 | 아래 섹션 참조 |

---

## 3. 라벨 분류 체계 (Label Taxonomy)

> **소스**: https://www.certik.com/products/skyinsights/introduction#label-api-classification-design

### 3.1 Entity Labels (Who It Is)

주소가 **어떤 종류의 서비스/엔티티**인지 분류

#### CeFi (Centralized Finance)

| Sub-category | 설명 | 예시 |
|-------------|------|------|
| **CEX** | 중앙화 거래소 | Binance, OKX, Coinbase |
| **Instant Swap** | KYC 없는 거래소 | FixedFloat, ChangeNow |
| **ATM** | 암호화폐 ATM | CoinChimp |
| **Payment** | 결제 서비스 | BitPay |
| **P2P** | P2P 거래 | - |
| **Custodian Wallet** | 수탁 지갑 | BitGo |

#### Infra (Infrastructure)

| Sub-category | 설명 |
|-------------|------|
| Miner | 채굴자 |
| Validator | 검증자 |
| Builder | 블록 빌더 |
| Proposer | 블록 제안자 |
| Staker | 스테이커 |
| Sequencer | 시퀀서 (L2) |
| Account Abstraction | AA (Biconomy 등) |
| Wallet | Web3 지갑 (MetaMask 등) |

#### Dapp (Decentralized Applications)

| Sub-category | 설명 |
|-------------|------|
| **DEX** | 탈중앙 거래소 |
| **Bridge** | 크로스체인 브릿지 |
| **Lending** | 대출 프로토콜 |
| **Staking** | 스테이킹 서비스 |
| **NFT Market** | NFT 마켓플레이스 |
| **Derivatives** | 파생상품 |
| **Oracle** | 오라클 |
| **ENS** | 도메인 서비스 |
| **Payment** | 결제 |
| **Game** | 게임 |

#### Token

| Sub-category | 설명 |
|-------------|------|
| ERC20 | ERC20 토큰 |
| ERC721 | NFT |
| ERC1155 | Multi-token |
| SPL | Solana 토큰 |
| Stablecoin | 스테이블코인 |

### 3.2 Behavior Labels (What It Does)

주소가 **어떤 행동/위험**과 연관되는지 분류

#### Hack

| Sub-category | 설명 |
|-------------|------|
| **Contract Exploit** | 스마트컨트랙트 취약점 공격 |
| **Private Key Compromise** | 개인키 탈취 |
| **Malware** | 악성코드 |
| **Ransomware** | 랜섬웨어 |
| **Unauthorized Access** | 무단 접근 |
| **Social Engineering** | 사회공학 |
| **Supply Chain Attack** | 공급망 공격 |
| **DNS Hijack** | DNS 하이재킹 |
| **Wallet Clipper** | 지갑 주소 변조 |

#### Sanction

| Sub-category | 설명 |
|-------------|------|
| **OFAC** | 미국 OFAC 제재 |
| **US:FBI Lazarus** | FBI 지정 Lazarus 그룹 |
| **US:OFAC** | 미국 OFAC |
| **EU** | EU 제재 |
| **UN** | UN 제재 |
| **UK** | 영국 제재 |
| **UK:HMT** | 영국 재무부 |
| **CN** | 중국 제재 |
| **JP:MOF** | 일본 재무성 |
| **FR:Trésor** | 프랑스 재무부 |
| **IL:Sanctioned** | 이스라엘 제재 |
| **NBCTF** | 이스라엘 NBCTF |
| **GLOBAL:Ransomware** | 글로벌 랜섬웨어 |

#### Scam

| Sub-category | 설명 |
|-------------|------|
| **Rugpull** | 러그풀 |
| **Ponzi** | 폰지 사기 |
| **Fake Token** | 가짜 토큰 |
| **Phishing** | 피싱 |
| **Impersonation** | 사칭 |
| **Investment Fraud** | 투자 사기 |
| **Giveaway Scam** | 경품 사기 |
| **Social Media Scam** | SNS 사기 |
| **Honeypot** | 허니팟 |

#### Illegal Activity

| Sub-category | 설명 |
|-------------|------|
| **Money Laundering** | 자금세탁 |
| **Terrorism** | 테러자금 |
| **Darknet** | 다크넷 |
| **Cyber Crime** | 사이버범죄 |
| **Blackmail** | 협박 |
| **Child Abuse Content** | 아동학대 콘텐츠 |
| **Gambling** | 도박 |

#### Bot

| Sub-category | 설명 |
|-------------|------|
| **MEV Bot** | MEV 봇 |
| **Trading Bot** | 트레이딩 봇 |
| **Sniping Bot** | 스나이핑 봇 |
| **Arbitrage Bot** | 차익거래 봇 |
| **Front-running Bot** | 프론트러닝 봇 |
| **Liquidation Bot** | 청산 봇 |
| **Airdrop Hunter Bot** | 에어드랍 헌터 |
| **Spam Bot** | 스팸 봇 |

#### Mixer

| Sub-category | 설명 |
|-------------|------|
| **Contract Mixer** | 컨트랙트 믹서 (Tornado Cash) |
| **Custodial Mixer** | 수탁형 믹서 |
| **Privacy Pool** | 프라이버시 풀 |

---

## 4. 전략적 고려사항

> ⚠️ 내부 전용 - 외부 공유 금지

### 4.1 CertiK의 비즈니스 의도

**ToS "Systematically retrieve" 금지 조항의 본질**:
- 고객이 라벨 DB를 자체 구축하면 → CertiK API 의존도 감소
- 계속 API 호출하게 만들어야 → 수익 모델 유지
- 결국 **API 종속성 유지 전략**

### 4.2 우리의 대응 전략 (rei 방향)

**합법적 캐시 축적 전략**:

1. **ToS 문구상 준수**
   - "Systematically retrieve" = 의도적 크롤링/수집 안 함
   - 캐시 목적의 저장은 업계 표준 관행

2. **실서비스 운영 중 자연스러운 축적**
   - Investigation에서 조회되는 주소 = 수사/분석 대상 = **중요한 주소**
   - CEX hot wallet, Mixer, 해킹 주소, Sanction 주소
   - 자주 조회되는 주소일수록 중요도 높음

3. **결과적 효과**
   - 크롤링 없이도 **핵심 라벨 DB 자연 구축**
   - 이 데이터로 알고리즘 검증/학습 가능
   - CertiK 의존도 점진적 감소

**rei 원문** (Slack):
> "일부러 데이터를 쌓기 위해 api를 호출하지는 않으니까요. 다만, 우리가 api를 테스트하는 과정에서 주요 라벨들을 확인하게 될 것이고, 그것에 대한 캐시 데이터만으로도 우리한테는 중요한 정보가 될 것으로 생각합니다."

### 4.3 리스크

| 리스크 | 가능성 | 대응 |
|--------|--------|------|
| CertiK이 캐시 저장 문제 삼음 | 낮음 | 업계 표준 관행, 성능 목적 주장 |
| 계약 시 캐시 금지 조항 추가 | 중간 | 협상 시 주의, 조항 확인 필요 |
| Rate Limit으로 축적 속도 제한 | 높음 | 캐시 TTL 길게, 효율적 조회 |

---

## 5. 캐시 구조 분석

### 5.1 rei 요청 구조

```
┌───────────────┐     ┌───────────────┐     ┌───────────────┐
│ CertiK API    │────▶│ In-Memory     │────▶│ PostgreSQL    │
│ (외부 호출)     │     │ (Caffeine)    │     │ (2차 캐시/DB)   │
└───────────────┘     └───────────────┘     └───────────────┘
                           │                      │
                           ▼                      ▼
                      빠른 조회            알고리즘 검증/학습
```

### 5.2 시스템 통합 아키텍처: Lambda Admin Data Proxy Layer

> **배경**: Super Admin Tag Mart가 **Single Source of Truth**로 모든 Tag 데이터를 중앙 관리
> Lambda Admin이 이미 데이터 중앙 관리 역할 → 외부 API 프록시도 여기서 담당
>
> 참고: `clair-service-api-v2/apps/lambda_admin/api/pre_knowledge/Super-Admin-로드맵.md`

#### Architecture

```
┌──────────────────────────────────────────────────────────────────────────┐
│                         Consumer Services                                │
├──────────────────────────────────────────────────────────────────────────┤
│                                                                          │
│  ┌─ CLAIR ──────────────────┐     ┌─ LES ───────────────────┐            │
│  │  ┌──────────────────┐    │     │  ┌──────────────────┐   │            │
│  │  │  Caffeine Cache  │    │     │  │  Caffeine Cache  │   │            │
│  │  └────────┬─────────┘    │     │  └────────┬─────────┘   │            │
│  │           │ MISS         │     │           │ MISS        │            │
│  │           ▼              │     │           ▼             │            │
│  │  ┌──────────────────┐    │     │  ┌──────────────────┐   │            │
│  │  │  CLAIR Tag DB    │◀───│──┬──│──│   LES Tag DB     │   │            │
│  │  │  (Internalized)  │    │  │  │  │  (Internalized)  │   │            │
│  │  └──────────────────┘    │  │  │  └──────────────────┘   │            │
│  └──────────┬───────────────┘  │  └──────────┬──────────────┘            │
│             │                  │             │                           │
│             │ Before           │ Pipeline    │ Before                    │
│             │ Internalization  │ Update      │ Internalization           │
│             │                  │             │                           │
└─────────────│──────────────────│─────────────│───────────────────────────┘
              │                  │             │
              └─────────┬────────│─────────────┘
                        │        │
                        ▼        │
┌───────────────────────────────────────────────────────────────────────────┐
│                   Lambda Admin (Data Proxy Layer)                         │
├───────────────────────────────────────────────────────────────────────────┤
│                                                                           │
│  ┌─ Data Proxy ────────────────────────────────────────────────────┐      │
│  │  • Call External API → Save to Provider Storage → Return raw    │      │
│  │  • No caching (Caching is Service responsibility)               │      │
│  └─────────────────────────────────┬───────────────────────────────┘      │
│                                    │                                      │
│                                    ▼                                      │
│  ┌─ Provider Storage (Raw Data) ───────────────────────────────────┐      │
│  │  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐     │      │
│  │  │ CertiK Storage │  │ Chainalysis    │  │ Other Provider │     │      │
│  │  │ (Raw format)   │  │ Storage        │  │ Storage        │     │      │
│  │  └───────┬────────┘  └───────┬────────┘  └───────┬────────┘     │      │
│  └──────────│───────────────────│───────────────────│──────────────┘      │
│             │                   │                   │                     │
│             └───────────────────┼───────────────────┘                     │
│                                 │ Async Batch                             │
│                                 ▼                                         │
│  ┌─ Async Batch Layer ─────────────────────────────────────────────┐      │
│  │                                                                 │      │
│  │  ┌──────────────┐     ┌──────────────┐     ┌──────────────┐     │      │
│  │  │ Analysis     │ ──▶ │  Tag Mart    │ ──▶ │   Pipeline   │─────│──┐   │
│  │  │ (Normalize)  │     │  (Unified)   │     │              │     │  │   │
│  │  └──────────────┘     └──────────────┘     └──────────────┘     │  │   │
│  │                                                                 │  │   │
│  └─────────────────────────────────────────────────────────────────┘  │   │
│                                                                       │   │
└───────────────────────────────────────────────────────────────────────│───┘
                                                                        │
                                                                        └────────────────── To Consumer Services (CLAIR/LES Tag DB) 

┌───────────────────────────────────────────────────────────────────────────┐
│                           External APIs                                   │
├───────────────────────────────────────────────────────────────────────────┤
│   CertiK API (/kya/labels, /kya/risk)   │   Chainalysis API (Future)      │
└───────────────────────────────────────────────────────────────────────────┘

Summary:
  [Phase 1] Service Cache MISS → Data Proxy → External API → Provider Storage + Return raw
  [Phase 2] Provider Storage → Analysis → Tag Mart → Pipeline → Service Tag DB (Async)
  [Phase 3] Service Cache MISS → Service Tag DB (No External API call needed!)
```

#### 조회 흐름

```
[Phase 1: 내재화 전 - 실시간 조회]
1. Service Cache 확인 → HIT → 반환
2. Data Proxy 요청 → CertiK API 호출 → Provider Storage 저장 + 원본 반환
3. Service에서 캐시 저장 + CustomTag 변환

[Phase 2: 비동기 배치 - 내재화]
Provider Storage → 분석/마트화 → Tag Mart → Pipeline → Service Tag DB 업데이트

[Phase 3: 내재화 후]
1. Service Cache 확인 → HIT → 반환
2. Service 자체 Tag DB 조회 → 내재화된 데이터 반환
※ Data Proxy/CertiK 호출 불필요!
```

#### 데이터 플로우 (Mermaid)

**Phase 1: 실시간 조회 (초기 - 내재화 전)**

```mermaid
sequenceDiagram
    participant Service as CLAIR/LES<br/>(Service)
    participant Cache as Service Cache<br/>(Caffeine)
    participant Proxy as Data Proxy Layer<br/>(Lambda Admin)
    participant Storage as Provider Storage<br/>(CertiK 원본 테이블)
    participant API as CertiK API

    Note over Service,API: 실시간 조회 플로우 (내재화 전)

    Service->>Cache: 1. 자체 캐시 확인
    alt Cache HIT
        Cache-->>Service: 캐시된 응답 반환
    else Cache MISS
        Service->>Proxy: 2. Data Proxy 요청
        Proxy->>API: CertiK API 호출
        API-->>Proxy: CertiK 원본 응답
        Proxy->>Storage: Provider Storage에 원본 저장<br/>(+ 호출 서비스 기록)
        Proxy-->>Service: 원본 응답 그대로 반환
        Service->>Cache: 응답 캐시 저장
    end

    Note over Service: Service 내부에서 CustomTag로 변환<br/>(캐싱/변환 모두 Service 책임)
```

**Phase 2: 비동기 분석 & 내재화 Pipeline**

```mermaid
sequenceDiagram
    participant Storage as Provider Storage<br/>(CertiK 원본)
    participant Analysis as 분석/마트화 Layer
    participant Mart as Tag Mart<br/>(통합)
    participant Pipeline as Data Pipeline
    participant ServiceDB as Service Tag DB<br/>(CLAIR/LES 자체 DB)

    Note over Storage,ServiceDB: 비동기 배치 - 분석 & 내재화

    Storage->>Analysis: 축적된 CertiK 원본 데이터
    Analysis->>Analysis: 분석/정제/매핑
    Analysis->>Mart: Tag Mart 형태로 마트화

    Note over Mart,ServiceDB: Pipeline으로 서비스 DB에 업데이트

    Mart->>Pipeline: 새로 내재화된 태그 데이터
    Pipeline->>ServiceDB: CLAIR/LES 자체 Tag DB 업데이트
```

**Phase 3: 내재화 후 조회 (외부 API 호출 불필요)**

```mermaid
sequenceDiagram
    participant Service as CLAIR/LES<br/>(Service)
    participant Cache as Service Cache<br/>(Caffeine)
    participant ServiceDB as Service Tag DB<br/>(내재화된 데이터)

    Note over Service,ServiceDB: 내재화 후 - CertiK API 호출 불필요

    Service->>Cache: 1. 자체 캐시 확인
    alt Cache HIT
        Cache-->>Service: 캐시된 응답 반환
    else Cache MISS
        Service->>ServiceDB: 2. 자체 Tag DB 조회
        ServiceDB-->>Service: 내재화된 태그 데이터 반환
        Service->>Cache: 응답 캐시 저장
    end

    Note over Service: Data Proxy/CertiK 호출 없이<br/>자체 DB에서 직접 조회
```

#### 저장소 역할

| 저장소 | 역할 | 위치 |
|--------|------|------|
| **Service Cache** | 실시간 조회 캐싱 | 각 서비스 (CLAIR, LES) |
| **Provider Storage** | 외부 API 원본 저장 | Lambda Admin |
| **Tag Mart** | 분석 후 통합 데이터 마트 | Lambda Admin |
| **Service Tag DB** | 내재화된 태그 (Pipeline 업데이트) | 각 서비스 (CLAIR, LES) |

#### CertiK Storage 저장 예시

```json
{
  "id": "certik_123",
  "chain": "eth",
  "address": "0x...",
  "raw_response": {
    "entity_id": "Binance",
    "labels": [
      { "category": "CeFi", "sub_category": "CEX", "label": "Binance Hot Wallet" }
    ],
    "risk_score": 0,
    "risk_level": "None"
  },
  "called_by": ["CLAIR", "LES"],
  "created_at": "2025-01-16T...",
  "mart_synced": false  // 마트화 여부
}
```

#### Tag Mart 저장 예시 (마트화 후)

```json
{
  "provider": "certik",
  "scope": "entity_label",
  "category": "CeFi",
  "sub_category": "CEX",
  "tag_name": "Binance Hot Wallet",
  "target_id": "0x...",
  "source_id": "certik_123",  // 원본 참조
  "created_at": "2025-01-16T..."
}
```

#### 장점

| 항목 | 설명 |
|------|------|
| **원본 보존** | Provider별 원본 형태 그대로 저장 |
| **의존성 분리** | 실시간 조회는 원본, 마트화는 비동기 배치 |
| **분석 유연성** | 원본 데이터로 자유롭게 분석/학습 가능 |
| **마트 품질** | 분석 후 정제된 데이터만 Tag Mart에 저장 |
| **확장성** | 새 Provider 추가 시 Storage만 추가 |

#### Consumer 사용 예시

```kotlin
// CLAIR Investigation에서는 Lambda Admin API만 호출
class TagService(
    private val lambdaAdminClient: LambdaAdminClient
) {
    suspend fun getTags(chain: String, address: String): List<Tag> {
        // Lambda Admin이 알아서 캐시/외부API 처리
        return lambdaAdminClient.getTags(chain, address)
    }
}
```

#### Tag Mart 내부 활용

Lambda Admin 내에서 축적된 데이터로 수행 가능한 작업:

| 작업 | 설명 |
|------|------|
| **마트화** | Provider별 데이터 정규화/통합 |
| **집계** | 라벨별 통계, 체인별 커버리지 |
| **분석** | 알고리즘 검증, 패턴 분석 |
| **학습 데이터** | ML 모델 학습용 데이터셋 구축 |

#### 미래 고려사항: 데이터 레이어 분리

필요시 Data Proxy Layer를 별도 서비스로 분리 가능:

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│  Lambda Admin   │     │  Data Proxy     │     │  Tag Mart       │
│  (Admin UI)     │────▶│  Service        │────▶│  (PostgreSQL)   │
│                 │     │  (외부 API 연동) │     │                 │
└─────────────────┘     └─────────────────┘     └─────────────────┘
```

### 5.3 Lambda Admin Data Proxy Layer 구현 예시

```kotlin
// Lambda Admin 내부 - Data Proxy Layer

// 1. External API Client (CertiK)
class CertikApiClient(
    private val apiKey: String,
    private val apiSecret: String
) {
    suspend fun getLabels(chain: String, address: String): CertikLabelResponse
    suspend fun getRisk(chain: String, address: String): CertikRiskResponse
}

// 2. Data Proxy Service (Lambda Admin 내부)
class DataProxyService(
    private val certikClient: CertikApiClient,
    private val tagMartRepository: TagMartRepository,  // Tag Mart DB
    private val cache: CaffeineCache
) {
    suspend fun getTags(chain: String, address: String): List<Tag> {
        // 1. Caffeine 캐시 확인
        cache.get(address)?.let { return it }

        // 2. Tag Mart DB 확인
        tagMartRepository.findByTargetIdAndProvider(address, "certik")
            ?.let {
                cache.put(address, it)
                return it
            }

        // 3. External API 호출 (CertiK) + Tag Mart에 저장
        val response = certikClient.getLabels(chain, address)
        val tags = convertToTags(response, provider = "certik")
        tagMartRepository.saveAll(tags)  // Tag Mart에 저장 (학습/분석용)
        cache.put(address, tags)
        return tags
    }
}

// 3. Unified Tag API (Consumer 노출용)
@RestController
class TagApiController(
    private val dataProxyService: DataProxyService
) {
    @GetMapping("/api/tags")
    suspend fun getTags(
        @RequestParam chain: String,
        @RequestParam address: String
    ): List<Tag> {
        // Consumer는 이 API만 호출하면 됨
        return dataProxyService.getTags(chain, address)
    }
}
```

### 5.4 ToS 준수 분석

**CertiK Terms of Use (Section 5)**:
> "Systematically retrieve data or other content from the Site to create or compile, directly or indirectly, a collection, compilation, database, or directory without written permission"

**우리 구조의 ToS 준수 여부**:

| 행위 | ToS 위반 여부 | 이유 |
|------|-------------|------|
| API 호출 시 캐시 저장 | ✅ 준수 | "Systematically retrieve" 아님 |
| 조회된 주소만 저장 | ✅ 준수 | 서비스 성능을 위한 캐시 |
| 전체 DB 크롤링 | ❌ 위반 | 이건 하지 않음 |

**rei 의견 (Slack)**:
> "Systematically retrieve data" 를 하지는 않을거예요. 캐시니까.

---

## 6. 데이터 매칭 분석

> 섹션 3의 라벨 분류 체계를 기반으로 우리 시스템과의 매칭 분석

### 6.1 Investigation Stopping Point 매칭

| 우리 카테고리 | 용도 | CertiK 매칭 | 상태 |
|--------------|------|-------------|------|
| **CEX** | 추적 중단 | `CeFi/CEX` | ✅ 공식 확인 |
| **MIXER** | 추적 중단 | `Mixer/*` (Contract/Custodial/Privacy Pool) | ✅ 공식 확인 |
| **BRIDGE** | 크로스체인 추적 | `Dapp/Bridge` | ✅ 공식 확인 |
| **DEX** | 카테고리 태그 | `Dapp/DEX` | ✅ 공식 확인 |
| **HIGH_FREQUENCY** | 추적 중단 | `Bot/*` (MEV/Trading/Sniping 등) | ✅ 공식 확인 (더 세분화됨) |

### 6.2 Risk 태그 매칭

| 우리 Risk 타입 | CertiK 매칭 | 상태 |
|---------------|-------------|------|
| **Hack** | `Hack/*` (9종: Contract Exploit, Ransomware 등) | ✅ 공식 확인 |
| **Scam** | `Scam/*` (9종: Rugpull, Phishing 등) | ✅ 공식 확인 |
| **Phishing** | `Scam/Phishing` | ✅ 공식 확인 |
| **Sanctioned** | `Sanction/*` (13종: OFAC, Lazarus 등) | ✅ 공식 확인 |

### 6.3 FrAML 필요 라벨

| FrAML 필요 | CertiK 매칭 | 상태 |
|-----------|-------------|------|
| **OFAC 제재** | `Sanction/OFAC`, `Sanction/US:OFAC` | ✅ 공식 확인 |
| **Lazarus Group** | `Sanction/US:FBI Lazarus` | ✅ 공식 확인 (add-on 불필요!) |
| **Money Laundering** | `Illegal Activity/Money Laundering` | ✅ 공식 확인 |
| **Terrorism** | `Illegal Activity/Terrorism` | ✅ 공식 확인 |
| **Darknet** | `Illegal Activity/Darknet` | ✅ 공식 확인 |
| **Gambling** | `Illegal Activity/Gambling` | ✅ 공식 확인 |
| PEP | ❌ 없음 | 별도 소스 필요 |

### 6.4 CertiK에서 얻을 수 있는 추가 가치

| CertiK 기능 | 현재 우리 시스템 | 상태 |
|------------|-----------------|------|
| **Risk Score (0-5)** | Binary (risk/not) | ✅ 공식 확인 |
| **Risk Level (High/Medium/Low/None)** | 없음 | ✅ 공식 확인 |
| **Sanction 세분화** (OFAC/EU/UN/UK/Lazarus 등 13종) | 단순 "Sanctioned" | ✅ 공식 확인 |
| **Bot 세분화** (MEV/Sniping/Arbitrage 등 8종) | HIGH_FREQUENCY만 | ✅ 공식 확인 |
| **Hack 세분화** (9종) | 단순 "Hack" | ✅ 공식 확인 |
| **Scam 세분화** (9종) | 단순 "Scam" | ✅ 공식 확인 |
| **Instant Swap** (KYC 없는 거래소) | 없음 | ✅ 공식 확인 |
| **Infra 라벨** (Miner/Validator/Sequencer 등) | 없음 | ✅ 공식 확인 |

### 6.5 매칭 결론

**완벽 매칭 (모두 공식 문서에서 확인)**:
- Stopping Point: CEX, MIXER, BRIDGE, DEX ✅
- Risk: Hack, Scam, Sanction (Lazarus 포함) ✅
- FrAML: Money Laundering, Terrorism, Darknet ✅
- Bot: HIGH_FREQUENCY → Bot/* (더 세분화) ✅

**없는 것**:
- PEP (정치적 노출인) → 별도 소스 필요

---

## 7. API 형태 충분성 평가

### 7.1 확인된 API 형태

```http
GET /kya/labels?address={address}&chain={chain}
GET /kya/risk?chain={chain}&address={address}
GET /kya/screening?chain={chain}&address={address}
GET /kyt/risk?chain={chain}&txnHash={txnHash}
```

**장점**:
- 단순한 REST API (GET)
- 응답 구조 명확 (`code`, `message`, `data`)
- 기존 chainabuse 연동 패턴과 유사
- 캐시 적용 용이

**우려사항**:

| 항목 | 상태 | 영향 |
|------|------|------|
| Bulk API | ❌ 문서에 없음 | 대량 조회 시 N번 호출 필요 |
| Rate Limit | ⚠️ 429 오류 존재 확인 | 정확한 limit 미확인 |
| multi-chain 조회 | ✅ `chain=multi-chain` 지원 | 여러 체인 한 번에 조회 가능 |

### 7.2 우리 Use Case별 적합성

| Use Case | API 적합성 | 비고 |
|----------|-----------|------|
| **Investigation 실시간 조회** | ✅ 적합 | 캐시 + 필요시 API 호출 |
| **AutoTrace Stopping Point** | ✅ 적합 | `/kya/labels`로 CEX/MIXER 확인 |
| **Risk 평가** | ✅ 적합 | `/kya/risk`로 0-5 점수 + risk_reasons |
| **거래 위험도** | ✅ 적합 | `/kyt/risk`로 tx 단위 평가 |
| **배치 Enrichment** | ⚠️ 조건부 | Bulk API 없음, Rate Limit 확인 필요 |
| **학습 데이터 수집** | ✅ 적합 | 조회 시 자연스럽게 DB에 축적 |

### 7.3 rei 요청 구조와의 적합성

| rei 요청 | API 지원 | 비고 |
|----------|---------|------|
| in-memory cache | ✅ 가능 | 응답을 Caffeine에 저장 |
| DB 2차 캐시 | ✅ 가능 | 응답을 PostgreSQL에 저장 |
| 알고리즘 검증/학습 | ✅ 가능 | DB에 축적된 데이터 활용 |
| ToS 준수 | ✅ 가능 | 캐시 목적, systematic retrieve 아님 |

### 7.4 결론

**현재 확인된 API 형태로 충분한가?**

→ **rei 요청 구조 구현에 충분함**

| 항목 | 결론 |
|------|------|
| 기본 연동 | ✅ 가능 |
| 캐시 구조 | ✅ 가능 |
| Stopping Point (CEX/MIXER) | ✅ 문서 확인됨 |
| Risk Score | ✅ 문서 확인됨 |
| Bulk 처리 | ⚠️ 개별 호출 필요, Rate Limit 확인 후 전략 수립 |

---

## 8. 다음 단계

### 8.1 API Key 수령 전 준비

- [x] API 스펙 분석 (이 문서)
- [x] 아키텍처 설계 (Data Proxy Layer)
- [ ] 테스트용 주소 샘플 준비 (아래 8.2 참조)

### 8.2 API Key 수령 후 - 검증 체크리스트

#### 검증 목표

> API 테스트 후 **구매 가치 판단**을 위한 체크리스트
>
> - 기존 작동 확인: 우리 데이터와 동일하게 되는가?
> - 추가 가치 확인: 우리가 못하던 것이 되는가?

#### [1] 기존 작동 확인 (우리 데이터와 동일하게 되는가?)

> Investigation/FrAML에서 사용 중인 주소로 테스트

| 테스트 항목 | 테스트 방법 | 기대 결과 | 결과 |
|------------|------------|----------|------|
| **CEX 라벨** | 우리가 아는 거래소 주소 (Binance, OKX 등) | 동일하거나 더 정확 | ⏳ |
| **MIXER 라벨** | Tornado Cash 등 알려진 믹서 주소 | 동일하거나 더 정확 | ⏳ |
| **BRIDGE 라벨** | 우리가 태깅한 브릿지 주소 | 동일하거나 더 정확 | ⏳ |
| **DEX 라벨** | Uniswap, PancakeSwap 등 | 동일하거나 더 정확 | ⏳ |
| **Hack/Scam** | 우리가 이미 태깅한 해킹 주소 | 동일하거나 더 정확 | ⏳ |

**테스트 데이터 준비:**
- [ ] Investigation에서 자주 조회되는 주소 샘플 추출
- [ ] 우리가 이미 태깅한 CEX/MIXER/BRIDGE/Hack 주소 목록 정리

#### [2] 추가 가치 확인 (우리가 못하던 것이 되는가?)

> 우리 시스템에 없거나 부족한 기능 테스트

| 테스트 항목 | 현재 우리 상태 | CertiK 기대 | 결과 |
|------------|---------------|------------|------|
| **Lazarus 그룹** | ❌ 없음 | `Sanction/US:FBI Lazarus` | ⏳ |
| **OFAC/제재 세분화** | 단순 "Sanctioned" | OFAC/EU/UN/UK 등 13종 구분 | ⏳ |
| **Risk Score** | Binary (risk/not) | 0-5 정량적 점수 | ⏳ |
| **MEV Bot 탐지** | HIGH_FREQUENCY만 | MEV/Sniping/Arbitrage 등 8종 | ⏳ |
| **Instant Swap** | ❌ 없음 | KYC 없는 거래소 식별 | ⏳ |
| **Hack 세분화** | 단순 "Hack" | 9종 (Exploit, Ransomware 등) | ⏳ |

**테스트 데이터 준비:**
- [ ] 우리가 못 잡는 것으로 알려진 주소 목록 (있다면)
- [ ] Lazarus 관련 공개 주소 수집

#### [3] 기술적 확인

| 항목 | 확인 방법 | 기대치 | 결과 |
|------|----------|--------|------|
| **Rate Limit** | 연속 호출 테스트 | 분당 X회 이상 | ⏳ |
| **응답 속도** | 평균 응답 시간 측정 | 500ms 이하 | ⏳ |
| **체인 커버리지** | ETH, TRON, BTC 테스트 | 모두 지원 | ⏳ |
| **에러 처리** | 잘못된 주소, 없는 체인 | 명확한 에러 메시지 | ⏳ |

#### 판단 매트릭스

```
┌──────────────────┬──────────────────┬─────────────────────────────┐
│ 기존 작동        │ 추가 가치         │ 결론                        │
├──────────────────┼──────────────────┼─────────────────────────────┤
│ ✅ 동일/더 좋음   │ ✅ 2개 이상       │ → 구매 추천                 │
│ ✅ 동일/더 좋음   │ ❌ 미미함         │ → 가격 협상 or 보류          │
│ ❌ 우리보다 부족  │ ✅ 있음          │ → 부분 활용 검토 (보완재)     │
│ ❌ 부족          │ ❌ 없음          │ → 구매 불필요                │
└──────────────────┴──────────────────┴─────────────────────────────┘
```

### 8.3 검증 완료 후 (구매 결정 시)

- [ ] Provider Storage 테이블 스키마 확정
- [ ] CertikApiClient 구현
- [ ] Data Proxy API 구현
- [ ] Pipeline 설계 (Tag Mart → Service Tag DB)

---

## 9. 참고 자료

### 9.1 내부 문서

- [Tag System](../investigation/tag/tag.md) - 현재 태그 시스템 구조
- [Tag Architecture](../investigation/tag/architecture.md) - UnifiedTagEnrichmentService
- [AutoTrace Stopping Points](../investigation/autotrace/stopping-points.md) - Stopping Point 정의
- [FrAML Schema](../domain/ontology/framl-schema-vocabulary.md) - FrAML 온톨로지

### 9.2 외부 링크

**공식 문서**:
- [SkyInsights Overview](https://www.certik.com/products/skyinsights/introduction#overview)
- [Label API Classification Design](https://www.certik.com/products/skyinsights/introduction#label-api-classification-design) ⭐ 라벨 분류 체계
- [API Base Information](https://www.certik.com/products/skyinsights/documentation#base-information)
- [API Endpoints](https://www.certik.com/products/skyinsights/documentation#api-endpoints) ⭐ API 스펙
- [Supported Chains](https://www.certik.com/products/skyinsights/documentation#supported-chains)
- [Swagger UI](https://api2.skyinsights.certik.com/swagger/) (JS 렌더링)

**기타**:
- [CertiK Terms of Use](https://www.certik.com/company/terms-of-use)

### 9.3 Slack 대화

- 채널: #clair-business (가정)
- 기간: 2025-01-07 ~ 2025-01-16
- 참여자: Rim, Jake, Jenya, rei, Ethan, Max, Michael, Daniel

---

*마지막 업데이트: 2025-01-16*
*작성자: Ethan*
*상태: Test API Key 수령 대기*
