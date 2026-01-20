---
title: Knowledge Graph AI Assistant
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/knowledge-graph"
  - "topic/graph-rag"
  - "topic/nl2sparql"
---
# Knowledge Graph AI Assistant

**Graph RAG** 기반 자연어 쿼리 시스템

---
**Last Updated**: 2026-01-05 | **Version**: 2.2
---

## TL;DR

- **아키텍처 유형**: **Graph RAG** (Knowledge Graph 기반 검색 + LLM 생성)
- **핵심 기능**: NL2SPARQL (자연어 → SPARQL-like 쿼리 변환)
- **ReAct 패턴**: 쿼리 검증 + 자체 수정 루프 (최대 3회 재시도)
- **LLM**: Google Gemini 2.0 Flash (빠르고 비용 효율적)
- **독립 서비스**: KG 서비스의 전문 Agent (NEXY 등 외부 시스템과 연동 가능)

⏱️ Reading time: ~15 minutes

---

## Graph RAG 아키텍처

KG AI Assistant는 **Graph RAG** 시스템입니다.

### RAG 정의

```
R: Retrieval   → SPARQL 쿼리로 Knowledge Graph에서 데이터 검색
A: Augmented   → 검색된 블록체인 데이터로 프롬프트 강화
G: Generation  → Gemini가 쿼리 결과 해석 및 응답 생성
```

### Graph RAG vs Vector RAG

| 특성 | Vector RAG | Graph RAG (KG AI) |
|------|-----------|-------------------|
| **검색 방식** | 임베딩 유사도 | SPARQL 그래프 쿼리 |
| **데이터 구조** | 비정형 텍스트 청크 | 구조화된 Knowledge Graph |
| **Multi-hop** | ❌ 단일 검색 | ✅ A→B→C 관계 탐색 |
| **정확도** | 의미론적 유사도 | 정확한 조건 매칭 |
| **용도** | 문서 QA | 블록체인 조사 (정확한 쿼리 필요) |

### 시스템 위치 및 연동

KG AI Assistant는 **독립적인 Graph RAG 서비스**로, 다양한 클라이언트와 연동할 수 있습니다.

```
┌─────────────────────────────────────────────────────────────────┐
│               외부 클라이언트 (연동 가능)                         │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────────┐  │
│  │    NEXY     │  │  기타 AI    │  │  직접 API 호출          │  │
│  │ (Agentic   │  │  프로젝트   │  │  (Frontend, Script)    │  │
│  │   RAG)     │  │             │  │                         │  │
│  └──────┬──────┘  └──────┬──────┘  └───────────┬─────────────┘  │
└─────────┼────────────────┼─────────────────────┼────────────────┘
          │                │                     │
          └────────────────┼─────────────────────┘
                           ▼
┌─────────────────────────────────────────────────────────────────┐
│  🤖 KG AI Assistant (Graph RAG) - 이 시스템                      │
│  ─────────────────────────────────────────────────────────────  │
│  R: SPARQL 쿼리 → 블록체인 KG 검색                               │
│  A: 트랜잭션/주소 데이터로 프롬프트 강화                          │
│  G: Gemini가 쿼리 결과 해석                                      │
└─────────────────────────────────────────────────────────────────┘
                              │
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│  🔧 KG API (Data Source)                                         │
│  ─────────────────────────────────────────────────────────────  │
│  Knowledge Graph 저장소 (Elasticsearch 기반)                     │
└─────────────────────────────────────────────────────────────────┘
```

**연동 예시**: [NEXY - Agentic RAG](../../nexy/nexy.md)

---

## 개요

Knowledge Graph AI Assistant는 블록체인 AML/FDS 조사관이 자연어로 질문하고 의심 패턴을 자동으로 탐지할 수 있도록 돕는 **Graph RAG** 기반 어시스턴트입니다.

### 핵심 기능

1. **NL2SPARQL**: 자연어를 SPARQL-like 쿼리로 자동 변환
2. **ReAct 패턴**: 쿼리 검증 + 자체 수정 루프 (최대 3회 재시도)
3. **Tag Enrichment**: FrAML 분석용 태그 자동 조회 및 결과 enrichment
4. **Memory Block**: 대화 컨텍스트 관리 (이전 쿼리 결과 활용)
5. **API 연동**: Graph Query API로 외부 시스템(NEXY 등)과 연동

## 아키텍처

### 시스템 구성 (v2)

```
┌─────────────────────────────────────────────────────────────┐
│              외부 클라이언트 (NEXY, 기타 시스템)              │
│                    - Graph Query API 호출                    │
│                    - 자연어 질문 전송                         │
└────────────────────────┬────────────────────────────────────┘
                         │ Graph Query API
                         ▼
┌─────────────────────────────────────────────────────────────┐
│              KG AI Assistant (Port: 8004)                   │
│                                                             │
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────┐ │
│  │ Thinking Query  │  │   NL2SPARQL     │  │   Schema    │ │
│  │      AI         │──│   Service       │──│   Service   │ │
│  │ (ReAct 패턴)    │  │ (쿼리 생성)     │  │ (검증)      │ │
│  └────────┬────────┘  └─────────────────┘  └─────────────┘ │
│           │                                                 │
│  ┌────────▼────────┐  ┌─────────────────┐  ┌─────────────┐ │
│  │   Tag Service   │  │  Result         │  │   Gemini    │ │
│  │ (FrAML 연동)    │  │  Enricher       │  │   Client    │ │
│  └─────────────────┘  └─────────────────┘  └──────┬──────┘ │
└──────────────────────────────────────────────────┬────────┘
                                                   │
        ┌──────────────────────────────────────────┼─────────┐
        │                                          │         │
        ▼                                          ▼         ▼
┌───────────────┐  ┌───────────────────────┐  ┌───────────────┐
│ KG API        │  │ Investigation API     │  │ Gemini API    │
│ (Port: 8003)  │  │ (Port: 8000)          │  │ (External)    │
│               │  │                       │  │               │
│ - Query Engine│  │ - Tag API             │  │ Flash 2.0     │
│ - Discovery   │  │ - Account enrichment  │  │ (NL2SPARQL)   │
│ - Filter      │  └───────────────────────┘  └───────────────┘
└───────────────┘
```

### 핵심 컴포넌트

| 컴포넌트 | 역할 | 파일 |
|---------|------|------|
| **Thinking Query AI** | ReAct 패턴 기반 쿼리 검증/수정 루프 | `agents/thinking_query_ai.py` |
| **NL2SPARQL Service** | 자연어 → SPARQL-like 변환 | `services/nl2sparql_service.py` |
| **Schema Service** | Discovery API 기반 동적 스키마 로드 및 검증 | `services/schema_service.py` |
| **KG API Client** | KG API 연동 (Query + Discovery) | `services/kg_api_client.py` |
| **Tag Service** | FrAML 태그 조회/분석 | `services/tag_service.py` |
| **Result Enricher** | 결과에 태그 정보 추가 | `services/result_enricher.py` |
| **Gemini Client** | LLM API 호출 | `agents/gemini_client.py` |

### 기술 스택

**Backend (Python)**
- FastAPI: REST API 프레임워크
- Google Generative AI: Gemini 2.0 Flash LLM
- httpx: 비동기 HTTP 클라이언트
- Pydantic v2: 데이터 검증

**LLM 선택 이유 (Gemini)**
- 빠른 응답 속도 (Haiku 수준)
- 비용 효율적 (Claude 대비 저렴)
- 한국어 성능 우수
- Google A2A 프로토콜 호환

## 데이터 흐름

### 1. ReAct Pattern Flow (핵심)

```
NEXY Question
      │
      ▼
┌─────────────────────────────────────────────────────────────┐
│  [Thought] 스키마 확인 + Tag 정보 조회                       │
│  - entity_types에서 predicate 힌트 추출                      │
│  - 질문에서 주소 추출 → Tag Service 조회                     │
│  - Memory Block에서 이전 findings 로드                       │
└─────────────────────────────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────────────────────────────┐
│  [Action] NL2SPARQL → 쿼리 생성                              │
│  - Gemini API 호출 (Few-shot prompting)                     │
│  - Schema Service로 사전 검증                                │
└─────────────────────────────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────────────────────────────┐
│  [Action] KG API 실행                                        │
│  - POST /api/v1/knowledge-graph/ontology/query              │
│  - 그래프 결과 반환 (nodes, edges)                           │
└─────────────────────────────────────────────────────────────┘
      │
      ▼
┌─────────────────────────────────────────────────────────────┐
│  [Observation] 결과 평가                                     │
│  - 성공: Tag Enrichment 후 반환                              │
│  - 실패/불충분: 문제 분석 → 쿼리 수정 → 재시도 (최대 3회)    │
└─────────────────────────────────────────────────────────────┘
      │
      ▼
Tag Enriched Response → NEXY
```

### 2. NEXY ↔ KG AI 통신

```
NEXY Thinking AI
      │
      │ GraphQueryRequest
      │ - question: "이더리움에서 100 ETH 이상 전송"
      │ - entity_types: ["BlockchainTransferAction"]
      │ - conversation_context: {key_findings, focus_addresses}
      │ - network: "ethereum"
      │
      ▼
KG AI (Thinking Query AI)
      │
      │ GraphQueryResponse
      │ - status: "success"
      │ - graph_response: {nodes, edges, metadata}
      │ - results: {bindings, total_count}
      │ - query_history: [{attempt, query, result_status}]
      │ - confidence: 0.85
      │
      ▼
NEXY Thinking AI → 결과 분석 → 다음 쿼리 계획
```

### 3. Memory Block Architecture

```
Iteration 1: "이더리움 고액 전송 조회"
      │
      │ key_findings: []
      ▼
KG AI → 결과: 50건 발견, 주요 주소 3개 추출
      │
      ▼
Iteration 2: "그 중 믹서로 보낸 거래"
      │
      │ key_findings: [
      │   {query_id: "q1", discovered_addresses: [...], tx_count: 50}
      │ ]
      │ focus_addresses: ["0xabc...", "0xdef..."]
      ▼
KG AI → 컨텍스트 활용하여 정확한 쿼리 생성
```

## 주요 컴포넌트

### Thinking Query AI (ReAct 패턴)

쿼리 검증 + 자체 수정 루프를 담당합니다.

**핵심 로직** (`agents/thinking_query_ai.py`):

```python
async def process_query(self, request: GraphQueryRequest) -> GraphQueryResponse:
    """
    ReAct Pattern Loop:
    1. [Thought] 스키마 확인 + Tag 정보 조회
    2. [Action] NL2SPARQL → 쿼리 생성
    3. [Action] KG API 실행
    4. [Observation] 결과 평가
       - 성공: 반환
       - 실패: 문제 분석 → 수정 → 재시도 (최대 max_retries)
    """
```

**결과 평가 기준**:
- `MIN_RESULTS_FOR_SUCCESS = 1` (최소 1개 결과)
- `CONFIDENCE_BOOST_PER_RESULT = 0.05` (결과 수에 따른 신뢰도 증가)
- 상태: `success`, `empty`, `insufficient`, `error`

### Tag Service (FrAML 연동)

주소에서 태그 정보를 조회하여 쿼리 컨텍스트에 추가합니다.

**기능**:
- 주소 추출: 질문에서 블록체인 주소 자동 추출
- 태그 조회: Investigation API의 Tag API 호출
- 위험도 평가: 태그 기반 리스크 레벨 계산
- 컨텍스트 생성: NL2SPARQL 프롬프트에 태그 정보 추가

**태그 가이드** (NL2SPARQL 프롬프트에 포함):
```
- MIXER 태그: 자금세탁 도구 관련 (Tornado Cash 등) - 🔴 고위험
- RISK 태그: 사기, 피싱, 제재 대상 주소 - 🔴 고위험
- CEX/DEX 태그: 거래소 관련 - 자금 출처/목적지 확인 필요
- BRIDGE 태그: 크로스체인 브릿지 - 체인 호핑 추적 필요
```

### Result Enricher (결과 Enrichment)

쿼리 결과에 태그 정보를 추가합니다.

**Enrichment 대상**:
1. **Graph Response**: 노드에 태그 메타데이터 추가
2. **Bindings**: 주소 필드에 태그 정보 추가

**메타데이터 구조**:
```json
{
  "metadata": {
    "tag_enrichment": {
      "total_addresses": 10,
      "enriched_addresses": 8,
      "high_risk_count": 2
    }
  }
}
```

### Schema Service (Dynamic Schema Learning)

SchemaService는 **Discovery API 기반 동적 스키마 학습**을 수행합니다.

**핵심 기능 (2026-01 구현)**:
- KG API Discovery 엔드포인트에서 Entity Types, Predicates 자동 로드
- 서버 시작 시 스키마 자동 학습 (lifespan 이벤트)
- 캐시 TTL (1시간) + 수동 리프레시 지원
- JSON 파일 fallback (Discovery 실패 시)

**Discovery API 연동**:
```
KG API Discovery Endpoints:
  GET /api/v1/knowledge-graph/ontology/types     → Entity Types 목록
  GET /api/v1/knowledge-graph/ontology/types/{type}/predicates → Type별 Predicates
  GET /api/v1/knowledge-graph/ontology/graphs    → Graph 목록
  GET /api/v1/knowledge-graph/ontology/stats     → 온톨로지 통계
```

**Predicate 검증 흐름**:
```
NL2SPARQL Service
      │
      ▼ _is_valid_predicate(predicate)
      │
      ├─ Core Prefix? (rdf:, rdfs:, schema:, xsd:) → ✅ 허용
      │
      └─ SchemaService.is_valid_predicate()
           │
           └─ Discovery에서 로드된 734개 predicates에서 확인
```

**환경 변수**:
```bash
USE_DISCOVERY_API=true      # Discovery API 사용 여부 (기본: true)
DISCOVERY_CACHE_TTL=3600    # 캐시 유효 시간 (초, 기본: 1시간)
```

**API 엔드포인트**:
- `GET /schema/discovery` - Discovery 상태 조회
- `POST /schema/discovery/refresh` - 스키마 강제 리프레시

**쿼리 검증 항목**:
- WHERE 절 비어있는지 확인
- 사용된 predicate 유효성 검사 (동적 검증)
- Cross-entity JOIN 감지 (경고만, 차단 안 함)
- 성능 문제 경고 (범위 너무 넓은 쿼리)

## API 명세

### Graph Query API (NEXY ↔ KG AI)

**주요 API**: NEXY Thinking AI가 호출하는 Graph Query API

```http
POST /api/v1/graph-query
Content-Type: application/json

{
  "question": "이더리움에서 100 ETH 이상 전송한 거래 찾아줘",
  "entity_types": ["BlockchainTransferAction"],
  "context": {
    "focus_entities": ["0x1234..."]
  },
  "conversation_context": {
    "original_question": "고액 자금 추적",
    "iteration": 2,
    "key_findings": [
      {
        "query_id": "q1",
        "summary": "50건 발견, 주요 주소 3개",
        "discovered_addresses": ["0xabc...", "0xdef..."],
        "tx_count": 50
      }
    ],
    "focus_addresses": ["0xabc...", "0xdef..."]
  },
  "max_retries": 3,
  "min_confidence": 0.6,
  "network": "ethereum"
}

Response:
{
  "status": "success",  // success, partial_success, failed
  "graph_response": {
    "nodes": [
      {
        "id": "https://clairx.ai/BlockchainTransferAction/...",
        "type": "BlockchainTransferAction",
        "label": "Transfer #1",
        "properties": {...}
      }
    ],
    "edges": [
      {
        "source": "node1",
        "target": "node2",
        "type": "sender",
        "label": "sender"
      }
    ],
    "metadata": {
      "node_count": 10,
      "edge_count": 15,
      "tag_enrichment": {
        "total_addresses": 10,
        "enriched_addresses": 8,
        "high_risk_count": 2
      }
    }
  },
  "results": {
    "bindings": [...],
    "total_count": 50
  },
  "query_history": [
    {
      "attempt": 1,
      "query": {...},
      "result_status": "success",
      "result_count": 50
    }
  ],
  "final_query": {...},
  "total_attempts": 1,
  "confidence": 0.85,
  "explanation": "50건의 결과를 찾았습니다. 신뢰도: 85%",
  "suggestions": null,
  "execution_time": "1.25s"
}
```

### NL2SPARQL API (내부용)

```http
POST /api/v1/ai/nl2sparql
Content-Type: application/json

{
  "question": "자연어 질문",
  "context": "스키마 힌트, Tag 정보 등"
}

Response:
{
  "generated_query": {
    "select": ["?transfer", "?sender", "?value"],
    "where": [
      {"subject": "?transfer", "predicate": "rdf:type", "object": "BlockchainTransferAction"},
      ...
    ],
    "filter": {
      "?value": {"gte": "100000000000000000000"}
    },
    "limit": 50
  },
  "explanation": "이더리움 네트워크에서 100 ETH 이상 전송 조회",
  "confidence": 0.85,
  "requires_approval": false
}
```

### Health Check

```http
GET /health

Response:
{
  "status": "healthy",
  "version": "2.0.0",
  "llm": "gemini-2.0-flash",
  "kg_api": "connected"
}
```

## 환경 설정

### 필수 환경변수

```bash
# Google Gemini API
GOOGLE_API_KEY=AIza...                      # Gemini API 키
AI_MODEL_NL2SPARQL=gemini-2.0-flash-exp     # NL2SPARQL용 모델
AI_MODEL_INSIGHTS=gemini-2.0-flash-exp      # 분석용 모델

# Knowledge Graph API
KG_API_BASE_URL=http://localhost:8003

# Investigation API (Tag Service 연동)
INVESTIGATION_API_BASE_URL=http://localhost:8000

# Server
PORT=8004
HOST=0.0.0.0
LOG_LEVEL=INFO
ENVIRONMENT=local-local

# SSL 검증 비활성화 (개발 환경)
DISABLE_SSL_VERIFY=true
```

### 선택적 환경변수

```bash
# AI 설정
AI_MAX_TOKENS=4096
AI_TEMPERATURE=0.2  # 쿼리 생성은 낮게 (0.0-0.5)
AI_TIMEOUT=30       # API 타임아웃 (초)

# Logging
LOG_FORMAT=json  # text 또는 json
LOG_FILE=logs/ai-assistant.log
```

### .env 예시

```bash
# apps/knowledge-graph/ai-assistant/.env
GOOGLE_API_KEY=AIzaSy...
KG_API_BASE_URL=http://localhost:8003
INVESTIGATION_API_BASE_URL=http://localhost:8000
PORT=8004
HOST=0.0.0.0
LOG_LEVEL=INFO
ENVIRONMENT=local-local
AI_MODEL_NL2SPARQL=gemini-2.0-flash-exp
AI_TIMEOUT=30
DISABLE_SSL_VERIFY=true
```

## 보안 고려사항

### 1. API 키 관리
- 환경변수로만 관리 (코드에 하드코딩 금지)
- `.env` 파일은 `.gitignore`에 추가
- Production에서는 Secret Manager 사용 권장

### 2. 쿼리 검증
- 생성된 쿼리는 반드시 사용자 승인 후 실행
- SQL Injection 방지를 위한 쿼리 파싱
- 실행 시간 제한 (타임아웃)

### 3. Rate Limiting
- 사용자별 요청 제한
- API 비용 관리를 위한 일일 토큰 제한
- DDoS 방지

### 4. 데이터 보안
- 민감한 쿼리 결과는 로그에 남기지 않음
- 세션 데이터는 일정 시간 후 자동 삭제
- HTTPS 필수 (Production)

## 성능 최적화

### 1. Claude API 캐싱
- 동일한 질문에 대한 응답 캐싱 (1시간)
- Redis 사용 권장

### 2. 쿼리 결과 캐싱
- 자주 실행되는 패턴 쿼리 결과 캐싱
- TTL: 10분

### 3. 비동기 처리
- FastAPI의 async/await 활용
- 패턴 탐지는 백그라운드 작업으로 실행

### 4. 배치 처리
- 여러 패턴을 동시에 스캔
- 병렬 쿼리 실행

## 모니터링 및 메트릭

### 주요 메트릭

1. **NL2SPARQL 성능**
   - 쿼리 생성 성공률
   - 평균 응답 시간
   - 사용자 승인률

2. **Pattern Detection**
   - 탐지된 패턴 수
   - False Positive 비율
   - 알림 검토 시간

3. **Conversation**
   - 평균 대화 턴 수
   - 세션 지속 시간
   - Follow-up 사용률

4. **AI 사용량**
   - API 호출 횟수
   - 토큰 사용량
   - 비용

### 로그 구조

```json
{
  "timestamp": "2025-01-15T10:00:00Z",
  "level": "INFO",
  "component": "nl2sparql",
  "action": "query_generated",
  "user_id": "user-123",
  "question": "이더리움에서 100 ETH 이상...",
  "confidence": 0.85,
  "execution_time_ms": 1250
}
```

## 로컬 실행

### 서버 시작

```bash
cd ~/clair/clair-service-api-v2/apps/knowledge-graph/ai-assistant

# 가상환경 활성화
source .venv/bin/activate

# 서버 실행
python main.py
```

### 의존성 확인

```bash
# KG API (Port 8003) 필수
curl http://localhost:8003/actuator/health

# Investigation API (Port 8000) 선택 - Tag Service 연동 시 필요
curl http://localhost:8000/management/health
```

## 확장 계획

### 완료된 기능 ✅
- [x] ReAct 패턴 기반 쿼리 검증/수정 루프
- [x] Memory Block Architecture (대화 컨텍스트 관리)
- [x] Tag Service 연동 (FrAML 분석)
- [x] NEXY Graph Query API
- [x] Schema Service 동적 검증
- [x] Cross-entity JOIN 지원
- [x] **Dynamic Schema Learning** (2026-01) - Discovery API 기반 자동 스키마 학습

### 진행 중 🔄
- [ ] NEXY 완전 통합 (Workflow 연동)
- [ ] 패턴 탐지 자동화

### 향후 계획 📋
- [ ] Multi-agent 협업 (NEXY + KG AI + Report AI)
- [ ] 그래프 시각화 자동 생성
- [ ] A2A 프로토콜 완전 지원

## 참고 자료

### 내부 문서
- [KG API Endpoints Guide](../guides/kg-api-endpoints-and-testing.md)
- [Query Language Spec](../architecture/query-language.md)
- [Ontology Model](../../domain/ontology-model.md)
- [Tag System](../../investigation/tag/)
- [NL2SPARQL Design](./nl2sparql-design.md)

### 외부 문서
- [Google Gemini API](https://ai.google.dev/docs)
- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [ReAct Pattern Paper](https://arxiv.org/abs/2210.03629)

## FAQ

### Q: NL2SPARQL의 정확도는?
A: ReAct 패턴으로 자체 수정 루프를 거치므로 일반적인 AML 쿼리는 85-90% 정확도. 최대 3회 재시도로 성공률 향상.

### Q: Tag 정보는 어디서 오나요?
A: Investigation API의 Tag API를 통해 조회. Lambda 태그, Custom 태그, Chainabuse 태그를 모두 지원.

### Q: 비용은 얼마나 드나요?
A: Gemini 2.0 Flash는 매우 저렴 (무료 티어 있음). 유료 사용 시 월 1000건 쿼리 기준 약 $5-10 예상.

### Q: Claude 대신 Gemini를 선택한 이유는?
A: 속도, 비용, 한국어 성능, Google A2A 프로토콜 호환성을 고려하여 Gemini 선택. 필요시 LLM 클라이언트 교체로 Claude/GPT-4 사용 가능.

### Q: NEXY와 어떻게 연동되나요?
A: NEXY Thinking AI가 Graph Query API를 호출하여 KG 데이터를 조회. Memory Block Architecture로 대화 컨텍스트를 유지.
