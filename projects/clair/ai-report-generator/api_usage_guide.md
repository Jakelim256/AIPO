---
title: AI Report Generator API 사용 가이드
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/ai"
---
# AI Report Generator API 사용 가이드

## TL;DR

- **Base URL**: `localhost:8123` (local) / `clair-ai-report-generator.luniverse.com` (prd)
- **인증**: **JWT Bearer Token** (Internal scope 권장)
- **핵심 API**: `POST /api/v1/reports/generate` → `GET /status` → `GET /{id}?format=html`
- **처리 시간**: **Full 60-90초**, **Targeted 45-70초**
- **일일 한도**: **3개/사용자**

⏱️ Reading time: ~10 minutes

## Base URL

| 환경 | URL |
|-----|-----|
| Local | `http://localhost:8123` |
| DEV | `https://clair-ai-report-generator-dev.luniverse.com` |
| PRD | `https://clair-ai-report-generator.luniverse.com` |

## 인증

모든 API는 JWT Bearer Token 인증이 필요합니다.

```bash
curl -X POST "http://localhost:8123/api/v1/reports/generate" \
  -H "Authorization: Bearer YOUR_TOKEN_HERE" \
  -H "Content-Type: application/json" \
  -d '{"task_id": "...", "report_type": "full"}'
```

### Internal Token (AI Report Generator용)

AI Report Generator는 `scope: "internal"` 토큰을 사용하여 모든 사용자의 task에 접근합니다.

```bash
# .env 파일에 설정
CLAIR_API_KEY="eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIiwic2NvcGUiOiJpbnRlcm5hbCIsInJvbGVJZCI6WzFdLCJpYXQiOjE3MzU2ODk2MDAsImV4cCI6NDEwMjQ0NDgwMCwianRpIjoiMDAwMDAwMDAtMDAwMC0wMDAwLTAwMDAtMDAwMDAwMDAwMDAwIn0.11Qr4eLN1sj6M4V3zlYjOq0wr3L7f02jwyRnp2B5EJ4"
```

---

## API 엔드포인트

### 1. 보고서 생성

#### `POST /api/v1/reports/generate`

**Request Body**:
```json
{
  "task_id": "595500a9-12f2-4f10-a628-d681b27272ad",
  "report_type": "full",
  "target_address": "TU4vEruvZwLLkSfV9bNw12EJTPvNr7Pvaa",
  "target_tag": "Bybit",
  "language": "en"
}
```

| 필드 | 타입 | 필수 | 설명 |
|-----|------|-----|-----|
| `task_id` | string | ✅ | 완료된 AutoTrace task ID |
| `report_type` | string | ✅ | `full` 또는 `targeted` |
| `target_address` | string | targeted만 | 타겟 주소 |
| `target_tag` | string | ❌ | 타겟 태그 (Binance, Bybit 등) |
| `language` | string | ❌ | `en` (기본값), `ko` (미지원) |

**Response**:
```json
{
  "success": true,
  "data": {
    "report_id": "626a2b45-932b-496c-b6ce-ed0daaa1831c",
    "status": "PENDING",
    "message": "Report generation started",
    "created_at": "2025-11-25T00:50:20.360941"
  }
}
```

---

### 2. 상태 조회

#### `GET /api/v1/reports/{report_id}/status`

**Response**:
```json
{
  "success": true,
  "data": {
    "report_id": "626a2b45-932b-496c-b6ce-ed0daaa1831c",
    "status": "COMPLETED",
    "progress": 100.0,
    "message": "Report completed",
    "created_at": "2025-11-25T00:50:20.360941",
    "updated_at": "2025-11-25T00:51:39.216182"
  }
}
```

**Status 값**:
| 상태 | 설명 |
|-----|-----|
| `PENDING` | 대기 중 |
| `IN_PROGRESS` | 처리 중 (AI 분석 진행) |
| `COMPLETED` | 완료 |
| `FAILED` | 실패 |

---

### 3. 보고서 다운로드

#### `GET /api/v1/reports/{report_id}?format=html|json`

**Query Parameters**:
- `format`: `html` (기본) 또는 `json`

**Response**: 
- `format=html` → HTML 파일 (Content-Type: text/html)
- `format=json` → `html_content`, `json_data`(AI 보고서 데이터), `preprocessed_data`(템플릿 렌더링에 사용된 원본 전처리 데이터) 포함 JSON  
  - 과거 생성된 리포트는 `preprocessed_data`가 비어 있을 수 있습니다. 최신 생성 건에서 확인하세요.

---

### 4. Health Check

#### `GET /healthcheck`

인증 불필요.

```json
{
  "status": "healthy",
  "timestamp": "2025-11-24T14:56:06.693339",
  "service": "report-generator"
}
```

---

## 사용 예제

### Full Report 생성 (cURL)

```bash
TOKEN="eyJhbGciOiJIUzI1NiJ9..."
TASK_ID="595500a9-12f2-4f10-a628-d681b27272ad"

# 1. Report 생성
REPORT_ID=$(curl -s -X POST "http://localhost:8123/api/v1/reports/generate" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{\"task_id\": \"$TASK_ID\", \"report_type\": \"full\"}" \
  | jq -r '.data.report_id')

echo "Report ID: $REPORT_ID"

# 2. 상태 확인 (완료까지 대기)
for i in {1..30}; do
  sleep 3
  STATUS=$(curl -s "http://localhost:8123/api/v1/reports/$REPORT_ID/status" \
    -H "Authorization: Bearer $TOKEN" \
    | jq -r '.data.status')

  echo "[$i] Status: $STATUS"

  if [ "$STATUS" = "COMPLETED" ]; then
    echo "Report completed!"
    break
  elif [ "$STATUS" = "FAILED" ]; then
    echo "Report failed"
    break
  fi
done

# 3. HTML 다운로드
curl -s "http://localhost:8123/api/v1/reports/$REPORT_ID?format=html" \
  -H "Authorization: Bearer $TOKEN" \
  > /tmp/full_report.html

echo "Report saved to /tmp/full_report.html"
```

### Targeted Report 생성 (cURL)

```bash
TOKEN="eyJhbGciOiJIUzI1NiJ9..."
TASK_ID="595500a9-12f2-4f10-a628-d681b27272ad"
TARGET_ADDRESS="TU4vEruvZwLLkSfV9bNw12EJTPvNr7Pvaa"

# Bybit 타겟 보고서 생성
curl -X POST "http://localhost:8123/api/v1/reports/generate" \
  -H "Authorization: Bearer $TOKEN" \
  -H "Content-Type: application/json" \
  -d "{
    \"task_id\": \"$TASK_ID\",
    \"report_type\": \"targeted\",
    \"target_address\": \"$TARGET_ADDRESS\",
    \"target_tag\": \"Bybit\"
  }"
```

### Python 예제

```python
import requests
import time

token = "eyJhbGciOiJIUzI1NiJ9..."
headers = {
    "Authorization": f"Bearer {token}",
    "Content-Type": "application/json"
}

# 1. Full Report 생성
response = requests.post(
    "http://localhost:8123/api/v1/reports/generate",
    headers=headers,
    json={
        "task_id": "595500a9-12f2-4f10-a628-d681b27272ad",
        "report_type": "full"
    }
)
report_id = response.json()['data']['report_id']
print(f"Report ID: {report_id}")

# 2. 상태 확인 (폴링)
for i in range(30):
    time.sleep(3)
    response = requests.get(
        f"http://localhost:8123/api/v1/reports/{report_id}/status",
        headers=headers
    )
    status = response.json()['data']['status']
    progress = response.json()['data']['progress']
    print(f"[{i+1}] {status} - {progress}%")

    if status == 'COMPLETED':
        break
    elif status == 'FAILED':
        print("Failed:", response.json())
        break

# 3. HTML 다운로드
if status == 'COMPLETED':
    response = requests.get(
        f"http://localhost:8123/api/v1/reports/{report_id}?format=html",
        headers=headers
    )
    with open('/tmp/report.html', 'w') as f:
        f.write(response.text)
    print("Report saved to /tmp/report.html")
```

---

## 에러 처리

### 에러 응답 형식

```json
{
  "success": false,
  "error": {
    "code": "TASK_NOT_FOUND",
    "message": "AutoTrace task not found",
    "details": {
      "task_id": "invalid-task-id"
    }
  }
}
```

### 주요 에러 코드

| 코드 | HTTP | 설명 | 해결 방법 |
|-----|------|-----|----------|
| `TASK_NOT_FOUND` | 404 | AutoTrace task 없음 | task_id 확인 |
| `TASK_NOT_COMPLETED` | 400 | Task 미완료 | AutoTrace 완료 대기 |
| `PERMISSION_DENIED` | 403 | 권한 없음 | Internal token 사용 |
| `INVALID_TARGET_ADDRESS` | 400 | 잘못된 주소 형식 | 주소 형식 확인 |
| `RATE_LIMIT_EXCEEDED` | 429 | 일일 한도 초과 | 다음 날 대기 |
| `AI_GENERATION_FAILED` | 500 | AI 분석 실패 | 재시도 또는 로그 확인 |

### 재시도 로직

```python
import time

def generate_report_with_retry(task_id, report_type, max_retries=3):
    for attempt in range(max_retries):
        try:
            response = requests.post(
                "http://localhost:8123/api/v1/reports/generate",
                headers={"Authorization": f"Bearer {token}"},
                json={"task_id": task_id, "report_type": report_type}
            )

            if response.status_code == 200:
                return response.json()['data']['report_id']
            elif response.status_code == 429:  # Rate limit
                wait_time = 2 ** attempt
                print(f"Rate limited, waiting {wait_time}s...")
                time.sleep(wait_time)
            else:
                print(f"Error: {response.json()}")
                break

        except Exception as e:
            print(f"Attempt {attempt + 1} failed: {e}")
            if attempt < max_retries - 1:
                time.sleep(2 ** attempt)

    return None
```

---

## Rate Limiting

### 응답 헤더

```
X-RateLimit-Limit: 3
X-RateLimit-Remaining: 2
X-RateLimit-Reset: 1697712000
```

### 기본값

- 일일 한도: 사용자당 3개 (`AI_REPORT_DAILY_LIMIT=3`)
- 리셋 시간: 매일 00:00 UTC

---

## 성능 및 제한사항

### 처리 시간

| Report Type | 평균 처리 시간 | 트랜잭션 수 |
|-------------|--------------|------------|
| Full Report | 60-90초 | 154개 |
| Targeted Report | 45-70초 | 95개 (평균) |

### 크기 제한

- HTML 출력: ~200-300 KB
- AI 분석 입력: 최대 100개 샘플 트랜잭션

---

## 트러블슈팅

### 1. Full Report가 비어있음

**증상**: "Detailed Transaction List"가 비어있음

**원인**: Internal scope bypass 미적용

**해결**: Investigation API 최신 버전 확인 (commit `4543a2414` 이후)

### 2. Task ownership error

**증상**: `PermissionException: User 1 does not have permission to access task`

**해결**: Internal scope 토큰 사용

### 3. Report 생성이 너무 느림

**해결**:
- Status API로 진행률 확인 (`progress` 필드)
- 타임아웃 설정 증가

---

---

## 다음 단계

- 시스템 아키텍처 이해가 필요하면 → [AI Report Generator 개요](./ai-report-generator.md)
- Claude Tool Calling 등 기술 세부사항 확인하려면 → [기술 노트](./technical_notes.md)
