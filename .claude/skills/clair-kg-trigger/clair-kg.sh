#!/bin/zsh

CLAIR_ROOT="$HOME/clair/clair-service-api-v2"

# 서비스별 포트
get_port() {
  case $1 in
    nexy-be) echo 8005 ;;
    nexy-fe) echo 4001 ;;
    kg-ai) echo 8004 ;;
    kg-be) echo 8003 ;;
    kg-fe) echo 4000 ;;
    *) echo "" ;;
  esac
}

# 서비스별 로그
get_log() {
  echo "/tmp/$1.log"
}

# 그룹 확장
expand_group() {
  case $1 in
    all|"") echo "nexy-be nexy-fe kg-ai kg-be kg-fe" ;;
    nexy) echo "nexy-be nexy-fe" ;;
    kg) echo "kg-ai kg-be kg-fe" ;;
    be) echo "nexy-be kg-ai kg-be" ;;
    fe) echo "nexy-fe kg-fe" ;;
    *) echo "$1" ;;
  esac
}

start_service() {
  local svc=$1
  local port=$(get_port $svc)
  local log=$(get_log $svc)

  if lsof -ti:$port > /dev/null 2>&1; then
    echo "⚠️  $svc: 이미 실행 중 (port $port)"
    return
  fi

  case $svc in
    nexy-be)
      (cd "$CLAIR_ROOT/apps/nexy/backend" && source .venv/bin/activate && python main.py > "$log" 2>&1 &)
      ;;
    nexy-fe)
      (cd "$CLAIR_ROOT/apps/nexy/frontend" && PORT=4001 npm run dev > "$log" 2>&1 &)
      ;;
    kg-ai)
      (cd "$CLAIR_ROOT/apps/knowledge-graph/ai-assistant" && source .venv/bin/activate && python main.py > "$log" 2>&1 &)
      ;;
    kg-be)
      (cd "$CLAIR_ROOT" && SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:knowledge-graph:api:bootRun > "$log" 2>&1 &)
      ;;
    kg-fe)
      (cd ~/clair/lambda-clair-fe/apps/knowledge-graph && PORT=4000 npm run start > "$log" 2>&1 &)
      ;;
  esac

  echo "🚀 $svc: 시작 중... (port $port, log: $log)"
}

stop_service() {
  local svc=$1
  local port=$(get_port $svc)

  if lsof -ti:$port > /dev/null 2>&1; then
    lsof -ti:$port | xargs kill -9 2>/dev/null
    echo "🛑 $svc: 중지됨 (port $port)"
  else
    echo "⚪ $svc: 실행 중 아님"
  fi
}

status_service() {
  local svc=$1
  local port=$(get_port $svc)
  local log=$(get_log $svc)

  local pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [[ -n "$pid" ]]; then
    local start_time=$(ps -p $pid -o lstart= 2>/dev/null | xargs)
    echo "✅ $svc: UP (port $port, pid $pid)"
    echo "   시작: $start_time"
    echo "   로그: $log"
  else
    echo "❌ $svc: DOWN"
  fi
}

logs_service() {
  local svc=$1
  local log=$(get_log $svc)

  echo "=== $svc 로그 (최근 50줄) ==="
  tail -50 "$log" 2>/dev/null || echo "로그 파일 없음: $log"
}

# 메인
ACTION=$1
TARGET=$2

if [[ -z "$ACTION" ]]; then
  echo "Usage: $0 <action> [service|group]"
  echo ""
  echo "Actions: start, stop, restart, status, logs"
  echo "Services: nexy-be, nexy-fe, kg-ai, kg-be, kg-fe"
  echo "Groups: all, nexy, kg, be, fe"
  echo ""
  echo "Examples:"
  echo "  $0 status              # 전체 상태"
  echo "  $0 restart kg-be       # kg-be 재시작"
  echo "  $0 logs nexy-be        # nexy-be 로그"
  echo "  $0 restart be          # 백엔드 전체 재시작"
  exit 0
fi

SERVICES=$(expand_group "$TARGET")

for svc in ${=SERVICES}; do
  local port=$(get_port $svc)
  if [[ -z "$port" ]]; then
    echo "❓ 알 수 없는 서비스: $svc"
    continue
  fi

  case $ACTION in
    start)
      start_service "$svc"
      ;;
    stop)
      stop_service "$svc"
      ;;
    restart)
      stop_service "$svc"
      sleep 1
      start_service "$svc"
      ;;
    status)
      status_service "$svc"
      ;;
    logs)
      logs_service "$svc"
      ;;
    *)
      echo "❓ 알 수 없는 액션: $ACTION"
      exit 1
      ;;
  esac
  echo ""
done
