---
title: Frontend System Overview
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/frontend"
related:
  - "../business/business.md"
---
# Frontend System Overview

> 이 Hub는 사람을 위한 TOC입니다. AI는 TL;DR과 "다음 단계"를 참고하세요.

## TL;DR

**Lambda Clair Frontend**는 **pnpm workspace** + **Turborepo** 기반 **모노레포**입니다.
- **Tech Stack**: **Next.js 15**, **React 19**, **TypeScript**, **Tailwind CSS**
- **Apps**: **web** (사용자), **customer-admin** (고객), **lambda-admin** (운영)
- **Shared**: **clair-ui** (컴포넌트), **clair-utils** (SDK + 유틸)
- **State**: **Zustand** (client), **TanStack Query** (server), **nuqs** (URL)
- **Backend 연동**: **Orval** 자동 생성 API SDK

⏱️ Reading time: ~8 minutes

## Overview

Lambda Clair 프론트엔드는 블록체인 데이터 분석 플랫폼의 사용자 인터페이스를 제공하는 Next.js 기반 모노레포 프로젝트입니다.

### 핵심 기능
- 온체인 데이터 검색 및 분석
- 트랜잭션 추적 (AutoTrace 결과 시각화)
- 케이스 관리 (조사 내용 저장)
- 주소/트랜잭션 모니터링
- 고객사별 프로젝트 관리

## Architecture

```mermaid
graph TB
    subgraph "Frontend Apps"
        A[web<br/>사용자 앱]
        B[customer-admin<br/>고객 관리]
        C[lambda-admin<br/>운영 관리]
    end

    subgraph "Shared Packages"
        D[@lambda256/clair-ui<br/>UI 컴포넌트]
        E[@lambda256/clair-utils<br/>API SDK + 유틸]
        F[eslint-config<br/>typescript-config]
    end

    subgraph "Backend Services"
        G[Investigation API<br/>Port 8000]
        H[Batch API<br/>AutoTrace]
        I[AI Report<br/>Port 8123]
    end

    A --> D
    A --> E
    B --> D
    B --> E
    C --> D
    C --> E

    E --> G
    E --> H
    E --> I

    style A fill:#e1f5ff
    style B fill:#e1f5ff
    style C fill:#e1f5ff
    style D fill:#fff4e6
    style E fill:#fff4e6
    style G fill:#f3e5f5
    style H fill:#f3e5f5
    style I fill:#f3e5f5
```

## Applications

### 1. web (`@lambda256/clair-client`)

**Port**: 3000 (dev)

**주요 페이지:**
- `/search` - 온체인 데이터 검색 (트랜잭션, 주소, 블록)
- `/cases` - 조사 케이스 관리
- `/traces/[caseId]` - 트랜잭션 추적 시각화 (Session 기반 그래프)
- `/monitoring` - 주소/트랜잭션 모니터링

**기술 스택:**
- Next.js 15 + React 19
- TanStack Query (서버 상태)
- Zustand (클라이언트 상태)
- nuqs (URL 상태)
- MSW (API mocking)
- next-intl (i18n)

### 2. customer-admin (`@lambda256/clair-customer-admin`)

**Port**: 3001 (dev)

**주요 페이지:**
- `/projects` - 프로젝트 생성 및 관리
- `/identity` - 멤버 초대 및 권한 관리
- `/configuration` - 프로젝트 설정
- `/logs` - 사용 로그

**URL 상태 관리:**
- `nuqs` + `zod`를 사용한 타입-세이프 URL 쿼리 관리
- 검색 필터, 페이지네이션을 URL과 동기화
- 페이지 새로고침/공유 시 상태 유지

### 3. lambda-admin (`@lambda256/clair-lambda-admin`)

**Port**: 3002 (dev)

Lambda256 내부 운영자용 관리 대시보드

## Shared Packages

### @lambda256/clair-ui

**목적**: 통합 UI 컴포넌트 라이브러리

**특징:**
- Radix UI primitives (접근성)
- Tailwind CSS (스타일링)
- Storybook (컴포넌트 문서화)
- 일관된 디자인 시스템

**주요 컴포넌트:**
- Button, Input, Select, Dialog
- Table, Tabs, Toast
- Form components
- Chart components (Chart.js)

📖 **상세**: [UI System Guide](./ui-system.md)

### @lambda256/clair-utils

**목적**: 공유 유틸리티 및 API SDK

**특징:**
- **Orval**: OpenAPI 명세로부터 자동 생성된 API 클라이언트
- **인증**: JWT 토큰 관리
- **공통 헬퍼**: 날짜 포맷, 유효성 검사

**API SDK 생성:**
```bash
# Backend OpenAPI 명세로부터 SDK 자동 생성
pnpm orval:generate
```

📖 **상세**: [API Integration Guide](../integration/api-sdk.md)

## State Management

### 3-Layer State Architecture

```mermaid
graph LR
    A[URL State<br/>nuqs] --> B[Server State<br/>TanStack Query]
    A --> C[Client State<br/>Zustand]
    B --> D[UI Components]
    C --> D

    style A fill:#e3f2fd
    style B fill:#f3e5f5
    style C fill:#fff9c4
    style D fill:#e8f5e9
```

**1. URL State (nuqs)**
- 검색 필터, 페이지네이션, 정렬 조건
- URL과 동기화 → 새로고침/공유 가능
- Zod로 타입 검증

**2. Server State (TanStack Query)**
- Backend API 데이터 (트랜잭션, 주소, 케이스 등)
- 캐싱, refetching, optimistic updates
- URL state 변경 시 자동 refetch

**3. Client State (Zustand)**
- UI 상태 (모달, 사이드바, 선택된 항목 등)
- 전역 상태 관리

📖 **상세**: [State Management Guide](./state-management.md)

## Development Workflow

### Setup
```bash
# 프론트엔드 저장소
cd ~/clair/lambda-clair-fe

# 의존성 설치
pnpm install

# 개발 서버 시작 (모든 앱)
pnpm dev

# 특정 앱만 시작
pnpm --filter @lambda256/clair-client dev
```

### Build & Test
```bash
# 전체 빌드
pnpm build

# 린트
pnpm lint

# 테스트
pnpm test

# API SDK 재생성
pnpm orval:generate
```

### Turborepo Cache
Turborepo는 빌드/테스트 결과를 캐싱하여 중복 작업 방지:
```bash
# 캐시 초기화
rm -rf .turbo node_modules/.cache
```

## Backend Integration

### API Endpoints (Investigation API)

Frontend는 다음 Backend API와 연동:

**Base URL**: `http://localhost:8000` (local)

**주요 API:**
- `POST /api/v1/sessions` - Session 생성
- `GET /api/v1/sessions/{id}/graph` - Session 그래프 조회
- `GET /api/v1/search/accounts` - 계정 검색
- `GET /api/v1/graphs/actions/transaction/{txHash}` - 트랜잭션 그래프
- `POST /api/v1/autotrace` - AutoTrace 실행
- `GET /api/v1/autotrace/{taskId}/cursor` - AutoTrace 결과

📖 **Backend API 문서**: Backend `knowledge/investigation/`

### Data Flow

```mermaid
sequenceDiagram
    participant User
    participant FE as Frontend<br/>(React)
    participant SDK as API SDK<br/>(Orval)
    participant BE as Backend<br/>(Investigation API)

    User->>FE: 트랜잭션 검색
    FE->>SDK: searchTransactions(params)
    SDK->>BE: GET /api/v1/search/transactions
    BE-->>SDK: { data: [...] }
    SDK-->>FE: Typed Response
    FE-->>User: 검색 결과 표시
```

📖 **상세**: [Data Flow Guide](../integration/data-flow.md)

## 다음 단계

- 컴포넌트 아키텍처를 이해하려면 → [Architecture](./architecture.md)
- 상태 관리 패턴을 확인하려면 → [State Management](./state-management.md)
- UI 컴포넌트 시스템을 파악하려면 → [UI System](./ui-system.md)
- Backend API SDK 사용법을 알고 싶다면 → [API SDK](../integration/api-sdk.md)
- Frontend-Backend 데이터 흐름을 이해하려면 → [Data Flow](../integration/data-flow.md)

## Best Practices

### Do ✅
- Orval로 생성된 SDK 사용 (타입 안전성)
- TanStack Query로 서버 데이터 관리
- nuqs로 검색 상태 URL과 동기화
- clair-ui 컴포넌트 재사용
- Storybook으로 컴포넌트 문서화

### Don't ❌
- 직접 fetch/axios 사용 (SDK 우선)
- useState로 서버 데이터 관리 (TanStack Query 사용)
- 하드코딩된 API URL (환경변수 사용)
- clair-ui 무시하고 새 컴포넌트 생성
- Backend 도메인 로직 복제 (Backend에서 처리)

## Troubleshooting

### API SDK 타입 오류
```bash
# OpenAPI 명세 업데이트 후 SDK 재생성
pnpm orval:generate
```

### Turborepo 캐시 문제
```bash
# 캐시 초기화
rm -rf .turbo node_modules/.cache
pnpm build
```

### Backend 연동 오류
1. Backend 서버 실행 확인 (`http://localhost:8000`)
2. CORS 설정 확인
3. JWT 토큰 유효성 확인
4. Backend logs 확인 (`/tmp/investigation-api.log`)

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-30 | Initial frontend knowledge base |
