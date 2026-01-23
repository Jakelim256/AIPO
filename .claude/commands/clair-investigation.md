---
description: Clair Investigation 서비스 관리 (start/stop/restart/status/logs)
argument-hint: <action> <service>
---

# Clair Investigation Service Manager

Clair Investigation 로컬 서비스를 관리합니다.

**Action**: $1
**Service**: $2

---

## 서비스 목록

| 서비스 | 포트 | 타입 | 설명 |
|--------|------|------|------|
| `docker` | - | Docker Compose | 사전 요구사항 (PostgreSQL, Redis, etc.) |
| `investigation-api` | 8000 | Spring Boot | Investigation API |
| `batch` | 8001 | Spring Boot | Batch 서비스 |
| `ai` | 8002 | Python FastAPI | AI Report Generator |
| `web` | 3000 | Next.js | Investigation Web Frontend |
| `customer-admin` | 3001 | Next.js | Customer Admin Frontend |

## 서비스 그룹

- `all` = docker + investigation-api + batch + ai + web + customer-admin
- `app` = investigation-api + batch + ai + web + customer-admin (Docker 제외)
- `be` = investigation-api + batch
- `fe` = web + customer-admin

## 사용법

```bash
# 전체 상태 확인
/clair-investigation
/clair-investigation status

# 전체 시작 (Docker → Apps)
/clair-investigation start all

# 앱만 시작 (Docker 제외)
/clair-investigation start app

# 개별 서비스 재시작
/clair-investigation restart investigation-api
/clair-investigation restart batch
/clair-investigation restart ai

# 로그 확인
/clair-investigation logs investigation-api
/clair-investigation logs ai

# 전체 중지
/clair-investigation stop all

# 앱만 중지 (Docker 유지)
/clair-investigation stop app
```

## Actions

- `start`: 서비스 시작 (Docker 먼저, 그 다음 앱)
- `stop`: 서비스 중지
- `restart`: 재시작 (stop → start)
- `status`: 상태 확인 (기본값)
- `logs`: 로그 출력

---

## Task

스크립트를 실행하여 서비스를 관리합니다.

```bash
~/.claude/skills/clair-investigation-trigger/clair-investigation.sh $1 $2
```
