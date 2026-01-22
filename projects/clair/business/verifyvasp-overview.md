---
title: VerifyVASP Overview
akb_type: node
status: active
tags:
  - type/reference
  - domain/business
  - project/clair
  - partner/vv
triggers:
  - "VV 개요"
  - "VerifyVASP"
  - "Travel Rule"
  - "VerifyName"
  - "VerifyWallet"
  - "VVAP"
related:
  - "business.md"
  - "les-vv-partnership.md"
  - "../clair.md"
---

# VerifyVASP Overview

VV(VerifyVASP) 전체 개요 - 조직 구조, 제품 라인업, 개발 로드맵

## TL;DR

- **VV**: Lambda256과 기술 파트너십으로 운영되는 Travel Rule 솔루션 (한국 80%+ 점유율, 160+ VASP)
- **조직 구조**: VV 본사(싱가포르) = 사업/정책, Lambda256 = 개발/운영
- **제품**: Travel Rule Protocol, VerifyName, VerifyWallet, CryptoScam, VVAP
- **LES 계약**: Clair Investigation을 VV에 화이트라벨로 제공 (상세: [les-vv-partnership.md](./les-vv-partnership.md))

---

## 1. VV와 Lambda256 관계

### 조직 구조

| 조직 | 역할 |
|------|------|
| **VV 본사** (VerifyVASP Pte. Ltd., 싱가포르) | 사업 전략, 회원사 온보딩, 글로벌 파트너십, Due Diligence 정책 |
| **Lambda256** (한국) | Central Server 개발/운영, Enclave 개발, API/콘솔 개발, 기술 지원 |

### 히스토리

| 시점 | 이벤트 |
|------|--------|
| 2018.05 | Lambda256, 두나무 블록체인 연구소로 출범 |
| 2019.03 | Lambda256 Co., Ltd.로 분사 독립 |
| 2020.07 | VerifyVASP 개발 및 지원 시작 |

### 시장 현황

- **한국 시장 점유율**: 80%+
- **글로벌 Alliance Members**: 110+
- **지원 국가**: 30개국+
- **주요 파트너**: Binance, Upbit, Bybit, OKX, KuCoin

---

## 2. 제품 라인업

### 2.1 Travel Rule Protocol

FATF Travel Rule 준수를 위한 VASP 간 개인정보 상호 교환

**프로세스**:
1. 송금 측: 컴플라이언스 확인 → 수취인 VASP 인증 → 개인정보 암호화 → 전송
2. 수취 측: VASP 인증 → 서명 검증 → 개인정보 복호화 → 컴플라이언스 검증 → 응답

### 2.2 VerifyName Protocol

Travel Rule 규제를 받지 않는 해외 거래소 대상 **Hash Matching** 방식 본인인증

| 유형 | 설명 |
|------|------|
| **VerifyBeneficiary** | 수신자 주소 검증 (내 거래소 → 상대 VASP) |
| **VerifyOriginator** | 송신자 주소 검증 (상대 VASP → 내 거래소) |

**작동 방식**: 송신자가 수취인 정보 입력 → VV가 Hash화 → 상대 VASP DB와 매칭 → 결과만 반환 (개인정보 전달 없음)

### 2.3 VerifyWallet

고객의 개인 지갑 주소 점유 증명 서비스

**작동 방식**:
1. 사용자가 지갑 종류 선택 (Metamask, Rainbow Wallet 등)
2. VV가 무작위 메시지 제공
3. 사용자가 개인 키로 서명
4. VV가 서명 검증으로 지갑 점유 입증

**개발 현황**:
- WalletConnect 대체 개발 진행 중 (2026.01, 6주)
- 지원 지갑 추가 예정 (2026.04, 12주)

### 2.4 CryptoScam

스캠 리포트 통합 시스템

**주요 기능**:
- 스캠 조회: 지갑 주소 스캠 이력 확인
- 스캠 신고: 새로운 스캠 사례 등록
- 자동 알림: 신고된 스캠 주소 거래 시 경고

**확장 계획**:
- VV-CryptoScam 연동 (Travel Rule 거래 시 Risk Assessment)
- Chrome Extension (웹 브라우징 중 스캠 주소 자동 감지)

### 2.5 VVAP (VV Authorization Protocol)

단일-목적 워크플로우 프로토콜 - 고객이 대상 VASP + Intent만 지정하면 Agent가 절차 자동 처리

| Intent | 설명 |
|--------|------|
| **Manual Verification** | 수동 트래블룰 검증 |
| **VASP Directory** | VASP 검색 + Confidence Score |
| **Counterparty DD** | 상대 VASP Due Diligence (Basic/Standard/Enhanced) |
| **Scam Report** | 스캠 조회/리포트 |
| **Settlement** | VASP 간 정산 협의 |

---

## 3. 2026년 개발 로드맵

| 예상 일정 | 과제 |
|----------|------|
| **2026.01** (6주) | VerifyWallet WalletConnect 대체 개발 |
| **2026.02** (8주) | DB 에이징 적용 |
| **2026.04** (12주) | VerifyWallet 지원 지갑 추가 |
| **2026.06** (4주) | VASP Connect Admin 기능 강화 |
| **2026.07** (6개월) | WalletConnect 대체 플랫폼 개발 |
| **2026.08~09** (10주) | VV Frontend 코드 리팩토링 |

### 추가 아이템 발굴 중

- Due Diligence 문서 업로드/조회 기능
- Enclave 고도화 (Sygna Hub 대응)
- 모니터링 시스템 강화
- VerifyVASP - CryptoScam 연동
- CryptoScam Chrome Extension

---

## 4. 현재 진행 중인 협업

### 4.1 LES(Law Enforcement Solution) 계약

- VV와 협업하여 LES ODM 계약서 작성 진행 중
- 한국 경찰청 온보딩 지원
- 상세: [les-vv-partnership.md](./les-vv-partnership.md)

### 4.2 Sygna 인수/통합

**Sygna 제품 구조**:

| 제품 | 설명 |
|------|------|
| **Hub** | Bridge 기능 자동 수행, 타 TR 솔루션 상호호환성 |
| **Gate** | 클라우드 기반 |
| **Bridge** | VAAI 기반 송수신 처리 |

**통합 계획**: 초기에 Sygna-VV 간 상호운용 → 점차 deprecate

**기술 검토 사항**:
- Hub에 PostgreDB 포함, 별도 IDC 필요할 수 있음
- Hub가 외부 프로토콜과 직접 통신 → 동시 업데이트 필요
- 예상 기술 스택: JavaScript, Go

### 4.3 VVAP Scam Report Agent PoC

신고자가 Agent에 스캠 신고 요청 → Agent가 CryptoScam 등록부터 대상 거래소 담당자 통지까지 자동 처리

**PoC 시나리오**:
1. 신고자: "스캠 등록 절차 알려줘"
2. Agent: 가입, API key 발급, PDF 작성 방법 안내
3. 신고자: PDF 첨부 + "스캠 신고 등록 해주고 upbit에 메일 보내줘"
4. Agent: PDF 분석 → CryptoScam 등록 → 대상 거래소에 이메일 발송
5. 상대거래소: 확인 후 상태 변경 (REPORTED → PENDING → IN_PROGRESS → CASE CLOSED)
6. Agent: 각 상태 변경 시 신고자에게 이메일 노티

---

## 5. 운영 정보

### 서비스 URL

| 환경 | URL |
|------|-----|
| 서비스 사이트 | https://www.verifyvasp.com/ |
| VASP Console (DEV) | https://vv-console.luniverse-dev.net/ |

### 관련 슬랙 채널

- `#noti-vv-error-prd`, `#noti-vv-error-staging` - 에러 로그
- `#noti-vv-healthcheck-prd`, `#noti-vv-healthcheck-staging` - 헬스체크

---

## 6. 용어 정리

| 용어 | 설명 |
|------|------|
| **VASP** | Virtual Asset Service Provider (거래소, 수탁사) |
| **Alliance** | VerifyVASP에 등록된 VASP 연합체 |
| **Enclave Server** | 각 VASP 인프라에 설치되는 서버 모듈 |
| **VV Central Server** | VV 운영 통신 중재 서버 |
| **Originator** | 가상자산 송신자 |
| **Beneficiary** | 가상자산 수취인 |
| **Sanction Screening** | 제재 목록 사전 검증 |
| **Risk Assessment** | 거래 위험 평가 |

---

## 다음 단계

- LES 계약 상세 → [les-vv-partnership.md](./les-vv-partnership.md)
- Clair 비즈니스 Hub → [business.md](./business.md)
- Clair 전체 개요 → [clair.md](../clair.md)
- Investigation 기능 → [investigation.md](../investigation/investigation.md)

---

*마지막 업데이트: 2026-01-20*
