---
description: Clair Investigation 서비스 관리 (start/stop/restart/status/logs) + Docker Compose
argument-hint: <action> <service>
allowed-tools: Bash(pkill:*), Bash(lsof:*), Bash(curl:*), Bash(kill:*), Bash(tail:*), Bash(cat:*), Bash(ps:*), Bash(docker:*), Bash(docker-compose:*)
---

# Clair Investigation Service Manager

**Action**: $1
**Service**: $2

---

## 서비스 정보

| 별칭 | 포트 | 타입 | 경로 | 헬스체크 |
|------|------|------|------|----------|
| `investigation-api` | 8000 | Spring Boot | `apps/investigation/api` | `/actuator/health` |
| `batch` | 8001 | Spring Boot | `apps/batch` | `/actuator/health` |
| `ai` | 8002 | Python FastAPI | `apps/ai/report-generator` | `/healthcheck` |
| `web` | 3000 | Next.js | `lambda-clair-fe/apps/web` | - |
| `customer-admin` | 3001 | Next.js | `lambda-clair-fe/apps/customer-admin` | - |
| `docker` | - | Docker Compose | `integration_test/docker-compose-local.yml` | - |

## 서비스 그룹

- `all` = docker, investigation-api, batch, ai, web, customer-admin
- `app` = investigation-api, batch, ai, web, customer-admin (without docker)
- `be` = investigation-api, batch
- `fe` = web, customer-admin

## 베이스 경로

```
CLAIR_ROOT=~/clair/clair-service-api-v2
```

---

## 서비스별 명령어

### docker (Docker Compose)

```bash
# 시작 (사전 요구사항)
cd $CLAIR_ROOT/integration_test && docker compose -f docker-compose-local.yml up -d

# 중지
cd $CLAIR_ROOT/integration_test && docker compose -f docker-compose-local.yml down

# 상태
cd $CLAIR_ROOT/integration_test && docker compose -f docker-compose-local.yml ps
```

### investigation-api (Spring Boot, port 8000)

```bash
# 시작
cd $CLAIR_ROOT && SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:investigation:api:bootRun > /tmp/investigation-api.log 2>&1 &

# 중지
lsof -ti:8000 | xargs kill -9 2>/dev/null

# 헬스체크
curl -s http://localhost:8000/actuator/health

# 로그
tail -50 /tmp/investigation-api.log
```

### batch (Spring Boot, port 8001)

```bash
# 시작
cd $CLAIR_ROOT && SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:batch:bootRun > /tmp/batch.log 2>&1 &

# 중지
lsof -ti:8001 | xargs kill -9 2>/dev/null

# 헬스체크
curl -s http://localhost:8001/actuator/health

# 로그
tail -50 /tmp/batch.log
```

### ai (Python FastAPI, port 8002)

```bash
# 시작
cd $CLAIR_ROOT/apps/ai/report-generator && source .venv/bin/activate && PORT=8002 python main.py > /tmp/ai.log 2>&1 &

# 중지
lsof -ti:8002 | xargs kill -9 2>/dev/null

# 헬스체크
curl -s http://localhost:8002/healthcheck

# 로그
tail -50 /tmp/ai.log
```

## 로그 위치

| 서비스 | 로그 파일 |
|--------|----------|
| investigation-api | `/tmp/investigation-api.log` |
| batch | `/tmp/batch.log` |
| ai | `/tmp/ai.log` |

---

## Task

### 인자 없이 호출 시 (`/clair-investigation`)

**status** 자동 실행 - 모든 서비스 상태 + Docker Compose 상태 표시

**출력 형식:**

| 서비스 | 상태 | 시작 시간 | 로그 |
|--------|------|----------|------|
| docker | UP/DOWN | - | - |
| investigation-api | UP/DOWN | 01/07 15:30 | /tmp/investigation-api.log |
| batch | UP/DOWN | 01/07 15:31 | /tmp/batch.log |
| ai | UP/DOWN | 01/07 15:32 | /tmp/ai.log |

**+ 사용법 안내 출력:**

```
Usage: /clair-investigation <action> [service]

Actions: start, stop, restart, status, logs
Services: docker, investigation-api, batch, ai
Groups: all, app, be

Examples:
  /clair-investigation restart investigation-api    # investigation-api 재시작
  /clair-investigation logs ai                      # ai 로그
  /clair-investigation start all                    # 전체 시작 (docker → app)
```

### 인자 있을 때

1. **$1** (action) 분석: start, stop, restart, status, logs
2. **$2** (service) 분석: 개별 서비스 또는 그룹
3. 해당 명령어 실행
4. 결과 보고

### Action별 동작

- **start**:
  - `docker` 먼저 시작
  - 서비스 시작 후 헬스체크로 확인
- **stop**: 포트로 프로세스 찾아서 kill (docker는 compose down)
- **restart**: stop 후 start 순차 실행
- **status**: 서비스 상태 + 시작 시간 + 로그 위치 표시
- **logs**: 최근 로그 50줄 출력

### 시작 순서 (start all)

1. Docker Compose 먼저 실행 확인/시작
2. investigation-api 시작
3. batch 시작
4. ai 시작
