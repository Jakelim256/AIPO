---
title: Backend Integration Overview
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/frontend"
---
# Backend Integration Overview

> 이 Hub는 사람을 위한 TOC입니다.

## TL;DR

Frontend는 **Orval**로 자동 생성된 **타입-세이프 SDK**를 통해 Backend API와 연동합니다.
- **SDK 위치**: `packages/utils/src/sdk/clair/`
- **생성 방법**: `pnpm orval:generate`
- **OpenAPI 소스**: Backend Investigation API (`http://localhost:8000/openapi.json`)
- **상태 관리**: **TanStack Query** (서버 데이터)
- **인증**: **JWT Bearer Token**

## Overview

Frontend와 Backend는 REST API를 통해 통신하며, Orval을 사용하여 OpenAPI 명세로부터 API 클라이언트를 자동 생성합니다.

## Architecture

```mermaid
graph TB
    subgraph "Backend Services"
        A[Investigation API<br/>Port 8000]
        B[Batch API<br/>Port 8080<br/>AutoTrace]
        C[AI Report<br/>Port 8123]
    end

    subgraph "API Definition"
        D[OpenAPI<br/>Specification]
    end

    subgraph "Frontend"
        E[Orval<br/>Code Generator]
        F[@lambda256/clair-utils<br/>Generated SDK]
        G[TanStack Query<br/>Hooks]
        H[React Components]
    end

    A -->|/openapi.json| D
    D -->|pnpm orval:generate| E
    E --> F
    F --> G
    G --> H

    H -->|HTTP Requests| A
    H -->|HTTP Requests| B
    H -->|HTTP Requests| C

    style A fill:#f3e5f5
    style B fill:#f3e5f5
    style C fill:#f3e5f5
    style D fill:#fff9c4
    style E fill:#e1f5ff
    style F fill:#e1f5ff
    style G fill:#e1f5ff
    style H fill:#e8f5e9
```

## Backend Services

### Investigation API (Port 8000)

**Base URL**: `http://localhost:8000` (local), `https://clair-service-api-v2.lambda256-dev.net` (dev)

**주요 API 그룹:**
- **Session API**: Workspace 관리 (`/api/v1/sessions`)
- **Graph API**: 트랜잭션/계정 그래프 (`/api/v1/graphs`)
- **Search API**: 엔티티 검색 (`/api/v1/search`)
- **AutoTrace API**: 자금 추적 (`/api/v1/autotrace`)
- **Tag API**: 커스텀 태그 (`/api/v1/tags`)

### Batch API (Port 8080)

AutoTrace 백그라운드 처리 서비스
- Investigation API에서 프록시되어 호출됨
- Frontend는 직접 접근하지 않음

### AI Report Generator (Port 8123)

AI 기반 리포트 생성 서비스
- 환경변수로 포트 변경 가능
- Investigation API 결과를 기반으로 리포트 생성

## API SDK

### Orval 자동 생성

```bash
# SDK 생성 (packages/utils 내에서 실행)
cd ~/clair/lambda-clair-fe
pnpm orval:generate
```

**생성 위치**: `packages/utils/src/sdk/clair/`

**생성되는 파일:**
- `*.ts` - API 함수 (e.g., `createSession`, `searchAccounts`)
- `*.msw.ts` - MSW 핸들러 (API mocking)
- `model.ts` - TypeScript 타입 정의

### SDK 사용 예시

```typescript
import { createSession, getSessionGraph } from '@lambda256/clair-utils/sdk/clair';
import { useQuery, useMutation } from '@tanstack/react-query';

// Session 생성
const { mutate: createNewSession } = useMutation({
  mutationFn: createSession,
  onSuccess: (data) => {
    console.log('Session created:', data.data.id);
  }
});

// Session 그래프 조회
const { data: graphData } = useQuery({
  queryKey: ['session-graph', sessionId],
  queryFn: () => getSessionGraph(sessionId, { size: 200, type: 'both' })
});
```

## Authentication

### JWT Token 관리

**Token 저장:**
- LocalStorage 또는 Cookie에 저장
- `clair-utils` 내 auth 유틸리티 사용

**Token 주입:**
```typescript
// Orval 생성 SDK는 자동으로 Authorization 헤더 추가
// packages/utils/src/sdk/clair/orval.config.ts에 설정됨

// 수동 설정 예시 (필요 시)
import axios from 'axios';

axios.defaults.headers.common['Authorization'] = `Bearer ${token}`;
```

**Token 갱신:**
- Refresh token 패턴 사용
- TanStack Query의 `onError`에서 401 처리

## Data Flow

### Typical Request Flow

```mermaid
sequenceDiagram
    participant User
    participant Component
    participant TanStack
    participant SDK
    participant API

    User->>Component: 트랜잭션 검색
    Component->>TanStack: useQuery({ queryFn })
    TanStack->>SDK: searchTransactions(params)
    SDK->>API: GET /api/v1/search/transactions
    API-->>SDK: { data: [...] }
    SDK-->>TanStack: Typed Response
    TanStack-->>Component: { data, isLoading, error }
    Component-->>User: 검색 결과 표시
```

## Environment Configuration

### Development

```bash
# .env.local (apps/web/)
NEXT_PUBLIC_API_BASE_URL=http://localhost:8000
NEXT_PUBLIC_BATCH_API_URL=http://localhost:8080
NEXT_PUBLIC_AI_REPORT_URL=http://localhost:8123
```

### Production

```bash
# .env.production
NEXT_PUBLIC_API_BASE_URL=https://clair-service-api-v2.luniverse.com
NEXT_PUBLIC_BATCH_API_URL=https://clair-batch-api.luniverse.com
NEXT_PUBLIC_AI_REPORT_URL=https://clair-ai-report-generator.luniverse.com
```

## Common Integration Patterns

### 1. Simple Data Fetch

```typescript
import { searchAccounts } from '@lambda256/clair-utils/sdk/clair';
import { useQuery } from '@tanstack/react-query';

function AccountSearch({ address }: { address: string }) {
  const { data, isLoading, error } = useQuery({
    queryKey: ['account', address],
    queryFn: () => searchAccounts({ address, size: 1 })
  });

  if (isLoading) return <div>Loading...</div>;
  if (error) return <div>Error: {error.message}</div>;

  return <div>{data?.data.accounts[0].address}</div>;
}
```

### 2. Mutation with Optimistic Update

```typescript
import { createSession } from '@lambda256/clair-utils/sdk/clair';
import { useMutation, useQueryClient } from '@tanstack/react-query';

function CreateSessionButton() {
  const queryClient = useQueryClient();

  const { mutate } = useMutation({
    mutationFn: createSession,
    onMutate: async (newSession) => {
      // Optimistic update
      await queryClient.cancelQueries({ queryKey: ['sessions'] });
      const previous = queryClient.getQueryData(['sessions']);

      queryClient.setQueryData(['sessions'], (old: any) => [
        ...old,
        { ...newSession, id: 'temp-id', status: 'ACTIVE' }
      ]);

      return { previous };
    },
    onError: (err, newSession, context) => {
      // Rollback on error
      queryClient.setQueryData(['sessions'], context?.previous);
    },
    onSuccess: () => {
      // Refetch to get server data
      queryClient.invalidateQueries({ queryKey: ['sessions'] });
    }
  });

  return <button onClick={() => mutate({ entityId: '...' })}>Create</button>;
}
```

### 3. Paginated Data

```typescript
import { searchTransactionsByAddress } from '@lambda256/clair-utils/sdk/clair';
import { useInfiniteQuery } from '@tanstack/react-query';

function TransactionList({ address }: { address: string }) {
  const {
    data,
    fetchNextPage,
    hasNextPage,
    isFetchingNextPage
  } = useInfiniteQuery({
    queryKey: ['transactions', address],
    queryFn: ({ pageParam = undefined }) =>
      searchTransactionsByAddress({
        address,
        size: 20,
        cursor: pageParam
      }),
    getNextPageParam: (lastPage) => lastPage.data.cursor,
    initialPageParam: undefined
  });

  return (
    <>
      {data?.pages.map((page) =>
        page.data.transactions.map((tx) => <div key={tx.id}>{tx.hash}</div>)
      )}
      {hasNextPage && (
        <button onClick={() => fetchNextPage()} disabled={isFetchingNextPage}>
          Load More
        </button>
      )}
    </>
  );
}
```

## Error Handling

### API Error Types

```typescript
// Orval 생성 SDK의 에러 타입
interface ApiError {
  error: {
    code: string;      // "COMMON_PARAMETERS_INVALID"
    message: string;   // "Session not found or expired"
  }
}
```

### Global Error Handler

```typescript
import { QueryClient } from '@tanstack/react-query';

const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      onError: (error) => {
        // 401: Token expired
        if (error.response?.status === 401) {
          // Redirect to login
        }
        // 403: Unauthorized
        if (error.response?.status === 403) {
          // Show permission error
        }
      }
    }
  }
});
```

## Testing

### MSW Integration

```typescript
import { http, HttpResponse } from 'msw';
import { setupServer } from 'msw/node';
import { getSearchAccountsResponseMock } from '@lambda256/clair-utils/sdk/clair/search.msw';

const server = setupServer(
  http.get('http://localhost:8000/api/v1/search/accounts', () => {
    return HttpResponse.json(getSearchAccountsResponseMock());
  })
);

beforeAll(() => server.listen());
afterEach(() => server.resetHandlers());
afterAll(() => server.close());
```

## Best Practices

### Do

- Orval 생성 SDK 사용 (타입 안전성)
- TanStack Query로 API 데이터 관리
- MSW로 API mocking (개발/테스트)
- 환경변수로 API URL 관리
- 에러 핸들링 일관성 유지

### Don't

- 직접 fetch/axios 사용 (SDK 우선)
- useState로 API 데이터 저장
- 하드코딩된 API URL
- Backend 도메인 로직 복제
- 에러 무시

## Troubleshooting

### SDK 타입 오류
```bash
# Backend OpenAPI 명세 변경 후 재생성
pnpm orval:generate
```

### CORS 오류
Backend `application-local.yml`에서 CORS 설정 확인:
```yaml
cors:
  allowed-origins:
    - http://localhost:3000
    - http://localhost:3001
```

### 401 Unauthorized
- JWT 토큰 유효성 확인
- Token 만료 시간 확인
- Backend logs 확인

## 다음 단계

- Orval SDK 상세를 보려면 → [API SDK Guide](./api-sdk.md)
- Frontend-Backend 흐름을 이해하려면 → [Data Flow Guide](./data-flow.md)
- Backend 응답 그룹핑 로직은 → [Transaction Grouping](./transaction-grouping.md)
- TanStack Query 사용법은 → [State Management](../frontend/state-management.md)
- Frontend 전체 구조는 → [Frontend Hub](../frontend/frontend.md)
- Investigation API 문서는 → [Investigation Hub](../investigation/investigation.md)

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-30 | Initial integration guide |
