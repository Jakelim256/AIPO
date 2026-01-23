---
description: Clair KG/NEXY 서비스 관리 (start/stop/restart/status/logs)
argument-hint: <action> <service>
allowed-tools: Bash(pkill:*), Bash(lsof:*), Bash(curl:*), Bash(kill:*), Bash(tail:*), Bash(cat:*), Bash(ps:*)
---

# Clair KG/NEXY Service Manager

**Action**: $1
**Service**: $2

---

## 서비스 정보

| 별칭 | 포트 | 타입 | 경로 | 헬스체크 |
|------|------|------|------|----------|
| `nexy-be` | 8005 | Python | `apps/nexy/backend` | `/health` |
| `nexy-fe` | 4001 | Next.js | `apps/nexy/frontend` | - |
| `kg-ai` | 8004 | Python | `apps/knowledge-graph/ai-assistant` | `/healthcheck` |
| `kg-be` | 8003 | Spring Boot | `apps/knowledge-graph/api` | `/actuator/health` |
| `kg-fe` | 4000 | React | `~/clair/lambda-clair-fe/apps/knowledge-graph` | - |

## 서비스 그룹

- `all` = nexy-be, nexy-fe, kg-ai, kg-be, kg-fe
- `nexy` = nexy-be, nexy-fe
- `kg` = kg-ai, kg-be, kg-fe
- `be` = nexy-be, kg-ai, kg-be
- `fe` = nexy-fe, kg-fe

## 베이스 경로

```
CLAIR_ROOT=~/clair/clair-service-api-v2
```

---

## 서비스별 명령어

### nexy-be (Python, port 8005)

```bash
# 시작
cd $CLAIR_ROOT/apps/nexy/backend && source .venv/bin/activate && python main.py > /tmp/nexy-be.log 2>&1 &

# 중지
lsof -ti:8005 | xargs kill -9 2>/dev/null

# 헬스체크
curl -s http://localhost:8005/health

# 로그
tail -50 /tmp/nexy-be.log
```

### nexy-fe (Next.js, port 4001)

```bash
# 시작
cd $CLAIR_ROOT/apps/nexy/frontend && PORT=4001 npm run dev > /tmp/nexy-fe.log 2>&1 &

# 중지
lsof -ti:4001 | xargs kill -9 2>/dev/null

# 로그
tail -50 /tmp/nexy-fe.log
```

### kg-ai (Python, port 8004)

```bash
# 시작
cd $CLAIR_ROOT/apps/knowledge-graph/ai-assistant && source .venv/bin/activate && python main.py > /tmp/kg-ai.log 2>&1 &

# 중지
lsof -ti:8004 | xargs kill -9 2>/dev/null

# 헬스체크
curl -s http://localhost:8004/healthcheck

# 로그
tail -50 /tmp/kg-ai.log
```

### kg-be (Spring Boot, port 8003)

```bash
# 시작
cd $CLAIR_ROOT/apps/knowledge-graph/api && SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:knowledge-graph:api:bootRun > /tmp/kg-be.log 2>&1 &

# 중지
lsof -ti:8003 | xargs kill -9 2>/dev/null

# 헬스체크
curl -s http://localhost:8003/actuator/health

# 로그
tail -50 /tmp/kg-be.log
```

### kg-fe (React CRA, port 4000)

```bash
# 시작
cd ~/clair/lambda-clair-fe/apps/knowledge-graph && PORT=4000 npm run start > /tmp/kg-fe.log 2>&1 &

# 중지
lsof -ti:4000 | xargs kill -9 2>/dev/null

# 로그
tail -50 /tmp/kg-fe.log
```

## 로그 위치

| 서비스 | 로그 파일 |
|--------|----------|
| nexy-be | `/tmp/nexy-be.log` |
| nexy-fe | `/tmp/nexy-fe.log` |
| kg-ai | `/tmp/kg-ai.log` |
| kg-be | `/tmp/kg-be.log` |
| kg-fe | `/tmp/kg-fe.log` |

---

## Task

### 인자 없이 호출 시 (`/clair-kg`)

**status** 자동 실행 - 모든 서비스 상태 + 시작 시간 + 로그 위치 표시

```bash
# 각 서비스별 상태 확인
ps -p $(lsof -ti:PORT) -o pid,lstart 2>/dev/null  # 시작 시간
```

**출력 형식:**

| 서비스 | 상태 | 시작 시간 | 로그 |
|--------|------|----------|------|
| nexy-be | UP/DOWN | 12/31 13:38 | /tmp/nexy-be.log |
| ... | ... | ... | ... |

**+ 사용법 안내 출력:**

```
Usage: /clair-kg <action> [service]

Actions: start, stop, restart, status, logs
Services: nexy-be, nexy-fe, kg-ai, kg-be, kg-fe
Groups: all, nexy, kg, be, fe

Examples:
  /clair-kg restart kg-ai    # kg-ai 재시작
  /clair-kg logs nexy-be     # nexy-be 로그
  /clair-kg stop be          # 백엔드 전체 중지
```

### 인자 있을 때

1. **$1** (action) 분석: start, stop, restart, status, logs
2. **$2** (service) 분석: 개별 서비스 또는 그룹
3. 해당 명령어 실행
4. 결과 보고

### Action별 동작

- **start**: 서비스 시작 후 헬스체크로 확인
- **stop**: 포트로 프로세스 찾아서 kill
- **restart**: stop 후 start 순차 실행
- **status**: 서비스 상태 + 시작 시간 + 로그 위치 표시
- **logs**: 최근 로그 50줄 출력

### status 명령어

```bash
# 포트별 PID + 시작 시간 조회
for port in 8005 4001 8004 8003 4000; do
  pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [ -n "$pid" ]; then
    ps -p $pid -o lstart= 2>/dev/null
  fi
done
```
