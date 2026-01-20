---
title: Lambda Admin App Guide
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/frontend"
---
# Lambda Admin App Guide

## TL;DR

Lambda256 내부 운영자를 위한 관리 대시보드입니다.
- **Package**: `@lambda256/clair-lambda-admin`
- **Port**: 3002 (dev)
- **상태**: 개발 초기 단계
- **목적**: 서비스 전반 모니터링 및 관리

⏱️ Reading time: ~3 minutes

## Overview

Lambda Admin은 Lambda256 내부 운영팀이 Clair 서비스 전체를 모니터링하고 관리하는 내부용 대시보드입니다.

## Application Structure

```
apps/lambda-admin/
├── app/
│   └── (미구현)
├── components/
└── lib/
```

## Planned Features

### 1. Service Monitoring
- 전체 서비스 상태 모니터링
- API 응답 시간 및 에러율
- 사용량 통계

### 2. User Management
- 전체 사용자 관리
- 권한 관리
- 사용 이력 조회

### 3. System Administration
- 서비스 설정 관리
- 데이터베이스 관리
- 로그 조회

## Development Status

**Current Status**: 🚧 Under Development

**Roadmap**:
- [ ] 기본 레이아웃 구성
- [ ] Service monitoring dashboard
- [ ] User management
- [ ] System logs viewer

## Related Documentation

### Frontend
- 📖 [Frontend Overview](../frontend.md) - 전체 시스템
- 📖 [Web App](../web/web.md) - 사용자 앱
- 📖 [Customer Admin](../customer-admin/customer-admin.md) - 고객 관리

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 0.1 | 2025-01-30 | Initial placeholder |
