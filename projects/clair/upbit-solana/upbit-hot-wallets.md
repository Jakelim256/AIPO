---
title: Upbit Solana 핫월렛 주소 (역추적 결과)
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
triggers:
  - "업비트 핫월렛 주소 확인할 때"
  - "Helius API로 역추적한 결과 볼 때"
  - "해커 주소에서 From 주소 추출 방법 알아볼 때"
related:
  - "./upbit-solana.md"
  - "./wallet-addresses.md"
---

## TL;DR

- **추적 성공**: 162개 해커 주소 중 20개(12%) 추적
- **발견된 핫월렛**: 7개 (멀티토큰 4개 + 단일토큰 3개)
- **해킹 시간대**: 04:45~05:00 (15분 내 집중)
- **추적 방법**: Helius API로 주소당 최근 50개 트랜잭션 조회
# Upbit Solana 핫월렛 주소 (역추적 결과)

> Helius API를 사용하여 170개 해커 수령 주소에서 역추적한 업비트 핫월렛 주소 목록

## 📊 추적 결과 요약

- **총 해커 주소**: 162개 (공지 기준 170개)
- **추적 성공**: 20개 (12%)
- **발견된 핫월렛**: 7개
- **추적 시간 범위**: 2025-11-27 04:42 ±6시간
- **트랜잭션 조회**: 주소당 최근 50개

## 🔑 발견된 업비트 핫월렛 (7개)

### 1. 3wsqrnGrCXXSgZ5Zr5W1UJXmaH88tsWmKoH7CD2x8kff (5회 사용)
**토큰**: 2Z, BONK, DRIFT

**전송 내역**:
- `FQj3FoGz...` ← 2Z (2025-11-27 04:45:43)
- `6duCWkZt...` ← BONK (2025-11-27 04:55:45)
- `7tzjjkgk...` ← DRIFT (2025-11-27 04:51:34)
- `7SmevKfd...` ← DRIFT (2025-11-27 04:56:32)
- `6vfJXorL...` ← DRIFT (2025-11-27 04:57:10)

### 2. GTLRVCP1ocHdLb551qMoevfDx6soPTM7mRCAgpUzDkCe (5회 사용)
**토큰**: 2Z, BONK, DRIFT, JUP, TRUMP

**전송 내역**:
- `EYfSmgMA...` ← 2Z (2025-11-27 04:50:15)
- `29g7f1ZK...` ← BONK (2025-11-27 04:49:02)
- `CnkUNcug...` ← DRIFT (2025-11-27 04:52:03)
- `AHqD9krz...` ← JUP (2025-11-27 04:56:53)
- `9FUCeNpx...` ← TRUMP (2025-11-27 04:46:35)

### 3. 3go9Zq2aKCeSKK5YYb3tAoWENbz8quf6ennHDDQv7BMy (4회 사용)
**토큰**: 2Z, ACS, HUMA, MOODENG

**전송 내역**:
- `EqTn5VVt...` ← 2Z (2025-11-27 04:54:51)
- `8indGV1B...` ← ACS (2025-11-27 04:54:00)
- `8kio4pi8...` ← HUMA (2025-11-27 04:47:53)
- `7wS5JRvr...` ← MOODENG (2025-11-27 04:50:48)

### 4. 4TW5DrFZF9UstxmgHCFZtuziPVTQfjknguyXAHsMhfJV (3회 사용)
**토큰**: BONK, DRIFT, PYTH

**전송 내역**:
- `273Cryay...` ← BONK (2025-11-27 04:55:57)
- `Ba27bfPZ...` ← DRIFT (2025-11-27 04:51:40)
- `6xcBbyG4...` ← PYTH (2025-11-27 04:49:12)

### 5. 9zbEDvAbSp1mjBtDEYyDCkLC3vQmkqW391YNG1d5av2u (1회 사용)
**토큰**: DOOD

**전송 내역**:
- `778TsNF5...` ← DOOD (2025-11-27 04:51:08)

### 6. BkJbee7mfsd4Xj9ejyREx1g1hcBXg98y2ugEJnA6XXcK (1회 사용)
**토큰**: SOL

**전송 내역**:
- `3x5bv7c4...` ← SOL (2025-11-27 04:59:27)

### 7. AjfnzdFfmk4RsUhZpun8nJLPARbjG3mkTCU2TetoZKSp (1회 사용)
**토큰**: SOL

**전송 내역**:
- `8gvRJyf7...` ← SOL (2025-11-27 04:54:48)

## 📈 토큰별 핫월렛 분포

| 토큰 | 핫월렛 개수 | 전송 횟수 |
|------|-----------|----------|
| DRIFT | 3개 | 6회 |
| BONK | 3개 | 3회 |
| 2Z | 3개 | 3회 |
| SOL | 2개 | 2회 |
| ACS | 1개 | 1회 |
| HUMA | 1개 | 1회 |
| MOODENG | 1개 | 1회 |
| JUP | 1개 | 1회 |
| TRUMP | 1개 | 1회 |
| DOOD | 1개 | 1회 |
| PYTH | 1개 | 1회 |

## 🔍 인사이트

### 핫월렛 운영 전략

1. **멀티 토큰 핫월렛 (Top 4)**
   - 여러 토큰을 하나의 핫월렛에서 관리
   - 운영 효율성 우선

2. **단일 토큰 핫월렛 (Bottom 3)**
   - SOL, DOOD 등은 전용 핫월렛 사용
   - 보안 격리 전략

### 해킹 시간대 집중

- **04:45 ~ 05:00**: 대부분의 전송 발생 (15분 내)
- **가장 빠른 전송**: 04:42:40 (SOON 토큰)
- **가장 늦은 전송**: 04:59:27 (SOL 토큰)

### 추적되지 않은 주소 (142개, 88%)

**원인 분석**:
1. **2차, 3차 전송 주소**: 핫월렛 → 중간 지갑 → 해커 주소
2. **시간 범위 밖**: ±6시간 내 트랜잭션 없음
3. **휴면 주소**: 아직 자금이 이동하지 않음
4. **다른 체인 이동**: Wormhole 등 브리지 사용

## 🛠️ 데이터 수집 방법

### 사용 API
- **Helius RPC**: 무제한 요청 (유료)
- **API Key**: `4a6cfaee-cfc6-4ec2-a86e-2946512c54c2`

### 추적 알고리즘
```python
1. wallet-addresses.md에서 170개 주소 파싱
2. 각 주소의 최근 50개 트랜잭션 조회
3. 해킹 시간(2025-11-27 04:42) ±6시간 필터링
4. 첫 번째 트랜잭션의 From 주소 추출 (핫월렛)
5. 중복 제거 및 통계 생성
```

### 스크립트 위치
- `~/clair/clair-service-api-v2/scripts/solana/extract_all_upbit_hot_wallets.py`

## 📦 데이터 파일

### JSON 결과
- **위치**: `/tmp/upbit_hot_wallets_full.json`
- **포함 정보**:
  - 7개 핫월렛 주소 목록
  - 20개 전송 상세 내역 (token, to, from, signature, block_time)
  - 요약 통계

### 활용 방안

1. **TransferAction 생성**
   ```kotlin
   From: 7개 핫월렛 주소
   To: 20개 해커 주소 (추적 성공)
   Network: solana
   BlockTimestamp: 2025-11-27 04:45 ~ 05:00
   ```

2. **나머지 142개 주소 추적**
   - 2차 전송 분석 (해커 주소 → 다음 주소)
   - 시간 범위 확대 (±24시간)
   - Wormhole 브리지 추적

3. **Tag System 통합**
   - 7개 핫월렛: `UPBIT_HOT_WALLET` 태그
   - 20개 해커 주소: `UPBIT_2025_HACK` 태그
   - 나머지 142개: 2차 추적 후 태깅

## ⚠️ 주의사항

### 데이터 정확성
- Helius API 응답 기준 (온체인 검증 필요)
- 공지사항 주소 목록 기준 (업비트 공식)
- 시간대: KST (UTC+9)

### 보안 고려
- API Key는 환경변수로 관리 필요
- 핫월렛 주소 노출 시 보안 위험
- 수사 협조 시에만 공개 권장

### 한계
- 12%만 추적 성공 (시간 제약)
- 2차, 3차 전송은 별도 분석 필요
- Cross-chain 이동 추적 불가 (현재)

## 📅 업데이트 이력

- **2025-11-27**: 초기 수집 완료 (20개 주소 추적)
- **작성자**: Clair Service Team
- **버전**: 1.0

---

**다음 단계**: 142개 미추적 주소 분석 → 2차 전송 패턴 파악 → 최종 도착지 추적
