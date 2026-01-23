#!/bin/zsh

CLAIR_ROOT="$HOME/clair/clair-service-api-v2"
FE_ROOT="$HOME/clair/lambda-clair-fe"
DOCKER_COMPOSE_FILE="$CLAIR_ROOT/integration_test/docker-compose-local.yml"

# Java 21 설정 (전역 JAVA_HOME이 없으면 기본값 사용)
if [[ -z "$JAVA_HOME" ]]; then
  export JAVA_HOME=/opt/homebrew/opt/openjdk@21
  export PATH="$JAVA_HOME/bin:$PATH"
fi

# 서비스별 포트
get_port() {
  case $1 in
    investigation-api) echo 8000 ;;
    batch) echo 8001 ;;
    ai) echo 8002 ;;
    web) echo 3000 ;;
    customer-admin) echo 3001 ;;
    docker) echo "" ;;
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
    all|"") echo "docker investigation-api batch ai web customer-admin" ;;
    app) echo "investigation-api batch ai web customer-admin" ;;
    be) echo "investigation-api batch" ;;
    fe) echo "web customer-admin" ;;
    *) echo "$1" ;;
  esac
}

# Docker Compose 상태 확인
check_docker() {
  if command -v docker-compose &> /dev/null; then
    if docker-compose -f "$DOCKER_COMPOSE_FILE" ps --quiet 2>/dev/null | grep -q .; then
      return 0  # Running
    fi
  fi
  return 1  # Not running
}

# Docker Compose 시작
start_docker() {
  if check_docker; then
    echo "⚠️  docker: 이미 실행 중"
    return
  fi

  echo "🚀 docker: Docker Compose 시작 중..."
  cd "$CLAIR_ROOT/integration_test" && docker-compose -f docker-compose-local.yml up -d > /dev/null 2>&1
  if [ $? -eq 0 ]; then
    echo "✅ docker: Docker Compose 시작됨"
  else
    echo "❌ docker: Docker Compose 시작 실패"
  fi
}

# Docker Compose 중지
stop_docker() {
  if ! check_docker; then
    echo "⚪ docker: 실행 중 아님"
    return
  fi

  cd "$CLAIR_ROOT/integration_test" && docker-compose -f docker-compose-local.yml down > /dev/null 2>&1
  echo "🛑 docker: Docker Compose 중지됨"
}

# Docker Compose 상태
status_docker() {
  if check_docker; then
    echo "✅ docker: UP (Docker Compose)"
    cd "$CLAIR_ROOT/integration_test" && docker-compose -f docker-compose-local.yml ps --format "   {{.Service}}: {{.Status}}"
  else
    echo "❌ docker: DOWN"
  fi
}

# 서비스 시작
start_service() {
  local svc=$1
  local port=$(get_port $svc)
  local log=$(get_log $svc)

  if [[ "$svc" == "docker" ]]; then
    start_docker
    return
  fi

  if lsof -ti:$port > /dev/null 2>&1; then
    echo "⚠️  $svc: 이미 실행 중 (port $port)"
    return
  fi

  case $svc in
    investigation-api)
      (cd "$CLAIR_ROOT" && SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:investigation:api:bootRun > "$log" 2>&1 &)
      ;;
    batch)
      (cd "$CLAIR_ROOT" && SPRING_PROFILES_ACTIVE=local-prd ./gradlew :apps:batch:bootRun > "$log" 2>&1 &)
      ;;
    ai)
      (cd "$CLAIR_ROOT/apps/ai/report-generator" && source .venv/bin/activate && PORT=8002 python main.py > "$log" 2>&1 &)
      ;;
    web)
      (cd "$FE_ROOT" && pnpm run dev --filter=@lambda256/clair-client -- -p 3000 > "$log" 2>&1 &)
      ;;
    customer-admin)
      (cd "$FE_ROOT" && pnpm run dev --filter=@lambda256/clair-customer-admin > "$log" 2>&1 &)
      ;;
  esac

  echo "🚀 $svc: 시작 중... (port $port, log: $log)"
}

# 서비스 중지
stop_service() {
  local svc=$1
  local port=$(get_port $svc)

  if [[ "$svc" == "docker" ]]; then
    stop_docker
    return
  fi

  if lsof -ti:$port > /dev/null 2>&1; then
    lsof -ti:$port | xargs kill -9 2>/dev/null
    echo "🛑 $svc: 중지됨 (port $port)"
  else
    echo "⚪ $svc: 실행 중 아님"
  fi
}

# 서비스 상태
status_service() {
  local svc=$1
  local port=$(get_port $svc)
  local log=$(get_log $svc)

  if [[ "$svc" == "docker" ]]; then
    status_docker
    return
  fi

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

# 서비스 로그
logs_service() {
  local svc=$1
  local log=$(get_log $svc)

  if [[ "$svc" == "docker" ]]; then
    echo "=== docker 로그 ==="
    cd "$CLAIR_ROOT/integration_test" && docker-compose -f docker-compose-local.yml logs --tail=50
    return
  fi

  echo "=== $svc 로그 (최근 50줄) ==="
  tail -50 "$log" 2>/dev/null || echo "로그 파일 없음: $log"
}

# 메인
ACTION=$1
TARGET=$2

if [[ -z "$ACTION" ]]; then
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "  Clair Investigation 서비스 상태"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""

  # Docker Compose 상태
  echo "📦 Docker Compose (Infrastructure)"
  if check_docker; then
    echo "   ✅ Status: UP"
    echo "   📋 Containers:"
    cd "$CLAIR_ROOT/integration_test" && docker-compose -f docker-compose-local.yml ps --format "table {{.Service}}\t{{.State}}\t{{.Status}}" 2>/dev/null | grep -v "^SERVICE" | while read line; do
      echo "      - $line"
    done
    echo "   🌐 Services:"
    echo "      - Elasticsearch: http://localhost:9200"
    echo "      - Kibana:        http://localhost:5601"
    echo "      - PostgreSQL:    localhost:5432"
    echo "      - Redis:         localhost:6379"
  else
    echo "   ❌ Status: DOWN"
  fi
  echo ""

  # Investigation API
  echo "🔧 investigation-api (Spring Boot)"
  local port=$(get_port investigation-api)
  local pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [[ -n "$pid" ]]; then
    local start_time=$(ps -p $pid -o lstart= 2>/dev/null | xargs)
    echo "   ✅ Status: UP (PID: $pid)"
    echo "   🕐 Started: $start_time"
    echo "   🌐 URL: http://localhost:$port"
    echo "   🏥 Health: http://localhost:$port/actuator/health"
    echo "   📝 Log: /tmp/investigation-api.log"
  else
    echo "   ❌ Status: DOWN"
    echo "   🌐 URL: http://localhost:$port (when running)"
  fi
  echo ""

  # Batch
  echo "⚙️  batch (Spring Boot)"
  local port=$(get_port batch)
  local pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [[ -n "$pid" ]]; then
    local start_time=$(ps -p $pid -o lstart= 2>/dev/null | xargs)
    echo "   ✅ Status: UP (PID: $pid)"
    echo "   🕐 Started: $start_time"
    echo "   🌐 URL: http://localhost:$port"
    echo "   🏥 Health: http://localhost:$port/actuator/health"
    echo "   📝 Log: /tmp/batch.log"
  else
    echo "   ❌ Status: DOWN"
    echo "   🌐 URL: http://localhost:$port (when running)"
  fi
  echo ""

  # AI
  echo "🤖 ai (Python FastAPI)"
  local port=$(get_port ai)
  local pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [[ -n "$pid" ]]; then
    local start_time=$(ps -p $pid -o lstart= 2>/dev/null | xargs)
    echo "   ✅ Status: UP (PID: $pid)"
    echo "   🕐 Started: $start_time"
    echo "   🌐 URL: http://localhost:$port"
    echo "   🏥 Health: http://localhost:$port/healthcheck"
    echo "   📝 Log: /tmp/ai.log"
  else
    echo "   ❌ Status: DOWN"
    echo "   🌐 URL: http://localhost:$port (when running)"
  fi
  echo ""

  # Web
  echo "🌐 web (Next.js)"
  local port=$(get_port web)
  local pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [[ -n "$pid" ]]; then
    local start_time=$(ps -p $pid -o lstart= 2>/dev/null | xargs)
    echo "   ✅ Status: UP (PID: $pid)"
    echo "   🕐 Started: $start_time"
    echo "   🌐 URL: http://localhost:$port"
    echo "   📝 Log: /tmp/web.log"
  else
    echo "   ❌ Status: DOWN"
    echo "   🌐 URL: http://localhost:$port (when running)"
  fi
  echo ""

  # Customer Admin
  echo "👤 customer-admin (Next.js)"
  local port=$(get_port customer-admin)
  local pid=$(lsof -ti:$port 2>/dev/null | head -1)
  if [[ -n "$pid" ]]; then
    local start_time=$(ps -p $pid -o lstart= 2>/dev/null | xargs)
    echo "   ✅ Status: UP (PID: $pid)"
    echo "   🕐 Started: $start_time"
    echo "   🌐 URL: http://localhost:$port"
    echo "   📝 Log: /tmp/customer-admin.log"
  else
    echo "   ❌ Status: DOWN"
    echo "   🌐 URL: http://localhost:$port (when running)"
  fi
  echo ""

  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo "  사용법"
  echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
  echo ""
  echo "Actions: start, stop, restart, status, logs"
  echo "Services: docker, investigation-api, batch, ai, web, customer-admin"
  echo "Groups: all, app, be, fe"
  echo ""
  echo "Examples:"
  echo "  $0 start all                    # 전체 시작 (docker → app)"
  echo "  $0 start fe                     # 프론트엔드만 시작"
  echo "  $0 restart investigation-api    # investigation-api 재시작"
  echo "  $0 logs web                     # web 로그"
  echo "  $0 stop app                     # 앱 서비스만 중지 (docker 제외)"
  echo ""
  exit 0
fi

SERVICES=$(expand_group "$TARGET")

for svc in ${=SERVICES}; do
  local port=$(get_port $svc)
  if [[ -z "$port" && "$svc" != "docker" ]]; then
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
