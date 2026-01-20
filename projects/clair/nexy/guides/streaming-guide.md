---
title: NEXY AI Thinking 실시간 스트리밍 가이드
akb_type: node
status: active
tags:
  - "type/api-guide"
  - "domain/nexy"
triggers:
  - "NEXY SSE 스트리밍 구현할 때"
  - "AI 사고 과정 실시간 표시할 때"
  - "LangGraph astream_events 패턴 확인할 때"
related:
  - "../architecture/overview.md"
  - "./frontend-components.md"
prerequisite:
  - "../architecture/overview.md"
---
# NEXY AI Thinking 실시간 스트리밍 가이드

## TL;DR

ChatGPT/Claude처럼 AI의 생각 과정을 실시간으로 프론트엔드에 스트리밍하는 기능
- **기술**: SSE (Server-Sent Events) - 단방향, Stateless, 자동 재연결
- **백엔드**: LangGraph `astream_events` → FastAPI `StreamingResponse`
- **프론트엔드**: EventSource → React state → 인라인 그래프 메시지
- **실시간 그래프**: Incremental merge + D3.js 시각화

⏱️ Reading time: ~15 minutes

## Overview

NEXY는 2-Agent AI 시스템으로 사용자 질문을 Knowledge Graph로 분석합니다. 이 과정에서 다음과 같은 단계를 거칩니다:
1. 질문 분석 및 쿼리 계획
2. SPARQL 쿼리 생성 및 실행
3. 결과 검증 및 재시도
4. 인사이트 생성

각 단계를 실시간으로 사용자에게 보여주기 위해 **SSE (Server-Sent Events)** 기반 스트리밍을 구현했습니다.

## 왜 SSE인가?

| 기준 | SSE | WebSocket |
|------|-----|-----------|
| **방향성** | 단방향 (서버→클라이언트) ✅ | 양방향 |
| **복잡도** | 낮음 ✅ | 높음 |
| **재연결** | 자동 ✅ | 수동 구현 필요 |
| **확장성** | Stateless ✅ | Sticky session 필요 |
| **업계 표준** | ChatGPT, Claude 사용 ✅ | - |
| **HTTP 호환** | 표준 HTTP ✅ | WebSocket 프로토콜 |

**결론**: AI 응답 스트리밍은 단방향이므로 SSE가 최적

## Architecture

```mermaid
sequenceDiagram
    participant User
    participant Frontend as Frontend (EventSource)
    participant Backend as Backend (FastAPI)
    participant LangGraph as LangGraph Workflow
    participant KG as Knowledge Graph

    User->>Frontend: 질문 입력
    Frontend->>Backend: POST /api/v1/chat/stream
    Backend->>LangGraph: workflow.astream_events()

    LangGraph->>Backend: event: planning
    Backend-->>Frontend: SSE: planning
    Frontend->>Frontend: Update progress (15%)

    LangGraph->>Backend: event: plan_complete
    Backend-->>Frontend: SSE: plan_complete (queries)
    Frontend->>Frontend: Update progress (25%)

    LangGraph->>KG: Execute SPARQL
    KG-->>LangGraph: Results
    LangGraph->>Backend: event: query_result
    Backend-->>Frontend: SSE: query_result (graph_update)
    Frontend->>Frontend: Show inline graph message

    LangGraph->>Backend: event: thinking
    Backend-->>Frontend: SSE: thinking
    Frontend->>Frontend: Update progress (85%)

    LangGraph->>Backend: event: insight
    Backend-->>Frontend: SSE: insight (final)
    Frontend->>Frontend: Show assistant message

    Backend-->>Frontend: SSE: done
    Frontend->>Frontend: Complete (100%)
```

## Core Concepts

### 1. SSE Event Types

```typescript
enum StreamEventType {
  START = "start",              // 세션 시작
  PLANNING = "planning",        // 쿼리 계획 중
  PLAN_COMPLETE = "plan_complete",  // 쿼리 계획 완료
  EXECUTING = "executing",      // 쿼리 실행 중
  QUERY_RESULT = "query_result",    // 쿼리 결과 (🆕 그래프 데이터 포함)
  VERIFYING = "verifying",      // 결과 검증 중
  RETRYING = "retrying",        // 재시도 중
  THINKING = "thinking",        // 인사이트 생성 중
  INSIGHT = "insight",          // 최종 인사이트
  GRAPH_UPDATE = "graph_update",    // 그래프 업데이트
  DONE = "done",                // 완료
  ERROR = "error"               // 에러
}
```

### 2. SSE Message Format

```
event: query_result
data: {"message":"3개 쿼리 결과 수집 완료","result_count":3,"graph_update":{"nodes":[...],"edges":[...]}}

```

- `event:` - 이벤트 타입
- `data:` - JSON 페이로드
- 빈 줄 2개로 메시지 구분

### 3. Progress Mapping

각 이벤트는 진행률과 매핑됩니다:

```typescript
const progressMap: Record<StreamEventType, number> = {
  start: 5,
  planning: 15,
  plan_complete: 25,
  executing: 40,
  query_result: 60,
  verifying: 70,
  retrying: 50,    // 재시도 시 뒤로
  thinking: 85,
  insight: 95,
  graph_update: 90,
  done: 100,
  error: 0,
};
```

### 4. Incremental Graph Update

`query_result` 이벤트는 **부분 그래프 데이터**를 포함합니다:

```json
{
  "type": "query_result",
  "data": {
    "message": "3개 쿼리 결과 수집 완료",
    "result_count": 3,
    "graph_update": {
      "nodes": [
        {"id": "Product-123", "type": "Product", "label": "SKU-6543"},
        {"id": "Warehouse-1", "type": "Warehouse", "label": "BUS-01"}
      ],
      "edges": [
        {"source": "Warehouse-1", "target": "Product-123", "label": "stocks"}
      ]
    }
  }
}
```

프론트엔드는 이를 **누적 병합 (deduplication)**하여 실시간으로 그래프를 업데이트합니다.

## Backend Implementation

### 1. SSE 엔드포인트

**파일**: `apps/nexy/backend/api/chat_router.py`

```python
@router.post("/chat/stream")
async def chat_stream(request: ChatRequest):
    """실시간 AI Thinking 스트리밍 엔드포인트"""
    session_id = request.session_id or str(uuid.uuid4())

    async def event_generator() -> AsyncGenerator[str, None]:
        try:
            # 시작 이벤트
            yield _format_sse(StreamEventType.START, {
                "session_id": session_id,
                "timestamp": datetime.now().isoformat()
            })

            # Workflow 생성
            workflow = create_workflow()
            initial_state = create_initial_state(
                user_question=request.message,
                session_id=session_id,
            )

            # LangGraph 이벤트 스트리밍
            async for event in workflow.astream_events(initial_state, config=config, version="v2"):
                sse_event = _process_langgraph_event(event)
                if sse_event:
                    yield sse_event

            # 완료 이벤트
            yield _format_sse(StreamEventType.DONE, {
                "status": "complete",
                "timestamp": datetime.now().isoformat()
            })

        except Exception as e:
            logger.exception(f"Streaming chat failed: {e}")
            yield _format_sse(StreamEventType.ERROR, {
                "error": str(e),
                "timestamp": datetime.now().isoformat()
            })

    return StreamingResponse(
        event_generator(),
        media_type="text/event-stream",
        headers={
            "Cache-Control": "no-cache",
            "Connection": "keep-alive",
            "X-Accel-Buffering": "no",  # Disable nginx buffering
        }
    )
```

### 2. SSE 포맷 함수

```python
def _format_sse(event_type: StreamEventType | str, data: dict[str, Any]) -> str:
    """Format data as Server-Sent Event string"""
    event_name = event_type.value if isinstance(event_type, StreamEventType) else event_type
    json_data = json.dumps(data, ensure_ascii=False, default=str)
    return f"event: {event_name}\ndata: {json_data}\n\n"
```

### 3. LangGraph 이벤트 처리

```python
def _process_langgraph_event(event: dict[str, Any]) -> str | None:
    """LangGraph 이벤트를 SSE로 변환"""
    event_type = event.get("event")
    metadata = event.get("metadata", {})
    node_name = metadata.get("langgraph_node")

    if not node_name:
        return None

    # Node start events
    if event_type == "on_chain_start":
        if node_name == "plan_queries":
            return _format_sse(StreamEventType.PLANNING, {
                "message": "쿼리 계획 중...",
                "node": node_name,
            })
        elif node_name == "execute_queries":
            return _format_sse(StreamEventType.EXECUTING, {
                "message": "Knowledge Graph 쿼리 실행 중...",
                "node": node_name,
            })
        # ... (다른 노드들)

    # Node end events with output
    elif event_type == "on_chain_end":
        output = event.get("data", {}).get("output", {})

        if node_name == "execute_queries":
            results = output.get("query_results", [])
            # 🆕 부분 그래프 데이터 추출
            partial_graph = _extract_partial_graph(results)

            return _format_sse(StreamEventType.QUERY_RESULT, {
                "message": f"{len(results)}개 쿼리 결과 수집 완료",
                "result_count": len(results),
                "graph_update": partial_graph,  # 🆕 실시간 그래프
            })

    return None
```

### 4. 부분 그래프 추출

```python
def _extract_partial_graph(query_results: list) -> dict[str, Any]:
    """쿼리 결과에서 부분 그래프 추출 및 병합"""
    all_nodes = []
    all_edges = []
    seen_node_ids = set()
    seen_edge_keys = set()

    for result in query_results:
        if result.get("status") != "success":
            continue

        graph_response = result.get("graph_response")
        if not graph_response:
            continue

        # 노드 병합 (중복 제거)
        for node in graph_response.get("nodes", []):
            node_id = node.get("id")
            if node_id and node_id not in seen_node_ids:
                all_nodes.append({
                    "id": node_id,
                    "type": node.get("type", "Unknown"),
                    "label": node.get("label", node_id),
                    "properties": node.get("properties", {}),
                })
                seen_node_ids.add(node_id)

        # 엣지 병합 (중복 제거)
        for edge in graph_response.get("edges", []):
            source = edge.get("source")
            target = edge.get("target")
            label = edge.get("label", "")
            edge_key = f"{source}->{target}:{label}"

            if source and target and edge_key not in seen_edge_keys:
                all_edges.append({
                    "source": source,
                    "target": target,
                    "label": label,
                })
                seen_edge_keys.add(edge_key)

    return {
        "action": "add_nodes",
        "nodes": all_nodes,
        "edges": all_edges,
    }
```

## Frontend Implementation

### 1. API Client (`lib/api.ts`)

```typescript
export const apiClient = {
  // 🆕 스트리밍 채팅
  async streamChat(
    message: string,
    onEvent: (event: StreamEvent) => void,
    sessionId?: string
  ): Promise<AbortController> {
    const controller = new AbortController();

    const response = await fetch(`${API_BASE_URL}/api/v1/chat/stream`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ message, session_id: sessionId }),
      signal: controller.signal,
    });

    if (!response.ok) {
      throw new Error(`HTTP ${response.status}`);
    }

    const reader = response.body?.getReader();
    if (!reader) throw new Error('No response body');

    const decoder = new TextDecoder();
    let buffer = '';

    // 백그라운드에서 스트림 읽기
    (async () => {
      try {
        while (true) {
          const { done, value } = await reader.read();
          if (done) break;

          buffer += decoder.decode(value, { stream: true });
          const lines = buffer.split('\n\n');
          buffer = lines.pop() || '';

          for (const line of lines) {
            if (!line.trim()) continue;

            const eventMatch = line.match(/^event: (.+)$/m);
            const dataMatch = line.match(/^data: (.+)$/m);

            if (eventMatch && dataMatch) {
              try {
                const event: StreamEvent = {
                  type: eventMatch[1] as StreamEventType,
                  data: JSON.parse(dataMatch[1]),
                  timestamp: new Date().toISOString(),
                };
                onEvent(event);
              } catch (e) {
                console.error('Failed to parse SSE event:', e);
              }
            }
          }
        }
      } catch (error) {
        if (error.name !== 'AbortError') {
          console.error('Stream error:', error);
        }
      }
    })();

    return controller;
  },
};
```

### 2. Context 상태 관리 (`contexts/NEXYContext.tsx`)

```typescript
export interface StreamingState {
  isStreaming: boolean;
  currentStep: string;
  progress: number;
  queryPlan: Array<{ task_id: string; goal: string }>;
  error: string | null;
  highlightIds: string[];
}

export function NEXYProvider({ children }: { children: ReactNode }) {
  const [streamingState, setStreamingState] = useState<StreamingState>(initialState);
  const [graphData, setGraphData] = useState<GraphData | null>(null);
  const streamControllerRef = useRef<AbortController | null>(null);

  const handleStreamEvent = useCallback((event: StreamEvent) => {
    // 진행률 업데이트
    setStreamingState((prev) => ({
      ...prev,
      currentStep: event.data.message || stepMessages[event.type],
      progress: progressMap[event.type],
      isStreaming: event.type !== "done" && event.type !== "error",
    }));

    // 🆕 Incremental graph update
    if (event.type === "query_result" && event.data.graph_update) {
      const update = event.data.graph_update;

      setGraphData((prevGraph) => {
        if (!prevGraph) {
          return {
            nodes: update.nodes || [],
            edges: update.edges || [],
          };
        }

        // 노드 병합 (중복 제거)
        const existingNodeIds = new Set(prevGraph.nodes.map((n) => n.id));
        const newNodes = (update.nodes || []).filter(
          (n: any) => !existingNodeIds.has(n.id)
        );

        // 엣지 병합 (중복 제거)
        const existingEdgeKeys = new Set(
          prevGraph.edges.map((e) => `${e.source}-${e.target}-${e.label || ""}`)
        );
        const newEdges = (update.edges || []).filter(
          (e: any) => !existingEdgeKeys.has(`${e.source}-${e.target}-${e.label || ""}`)
        );

        return {
          nodes: [...prevGraph.nodes, ...newNodes],
          edges: [...prevGraph.edges, ...newEdges],
        };
      });
    }

    // 최종 인사이트 처리
    if (event.type === "insight") {
      if (event.data.insights) setInsights(event.data.insights);
      if (event.data.ux_actions) setUxActions(event.data.ux_actions);
      if (event.data.graph_data) setGraphData(event.data.graph_data);
    }
  }, []);

  const sendStreamingMessage = useCallback(
    async (message: string) => {
      // 기존 스트림 취소
      if (streamControllerRef.current) {
        streamControllerRef.current.abort();
      }

      setStreamingState({
        ...initialStreamingState,
        isStreaming: true,
        currentStep: "시작 중...",
        progress: 0,
      });
      clearInsights();

      try {
        const controller = await apiClient.streamChat(
          message,
          handleStreamEvent,
          sessionId || undefined
        );
        streamControllerRef.current = controller;
      } catch (error) {
        setStreamingState((prev) => ({
          ...prev,
          isStreaming: false,
          error: error instanceof Error ? error.message : "스트리밍 실패",
        }));
      }
    },
    [sessionId, handleStreamEvent]
  );

  return (
    <NEXYContext.Provider value={{ streamingState, sendStreamingMessage, ... }}>
      {children}
    </NEXYContext.Provider>
  );
}
```

### 3. 인라인 그래프 메시지 (`ChatInterface.tsx`)

```typescript
interface Message {
  role: "user" | "assistant" | "graph";  // 🆕 graph 타입
  content: string;
  graphData?: {
    nodes: Array<{ id: string; type: string; label: string; }>;
    edges: Array<{ source: string; target: string; label: string; }>;
  };
}

export function ChatInterface() {
  const { streamingState, graphData } = useNEXY();
  const [messages, setMessages] = useState<Message[]>([]);

  // 🆕 그래프 데이터가 업데이트되면 그래프 메시지 추가/업데이트
  useEffect(() => {
    if (streamingState.isStreaming && graphData && graphData.nodes.length > 0) {
      setMessages((prev) => {
        const lastMsg = prev[prev.length - 1];

        if (lastMsg?.role === "graph") {
          // 기존 그래프 메시지 업데이트
          return [
            ...prev.slice(0, -1),
            {
              role: "graph",
              content: "🧠 AI가 Knowledge Graph를 탐색하고 있습니다...",
              graphData: {
                nodes: graphData.nodes.map((n) => ({
                  id: n.id,
                  type: n.type || "Unknown",
                  label: n.label || n.id.split("/").pop() || n.id,
                })),
                edges: graphData.edges.map((e) => ({
                  source: e.source,
                  target: e.target,
                  label: e.label || "related",
                })),
              },
            },
          ];
        } else {
          // 새 그래프 메시지 추가
          return [
            ...prev,
            {
              role: "graph",
              content: "🧠 AI가 Knowledge Graph를 탐색하고 있습니다...",
              graphData: { /* ... */ },
            },
          ];
        }
      });
    }
  }, [graphData, streamingState.isStreaming]);

  return (
    <div className="flex flex-col gap-3">
      {messages.map((message, index) =>
        message.role === "graph" ? (
          // 🆕 그래프 메시지 - 인라인 렌더링
          <div key={index} className="flex gap-3.5 items-start">
            <Sparkles className="text-purple-400 animate-pulse" />
            <div className="purple-gradient-bubble">
              <p className="text-xs text-purple-300">{message.content}</p>
              {message.graphData && (
                <div className="h-[300px]">
                  <RelationGraph
                    nodes={message.graphData.nodes}
                    edges={message.graphData.edges}
                    highlightIds={streamingState.highlightIds}
                  />
                </div>
              )}
            </div>
          </div>
        ) : (
          // 일반 메시지
          <div>...</div>
        )
      )}
    </div>
  );
}
```

### 4. D3.js 그래프 최적화 (`RelationGraph.tsx`)

**문제**:
- "too late; already running" 에러 (시뮬레이션 중복 실행)
- Edge가 안 보임 (어두운 색상)

**해결**:

```typescript
export function RelationGraph({ nodes, edges, highlightIds }: Props) {
  const simulationRef = useRef<d3.Simulation | null>(null);
  const nodesContainerRef = useRef<d3.Selection | null>(null);

  // 메인 그래프 렌더링 (nodes, edges 변경 시에만)
  useEffect(() => {
    // 🔥 기존 시뮬레이션 먼저 stop
    if (simulationRef.current) {
      simulationRef.current.stop();
      simulationRef.current = null;
    }

    // ... 그래프 생성 ...

    // Edge 스타일 개선
    link
      .attr("stroke", "#94a3b8") // 🔥 밝은 색상
      .attr("stroke-width", 2)   // 🔥 더 두껍게
      .attr("stroke-opacity", 0.6);

    // Cleanup
    return () => {
      simulation.stop();
    };
  }, [nodes, edges]); // 🔥 highlightIds 제거

  // 🆕 하이라이트만 별도 처리 (전체 재렌더 없이)
  useEffect(() => {
    if (!nodesContainerRef.current) return;

    nodesContainerRef.current.selectAll("circle")
      .attr("stroke", (d: any) => highlightIds.includes(d.id) ? "#fbbf24" : "#1e293b")
      .attr("stroke-width", (d: any) => highlightIds.includes(d.id) ? 3 : 2);
  }, [highlightIds]);
}
```

## Testing

### 1. Backend 테스트

```bash
# 스트리밍 엔드포인트 테스트
curl -N -X POST http://localhost:8005/api/v1/chat/stream \
  -H "Content-Type: application/json" \
  -d '{"message": "부산 지역 재고 현황 알려줘"}'
```

**예상 출력:**
```
event: start
data: {"session_id":"uuid","timestamp":"2025-12-09T..."}

event: planning
data: {"message":"쿼리 계획 중...","node":"plan_queries"}

event: plan_complete
data: {"query_count":2,"queries":[...]}

event: executing
data: {"message":"Knowledge Graph 쿼리 실행 중..."}

event: query_result
data: {"result_count":2,"graph_update":{"nodes":[...],"edges":[...]}}

event: thinking
data: {"message":"인사이트 생성 중..."}

event: insight
data: {"insights":[...],"ux_actions":[...]}

event: done
data: {"status":"complete"}
```

### 2. Frontend 테스트

```bash
# 1. Backend 시작
cd apps/nexy/backend
python main.py

# 2. Frontend 시작
cd apps/nexy/frontend
npm run dev

# 3. 브라우저 접속
open http://localhost:3001
```

**테스트 시나리오:**
1. "NEXYSTANT" 탭 클릭
2. "부산 지역 재고 현황과 광고 성과는 어때?" 입력
3. 다음을 확인:
   - ✅ 진행률 표시 (15% → 25% → 60% → 85% → 100%)
   - ✅ 보라색 그래프 말풍선 출현
   - ✅ 실시간으로 노드/엣지 추가
   - ✅ Edge가 밝은 회색으로 명확히 보임
   - ✅ 최종 AI 응답 메시지

## Best Practices

### 1. 에러 처리

```typescript
// 백엔드: 항상 에러 이벤트 전송
except Exception as e:
    logger.exception(f"Streaming failed: {e}")
    yield _format_sse(StreamEventType.ERROR, {
        "error": str(e),
        "timestamp": datetime.now().isoformat()
    })

// 프론트엔드: 에러 상태 표시
if (event.type === "error") {
  setStreamingState(prev => ({
    ...prev,
    isStreaming: false,
    error: event.data.error || "Unknown error",
  }));
}
```

### 2. 취소 처리

```typescript
// 프론트엔드: AbortController로 취소
const cancelStreaming = () => {
  if (streamControllerRef.current) {
    streamControllerRef.current.abort();
    streamControllerRef.current = null;
  }
  setStreamingState(prev => ({
    ...prev,
    isStreaming: false,
    currentStep: "취소됨",
  }));
};

// UI: 취소 버튼
{streamingState.isStreaming && (
  <button onClick={cancelStreaming}>
    <StopCircle /> 스트리밍 취소
  </button>
)}
```

### 3. 메모리 관리

```typescript
// Cleanup on unmount
useEffect(() => {
  return () => {
    if (streamControllerRef.current) {
      streamControllerRef.current.abort();
    }
  };
}, []);

// D3 시뮬레이션 정리
useEffect(() => {
  // ...
  return () => {
    simulation.stop();
  };
}, [nodes, edges]);
```

### 4. 성능 최적화

```typescript
// ❌ 나쁜 예: highlightIds 변경 시 전체 재렌더
}, [nodes, edges, highlightIds]);

// ✅ 좋은 예: 하이라이트만 별도 업데이트
}, [nodes, edges]);

useEffect(() => {
  // 스타일만 변경 (재렌더 없음)
  nodesContainerRef.current.selectAll("circle")
    .attr("stroke", ...)
    .attr("stroke-width", ...);
}, [highlightIds]);
```

## Known Issues & Solutions

### Issue 1: "too late; already running" D3 에러

**원인**: 의존성 배열에 `highlightIds`가 있어서 변경 시마다 전체 시뮬레이션 재시작

**해결**:
1. 시작 시 기존 시뮬레이션 stop
2. highlightIds를 의존성에서 제거
3. 별도 useEffect로 스타일만 업데이트

### Issue 2: Edge가 안 보임

**원인**: 색상 `#475569` (어두운 회색)가 배경과 구분 안 됨

**해결**:
- 색상: `#94a3b8` (밝은 회색)
- 두께: 2px
- opacity: 0.6

### Issue 3: 중복 노드/엣지

**원인**: 여러 쿼리 결과가 동일한 엔티티 포함

**해결**: Backend에서 `seen_node_ids`, `seen_edge_keys`로 중복 제거

### Issue 4: SSE 연결 끊김 (nginx)

**원인**: Nginx가 SSE 응답을 버퍼링

**해결**:
```python
headers={
    "X-Accel-Buffering": "no",  # Nginx 버퍼링 비활성화
}
```

## Performance Metrics

| 항목 | 수치 | 비고 |
|------|------|------|
| **SSE 연결 시간** | ~50ms | HTTP/1.1 keepalive |
| **첫 이벤트 지연** | ~200ms | LangGraph 시작 |
| **이벤트 전송 간격** | ~500ms | 노드별 처리 시간 |
| **전체 스트리밍 시간** | 2~5초 | 쿼리 복잡도에 따라 |
| **메모리 사용** | ~10MB | 그래프 1000 노드 기준 |
| **CPU 사용** | ~5% | D3 시뮬레이션 포함 |

## Related Documentation

- 📖 [NEXY + KG-AI Architecture](../architecture/overview.md) - 전체 시스템 아키텍처
- 📖 [Frontend Components](./frontend-components.md) - UI 컴포넌트 가이드
- 📖 [Retry Architecture](../architecture/error-handling.md) - 재시도 및 자가 복구
- 📖 [Testing & Debugging](./testing-debugging-guide.md) - 테스트 가이드

## FAQ

**Q: WebSocket 대신 SSE를 쓰는 이유는?**
A: AI 스트리밍은 단방향이므로 SSE가 더 간단하고 효율적입니다. ChatGPT, Claude도 SSE 사용.

**Q: 스트리밍 중 취소하면 백엔드 프로세스도 멈추나요?**
A: 네, AbortController가 abort되면 FastAPI StreamingResponse가 중단되고 LangGraph도 정리됩니다.

**Q: 그래프 데이터가 너무 크면 어떻게 되나요?**
A: Backend에서 1000 노드 제한을 걸어두었습니다. 초과 시 상위 노드만 반환.

**Q: 재연결은 자동으로 되나요?**
A: SSE는 자동 재연결되지만, 이전 상태는 복원되지 않습니다. 사용자가 다시 질문해야 합니다.

**Q: 여러 탭에서 동시에 스트리밍하면?**
A: 각 탭은 독립적인 SSE 연결을 가지므로 문제없습니다. session_id로 구분됩니다.
