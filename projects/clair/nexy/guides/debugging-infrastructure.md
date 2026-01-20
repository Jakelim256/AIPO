---
title: NEXY Debugging Infrastructure
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/nexy"
---
# NEXY Debugging Infrastructure

## TL;DR

- **용도**: **NEXY API 호출** → **SSE 파싱** → **로그 수집** → **AI 사고 흐름 분석**까지 자동화
- **스크립트**: `scripts/nexy-debug/nexy_debug.py`
- **핵심 기능**: AI 사고 흐름 (**thought** → **query** → **result** → **evaluation**) 추적 및 **문제점 자동 탐지**
- **출력**: 구조화된 디버그 세션 + **`thinking_flow.md`** 리포트
- **연동**: **LangSmith** 트레이스 URL 자동 생성

---

## ⚡ Quick Reference (AI 용)

### 핵심 명령어

```bash
# 1. 디버그 세션 실행
python scripts/nexy-debug/nexy_debug.py "질문"

# 2. AI 사고 흐름 분석 (기존 세션)
python scripts/nexy-debug/thinking_analyzer.py debug_sessions/<세션ID>

# 3. 문제점 빠른 확인
cat debug_sessions/<세션ID>/analysis/thinking_flow.md | grep -A 30 "발견된 문제점"

# 4. JSON에서 error만 추출
jq '.issues[] | select(.severity == "error")' debug_sessions/<세션ID>/analysis/thinking_flow.json
```

### 핵심 출력 파일

| 파일 | 용도 | 우선 확인 |
|------|------|----------|
| `thinking_flow.md` | AI 사고 흐름 + 문제점 | ⭐ 최우선 |
| `thinking_flow.json` | 프로그래밍 처리용 | 자동화 시 |
| `summary.md` | 세션 요약 | 빠른 개요 |
| `sse_events.json` | 원본 SSE 이벤트 | 상세 디버깅 |

### Issue 심각도 해석

| 심각도 | 아이콘 | 의미 | 조치 |
|--------|--------|------|------|
| 🔴 error | `severity: "error"` | **즉시 수정 필요** - AI 로직 결함 | 코드 수정 필수 |
| 🟡 warning | `severity: "warning"` | **주의 관찰** - 비효율 또는 잠재적 문제 | 최적화 권장 |

### 문제 유형별 대응

| Issue Type | 의미 | 대응 방안 |
|------------|------|----------|
| `forced_termination` | 불만족 상태로 강제 종료 | max_iterations 증가 또는 종료 조건 완화 |
| `unresolved_missing_data` | 필요 데이터 미조회 | plan_next_query 로직에서 missing_data 반영 |
| `duplicate_query` | 동일 쿼리 반복 | 쿼리 중복 체크 로직 추가 |
| `thought_action_mismatch` | 사고-행동 불일치 | 프롬프트 개선 |
| `low_data_high_confidence` | 0건 결과에 높은 신뢰도 | confidence 계산 로직 검토 |

---

## Architecture

```
┌─────────────────────────────────────────────────────────────────────────┐
│                         nexy_debug.py (CLI)                             │
├─────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  1. API 호출        2. SSE 파싱         3. 로그 수집      4. 분석       │
│  ┌──────────┐      ┌──────────┐       ┌──────────┐     ┌──────────┐   │
│  │ httpx    │ ───▶ │SSEParser │ ───▶  │LogCollect│ ──▶ │Analyzer  │   │
│  │ SSE      │      │          │       │or        │     │          │   │
│  └──────────┘      └──────────┘       └──────────┘     └──────────┘   │
│       │                 │                  │                │          │
│       ▼                 ▼                  ▼                ▼          │
│  sse_raw.txt     sse_events.json    nexy_logs/       analysis/        │
│                                     kg_ai_logs/      summary.md       │
│                                                      thinking_flow.md │
│                                                                         │
└─────────────────────────────────────────────────────────────────────────┘
```

---

## AI Thinking Flow Analysis

### 개요

AI의 **사고 흐름(Thinking Flow)**을 자동 추출하여 합리성을 검증합니다.

```
┌────────────────────────────────────────────────────────────────────────┐
│                         반복 N의 사고 흐름                             │
├────────────────────────────────────────────────────────────────────────┤
│                                                                        │
│  1. THOUGHT (사고)           2. QUERY (쿼리)         3. RESULT (결과)  │
│  ┌─────────────────┐        ┌─────────────────┐     ┌─────────────────┐│
│  │ "사용자가 경기도 │  ───▶  │ task_type:      │ ──▶ │ status: success ││
│  │  캠페인 정보를   │        │   get_adspends  │     │ count: 8건      ││
│  │  요청했으므로..."│        │ filters:        │     │ time: 3.88s     ││
│  └─────────────────┘        │   {gyeonggi}    │     └─────────────────┘│
│           │                 └─────────────────┘            │           │
│           │                                                 │           │
│           └──────────── 4. EVALUATION (평가) ◀──────────────┘           │
│                        ┌─────────────────────┐                         │
│                        │ satisfied: false    │                         │
│                        │ confidence: 0.7     │                         │
│                        │ missing_data:       │                         │
│                        │   - 다른 지역 데이터│                         │
│                        │ next_action: query  │                         │
│                        └─────────────────────┘                         │
└────────────────────────────────────────────────────────────────────────┘
```

### 주요 컴포넌트

#### ThinkingStep (반복 단계)

각 반복(iteration)에서 추출되는 AI 사고 단계:

| 필드 | 설명 | 소스 |
|------|------|------|
| `thought` | AI의 사고 과정 | `plan_next_query` → `thought` |
| `query_task_type` | 쿼리 타입 | `plan_next_query` → `query.task_type` |
| `query_goal` | 쿼리 목표 | `plan_next_query` → `query.goal` |
| `query_filters` | 쿼리 필터 | `plan_next_query` → `query.filters` |
| `result_count` | 결과 건수 | KG AI `thinking_query` → `result_count` |
| `execution_time` | 실행 시간 | KG AI `thinking_query` → `execution_time` |
| `reflection` | 결과 성찰 | `reflect_on_result` → `reflection` |
| `is_satisfied` | 만족 여부 | `evaluate_satisfaction` → `is_satisfied` |
| `confidence` | 신뢰도 | `evaluate_satisfaction` → `confidence` |
| `reasoning` | 평가 이유 | `evaluate_satisfaction` → `reasoning` |
| `missing_data` | 부족한 데이터 | `evaluate_satisfaction` → `missing_data` |
| `next_action` | 다음 액션 | `evaluate_satisfaction` → `next_action` |

#### 자동 탐지 문제점 (Issue Types)

| 문제 유형 | 심각도 | 탐지 로직 | 의미 |
|----------|--------|----------|------|
| `duplicate_query` | 🟡 warning | 연속된 반복에서 동일 goal + filters | 동일한 쿼리 반복 실행 (비효율) |
| `unresolved_missing_data` | 🔴 error | missing_data가 다음 쿼리에서 미해결 | 필요한 데이터를 조회하지 않음 |
| `thought_action_mismatch` | 🟡 warning | thought에서 언급한 내용이 query에 미반영 | 생각과 행동의 불일치 |
| `forced_termination` | 🔴 error | 모든 반복이 is_satisfied=false인데 종료 | 불만족 상태로 강제 종료 |
| `low_data_high_confidence` | 🟡 warning | result_count=0인데 confidence=1.0 | 데이터 없이 높은 신뢰도 |

### 출력 파일

#### thinking_flow.md (Human-readable)

```markdown
# 🧠 AI 사고 흐름 분석

## 질문: "경기도 지역 캠페인 어때?"

---

## 📍 반복 1

### 🤔 AI의 사고
> "사용자는 경기도 지역 캠페인에 대한 정보를 요청했습니다. 먼저 광고 지출과 전환율 데이터를 조회합니다."

### 📝 생성된 쿼리
- **task_type**: get_adspends
- **goal**: 경기도 지역 캠페인의 광고 지출 및 전환율 파악
- **filters**: `{"targetRegion": "gyeonggi"}`

### 📊 실행 결과
- **결과**: 8건 (3.88초)
- **KG AI 상태**: success (1 attempt, confidence: 1.0)

### 💭 결과 성찰
> "경기도 지역의 4개 캠페인 광고 지출 데이터를 확인했습니다..."

### ⚖️ 평가
- **만족**: ❌ 아니오
- **신뢰도**: 0.70
- **이유**: "비교 가능한 데이터가 없어 패턴 분석 불가"
- **부족한 데이터**:
  - 다른 지역 캠페인 데이터
  - 이전 기간 데이터

---

## ⚠️ 발견된 문제점

### 🔴 [ERROR] 미해결 missing_data
**설명**: "다른 지역 캠페인 데이터"가 5번 반복 모두 요청되었으나 해결되지 않음
**관련 반복**: 1, 2, 3, 4, 5
**권장 조치**: 쿼리 계획에서 다른 지역 데이터 조회 로직 추가 필요

### 🟡 [WARNING] 중복 쿼리
**설명**: 반복 2-3에서 동일한 쿼리가 실행됨
**관련 반복**: 2, 3
**세부 정보**:
- goal: "연말감사-특가-9 CPA 계산"
- filters: 동일
```

#### thinking_flow.json (Machine-readable)

```json
{
  "question": "경기도 지역 캠페인 어때?",
  "total_iterations": 5,
  "steps": [
    {
      "iteration": 1,
      "thought": "사용자는 경기도 지역 캠페인...",
      "query": {
        "task_type": "get_adspends",
        "goal": "경기도 지역 캠페인의 광고 지출...",
        "filters": {"targetRegion": "gyeonggi"}
      },
      "result": {
        "count": 8,
        "execution_time": "3.88s",
        "kg_ai_status": "success"
      },
      "evaluation": {
        "is_satisfied": false,
        "confidence": 0.70,
        "reasoning": "비교 가능한 데이터가 없어...",
        "missing_data": ["다른 지역 캠페인 데이터"],
        "next_action": "query"
      }
    }
  ],
  "issues": [
    {
      "type": "unresolved_missing_data",
      "severity": "error",
      "description": "\"다른 지역 캠페인 데이터\"가 5번 요청되었으나 미해결",
      "iterations": [1, 2, 3, 4, 5]
    }
  ],
  "summary": {
    "has_issues": true,
    "issue_count": 2,
    "error_count": 1,
    "warning_count": 1
  }
}
```

### 분석 활용 가이드

#### 1. 빠른 문제 확인

```bash
# thinking_flow.md의 "발견된 문제점" 섹션 확인
cat debug_sessions/최신세션/analysis/thinking_flow.md | grep -A 20 "발견된 문제점"
```

#### 2. 특정 문제 유형 필터링

```bash
# JSON에서 error 수준 문제만 추출
cat debug_sessions/최신세션/analysis/thinking_flow.json | \
  jq '.issues[] | select(.severity == "error")'
```

#### 3. 중복 쿼리 패턴 분석

```bash
# 중복 쿼리가 있는 세션 찾기
for dir in debug_sessions/*/; do
  if grep -q "duplicate_query" "$dir/analysis/thinking_flow.json" 2>/dev/null; then
    echo "중복 쿼리 발견: $dir"
  fi
done
```

#### 4. AI 성찰 품질 검토

`thinking_flow.md`에서 각 반복의 **💭 결과 성찰** 섹션을 통해:
- AI가 결과를 올바르게 해석했는지
- 다음 행동 계획이 합리적인지
- missing_data가 실제로 필요한 데이터인지 검증

---

## Log Sources

### NEXY Backend (Port 8005)

```
apps/nexy/backend/logs/
├── nexy_backend.log              # 메인 애플리케이션 로그
├── gemini/                       # Gemini LLM 프롬프트/응답
│   ├── *_plan_queries_*.txt      # 쿼리 계획 프롬프트
│   ├── *_plan_queries_*.json     # 쿼리 계획 응답
│   ├── *_plan_next_query_*.txt   # 다음 쿼리 계획 프롬프트
│   ├── *_evaluate_satisfaction_* # 만족도 평가
│   ├── *_synthesize_*            # 결과 종합
│   └── *_reflect_on_result_*     # 결과 반영
├── a2a/                          # Agent-to-Agent 통신 로그
└── kg_ai/                        # KG AI 처리 로그
```

### KG AI Assistant (Port 8004)

```
apps/knowledge-graph/ai-assistant/logs/
├── ai-assistant.log              # 메인 로그
├── gemini/                       # NL2SPARQL 프롬프트/응답
│   ├── *_nl2sparql_prompt.txt    # SPARQL 생성 프롬프트
│   ├── *_nl2sparql_response.json # SPARQL 생성 응답
│   └── *_thinking_query_*        # 사고 과정 로그
├── a2a/                          # A2A 처리 로그
└── thinking_query/               # 재시도 추적 로그
```

### LangSmith

- **Project**: `nexy`
- **Tracing**: 활성화됨
- **URL**: `https://smith.langchain.com/o/{org}/projects/p/{project}`

---

## SSE Event Types

NEXY API는 Server-Sent Events로 실시간 응답을 스트리밍합니다:

| Event Type | Description | Key Fields |
|------------|-------------|------------|
| `start` | 세션 시작 | `session_id` |
| `planning` | 쿼리 계획 중 | `message` |
| `plan_complete` | 쿼리 계획 완료 | `queries[]` |
| `executing` | 쿼리 실행 중 | `query`, `iteration` |
| `query_result` | 쿼리 결과 | `result`, `graph_update`, `reflection` |
| `evaluating` | 결과 평가 | `evaluation` |
| `thinking` | 인사이트 생성 중 | `message` |
| `insight` | 최종 인사이트 | `message`, `insights[]`, `ux_actions[]`, `reasoning_chains[]` |
| `done` | 완료 | - |
| `error` | 에러 | `error`, `message` |

### query_result 이벤트 상세

```json
{
  "event": "query_result",
  "data": {
    "iteration": 1,
    "query": {
      "goal": "경기도 지역 캠페인 조회",
      "task_type": "SPARQL_QUERY"
    },
    "result": {
      "status": "success",
      "confidence": 0.85,
      "goal": "Campaign 정보 조회 완료",
      "data": [...]
    },
    "graph_update": {
      "action": "add",
      "nodes": [...],
      "edges": [...]
    },
    "reflection": "5개의 경기도 캠페인을 성공적으로 조회했습니다..."
  }
}
```

---

## Quick Start

### 1. 기본 사용

```bash
cd ~/clair/clair-service-api-v2

# 질문 실행 및 디버깅 데이터 수집
python scripts/nexy-debug/nexy_debug.py "경기도 지역 캠페인 진행중인거 좀 어때?"
```

### 2. 출력 예시

```
📡 NEXY API 호출 중...
✅ SSE 스트림 수신 완료 (12개 이벤트)
📁 로그 수집 중...
  - NEXY Gemini logs: 8개 파일
  - KG AI logs: 3개 파일
📊 분석 완료

📂 결과 저장됨: ./debug_sessions/20251212_104530_경기도지역/
🔗 LangSmith: https://smith.langchain.com/...
```

### 3. CLI 옵션

```bash
# 출력 디렉토리 지정
python scripts/nexy-debug/nexy_debug.py "질문" --output ./my_sessions/

# 상세 모드 (실시간 이벤트 출력)
python scripts/nexy-debug/nexy_debug.py "질문" --verbose

# 세션 목록 보기
python scripts/nexy-debug/nexy_debug.py --list

# 특정 세션 보기
python scripts/nexy-debug/nexy_debug.py --view 20251212_104530

# 로그 정리 (7일 이상)
python scripts/nexy-debug/nexy_debug.py --cleanup --days 7
```

---

## Output Structure

```
debug_sessions/
└── 20251212_104530_경기도지역/
    ├── metadata.json              # 세션 메타데이터
    ├── sse_events.json            # 파싱된 SSE 이벤트
    ├── sse_raw.txt                # 원본 SSE 스트림
    │
    ├── nexy_logs/                 # NEXY Backend 관련 로그
    │   ├── gemini/                # Gemini 프롬프트/응답
    │   ├── a2a/                   # A2A 통신 로그
    │   └── backend.log            # 시간대별 백엔드 로그
    │
    ├── kg_ai_logs/                # KG AI Assistant 관련 로그
    │   ├── gemini/                # NL2SPARQL 프롬프트/응답
    │   ├── thinking_query/        # 재시도 로그
    │   └── assistant.log          # 시간대별 로그
    │
    ├── analysis/                  # 분석 결과
    │   ├── timeline.json          # 이벤트 타임라인
    │   ├── query_flow.json        # 쿼리 실행 흐름
    │   ├── summary.md             # 사람이 읽기 좋은 요약
    │   ├── thinking_flow.md       # AI 사고 흐름 (Human-readable)
    │   └── thinking_flow.json     # AI 사고 흐름 (Machine-readable)
    │
    └── langsmith_url.txt          # LangSmith 트레이스 URL
```

### metadata.json

```json
{
  "session_id": "20251212_104530",
  "question": "경기도 지역 캠페인 진행중인거 좀 어때?",
  "start_time": "2025-12-12T10:45:30.123456",
  "end_time": "2025-12-12T10:45:45.789012",
  "duration_seconds": 15.67,
  "total_events": 12,
  "total_iterations": 4,
  "success_queries": 3,
  "failed_queries": 1,
  "final_confidence": 0.85
}
```

### analysis/summary.md

```markdown
## 세션 요약

- **질문**: "경기도 지역 캠페인 진행중인거 좀 어때?"
- **총 반복**: 4회
- **성공한 쿼리**: 3개
- **실패한 쿼리**: 1개 (재시도 후 성공)
- **최종 신뢰도**: 0.85
- **총 소요 시간**: 15.67초

### 쿼리 흐름

1. [SUCCESS] 경기도 지역 캠페인 조회 (5건)
2. [FAILED] 상품 재고 조회 (0건) - "Entity not found"
3. [SUCCESS] 상품 재고 재조회 (5건)
4. [SUCCESS] 재고 상태 분석 (5건)

### 발견된 문제

- iteration 2에서 쿼리 실패: clair:promotedProduct JOIN 실패
- SimpleQueryOptimizer가 Product를 먼저 조회하려 함

### 인사이트

5개의 경기도 지역 캠페인이 진행 중입니다:
- MLB 모자 (재고 충분)
- 갤럭시 S24 Ultra (재고 주의 필요)
...
```

---

## Script Components

### 1. nexy_debug.py (Main CLI)

메인 진입점. 모든 기능을 통합 관리.

```python
# 주요 기능
- NEXY API 호출 (SSE 스트리밍)
- 로그 수집 오케스트레이션
- 결과 저장 및 분석 트리거
```

### 2. sse_parser.py (SSE Parser)

SSE 스트림을 파싱하여 구조화된 이벤트로 변환.

```python
class SSEParser:
    def parse_stream(self, response) -> List[SSEEvent]
    def extract_graph_updates(self, events) -> List[GraphUpdate]
    def extract_insights(self, events) -> List[Insight]
```

### 3. log_collector.py (Log Collector)

타임스탬프 기반으로 관련 로그 수집.

```python
class LogCollector:
    def collect_nexy_logs(self, start_time, end_time) -> Dict
    def collect_kg_ai_logs(self, start_time, end_time) -> Dict
    def collect_gemini_prompts(self, start_time, end_time) -> List
```

### 4. analyzer.py (Session Analyzer)

디버그 세션 분석 및 요약 생성.

```python
class SessionAnalyzer:
    def create_timeline(self, events, logs) -> Timeline
    def generate_summary(self, session) -> str
    def get_langsmith_url(self, session_id) -> str
```

### 5. config.py (Configuration)

경로, URL 등 설정 관리.

```python
class Config:
    NEXY_API_URL = "http://localhost:8005"
    NEXY_LOGS_DIR = "apps/nexy/backend/logs"
    KG_AI_LOGS_DIR = "apps/knowledge-graph/ai-assistant/logs"
    OUTPUT_DIR = "debug_sessions"
    LANGSMITH_PROJECT = "nexy"
```

### 6. thinking_analyzer.py (Thinking Flow Analyzer)

AI 사고 흐름 분석 및 문제점 자동 탐지.

```python
class ThinkingFlowAnalyzer:
    def extract_thinking_flow(self) -> list[ThinkingStep]
        """Gemini 로그에서 사고 흐름 추출"""

    def detect_issues(self, flow: list[ThinkingStep]) -> list[Issue]
        """5가지 문제 유형 자동 탐지"""

    def generate_thinking_report(self) -> str
        """Markdown 리포트 생성"""

    def save_thinking_analysis(self) -> None
        """thinking_flow.md, thinking_flow.json 저장"""
```

---

## Timestamp-based Log Filtering

로그 파일명에서 타임스탬프를 추출하여 세션 시간대의 로그만 수집:

```
파일명 형식: YYYYMMDD_HHMMSS_microseconds_context_type.ext

예시:
20251212_104530_123456_plan_queries_prompt.txt
20251212_104530_123456_plan_queries_response.json
```

```python
def extract_timestamp(filename: str) -> datetime:
    """파일명에서 타임스탬프 추출"""
    # 20251212_104530_123456 형식 파싱
    match = re.match(r"(\d{8})_(\d{6})_(\d+)", filename)
    if match:
        date_str, time_str, micros = match.groups()
        return datetime.strptime(f"{date_str}_{time_str}", "%Y%m%d_%H%M%S")
    return None
```

---

## LangSmith Integration

### 환경변수 확인

```bash
# .env 파일 또는 환경변수
LANGSMITH_TRACING=true
LANGSMITH_PROJECT=nexy
LANGSMITH_API_KEY=lsv2_pt_...
```

### 트레이스 URL 생성

```python
def get_langsmith_url(session_id: str) -> str:
    """세션 ID로 LangSmith 트레이스 URL 생성"""
    base_url = "https://smith.langchain.com"
    # 시간대 기반 필터링
    return f"{base_url}/o/default/projects/p/nexy?filter=start_time>{session_start}"
```

---

## Debugging Workflow

### 1. 문제 발생 시

```bash
# 1. 디버그 세션 실행
python scripts/nexy-debug/nexy_debug.py "문제가 발생한 질문"

# 2. 결과 확인
cat debug_sessions/최신세션/analysis/summary.md

# 3. 실패한 쿼리 확인
cat debug_sessions/최신세션/sse_events.json | jq '.[] | select(.event=="query_result" and .data.result.status!="success")'

# 4. 관련 Gemini 프롬프트 확인
ls debug_sessions/최신세션/nexy_logs/gemini/
cat debug_sessions/최신세션/nexy_logs/gemini/*_plan_next_query_prompt.txt

# 5. KG AI NL2SPARQL 확인
cat debug_sessions/최신세션/kg_ai_logs/gemini/*_nl2sparql_response.json
```

### 2. 비교 디버깅

```bash
# 같은 질문, 다른 결과 비교
python scripts/nexy-debug/nexy_debug.py "질문" --output ./session_a/
# ... 코드 수정 ...
python scripts/nexy-debug/nexy_debug.py "질문" --output ./session_b/

# 차이점 비교
diff session_a/sse_events.json session_b/sse_events.json
```

---

## 프롬프트 최적화 가이드

### 문제 진단 워크플로우

```mermaid
stateDiagram-v2
    [*] --> DetectIssue: L1 테스트 실패
    DetectIssue --> AnalyzeLog: Gemini 로그 확인
    AnalyzeLog --> IdentifyPattern: 쿼리 패턴 분석
    IdentifyPattern --> UpdateOntology: important_notes 추가
    UpdateOntology --> AddExamples: Few-shot 예제 추가
    AddExamples --> RegeneratePrompt: generate_system_prompt.py 실행
    RegeneratePrompt --> RestartService: KG AI 재시작
    RestartService --> Verify: L1+L2+L3 검증
    Verify --> Success: 성공
    Verify --> DetectIssue: 실패 시 반복
    Success --> [*]
```

**진단 레벨:**
- **L1**: API 응답 확인 - `graph_data`가 비어있는가?
- **L2**: Gemini 로그 확인 - 쿼리가 올바른가?
- **L3**: Elasticsearch 쿼리 확인 - 데이터가 존재하는가?

### Case Study: Wildcard 이슈

**문제 상황:**
```bash
# 사용자 쿼리: "서울 지역 캠페인 조회"
# 응답: campaigns: [] (빈 배열)
# ES에는 15개 캠페인 존재 (seoul_gangnam, seoul_songpa 등)
```

**원인 (L2 Gemini 로그):**
```json
// Gemini가 생성한 잘못된 쿼리
{
  "clair:targetRegion": {
    "value": "https://clairx.ai/Place/seoul"  // ❌ Wildcard 누락
  }
}
```

**해결 방법:**

1. **Ontology에 important_notes 추가**
```json
// prompts/ontologies/advertising.json
{
  "important_notes": [
    "⭐ 광역시/도 단위 검색 시 반드시 wildcard(*) 사용. ✅ seoul* ❌ seoul"
  ]
}
```

2. **프롬프트 재생성 & 서비스 재시작**
```bash
cd apps/knowledge-graph/ai-assistant/prompts
python generate_system_prompt.py
lsof -ti:8004 | xargs kill 2>/dev/null
python main.py > /tmp/kg-ai-assistant.log 2>&1 &
```

3. **검증**
```bash
# L1: API 테스트
curl -s -X POST http://localhost:8005/api/v1/chat \
  -d '{"message": "서울 캠페인"}' | jq '.graph_data.campaigns | length'
# 15 → 성공

# L2: Gemini 로그
tail -50 logs/gemini_$(date +%Y%m%d).log | grep "seoul\*"
# "value": "https://clairx.ai/Place/seoul*" → 성공
```

---

## Best Practices

### 프롬프트 설계
- ✅ 중요 규칙은 **상단 30줄 이내** 배치
- ✅ Few-shot 예제 **3-5개** 추가 (엣지 케이스 포함)
- ✅ 프롬프트 길이 **1000줄 이하** 유지

### 테스팅
- ✅ **L1 → L2 → L3** 순차 검증
- ✅ **10회 반복 테스트**로 일관성 확인
- ✅ Wildcard 적용률 **80% 이상** 목표

### 디버깅
- ✅ `thinking_flow.md` **먼저 확인** (자동 분석 결과)
- ✅ Gemini 로그 확인 (L2)
- ✅ ES 쿼리 직접 실행 (L3)

---

## FAQ

**Q: thinking_flow.md에서 error가 발견되면?**
A: 해당 Issue Type의 대응 방안 참고 (Quick Reference 섹션). `forced_termination`은 max_iterations 증가, `unresolved_missing_data`는 plan_next_query 로직 수정.

**Q: Wildcard가 적용되지 않는 이유는?**
A: 프롬프트에서 규칙이 너무 아래 위치했거나 Few-shot 예제 없음. `important_notes`를 상단으로 이동하고 예제 추가.

**Q: Gemini 로그 위치?**
A: `apps/knowledge-graph/ai-assistant/logs/gemini_YYYYMMDD.log` 또는 디버그 세션의 `kg_ai_logs/gemini/`

**Q: 프롬프트 재생성 후 변경 미반영?**
A: KG AI Assistant 재시작 필수. `lsof -ti:8004 | xargs kill` 후 `python main.py`

---

## Dependencies

```
httpx>=0.25.0       # HTTP 클라이언트 (SSE 지원)
click>=8.0.0        # CLI 프레임워크
rich>=13.0.0        # 터미널 출력 포맷팅
pydantic>=2.0.0     # 데이터 검증
python-dateutil     # 타임스탬프 파싱
```

---

## 다음 단계

- SSE 스트리밍 구현 상세를 알고 싶다면 → [Streaming Guide](./streaming-guide.md)
- A2A 통신 구조를 이해하고 싶다면 → [KG AI Assistant Integration](./kg-ai-assistant-integration.md)
- 재시도 로직 구현을 확인하고 싶다면 → [Retry Architecture](./retry-architecture.md)

---

**Last Updated**: 2025-12-27 | **Version**: 2.0
