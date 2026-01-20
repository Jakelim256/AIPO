---
title: AI Report Generator 기술 노트
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/ai"
---
# AI Report Generator 기술 노트

## TL;DR

- **AI 모델**: Claude Haiku 4.5 (Tool Calling으로 구조화된 JSON 생성)
- **핵심 패턴**: Multiple tool_use blocks → 병합하여 완전한 응답 생성
- **필수**: `AsyncAnthropic` 사용 (동기 클라이언트는 서버 블로킹)
- **로그 위치**: `logs/ai_prompts/`, `logs/ai_responses/`
- **테스트**: `python examples/test_quick.py` → `test_real_server.py`

⏱️ Reading time: ~10 minutes

## Claude Haiku 4.5 Tool Calling

### 개요

Report Writer Agent는 Claude Haiku 4.5의 **Tool Calling** 메커니즘을 사용하여 구조화된 JSON을 생성합니다.

### 핵심 특징

1. **Multiple Tool Use Blocks**: Claude가 각 섹션을 별도의 block으로 반환
2. **Same Tool Name**: 모든 blocks가 동일한 tool name 사용
3. **Incremental Generation**: 섹션별로 순차적으로 생성

### Response 구조

```python
message = await client.messages.create(
    model="claude-haiku-4-5-20251001",
    tools=[{
        "name": "generate_report",
        "description": "Generate a structured report",
        "input_schema": response_schema
    }],
    tool_choice={"type": "tool", "name": "generate_report"},
    messages=[{"role": "user", "content": prompt}]
)

# Response: 여러 개의 tool_use blocks
message.content = [
    ToolUseBlock(type='tool_use', name='generate_report', input={'executive_summary': {...}}),
    ToolUseBlock(type='tool_use', name='generate_report', input={'transaction_flow': {...}}),
    ToolUseBlock(type='tool_use', name='generate_report', input={'final_destinations': {...}}),
    # ...
]
```

### Tool Use Blocks 병합

**올바른 추출 방법**:

```python
merged_result = {}
tool_use_count = 0

for content in message.content:
    if hasattr(content, 'type') and content.type == 'tool_use':
        if content.name == 'generate_report':
            tool_use_count += 1
            result = content.input
            if isinstance(result, dict):
                merged_result.update(result)

logger.info(f"Merged {tool_use_count} tool use blocks")
return merged_result
```

**잘못된 방법** (첫 번째 block만 추출):
```python
# ❌ 이렇게 하면 executive_summary만 반환됨
for content in message.content:
    if content.type == 'tool_use':
        return content.input  # 첫 번째만!
```

---

## AsyncAnthropic 필수 사용

### 문제점

FastAPI는 async 프레임워크입니다. 동기 클라이언트 사용 시 전체 서버가 블로킹됩니다.

```python
# ❌ 동기 클라이언트 - 서버 블로킹!
import anthropic
client = anthropic.Anthropic(api_key=api_key)
message = client.messages.create(...)  # 90초+ 블로킹
```

### 해결책

```python
# ✅ 비동기 클라이언트
import anthropic
client = anthropic.AsyncAnthropic(api_key=api_key)
message = await client.messages.create(...)  # 논블로킹
```

**성능 차이**:
- 동기: Status API 응답 90초+ (Claude 응답 대기)
- 비동기: Status API 응답 0.03초 (즉시 응답)

---

## Prompt Engineering

Tool schema만으로는 완전한 응답을 보장할 수 없습니다. USER PROMPT에 명확한 지시가 필요합니다.

### 필수 지시사항

```markdown
**CRITICAL INSTRUCTIONS**:
1. You MUST generate ALL 6 sections in this tool call:
   executive_summary, transaction_flow, final_destinations,
   risk_assessment, technical_glossary, recommendations
2. DO NOT stop after generating only executive_summary
3. The tool call is INCOMPLETE until ALL 6 fields are populated
4. Incomplete responses will be rejected and you will need to retry
```

---

## 테스트 가이드

### 테스트 스크립트

```bash
# 위치: apps/ai/report-generator/

# 1. 빠른 테스트 (Mock 데이터)
python examples/test_quick.py

# 2. 실제 서버 통합 테스트
python examples/test_real_server.py

# 3. 기존 Task ID로 테스트
python examples/test_real_server_with_task_id.py
```

### cURL 테스트

```bash
# 환경 변수 설정
export TOKEN="eyJhbGciOiJIUzI1NiJ9..."
export TASK_ID="595500a9-12f2-4f10-a628-d681b27272ad"

# Full Report 생성
curl -X POST 'http://localhost:8123/api/v1/reports/generate' \
  -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' \
  -d "{\"task_id\": \"$TASK_ID\", \"report_type\": \"full\"}"
```

### 상태 확인 스크립트

```bash
REPORT_ID="626a2b45-932b-496c-b6ce-ed0daaa1831c"

# 상태 폴링
for i in {1..30}; do
  sleep 3
  STATUS=$(curl -s "http://localhost:8123/api/v1/reports/$REPORT_ID/status" \
    -H "Authorization: Bearer $TOKEN" | jq -r '.data.status')
  PROGRESS=$(curl -s "http://localhost:8123/api/v1/reports/$REPORT_ID/status" \
    -H "Authorization: Bearer $TOKEN" | jq -r '.data.progress')
  echo "[$i] $STATUS - $PROGRESS%"
  [ "$STATUS" = "COMPLETED" ] && break
  [ "$STATUS" = "FAILED" ] && break
done
```

---

## 디버깅 도구

### 디버깅 스크립트

```bash
# AutoTrace 연결 확인
python scripts/debug_autotrace.py

# Task 상태 확인
python scripts/check_autotrace_status.py <task_id>

# Preprocessed 데이터 확인
python scripts/check_preprocessed_data.py

# Cursor API 직접 테스트
python scripts/check_cursor_api.py <task_id>
```

---

## 로그 파일

### 로그 위치

```
logs/
├── report_generator.log           # 메인 로그
├── ai_prompts/                    # AI 프롬프트 (디버깅용)
│   └── 20251119-{report_id}-prompt.txt
├── ai_responses/                  # AI 응답 (디버깅용)
│   ├── 20251119-{report_id}-response_attempt1.json
│   └── anthropic_raw_message_*.txt
├── preprocessed_data/             # 전처리 데이터
│   └── 20251119-{report_id}-preprocessed_data.json
└── final_destinations/            # 최종 도착지
    └── 20251119-{report_id}-final_destinations.json
```

### 로그 검색

```bash
# 특정 report_id 관련 모든 로그
grep "626a2b45" logs/report_generator.log

# AI 관련 로그만
grep "ANTHROPIC" logs/report_generator.log | tail -20

# 에러 로그만
grep "ERROR" logs/report_generator.log | tail -50

# Validation 에러
grep "Validation error" logs/report_generator.log
```

### Raw Message 로깅

```python
import datetime

timestamp = datetime.datetime.now().strftime("%Y%m%d_%H%M%S")
debug_file = f"logs/ai_responses/anthropic_raw_message_{timestamp}.txt"

with open(debug_file, "w") as f:
    f.write(f"=== ANTHROPIC RAW MESSAGE ===\n")
    f.write(f"Model: {self.model}\n")
    f.write(f"Stop Reason: {message.stop_reason}\n")
    f.write(f"Usage: input_tokens={message.usage.input_tokens}, ")
    f.write(f"output_tokens={message.usage.output_tokens}\n")
    f.write(f"Content Blocks: {len(message.content)}\n\n")

    for i, content in enumerate(message.content):
        f.write(f"--- Content Block {i} ---\n")
        f.write(f"Type: {content.type}\n")
        if hasattr(content, 'name'):
            f.write(f"Name: {content.name}\n")
        if hasattr(content, 'input'):
            f.write(f"Input Keys: {list(content.input.keys())}\n")
```

---

## 트러블슈팅

### 1. "Report is IN_PROGRESS" 계속 표시

**확인**:
```bash
grep "{report_id}" logs/report_generator.log | tail -10
```

**일반적인 소요 시간**:
- AutoTrace 데이터 수집: 10-30초
- AI 리포트 생성: 60-90초
- HTML 렌더링: 1-2초
- **총**: 약 1-2분

### 2. "Invalid or expired token"

```bash
# 로컬 테스트용 만료 안 되는 토큰 사용
export TOKEN="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIiwic2NvcGUiOiJpbnRlcm5hbCIsInJvbGVJZCI6WzFdLCJpYXQiOjE3MzU2ODk2MDAsImV4cCI6NDEwMjQ0NDgwMCwianRpIjoiMDAwMDAwMDAtMDAwMC0wMDAwLTAwMDAtMDAwMDAwMDAwMDAwIn0.11Qr4eLN1sj6M4V3zlYjOq0wr3L7f02jwyRnp2B5EJ4"
```

### 3. AI 생성 실패

**확인**:
```bash
# Anthropic API 키 확인
echo $ANTHROPIC_API_KEY

# AI 응답 로그 확인
ls -lht logs/ai_responses/ | head -5
cat logs/ai_responses/anthropic_raw_message_*.txt
```

### 4. Rate limit exceeded

```bash
# 사용량 확인
curl 'http://localhost:8123/api/v1/reports/usage' \
  -H "Authorization: Bearer $TOKEN"

# 환경변수로 제한 늘리기
AI_REPORT_DAILY_LIMIT=100
```

### 5. Database 연결 실패

```bash
# PostgreSQL 연결 확인
psql $DATABASE_URL -c "SELECT 1"

# 테이블 존재 확인
psql $DATABASE_URL -c "\dt ai_report_generation"
```

---

## 코드 참조

| 기능 | 파일 | 위치 |
|-----|------|-----|
| Tool Calling Provider | `agents/ai_providers.py` | AnthropicProvider class |
| Blocks 병합 로직 | `agents/ai_providers.py` | Lines 56-80 |
| Async 초기화 | `agents/ai_providers.py` | Lines 84-95 |
| 디버깅 로깅 | `agents/ai_providers.py` | Lines 164-186 |
| Report Writer | `agents/report_writer.py` | ReportWriterAgent class |
| AutoTrace Client | `processors/autotrace_client.py` | AutoTraceAPIClient class |

---

## Best Practices

1. **테스트 순서**: Quick test → Real server test → Manual test
2. **로그 활용**: 문제 발생 시 raw message 로그 먼저 확인
3. **Rate Limit**: 테스트 시 `DAILY_LIMIT` 증가
4. **토큰 관리**: 로컬은 만료 안 되는 테스트 토큰, 프로덕션은 실제 인증
5. **성능 모니터링**: Status API 응답 시간 추적

---

## 관련 문서

- [README](ai-report-generator.md) - 시스템 개요 및 아키텍처
- [API 사용 가이드](api_usage_guide.md) - 엔드포인트, 인증, 예제
