---
title: Customer Admin App Guide
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/frontend"
---
# Customer Admin App Guide

## TL;DR

고객사를 위한 관리 대시보드입니다.
- **Package**: `@lambda256/clair-customer-admin`
- **Port**: 3001 (dev)
- **주요 기능**: Projects, Identity, Configuration, Logs
- **State**: URL-based (nuqs + zod), TanStack Query
- **특징**: 타입-세이프 URL 쿼리 관리, 검색 필터 persistence

⏱️ Reading time: ~8 minutes

## Overview

Customer Admin은 고객사가 자사 프로젝트와 사용자를 관리하는 Self-service 대시보드입니다.

## Application Structure

```
apps/customer-admin/
├── app/
│   ├── (service)/
│   │   ├── projects/               # 프로젝트 관리
│   │   ├── identity/               # 멤버/권한 관리
│   │   ├── configuration/          # 설정
│   │   └── logs/                   # 사용 로그
│   ├── access-denied/              # 권한 오류 페이지
│   └── api/
│       └── healthcheck/            # Health check endpoint
├── components/                     # 페이지별 컴포넌트
├── hooks/                          # Custom hooks
└── lib/                            # 유틸리티
```

## Core Features

### 1. Projects (`/projects`)

**목적**: 프로젝트 생성 및 관리

**주요 기능:**
- 프로젝트 목록 조회
- 프로젝트 생성 (이름, 설명, 네트워크 설정)
- 프로젝트 수정/삭제
- 프로젝트별 설정 관리

**State Management:**
```typescript
// URL 상태 (nuqs + zod)
import { useQueryStates } from 'nuqs';
import { z } from 'zod';

const projectsSearchSchema = z.object({
  page: z.number().min(1).default(1),
  pageSize: z.number().min(10).max(100).default(20),
  sortBy: z.enum(['createdAt', 'name']).default('createdAt'),
  sortOrder: z.enum(['asc', 'desc']).default('desc')
});

const [params, setParams] = useQueryStates(projectsSearchSchema);

// Server 상태 (TanStack Query)
const { data: projects } = useQuery({
  queryKey: ['projects', params],
  queryFn: () => fetchProjects(params)
});
```

**주요 컴포넌트:**
- `ProjectList` - 프로젝트 목록 테이블
- `ProjectForm` - 프로젝트 생성/수정 폼
- `ProjectSettings` - 프로젝트 설정

### 2. Identity (`/identity`)

**목적**: 프로젝트 멤버 초대 및 권한 관리

**주요 기능:**
- 멤버 초대 (이메일)
- 역할 할당 (Admin, Member, Viewer)
- 권한 수정/해제
- 멤버 목록 조회

**Role-based Access Control:**
```typescript
enum Role {
  ADMIN = 'admin',      // 모든 권한
  MEMBER = 'member',    // 읽기/쓰기
  VIEWER = 'viewer'     // 읽기만
}

interface Member {
  id: string;
  email: string;
  role: Role;
  invitedAt: string;
  acceptedAt?: string;
}
```

**주요 컴포넌트:**
- `MemberList` - 멤버 목록
- `InviteForm` - 멤버 초대 폼
- `RoleSelect` - 역할 선택 드롭다운

### 3. Configuration (`/configuration`)

**목적**: 프로젝트 관련 설정 관리

**주요 기능:**
- API 키 관리 (생성, 조회, 삭제)
- Webhook 설정
- 알림 설정
- 네트워크 권한 설정

**주요 컴포넌트:**
- `ApiKeyManager` - API 키 관리
- `WebhookSettings` - Webhook 설정
- `NotificationSettings` - 알림 설정

### 4. Logs (`/logs`)

**목적**: 서비스 사용 로그 조회

**주요 기능:**
- API 호출 로그
- 사용자 활동 로그
- 로그 필터링 (기간, 사용자, 액션)
- CSV 내보내기

**주요 컴포넌트:**
- `LogList` - 로그 목록 테이블
- `LogFilter` - 로그 필터 폼

## URL-based State Management

### nuqs + zod Pattern

Customer Admin의 핵심 패턴은 **URL 쿼리 파라미터를 상태로 사용**하는 것입니다.

**장점:**
- 검색 조건 공유 가능 (URL 복사)
- 페이지 새로고침 시 상태 유지
- 브라우저 뒤로가기 지원
- 타입 안전성 (zod 검증)

**구현 예시:**

```typescript
// hooks/use-url-state.tsx
import { useQueryStates, parseAsInteger, parseAsString } from 'nuqs';
import { z } from 'zod';

const searchSchema = z.object({
  page: z.number().min(1).default(1),
  search: z.string().optional(),
  status: z.enum(['active', 'inactive', 'all']).default('all')
});

export function useProjectsUrlState() {
  const [params, setParams] = useQueryStates({
    page: parseAsInteger.withDefault(1),
    search: parseAsString,
    status: parseAsString.withDefault('all')
  });

  // Zod 검증
  const validated = searchSchema.parse(params);

  return [validated, setParams] as const;
}
```

**사용:**

```typescript
function ProjectsPage() {
  const [params, setParams] = useProjectsUrlState();

  // URL 파라미터 변경 → 자동으로 데이터 refetch
  const { data } = useQuery({
    queryKey: ['projects', params],
    queryFn: () => fetchProjects(params)
  });

  return (
    <FilterForm
      values={params}
      onChange={(newParams) => setParams(newParams)}
    />
  );
}
```

### Form Integration

react-hook-form과 URL state 통합:

```typescript
import { useForm } from 'react-hook-form';

function FilterForm({ values, onChange }) {
  const { register, handleSubmit } = useForm({
    defaultValues: values  // URL 파라미터로 초기화
  });

  const onSubmit = (data) => {
    onChange(data);  // URL 업데이트
  };

  return (
    <form onSubmit={handleSubmit(onSubmit)}>
      <input {...register('search')} />
      <select {...register('status')}>
        <option value="all">All</option>
        <option value="active">Active</option>
      </select>
      <button type="submit">Apply</button>
    </form>
  );
}
```

## Component Patterns

### Filter Form with Context

복잡한 필터 폼은 Context로 상태 공유:

```typescript
// components/FilterForm/FilterFormContext.tsx
import { createContext, useContext } from 'react';

interface FilterFormContext {
  values: FilterValues;
  onChange: (values: FilterValues) => void;
  reset: () => void;
}

const Context = createContext<FilterFormContext | null>(null);

export function FilterFormProvider({ children, values, onChange }) {
  const reset = () => onChange(defaultValues);

  return (
    <Context.Provider value={{ values, onChange, reset }}>
      {children}
    </Context.Provider>
  );
}

export const useFilterForm = () => {
  const context = useContext(Context);
  if (!context) throw new Error('useFilterForm must be within Provider');
  return context;
};
```

**사용:**

```typescript
<FilterFormProvider values={params} onChange={setParams}>
  <SearchInput />
  <StatusSelect />
  <DateRangePicker />
  <ResetButton />
</FilterFormProvider>
```

## Shared UI System

### clair-ui Components

```typescript
import {
  Button,
  Input,
  Select,
  Table,
  Dialog,
  Toast
} from '@lambda256/clair-ui';

<Table
  columns={[
    { key: 'name', header: 'Project Name' },
    { key: 'createdAt', header: 'Created' }
  ]}
  data={projects}
  onRowClick={(row) => router.push(`/projects/${row.id}`)}
/>
```

📖 **상세**: `knowledge/frontend/shared/ui-components.md`

## API Integration

### Endpoints Used

Customer Admin은 별도 Backend API를 사용 (Investigation API와 분리):

**Base URL**: `http://localhost:8001` (dev)

**주요 API:**
- `GET /api/v1/projects` - 프로젝트 목록
- `POST /api/v1/projects` - 프로젝트 생성
- `GET /api/v1/members` - 멤버 목록
- `POST /api/v1/members/invite` - 멤버 초대
- `GET /api/v1/logs` - 로그 조회

## Development Workflow

### Local Development

```bash
cd ~/clair/lambda-clair-fe

# 개발 서버 시작
pnpm --filter @lambda256/clair-customer-admin dev

# Port: http://localhost:3001
```

### Environment Variables

```bash
# .env.local
NEXT_PUBLIC_API_BASE_URL=http://localhost:8001
NEXT_PUBLIC_AUTH_PROVIDER=cognito
```

## Testing

### Unit Tests

```typescript
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { ProjectForm } from './ProjectForm';

describe('ProjectForm', () => {
  it('submits project data', async () => {
    const onSubmit = vi.fn();
    render(<ProjectForm onSubmit={onSubmit} />);

    await userEvent.type(screen.getByLabelText('Name'), 'My Project');
    await userEvent.click(screen.getByRole('button', { name: 'Create' }));

    await waitFor(() => {
      expect(onSubmit).toHaveBeenCalledWith({
        name: 'My Project'
      });
    });
  });
});
```

## Best Practices

### Do ✅
- nuqs로 검색 필터 URL 동기화
- Zod로 URL 파라미터 검증
- react-hook-form으로 폼 관리
- TanStack Query로 서버 상태 관리
- clair-ui 컴포넌트 재사용

### Don't ❌
- useState로 검색 필터 관리 (URL 사용)
- URL 파라미터 검증 생략
- 직접 fetch/axios 사용
- 중복 API 호출

## Related Documentation

### Frontend
- 📖 [Frontend Overview](../frontend.md) - 전체 시스템
- 📖 [Web App](../web/web.md) - 사용자 앱
- 📖 [Shared UI](../shared/ui-components.md) - UI 컴포넌트

### Integration
- 📖 [API SDK](../../integration/integration.md) - SDK 사용법

## Troubleshooting

### URL 파라미터 타입 오류
```typescript
// Zod 스키마 확인
const schema = z.object({
  page: z.number().min(1).default(1)  // 기본값 설정 필수
});
```

### 페이지 새로고침 시 상태 유실
```typescript
// parseAsInteger.withDefault() 사용
const [params] = useQueryStates({
  page: parseAsInteger.withDefault(1),  // ✅ 기본값 설정
  search: parseAsString  // ⚠️ undefined 가능
});
```

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-30 | Initial customer-admin guide |
