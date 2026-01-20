---
title: Upbit Solana 해킹 사건
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/investigation"
triggers:
  - "Upbit Solana 해킹 사건 전체 파악할 때"
  - "2025년 11월 업비트 핫월렛 침해 조사할 때"
  - "Solana 해킹 유출 주소 목록 확인할 때"
related:
  - "./incident-overview.md"
  - "./wallet-addresses.md"
  - "./upbit-hot-wallets.md"
---
# Upbit Solana 해킹 사건

## TL;DR

- **사건**: 2025-11-27 Upbit Hot Wallet 해킹, 약 445억 원 피해
- **유출**: 24개 토큰, 170+ 주소로 분산 전송
- **동결 성공**: LAYER 토큰 23억 원 회수
- **문서 구성**: 사건 개요, 지갑 주소 목록, 핫월렛 역추적 결과

> 2025년 11월 27일 발생한 Upbit Solana Hot Wallet 해킹 사건 상황 정리

## 📋 문서 목록

### 1. [사건 개요 (incident-overview.md)](./incident-overview.md)
- 사건 요약 및 경과
- 영향받은 24개 토큰 분석
- 통계 및 패턴 분석
- 보안 시사점

**주요 내용:**
- 발생 일시: 2025-11-27 04:42 KST
- 피해 규모: 약 445억 원
- 해킹 대상: Hot Wallet
- 유출 주소: 170개 이상
- 동결 성공: 솔레이어(LAYER) 약 23억 원

### 2. [지갑 주소 목록 (wallet-addresses.md)](./wallet-addresses.md)
- 토큰별 유출 주소 전체 목록 (170개 이상)
- 주소 분산 패턴 분석
- 추적 가능성 평가

**통계:**
- 최다 유출: SOL (47개 주소)
- 2위: RENDER (12개 주소)
- 3위: PYTH, LAYER (각 10개 주소)

### 3. [업비트 핫월렛 주소 (upbit-hot-wallets.md)](./upbit-hot-wallets.md) ⭐ NEW
- Helius API로 역추적한 업비트 핫월렛 7개 발견
- 20개 해커 주소 추적 성공 (12%)
- 토큰별 핫월렛 분포 및 전송 내역

**핵심 결과:**
- 발견된 핫월렛: 7개
- 추적 성공: 20개 / 162개 (12%)
- 가장 많이 사용된 핫월렛: `3wsqrnGr...` (5회)

## 📊 핵심 인사이트

### 해킹 패턴 분석

1. **자금 분산 전략**
   - SOL: 47개 주소로 최대 분산 (추적 회피)
   - USDC: 3개 주소만 사용 (스테이블코인 최소화)
   - 총 170+ 주소로 분산하여 동결 방지

2. **타이밍**
   - 2019년 11월 27일: ETH 해킹 (580억 원)
   - 2025년 11월 27일: SOL 해킹 (445억 원)
   - 정확히 6년 후 동일 날짜 → 의도적 공격 가능성

3. **동결 성공 사례**
   - 솔레이어(LAYER): 23억 원 동결
   - 중앙화된 제어 기능의 실용성 입증
   - 나머지 자산 동결 시도 중

### 보안 교훈

- **Hot Wallet 취약성**: 운영상 필수지만 항상 위험 노출
- **Cold Wallet 안전성**: 침해 없음, 분리 보관의 중요성
- **온체인 동결**: 탈중앙화 vs 보안의 트레이드오프
- **신속한 대응**: 탐지 즉시 입출금 중단 및 자산 이전

## 🔍 데이터 대응 계획

### 데이터팀
- Solana 트랜잭션 데이터를 **EVM TransferAction 형태로 변환**하여 적재
- 기존 Elasticsearch 인덱스 구조 활용
- **⚠️ From 주소 파악 필요**:
  - 공지에는 To 주소(해커) 170개만 공개됨
  - 업비트 핫월렛 주소(From)는 미공개
  - Solana Explorer로 역추적 필요 (각 To 주소의 입금 트랜잭션 조회)

### FE/BE 대응
- 기존 시스템으로 조회 가능 (추가 구현 불필요)
- Tag System: 해킹 주소 태깅
  - **HACK**: 해킹 관련 주소
  - **UPBIT_2025**: 이번 사건 특정
  - **FROZEN**: 동결된 주소 (LAYER)
- AutoTrace, Graph API, Search API 모두 기존 방식으로 작동

## 📖 참고 자료

### 뉴스 출처
- [블록미디어](https://www.blockmedia.co.kr/archives/1011836)
- [CoinDesk](https://www.coindesk.com/markets/2025/11/27/korea-s-upbit-suspends-deposit-and-withdrawal-service-after-abnormal-activity-in-solana-tokens)
- [Cointelegraph](https://cointelegraph.com/news/upbit-freezes-deposits-and-withdrawals-after-36m-hot-wallet-breach)
- [Decrypt](https://decrypt.co/350196/south-koreas-upbit-36-million-loss-solana-hot-wallet-breach)
- [Upbit 공식 공지](https://upbit.com/service_center/notice?id=5800&view=share)

---

**최종 업데이트:** 2025-11-27
**작성자:** Clair Service Team
**버전:** 1.0
