---
title: Web App (User-facing) Guide
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/frontend"
---
# Web App (User-facing) Guide

## TL;DR

사용자를 위한 블록체인 데이터 분석 웹 애플리케이션입니다.
- **Package**: `@lambda256/clair-client`
- **Port**: 3000 (dev)
- **Tech**: Next.js 15, React 19, TypeScript
- **주요 기능**: Search, Cases, Traces, Monitoring
- **상태 관리**: Zustand (client), TanStack Query (server), nuqs (URL)

⏱️ Reading time: ~10 minutes

## Overview

Web 앱은 Lambda Clair의 메인 사용자 인터페이스로, 블록체인 데이터 검색, 트랜잭션 추적, 케이스 관리 기능을 제공합니다.

## Application Structure

```
apps/web/
├── app/                            # Next.js App Router
│   ├── (auth)/                     # 인증 관련 페이지
│   │   └── auth/                   # 로그인/회원가입
│   ├── (service)/                  # 메인 서비스 페이지
│   │   ├── search/                 # 검색
│   │   ├── cases/                  # 케이스 관리
│   │   ├── traces/                 # 트랜잭션 추적 (Session 기반)
│   │   ├── monitoring/             # 모니터링
│   │   └── _components/            # 공통 컴포넌트
│   └── popup/                      # 팝업 페이지
│       └── reports/                # AI 리포트 팝업
├── components/                     # 페이지별 컴포넌트
├── hooks/                          # Custom React hooks
├── store/                          # Zustand stores
├── schemas/                        # Zod schemas
├── utils/                          # 유틸리티 함수
└── i18n/                           # 국제화
```

## Core Features

### 1. Search (`/search`)

**목적**: 온체인 데이터 검색 및 필터링

**주요 기능:**
- 트랜잭션 검색 (해시, 주소, 블록)
- 계정 검색 (주소, 태그)
- 고급 필터 (기간, 네트워크, 금액 범위)
- 검색 결과 목록 및 상세 보기

**State Management:**
```typescript
// URL 상태 (nuqs)
const [filters, setFilters] = useSearchParams({
  address: '',
  network: 'ethereum',
  from: null,
  to: null
});

// Server 상태 (TanStack Query)
const { data } = useQuery({
  queryKey: ['search', filters],
  queryFn: () => searchTransactions(filters)
});
```

**주요 컴포넌트:**
- `SearchForm` - 검색 폼 및 필터
- `SearchResults` - 검색 결과 목록
- `TransactionDetail` - 트랜잭션 상세

📖 **Backend API**: Backend `knowledge/investigation/search/`

### 2. Cases (`/cases`)

**목적**: 조사 케이스 생성 및 관리

**주요 기능:**
- 케이스 목록 조회
- 케이스 생성/수정/삭제
- 케이스별 저장된 그래프 데이터 조회
- 케이스 공유

**Data Flow:**
```mermaid
sequenceDiagram
    participant User
    participant CasePage
    participant SessionAPI
    participant CaseAPI

    User->>CasePage: 케이스 생성 클릭
    CasePage->>SessionAPI: POST /sessions (entityId)
    SessionAPI-->>CasePage: { sessionId, status: ACTIVE }
    Note over CasePage: 세션에서 데이터 수집
    CasePage->>SessionAPI: PUT /sessions/{id}/save
    SessionAPI-->>CaseAPI: Case 저장
    CaseAPI-->>CasePage: { caseId }
```

**주요 컴포넌트:**
- `CaseList` - 케이스 목록
- `CaseDetail` - 케이스 상세 (그래프 표시)
- `CaseForm` - 케이스 생성/수정 폼

📖 **Backend API**: Backend `knowledge/investigation/session/`

### 3. Traces (`/traces/[caseId]`)

**목적**: 트랜잭션 관계 추적 및 시각화

**주요 기능:**
- Session 기반 그래프 로드
- AutoTrace 결과 시각화
- 노드/엣지 인터랙션 (클릭, 확장, 필터링)
- 그래프 레이아웃 (Force-directed, Hierarchical)
- 태그 표시 (CEX, DEX, MIXER 등)

**Graph Visualization:**
```typescript
// Session 그래프 조회
const { data: graphData } = useQuery({
  queryKey: ['session-graph', sessionId],
  queryFn: () => getSessionGraph(sessionId, {
    size: 200,
    type: 'both' // nodes + edges
  })
});

// AutoTrace 결과 조회 (자동으로 세션에 추가됨)
const { data: traceData } = useQuery({
  queryKey: ['autotrace-result', sessionId, taskId],
  queryFn: () => getAutotraceResults(sessionId, taskId, {
    size: 100,
    type: 'both'
  })
});
```

**Graph Library:**
- **vis-network** 또는 **react-force-graph** (확인 필요)
- Force-directed layout
- Interactive zoom/pan

**주요 컴포넌트:**
- `GraphCanvas` - 그래프 캔버스
- `NodeDetail` - 노드 상세 정보 사이드바
- `GraphControls` - 레이아웃, 필터, 줌 컨트롤
- `AutoTracePanel` - AutoTrace 실행 패널

📖 **Backend API**:
- Backend `knowledge/investigation/session/`
- Backend `knowledge/investigation/autotrace/`

### 4. Monitoring (`/monitoring`)

**목적**: 주소/트랜잭션 모니터링 및 알림

**주요 기능:**
- 모니터링 대상 등록 (주소, 트랜잭션 패턴)
- 알림 설정 (금액, 빈도, 태그)
- 모니터링 목록 및 상세
- 알림 이력

**주요 컴포넌트:**
- `MonitoringList` - 모니터링 목록
- `MonitoringForm` - 모니터링 등록 폼
- `AlertHistory` - 알림 이력

## State Management

### 3-Layer Architecture

**1. URL State (nuqs)**
```typescript
import { useQueryStates, parseAsString, parseAsArrayOf } from 'nuqs';

const [params, setParams] = useQueryStates({
  address: parseAsString,
  networks: parseAsArrayOf(parseAsString),
  from: parseAsString,
  to: parseAsString
});
```

**특징:**
- URL 쿼리와 동기화
- 페이지 새로고침 시 상태 유지
- URL 공유 가능

**2. Server State (TanStack Query)**
```typescript
import { useQuery, useMutation } from '@tanstack/react-query';
import { searchTransactions } from '@lambda256/clair-utils/sdk/clair';

// 데이터 조회
const { data, isLoading, error } = useQuery({
  queryKey: ['transactions', params],
  queryFn: () => searchTransactions(params)
});

// 데이터 변경
const { mutate } = useMutation({
  mutationFn: createSession,
  onSuccess: () => {
    queryClient.invalidateQueries({ queryKey: ['sessions'] });
  }
});
```

**3. Client State (Zustand)**
```typescript
// store/ui-store.ts
import { create } from 'zustand';

interface UIStore {
  sidebarOpen: boolean;
  selectedNode: string | null;
  setSidebarOpen: (open: boolean) => void;
  setSelectedNode: (id: string | null) => void;
}

export const useUIStore = create<UIStore>((set) => ({
  sidebarOpen: true,
  selectedNode: null,
  setSidebarOpen: (open) => set({ sidebarOpen: open }),
  setSelectedNode: (id) => set({ selectedNode: id })
}));
```

## Routing & Navigation

### App Router Structure

```
/(auth)/
  └── auth/                         # 로그인 페이지

/(service)/
  ├── search/                       # 검색
  ├── cases/                        # 케이스 목록
  ├── cases/[id]/                   # 케이스 상세
  ├── traces/[caseId]/              # 트랜잭션 추적 (Session)
  └── monitoring/                   # 모니터링

popup/
  └── reports/[reportId]/           # AI 리포트 팝업
```

### Navigation Guards

```typescript
// middleware.ts
export function middleware(request: NextRequest) {
  const token = request.cookies.get('auth_token');

  // Protected routes
  if (request.nextUrl.pathname.startsWith('/cases')) {
    if (!token) {
      return NextResponse.redirect(new URL('/auth', request.url));
    }
  }
}
```

## API Integration

### Backend Endpoints Used

**Session API:**
- `POST /api/v1/sessions` - 세션 생성
- `GET /api/v1/sessions/{id}/graph` - 그래프 조회
- `PUT /api/v1/sessions/{id}/save` - 케이스 저장

**Search API:**
- `GET /api/v1/search/accounts` - 계정 검색
- `GET /api/v1/search/transactions/by-address` - 트랜잭션 검색

**Graph API:**
- `GET /api/v1/graphs/actions/transaction/{hash}` - 트랜잭션 그래프
- `GET /api/v1/graphs/objects/account/{address}` - 계정 그래프

**AutoTrace API:**
- `POST /api/v1/autotrace` - AutoTrace 실행
- `GET /api/v1/autotrace/{taskId}/status` - 상태 조회
- `GET /api/v1/sessions/{sessionId}/autotrace/{taskId}/results` - 결과 조회

📖 **SDK Usage**: `integration/integration.md`

## Styling

### Tailwind CSS

```typescript
// tailwind.config.ts
export default {
  content: [
    './app/**/*.{ts,tsx}',
    './components/**/*.{ts,tsx}',
    '../../packages/ui/src/**/*.{ts,tsx}' // clair-ui
  ],
  theme: {
    extend: {
      colors: {
        primary: {...},
        secondary: {...}
      }
    }
  }
}
```

### UI Components (clair-ui)

```typescript
import { Button, Input, Table } from '@lambda256/clair-ui';

<Button variant="primary" onClick={handleClick}>
  Search
</Button>
```

📖 **UI System**: `knowledge/frontend/shared/ui-components.md`

## Internationalization (i18n)

### next-intl Configuration

```typescript
// i18n/routing.ts
import { defineRouting } from 'next-intl/routing';

export const routing = defineRouting({
  locales: ['en', 'ko'],
  defaultLocale: 'ko'
});
```

### Usage

```typescript
import { useTranslations } from 'next-intl';

function SearchPage() {
  const t = useTranslations('search');

  return <h1>{t('title')}</h1>; // "검색" or "Search"
}
```

## Testing

### Vitest + React Testing Library

```typescript
import { render, screen } from '@testing-library/react';
import { SearchForm } from './SearchForm';

describe('SearchForm', () => {
  it('renders search input', () => {
    render(<SearchForm />);
    expect(screen.getByPlaceholderText('Search...')).toBeInTheDocument();
  });
});
```

### MSW (Mock Service Worker)

```typescript
import { http, HttpResponse } from 'msw';
import { setupServer } from 'msw/node';

const server = setupServer(
  http.get('http://localhost:8000/api/v1/search/accounts', () => {
    return HttpResponse.json({
      data: { accounts: [...] }
    });
  })
);
```

## Development Workflow

### Local Development

```bash
cd ~/clair/lambda-clair-fe

# 개발 서버 시작
pnpm --filter @lambda256/clair-client dev

# Port: http://localhost:3000
```

### Environment Variables

```bash
# .env.local
NEXT_PUBLIC_API_BASE_URL=http://localhost:8000
NEXT_PUBLIC_BATCH_API_URL=http://localhost:8080
NEXT_PUBLIC_AI_REPORT_URL=http://localhost:8123
```

### Build & Deploy

```bash
# Production build
pnpm --filter @lambda256/clair-client build

# Start production server
pnpm --filter @lambda256/clair-client start
```

## Common Patterns

### 1. Data Fetching with Pagination

```typescript
function TransactionList({ address }: { address: string }) {
  const {
    data,
    fetchNextPage,
    hasNextPage
  } = useInfiniteQuery({
    queryKey: ['transactions', address],
    queryFn: ({ pageParam }) =>
      searchTransactions({ address, cursor: pageParam }),
    getNextPageParam: (lastPage) => lastPage.data.cursor
  });

  return (
    <>
      {data?.pages.map((page) =>
        page.data.transactions.map((tx) => <TxRow key={tx.id} {...tx} />)
      )}
      {hasNextPage && <button onClick={() => fetchNextPage()}>More</button>}
    </>
  );
}
```

### 2. Form with URL Sync

```typescript
import { useQueryStates } from 'nuqs';
import { useForm } from 'react-hook-form';

function SearchForm() {
  const [params, setParams] = useQueryStates({
    address: parseAsString,
    network: parseAsString.withDefault('ethereum')
  });

  const { register, handleSubmit } = useForm({
    defaultValues: params
  });

  const onSubmit = (data) => {
    setParams(data); // URL 업데이트 → TanStack Query 자동 refetch
  };

  return <form onSubmit={handleSubmit(onSubmit)}>...</form>;
}
```

### 3. Optimistic Update

```typescript
const { mutate } = useMutation({
  mutationFn: deleteCase,
  onMutate: async (caseId) => {
    await queryClient.cancelQueries({ queryKey: ['cases'] });
    const previous = queryClient.getQueryData(['cases']);

    queryClient.setQueryData(['cases'], (old: any) =>
      old.filter((c) => c.id !== caseId)
    );

    return { previous };
  },
  onError: (err, caseId, context) => {
    queryClient.setQueryData(['cases'], context?.previous);
  }
});
```

## Best Practices

### Do ✅
- Orval SDK 사용 (타입 안전성)
- TanStack Query로 서버 상태 관리
- nuqs로 검색 필터 URL 동기화
- clair-ui 컴포넌트 재사용
- MSW로 API mocking
- Suspense + Error Boundary로 로딩/에러 처리

### Don't ❌
- useState로 API 데이터 저장
- 직접 fetch/axios 사용
- 중복 API 호출 (TanStack Query 캐시 활용)
- clair-ui 무시하고 새 컴포넌트 생성
- Backend 도메인 로직 복제

## Related Documentation

### Frontend
- 📖 [Frontend Overview](../frontend.md) - 전체 시스템 개요
- 📖 [Shared UI](../shared/ui-components.md) - clair-ui 컴포넌트
- 📖 [State Management](../../frontend/frontend.md#state-management) - 상태 관리 패턴

### Integration
- 📖 [API SDK](../../integration/integration.md) - Orval SDK 사용법
- 📖 [Backend APIs](../../investigation/) - Backend API 문서

### Backend
- 📖 Backend `knowledge/investigation/session/` - Session API
- 📖 Backend `knowledge/investigation/autotrace/` - AutoTrace
- 📖 Backend `knowledge/investigation/search/` - Search API

## Troubleshooting

### API 연동 오류
```bash
# Backend 서버 실행 확인
curl http://localhost:8000/actuator/health

# SDK 재생성
pnpm orval:generate
```

### 빌드 오류
```bash
# 캐시 초기화
rm -rf .next node_modules/.cache
pnpm install
pnpm build
```

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-30 | Initial web app guide |
