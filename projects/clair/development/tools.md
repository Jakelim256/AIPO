---
title: Development Tools
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/investigation"
  - "domain/storage"
triggers:
  - "테스트 환경 설정할 때"
  - "ES 직접 쿼리할 때"
  - "API 테스트 스크립트 사용할 때"
related:
  - "../storage/elasticsearch/elasticsearch.md"
  - "../investigation/investigation.md"
---
# Development Tools

## TL;DR

Clair 개발 시 사용하는 유틸리티 도구 모음입니다.
- **Test Utils**: API 테스트를 위한 자동화 스크립트 (사용자 생성, 로그인, 토큰 발급)
- **ES Query Tool**: Elasticsearch 직접 조회 도구 (네트워크별 인덱스 검색, Nested 쿼리)
- **위치**: `scripts/test-utils/`, `scripts/es-query-tool/`

⏱️ Reading time: ~8 minutes

## Overview

Clair 프로젝트에서 개발 및 테스트를 위해 사용하는 유틸리티 도구들입니다. API 테스트, Elasticsearch 쿼리, 데이터 검증 등의 작업을 자동화하여 개발 생산성을 높입니다.

## Test Utils Scripts

**위치**: `scripts/test-utils/`

API 테스트를 위한 유틸리티 스크립트 모음입니다.

### 1. setup_test_environment.py

완전 자동화된 테스트 환경 설정 도구 ⭐

**기능:**
- 테스트 사용자 생성 (testuser1, testuser2)
- Member role 및 workspace 권한 부여
- 로그인 테스트
- 세션 격리 검증

**사용법:**
```bash
python scripts/test-utils/setup_test_environment.py
```

**생성되는 계정:**
- `testuser1@example.com` / `test123`
- `testuser2@example.com` / `test123`
- 두 계정 모두 Member role과 workspace 권한 보유

### 2. encrypt_password.py

RSA 암호화 및 로그인 토큰 발급 도구

**기능:**
- RSA 공개키 조회
- 패스워드 암호화
- 로그인 및 JWT 토큰 반환

**사용법:**
```bash
python scripts/test-utils/encrypt_password.py testuser1@example.com test123 http://localhost:8000
```

**출력:**
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "refreshToken": "..."
}
```

### 3. setup_test_users.sql

테스트 사용자를 PostgreSQL에 직접 생성하는 SQL 스크립트

**사용법:**
```bash
PGPASSWORD='clair1234' psql -h localhost -p 5432 -U clair_admin -d clair < scripts/test-utils/setup_test_users.sql
```

**포함 내용:**
- Member role 생성
- Workspace 권한 부여
- BCrypt 암호화된 패스워드

### 4. generate_bcrypt_hash.py

BCrypt 해시 생성 도구

**사용법:**
```bash
python scripts/test-utils/generate_bcrypt_hash.py test123
```

**출력:**
- BCrypt 해시 값
- SQL INSERT 문 (즉시 사용 가능)

## Elasticsearch Query Tool

**위치**: `scripts/es-query-tool/`

블록체인 데이터를 Elasticsearch에서 직접 조회할 수 있는 경량 HTTP 클라이언트입니다.

### 필수 사항

⚠️ **ES 직접 쿼리 시 반드시 준수:**
- **반드시 `scripts/es-query-tool/es_http_client.py` 사용**
- PRD ES 크레덴셜은 `scripts/es-query-tool/.env` 파일에 설정
- curl이나 다른 방식으로 ES에 직접 접근하지 말 것

### 주요 기능

- ✅ 네트워크별 인덱스 검색 (`ethereum_mainnet_blockchain_transfer_action*`)
- ✅ 다중 인덱스 검색 (전체 네트워크 통합 조회)
- ✅ Nested 쿼리 (Clair 온톨로지 구조)
- ✅ 환경변수 지원 (ES_URL, ES_USER, ES_PASS)

### 빠른 시작

#### 1. Dev ES 설정 (Read-only)

개발 및 조회용 ES 서버:

```bash
export ES_URL="http://clair-es-read.luniverse.com:9200"
export ES_USER="ethan"
export ES_PASS="luniverse1@Q"
```

#### 2. PRD ES 설정 (HTTPS)

local-prd 프로파일용 (권장: `.env` 파일 사용):

```bash
cd scripts/es-query-tool
cp .env.example .env
# .env 파일 편집하여 PRD ES 크레덴셜 입력
```

### CLI 사용법

#### 인덱스 조회

```bash
python scripts/es-query-tool/es_http_client.py indices "tron*"
```

#### 데이터 검색

```bash
python scripts/es-query-tool/es_http_client.py search "ethereum_mainnet_blockchain_transfer_action*" -s 10
```

#### 문서 개수 확인

```bash
python scripts/es-query-tool/es_http_client.py count "tron_mainnet_blockchain_transfer_action*"
```

### Python 코드 통합

```python
from es_http_client import ESHttpClient

# 환경변수 자동 로드 (.env 파일 또는 ES_URL, ES_USER, ES_PASS)
client = ESHttpClient()

# 인덱스 조회
indices = client.indices("tron*")

# 검색 쿼리
result = client.search(
    index="tron_mainnet_blockchain_transfer_action*",
    query={
        "query": {
            "nested": {
                "path": "predicates",
                "query": {
                    "bool": {
                        "must": [
                            {"term": {"predicates.name": "transactionId"}},
                            {"term": {"predicates.value_keyword": "tx_hash"}}
                        ]
                    }
                }
            }
        },
        "size": 10
    }
)
```

### ES 환경별 용도

**Dev ES** (clair-es-read):
- 로컬 개발 시 조회 전용
- 데이터 탐색 및 쿼리 테스트
- 최소한의 데이터 (성능 테스트 부적합)

**PRD ES**:
- local-prd 프로파일
- 실제 프로덕션 데이터 조회
- 접속 정보는 팀 내부에서 공유
- `.env` 파일 사용 권장 (Git 커밋 방지)

## Best Practices

### Test Utils

**✅ 권장:**
- `setup_test_environment.py` 사용으로 완전 자동화
- 테스트 계정은 testuser1, testuser2 사용 (이미 권한 설정됨)
- 토큰 발급 시 `encrypt_password.py` 사용

**❌ 비권장:**
- 수동으로 사용자 생성 (권한 설정 누락 위험)
- production 계정으로 테스트

### ES Query Tool

**✅ 권장:**
- 항상 `es_http_client.py` 사용
- `.env` 파일로 크레덴셜 관리 (Git 커밋 방지)
- 네트워크별 인덱스 패턴 사용 (`ethereum_mainnet_*`)

**❌ 비권장:**
- curl로 직접 ES 접근 (크레덴셜 노출 위험)
- 전체 인덱스 검색 (`*`) - 성능 저하
- 크레덴셜을 코드에 하드코딩

## Troubleshooting

### Test Utils 관련

**문제**: `setup_test_environment.py` 실행 시 사용자 이미 존재 에러

**해결**:
```bash
# PostgreSQL에서 기존 사용자 삭제
PGPASSWORD='clair1234' psql -h localhost -p 5432 -U clair_admin -d clair
DELETE FROM user_account WHERE email IN ('testuser1@example.com', 'testuser2@example.com');
```

**문제**: JWT 토큰 만료

**해결**:
```bash
# 새 토큰 발급
python scripts/test-utils/encrypt_password.py testuser1@example.com test123 http://localhost:8000
```

### ES Query Tool 관련

**문제**: Connection refused

**해결**:
- ES_URL 환경변수 확인
- ES 서버 상태 확인 (VPN 연결 필요 여부)
- `.env` 파일 경로 확인

**문제**: Authentication failed

**해결**:
- ES_USER, ES_PASS 환경변수 확인
- `.env` 파일 크레덴셜 확인

## Related Documentation

### Prerequisites
- 📖 [Investigation API](../investigation/) - API 테스트 대상

### Related Scripts
- 📖 [ES Query Tool README](../../scripts/es-query-tool/es-query-tool.md) - 상세 가이드
  - 두 ES 서버의 차이점 및 사용 시나리오
  - ES 연결 정보 및 인증
  - CLI 사용법 (search, count, indices 등)
  - Python 코드 통합
  - 네트워크별 인덱스 전략
  - 실제 쿼리 예제 (Bitcoin UTXO, Bridge Action 등)
  - Nested 쿼리 패턴

### Related Knowledge
- 📖 [Elasticsearch Data Model](../storage/elasticsearch/data-model.md) - ES 인덱스 구조
- 📖 [Ontology Model](../domain/ontology-model.md) - Predicates 구조

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-22 | Initial documentation |
