---
title: AI Report Generator
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/ai"
related:
  - "../business/business.md"
---
# AI Report Generator

> 이 Hub는 사람을 위한 TOC입니다. AI Report Generator 하위 문서들의 진입점으로 활용하세요.

AutoTrace 결과를 기반으로 수사기관용 분석 보고서를 AI가 자동 생성하는 시스템입니다.

## TL;DR

- **AutoTrace 결과** → **수사기관용 HTML 보고서** 자동 생성
- **Claude Haiku 4.5** (Tool Calling) 기반 AI 분석
- 포트: **8123** (기본)
- **Full Report** (전체) / **Targeted Report** (특정 거래소) 2가지 타입
- **3-Stage 워크플로우**: Data Preprocessor → Report Writer Agent → Template Renderer

## 핵심 가치

- **이해하기 쉬운 보고서**: 블록체인 전문 지식 없이도 이해 가능
- **법적 증빙력**: 법원/수사기관에서 활용 가능한 수준의 문서화
- **자동화**: 복잡한 분석 과정을 AI가 자동 수행
- **신속한 대응**: 실시간 보고서 생성

## 시스템 아키텍처

```
┌─────────────────────────────────────────────────────────────────┐
│                    AI Report Generator                          │
├─────────────────────────────────────────────────────────────────┤
│                                                                  │
│  ┌──────────────────┐   ┌──────────────────┐   ┌─────────────┐ │
│  │ Data Preprocessor│──▶│ Report Writer    │──▶│  Template   │ │
│  │   (Python)       │   │ Agent (AI)       │   │  Renderer   │ │
│  └────────┬─────────┘   └────────┬─────────┘   └──────┬──────┘ │
│           │                      │                     │        │
│           ▼                      ▼                     ▼        │
│   AutoTrace 데이터 수집    JSON 분석 데이터 생성    HTML 렌더링   │
│                                                                  │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
                    ┌─────────────────┐
                    │ Investigation   │
                    │ API (AutoTrace) │
                    └─────────────────┘
```

## 3-Stage 워크플로우

### Stage 1: Data Preprocessor (Python)

AutoTrace 결과를 수집하고 전처리합니다.

**입력**: `task_id` (AutoTrace 완료된 작업)

**처리 내용**:
1. Investigation API에서 AutoTrace 결과 조회
   - `/api/v1/autotrace/{taskId}/summary` - 요약 정보
   - `/api/v1/autotrace/{taskId}/cursor` - 전체 트랜잭션 (cursor 기반)
   - `/api/v1/autotrace/{taskId}/stopping-point-paths` - 최종 도착지 경로
2. 통계 계산 (총 금액, 트랜잭션 수, 주소 분류)
3. 데이터 정규화 및 구조화

**출력**:
```python
{
    "overview": {
        "total_traced": "315.848 ETH",
        "trace_completion": 95.5,
        "execution_time": 120.5
    },
    "transactions": [...],        # 전체 트랜잭션 목록
    "final_destinations": [...],  # 최종 도착지 (거래소, EOA 등)
    "statistics": {...}           # 통계 정보
}
```

### Stage 2: Report Writer Agent (AI)

전처리된 데이터를 분석하여 리포트용 JSON을 생성합니다.

**AI 모델**: Claude Haiku 4.5 (`claude-haiku-4-5-20251001`)

**생성 내용**:
- `executive_summary`: 핵심 요약, 위험도 평가, 즉시 조치사항
- `transaction_flow`: 자금 흐름 분석
- `final_destinations`: 최종 도착지 분석 (거래소 입금 강조)
- `risk_assessment`: 위험 요소 평가
- `technical_glossary`: 기술 용어 설명 (EOA, DEX, Bridge 등)
- `recommendations`: 권장 조치사항

**출력**: 구조화된 JSON (Pydantic 스키마 검증)

### Stage 3: Template Renderer (Jinja2)

JSON 데이터와 원시 데이터를 결합하여 HTML 보고서를 생성합니다.

**템플릿 특징**:
- A4 가로(Landscape) 형태 인쇄 최적화
- 2단 레이아웃: 좌측 요약 + 우측 상세 테이블
- TailwindCSS + Chart.js 시각화

**출력**: 완성된 HTML 보고서

## 보고서 타입

### 1. Full Report (전체 보고서)

전체 AutoTrace 결과를 종합 분석한 보고서입니다.

**사용 API**: `/api/v1/autotrace/{taskId}/cursor`

**포함 내용**:
- Executive Summary (AI 분석)
- Destination Breakdown (거래소/미확인 주소별 분류)
- **Detailed Transaction List** (전체 트랜잭션 목록)
- Recommendations (AI 권장사항)

**사용 시나리오**:
- 전체 자금 흐름 파악이 필요한 경우
- 법원 제출용 종합 보고서
- 다수의 거래소로 분산된 자금 추적

### 2. Targeted Report (타겟 보고서)

특정 거래소/주소로 유입된 자금에 집중한 보고서입니다.

**사용 API**: `/api/v1/autotrace/{taskId}/stopping-point-paths`

**포함 내용**:
- Target-specific Summary (해당 거래소 중심 요약)
- Fund Flow to Target (타겟으로의 자금 흐름)
- Transaction Paths (타겟까지의 경로 분석)
- Legal Action Plan (법적 조치 계획)
- Contact Information (거래소 컴플라이언스 연락처)

**사용 시나리오**:
- 특정 거래소에 동결 요청할 때
- 단일 도착지에 대한 상세 분석
- 빠른 법적 조치가 필요한 경우

## 기술 스택

| 구분 | 기술 |
|------|-----|
| Framework | FastAPI + Python 3.11+ |
| AI Model | Claude Haiku 4.5 (Tool Calling) |
| Workflow | LangGraph |
| Template | Jinja2 + TailwindCSS |
| Database | PostgreSQL (상태 관리) |
| Integration | Investigation API (AutoTrace) |

## 디렉토리 구조

```
apps/ai/report-generator/
├── api/                    # FastAPI 엔드포인트
│   └── report_router.py
├── agents/                 # AI 에이전트
│   ├── ai_providers.py     # Anthropic Provider (Tool Calling)
│   └── report_writer.py    # Report Writer Agent
├── processors/             # 데이터 처리
│   ├── autotrace_client.py # AutoTrace API 클라이언트
│   ├── data_preprocessor.py
│   └── template_renderer.py
├── schemas/                # Pydantic 모델
│   └── report_data.py
├── templates/              # Jinja2 HTML 템플릿
│   ├── base/
│   └── sections/
├── strategies/             # 보고서 생성 전략
│   ├── full_report_strategy.py
│   └── targeted_report_strategy.py
├── logs/                   # 로그 및 디버깅
│   ├── ai_prompts/
│   ├── ai_responses/
│   └── preprocessed_data/
└── main.py                 # 서버 진입점
```

## 서비스 실행

```bash
# 1. 서버 시작
cd ~/clair/clair-service-api-v2/apps/ai/report-generator
source .venv/bin/activate
python main.py > /tmp/ai-report-generator.log 2>&1 &

# 2. 서버 준비 확인 (기본 포트 8123)
curl -s http://localhost:8123/healthcheck

# 3. 서버 종료
pkill -f "main.py"
```

## 환경 변수

```bash
# .env 파일
ANTHROPIC_API_KEY=sk-ant-...        # Claude API 키
CLAIR_API_BASE_URL=http://localhost:8000  # Investigation API
CLAIR_API_KEY=eyJhbGciOiJIUzI1NiJ9...     # Internal Token (scope: internal)
DATABASE_URL=postgresql://...        # PostgreSQL 연결
AI_REPORT_DAILY_LIMIT=3             # 일일 생성 한도
PORT=8123                           # 서버 포트
```

## Internal Scope 인증

AI Report Generator는 **internal scope** 토큰을 사용하여 모든 사용자의 AutoTrace task에 접근합니다.

### 동작 방식

1. Internal Token의 JWT claims:
   ```json
   {
     "sub": "1",
     "scope": "internal",  // 핵심
     "roleId": [1],
     "exp": 4102444800     // 2100년까지 유효
   }
   ```

2. Investigation API에서 `scope: "internal"` 확인 시:
   - Task ownership check 우회
   - 다른 사용자의 task 결과 조회 가능

### 보안 고려사항

- Internal Token은 `.env` 파일에 저장 (Git 커밋 방지)
- 프로덕션: Secret Management 시스템으로 관리
- Audit logging에 `isInternalScope` 플래그 기록

## 성능 지표

| 보고서 타입 | 평균 처리 시간 | 트랜잭션 수 |
|------------|--------------|------------|
| Full Report | 60-90초 | 154개 (테스트 기준) |
| Targeted Report | 45-70초 | 95개 (평균) |

## Known Issues

1. **다국어 지원 미구현**: `language: "ko"` 파라미터 수용하지만 영어로만 생성
2. **Anthropic API SSL**: 일부 환경에서 SSL 인증서 이슈 → Mock fallback 사용

## 다음 단계

- API 엔드포인트, 인증, 사용 예제를 알고 싶다면 → [API 사용 가이드](api_usage_guide.md)
- Claude Haiku Tool Calling 상세 구현을 보고 싶다면 → [기술 노트](technical_notes.md)
- AutoTrace 테스트 방법이 궁금하다면 → [AutoTrace 테스트 가이드](../investigation/autotrace/testing-guide.md)
