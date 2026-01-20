---
title: Upbit Solana 해킹 사건 개요
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
triggers:
  - "Upbit 해킹 사건 경과 확인할 때"
  - "영향받은 24개 토큰 목록 볼 때"
  - "해킹 패턴 및 보안 시사점 분석할 때"
related:
  - "./upbit-solana.md"
  - "./wallet-addresses.md"
---
# Upbit Solana 해킹 사건 개요

## TL;DR

- **발생**: 2025-11-27 04:42 KST, 피해 약 445억 원
- **대상**: Hot Wallet (Cold Wallet 안전)
- **토큰**: SOL 포함 24개, SOL이 47개 주소로 최다 분산
- **동결**: LAYER 23억 원 성공, 나머지 추가 시도 중

## 사건 요약

- **발생 일시**: 2025-11-27 04:42 (KST)
- **피해 거래소**: Upbit (두나무 운영)
- **피해 규모**: 약 445억 원 상당 (초기 발표 540억 원에서 정정)
- **해킹 대상**: Hot Wallet (핫월렛)
- **안전 확인**: Cold Wallet (콜드월렛)은 침해 없음

## 사건 경과

### 1. 초기 발견 및 대응 (04:42)
- Solana 네트워크 계열 자산이 내부에서 지정하지 않은 외부 지갑으로 전송됨을 탐지
- 즉시 전체 입출금 서비스 중단
- 모든 자산을 안전한 Cold Wallet으로 긴급 이전

### 2. 온체인 동결 조치
- 솔레이어(LAYER) 약 23억 원 상당 동결 성공 (초기 발표 120억 원에서 정정)
- 나머지 자산에 대해서도 프로젝트 및 기관과 협력하여 추가 동결 시도 중

### 3. 사용자 보호 조치
- 회원 자산에 피해 없도록 업비트 보유 자산으로 전액 보전 예정
- 전체 디지털 자산 입출금 시스템 보안 점검 진행
- 안전성 확보 후 입출금 서비스 순차 재개 계획

## 역사적 배경

- **2019년 11월 27일**: Upbit에서 342,000 ETH (약 580억 원) 해킹 사건 발생
- **2025년 11월 27일**: 정확히 6년 후 동일 날짜에 Solana 해킹 발생
- 날짜의 일치가 우연인지 의도적인지는 수사 진행 중

## 영향받은 자산 (24개 토큰)

### 1. 주요 DeFi 토큰
- **SOL** (Solana): 메인 네트워크 토큰, 최다 유출 주소 (47개 주소)
- **JUP** (Jupiter): Solana DEX Aggregator
- **RAY** (Raydium): Solana DEX
- **ORCA** (Orca): Solana AMM DEX
- **DRIFT** (Drift): Solana 파생상품 프로토콜

### 2. 인프라 & 오라클
- **PYTH** (Pyth Network): Oracle 서비스 (10개 주소)
- **RENDER** (Render Token): GPU 렌더링 네트워크 (12개 주소)
- **JTO** (Jito): Solana MEV 인프라 (6개 주소)
- **W** (Wormhole): Cross-chain 브리지 (4개 주소)

### 3. 레이어 2 & 확장성
- **LAYER** (Solayer): Solana 레이어 2 (동결 성공, 10개 주소)
- **SONIC** (Sonic SVM): Solana VM 확장

### 4. Meme & NFT 토큰
- **BONK** (Bonk): Solana 밈코인 (7개 주소)
- **MEW** (Cat in a Dog's World): 밈코인 (3개 주소)
- **MOODENG** (Moodeng): 밈코인 (3개 주소)
- **PENGU** (Pudgy Penguin): NFT 프로젝트 토큰 (6개 주소)
- **DOOD** (Doodles): NFT 프로젝트 토큰 (3개 주소)
- **TRUMP** (Official Trump): 정치 테마 토큰 (10개 주소)

### 5. 기타 DeFi & 게임
- **ME** (Magic Eden): NFT 마켓플레이스 (5개 주소)
- **HUMA** (Huma Finance): 대출 프로토콜 (1개 주소)
- **IO** (Ionet): GPU 컴퓨팅 네트워크 (1개 주소)
- **ACS** (Access Protocol): 콘텐츠 구독 프로토콜 (2개 주소)
- **2Z** (DoubleZero): 게임 토큰 (5개 주소)
- **SOON** (Soon): Solana Optimistic Network (1개 주소)

### 6. 스테이블코인
- **USDC** (USD Coin): 3개 주소로 유출

## 통계 분석

### 토큰별 유출 주소 개수
| 토큰 | 유출 주소 개수 | 비고 |
|------|---------------|------|
| SOL | 47 | 최다 유출 |
| RENDER | 12 | 2위 |
| PYTH | 10 | 3위 |
| LAYER | 10 | 동결 성공 |
| TRUMP | 10 | |
| DRIFT | 7 | |
| BONK | 7 | |
| JTO | 6 | |
| PENGU | 6 | |
| JUP | 5 | |
| ME | 5 | |
| 2Z | 5 | |
| W | 4 | |
| ORCA | 3 | |
| DOOD | 3 | |
| MEW | 3 | |
| MOODENG | 3 | |
| USDC | 3 | |
| ACS | 2 | |
| RAY | 2 | |
| SONIC | 5 | |
| HUMA | 1 | 최소 유출 |
| IO | 1 | |
| SOON | 1 | |

**총 유출 주소 개수**: 약 170개 이상

### 특징적인 패턴

1. **SOL 집중 공격**: 47개 주소로 분산하여 SOL 전송
   - 추적 회피 및 동결 방지 전략으로 추정
   - 가장 유동성이 높은 자산 우선 탈취

2. **스테이블코인 소량 유출**: USDC는 3개 주소로만 전송
   - 비교적 추적이 용이한 스테이블코인은 소량만 탈취

3. **동결 가능 토큰 집중**: LAYER는 동결 기능이 있어 23억 원 회수 성공
   - 중앙화된 제어 기능이 있는 토큰의 장단점 노출

4. **분산 전략**: 대부분의 토큰을 2개 이상의 주소로 분산
   - 한 지갑이 동결되더라도 나머지 자금 확보 가능

## 보안 시사점

### Hot Wallet 관리의 중요성
- 거래소 운영을 위해 Hot Wallet은 필수적
- 하지만 Hot Wallet은 항상 해킹 위험에 노출
- Cold Wallet 자동 이전 정책의 중요성 확인

### 온체인 동결 기능의 효용
- LAYER 토큰은 동결 기능으로 일부 자금 회수 성공
- 탈중앙화 vs 보안 사이의 트레이드오프
- 긴급 상황 시 중앙화된 제어의 실용성 입증

### 날짜의 일치
- 2019년 11월 27일 ETH 해킹 (580억 원)
- 2025년 11월 27일 SOL 해킹 (445억 원)
- 의도적인 공격 시점 선택 가능성
- 내부자 개입 또는 장기 계획된 공격 추정

## 관련 주소 데이터

### 공개된 정보
- **To Address (해커 수령 주소)**: 170개 전체 공개 ✅
- **From Address (업비트 핫월렛 주소)**: 공개 안 됨 ❌

### From 주소 파악 방법
업비트가 보안상 핫월렛 주소를 공개하지 않았으므로, 다음 방법으로 역추적 필요:

1. **Solana Explorer 역추적**
   - 각 To 주소의 2025-11-27 04:42 전후 입금 트랜잭션 조회
   - 해당 시간대의 From 주소 추출

2. **공통 패턴 분석**
   - 170개 주소가 동일 시간에 입금받았으므로
   - 공통 From 주소들이 업비트 핫월렛

3. **예상 구조**
   - 토큰별 분산 Hot Wallet (SOL 전용, USDC 전용 등) 또는
   - 단일 Master Hot Wallet

**데이터팀 작업 필요**: TransferAction 적재 전 From 주소 파악 필수

전체 유출 주소 목록은 `wallet-addresses.md` 참조.

## Sources
- [Upbit 공식 공지사항](https://upbit.com/service_center/notice?id=5800&view=share)
- [블록미디어 보도](https://www.blockmedia.co.kr/archives/1011836)
- [CoinDesk 보도](https://www.coindesk.com/markets/2025/11/27/korea-s-upbit-suspends-deposit-and-withdrawal-service-after-abnormal-activity-in-solana-tokens)
- [Cointelegraph 보도](https://cointelegraph.com/news/upbit-freezes-deposits-and-withdrawals-after-36m-hot-wallet-breach)
