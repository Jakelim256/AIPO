---
title: "Label Sync Architecture"
akb_type: node
status: active
tags:
  - "type/node"
  - "domain/lambda-admin"
  - "layer/label-sync"
  - "architecture"
---

# Label Sync Architecture

## TL;DR

- **목적**: Lambda Admin의 마스터 레이블 → 각 Organization 서비스 DB로 동기화
- **핵심 과제**: PostgreSQL Cross-Database 제약 → Application-level 동기화
- **2-Phase Batch Processing**: Phase 1 배치 처리 → Phase 2 개별 재처리 (실패 시)
- **성능 개선**: migration_tracking INSERT 1000배 감소, 실패 레코드만 추적

---

## 시스템 개요

Label Sync는 **Lambda Admin의 마스터 레이블 데이터를 각 Organization의 서비스 DB로 동기화**하는 시스템입니다.

### 핵심 과제와 해결 방법

| 과제 | 해결 방법 |
|------|-----------|
| **Cross-Database 제약** | Application-level 비교 및 동기화 |
| **대용량 데이터** (10M) | 메타데이터 캐싱 + 배치별 비교 |
| **동적 연결 관리** | 1:N Organization DB 연결 정보 |
| **보안** | RSA 암호화 패스워드 저장 |

### 데이터 플로우

```
1. 데이터 플랫폼 팀 → CSV 업로드 (Chainalysis, Elliptic 등)
   ↓
2. lambda_admin.data_label 테이블에 INSERT (label_source='admin')
   ↓
3. Super Admin이 Label Sync 실행
   ↓
4. Organization별 custom_tags 테이블로 동기화
   ↓
5. Investigation API가 custom_tags 조회 (Tag 검색, Graph Enrichment)
```

---

## 2-Phase Batch Processing 철학

### 왜 2-Phase인가?

**문제**: 200,000건 레이블 동기화 시 개별 INSERT마다 `migration_tracking` 레코드 생성 → 200,000개 레코드 생성 → 성능 저하

**해결**: 배치 단위 처리 + 실패 시에만 개별 처리

### Phase 1: 배치 단위 빠른 처리

- 1000건 Batch INSERT/UPDATE 시도
- 성공 시: `migration_tracking` **1건만** INSERT (1000건이 아님!)
- 대부분의 배치가 Phase 1에서 성공 (800개 중 790개)

### Phase 2: 개별 레코드 처리 (Fallback)

- Phase 1 실패 시 자동 진입
- 개별 레코드별 재처리 (1000번 루프)
- 성공/실패 정확히 구분
- `migration_tracking` 1건 + `migration_failed_records` N건 INSERT

### 성능 개선 수치

| 항목 | 기존 | 개선 | 개선율 |
|------|------|------|--------|
| `migration_tracking` INSERT | 200,000개 | 200개 | **1000배 감소** |
| 실패 레코드 추적 | 200,000개 | 실패 건수만 (50개) | **4000배 감소** |
| 동기화 시간 | ~30분 | ~5분 | **6배 향상** |

---

## Database 구조 (Multi-Database)

### PostgreSQL Cross-Database 제약

**문제**: PostgreSQL은 같은 서버 내 다른 Database 간 JOIN이 불가능

```
PostgreSQL Server
├─ Database: lambda_admin (Master)
│   └─ data_label (마스터 레이블, ~200,000개)
│
├─ Database: clair (CLAIR 서비스)
│   └─ custom_tags (5M+ records)
│
└─ Database: les (LES 서비스)
    └─ custom_tags (5M+ records)

❌ SELECT * FROM lambda_admin.data_label JOIN clair.custom_tags
```

**해결**: Application-level에서 양쪽 DB에 별도 연결 후 비교/동기화

### Organization = 런칭된 서비스

- **CLAIR**: PostgreSQL DB `clair` 사용 (자체 custom_tags)
- **LES**: PostgreSQL DB `les` 사용 (자체 custom_tags)
- 각 Organization마다 독립적인 DB와 custom_tags 테이블 보유

---

## 동기화 설계 원칙

### 1. 원본 보존

- lambda_admin.data_label은 절대 수정하지 않음
- 동기화는 단방향 (Master → Organization)

### 2. 서비스 독립성

- 각 Organization은 자체 custom_tags 테이블 사용
- Lambda Admin 장애 시에도 기존 데이터로 서비스 지속 가능

### 3. 부분 실패 허용

- 50건 실패해도 나머지 199,950건은 동기화 완료
- 실패 레코드만 별도 추적하여 재시도 가능

### 4. 추적 가능성

- 모든 동기화 실행은 `migration_log`에 기록
- 배치별 상태는 `migration_tracking`에 기록
- 실패 레코드는 `migration_failed_records`에 상세 기록

---

## Failed Batch Retry 설계

### Organization 자동 식별

**문제**: 실패한 레코드를 어느 Organization DB에 넣을지 어떻게 아나?

**해결**: `execution_id`로 자동 식별

```
1. 동기화 실행 시
   POST /api/v1/label-sync/organizations/1/sync (CLAIR)
   → migration_log에 execution_id 생성
   → organization_id=1, database_name='clair' 함께 저장

2. Retry 버튼 클릭
   POST /api/v1/label-sync/retry-failed/{executionId}

3. Backend 처리
   → execution_id로 organization_id 조회
   → CLAIR DB 연결 생성
   → 해당 Organization DB에만 재시도
```

### 장점

- **효율성**: 50건 실패 시 50건만 재시도 (200,000건 전체 재동기화 불필요)
- **추적성**: `migration_failed_records`에 실패 레코드 상세 이력
- **유연성**: 에러 원인 해결 후 선택적 재시도 가능

---

## 성능 최적화 원칙

### 1. 메타데이터 캐싱

- **문제**: 천만 건 custom_tags 전체 비교 시 응답 시간 5초 이상
- **해결**: `label_sync_status` 테이블로 동기화율 사전 계산
- **개선**: ~5초 → ~50ms (100배 향상)

### 2. 배치별 비교

- **문제**: 200,000건 Master를 한 번에 메모리 로드 시 OOM 위험
- **해결**: 1000건씩 배치 단위 EXISTS 쿼리
- **개선**: 메모리 사용량 ~2GB → ~100MB

### 3. 인덱스 활용

- `custom_tags` 테이블에 `(name, target_id, provider)` UNIQUE 인덱스
- EXISTS 쿼리가 인덱스 스캔으로 처리됨
- **개선**: 쿼리 속도 ~5초 → ~100ms (50배 향상)

### 4. Connection Pool 제한

- Organization당 최대 5개 연결
- Organization DB별 Connection Pool 과다 생성 방지

> **구현 상세** (DDL, Service, Repository): `clair-service-api-v2` repo 참조

---

## 다음 단계

- 상위 Hub로 가려면 → [lambda-admin.md](../lambda-admin.md)
- 4-Layer 아키텍처 → [4-layer-architecture.md](../4-layer-architecture.md)
