---
title: Blockchain Technical Documentation
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/blockchain"
---

# Blockchain Technical Documentation

> 이 Hub는 사람을 위한 TOC입니다. AI는 CLAUDE.md 라우팅 또는 Grep으로 Node에 직접 접근합니다.

블록체인 기술 관련 문서를 관리합니다. 네트워크별 특성, 토큰 식별, 크로스체인 브리지 패턴 등을 다룹니다.

## TL;DR

- **토큰 식별**: Native vs ERC-20 vs TRC-10 구분 방법
- **Bitcoin 클러스터링**: Co-spend Heuristic 기반 주소 그룹핑
- **브리지 패턴**: Deposit → Withdraw 크로스체인 자산 이동

---

## Documentation Structure

```
blockchain/
├── blockchain.md              # This file (Hub)
├── token-identification.md    # 토큰 식별 방법
├── bitcoin-clustering.md      # Bitcoin 주소 클러스터링
└── bridge-patterns.md         # 크로스체인 브리지 패턴
```

---

## 문서 목록

### [Token Identification](./token-identification.md)
**목적**: 블록체인별 토큰 식별 방법

- Native Token (ETH, TRX) vs Contract Token (ERC-20, TRC-20)
- SubIndex 기반 구분 (traceIndex, logIndex)
- Entity ID 형식 및 예시

**난이도**: Intermediate | 10min

---

### [Bitcoin Clustering](./bitcoin-clustering.md)
**목적**: Bitcoin UTXO 기반 주소 클러스터링

- Co-spend Heuristic (공동 지출 휴리스틱)
- CoinJoin 감지 및 PARIPASSU 휴리스틱
- Graph API / AutoTrace 적용

**난이도**: Advanced | 15min

---

### [Bridge Patterns](./bridge-patterns.md)
**목적**: 크로스체인 브리지 프로토콜 패턴

- BridgeDepositAction / BridgeWithdrawAction
- Source Chain → Target Chain 자산 이동
- AutoTrace 브리지 추적 로직

**난이도**: Advanced | 15min

---

## 관련 문서

- 📖 [Clair Hub](../clair.md) - 상위 프로젝트
- 📖 [Entity ID System](../domain/entity-id-system.md) - Entity ID 체계
- 📖 [Investigation](../investigation/investigation.md) - AutoTrace 시스템

---

*마지막 업데이트: 2026-01-13*
