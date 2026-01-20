---
title: Frontend Lint Rules (Clair FE)
akb_type: node
status: active
tags:
  - "type/reference"
  - "domain/frontend"
---
# Frontend Lint Rules (Clair FE)

## TL;DR

Frontend 코드 작성 시 반드시 준수해야 하는 ESLint 규칙 모음입니다.
- **핵심 규칙**: TypeScript 타입 안정성, null 사용 금지, 복잡도 제한 (15 이하)
- **자동 수정**: Import order, Prettier formatting, Tailwind class order
- **Pre-commit Hook**: Lint 통과하지 못하면 commit 차단

⏱️ Reading time: ~10 minutes

## Overview

Clair Frontend 프로젝트는 공유 ESLint 설정을 사용하여 코드 품질을 유지합니다. 이 문서는 자주 위반하는 규칙들과 올바른 사용법을 설명합니다.

## ESLint Configuration

Frontend 프로젝트는 공유 ESLint 설정을 사용합니다:
- **Location**: `~/clair/lambda-clair-fe/packages/eslint-config/`
- **Config Files**:
  - `next.js` - Next.js 앱용 (apps/web, apps/customer-admin, apps/lambda-admin)
  - `library.js` - 라이브러리용 (packages/ui, packages/utils)
  - `base.js` - 기본 설정

### Enabled Plugins

1. **TypeScript ESLint**: `typescript-eslint`
   - Recommended, Strict, Stylistic configs 활성화
2. **Unicorn**: `eslint-plugin-unicorn`
   - Recommended config 활성화
3. **SonarJS**: `eslint-plugin-sonarjs`
   - Code quality & complexity checks
4. **Tailwind CSS**: `eslint-plugin-tailwindcss`
   - Classname order, shorthand enforcement
5. **TanStack Query**: `@tanstack/eslint-plugin-query`
6. **Prettier**: `eslint-plugin-prettier/recommended`
7. **Import**: `eslint-plugin-import`

## Critical Rules (자주 위반하는 규칙)

### 1. TypeScript Type Safety

**❌ 절대 금지:**
```typescript
// ❌ Bad: any 타입 사용
function process(data: any) { ... }
const response: any = await fetch();

// ❌ Bad: non-null assertion
const value = maybeUndefined!;
items.get(key)!.push(value);
```

**✅ 올바른 방법:**
```typescript
// ✅ Good: unknown 또는 적절한 타입 사용
function process(data: unknown) { ... }
interface ApiResponse { /* ... */ }
const response: ApiResponse = await fetch();

// ✅ Good: 조건부 체크 사용
const value = maybeUndefined ?? defaultValue;
const item = items.get(key);
if (item) {
  item.push(value);
}
```

**Rule**: `@typescript-eslint/no-explicit-any`, `@typescript-eslint/no-non-null-assertion`

### 2. Null vs Undefined

**❌ 절대 금지:**
```typescript
// ❌ Bad: null 사용
return null;
const data = response.data ?? null;
```

**✅ 올바른 방법:**
```typescript
// ✅ Good: undefined 사용
return undefined;
const data = response.data ?? undefined;
return; // void 함수에서는 명시적 return 생략
```

**Rule**: `unicorn/no-null`

### 3. Cognitive Complexity

**❌ 복잡도 초과 (15 이상):**
```typescript
// ❌ Bad: 중첩된 if/for, 긴 함수 (Complexity > 15)
function processData(items: Item[]) {
  for (const item of items) {
    if (item.type === 'A') {
      for (const subItem of item.children) {
        if (subItem.valid) {
          // 여러 중첩 로직...
        }
      }
    } else if (item.type === 'B') {
      // 또 다른 복잡한 로직...
    }
  }
}
```

**✅ 함수 분리:**
```typescript
// ✅ Good: 작은 함수로 분리
function processTypeA(item: Item) {
  return item.children.filter(sub => sub.valid);
}

function processTypeB(item: Item) {
  // B 타입 처리
}

function processData(items: Item[]) {
  for (const item of items) {
    if (item.type === 'A') {
      processTypeA(item);
    } else if (item.type === 'B') {
      processTypeB(item);
    }
  }
}
```

**Rule**: `sonarjs/cognitive-complexity` (max: 15)

### 4. Unused Variables

**❌ 사용하지 않는 변수:**
```typescript
// ❌ Bad: 선언 후 미사용
const rawMetadata = response.metadata; // 사용 안 함
const [first, second] = items; // second 사용 안 함
```

**✅ 제거 또는 사용:**
```typescript
// ✅ Good: 필요한 것만 선언
// rawMetadata 제거

// ✅ Good: underscore prefix for intentionally unused
const [first, _second] = items; // ESLint에서 허용
```

**Rule**: `@typescript-eslint/no-unused-vars`, `sonarjs/no-unused-vars`

### 5. Import Organization

**❌ 잘못된 import 순서:**
```typescript
// ❌ Bad: 순서 뒤섞임, 중복
import { useState } from 'react';
import type { Account } from './type';
import { Button } from '@/components/ui';
import React from 'react'; // 중복
```

**✅ 올바른 import 순서:**
```typescript
// ✅ Good: type → builtin → external → internal
import type { Account } from './type'; // type 먼저
import { useState } from 'react'; // builtin
import { Button } from '@/components/ui'; // internal
```

**Rule**: `import/order`, `import/no-duplicates`, `import/first`

### 6. Console & Debugging

**⚠️ Production 코드:**
- `console.log()` 사용 금지 (개발 시에만 허용)
- Debug 코드는 커밋 전 제거

**Rule**: `no-console` (warning in production)

## Complexity Limits

- **Cognitive Complexity**: 15 이하
- **Function length**: 100 lines 이하 권장
- **File length**: 500 lines 이하 권장

## Auto-fix 가능 규칙

다음 규칙들은 `pnpm lint` 실행 시 자동 수정됩니다:
- Import order
- Prettier formatting
- Tailwind class order
- 불필요한 세미콜론/괄호

## Lint 실행 및 수정

```bash
# Lint 체크
cd ~/clair/lambda-clair-fe
pnpm lint

# 특정 앱만 lint
pnpm --filter @lambda256/clair-client lint

# Auto-fix 적용 (이미 lint 명령에 --fix 포함)
pnpm lint
```

## Common Fixes Summary

1. **`any` → `unknown`** or proper type
2. **`null` → `undefined`**
3. **Remove unused variables**
4. **Remove non-null assertions (`!`)** → use conditional checks
5. **Split complex functions** (Cognitive Complexity > 15)
6. **Fix import order** (type → builtin → external → internal)
7. **Use `undefined` in JSON.stringify** instead of `null`

## Pre-commit Hook

Frontend 프로젝트는 pre-commit hook이 설정되어 있습니다:
- Husky + lint-staged
- Commit 전 자동으로 변경된 파일에 대해 lint 실행
- Lint 통과하지 못하면 commit 차단

**⚠️ Hook 우회 금지**: `--no-verify` 사용 금지

## Commit Message Rules (commitlint)

Frontend 프로젝트는 commitlint를 사용합니다:

**규칙:**
- **Type**: `feat`, `fix`, `chore`, `docs`, `style`, `refactor`, `test`, `perf`, `ci`, `build`, `revert`
- **Format**: `type(scope): subject`
- **Subject**: 50자 이하
- **Body**: 각 줄 **100자 이하** (⚠️ CRITICAL)
- **Footer**: 각 줄 100자 이하

**❌ 실패 예시:**
```bash
# Body 줄이 100자 초과
chore: remove deprecated files
Removed outdated specification and test files for BridgeStrategy. These files are no longer relevant to the current implementation.
# ↑ 이 줄이 100자를 초과하여 커밋 실패
```

**✅ 성공 예시:**
```bash
chore: remove deprecated BridgeStrategy test files

Removed outdated specification and test files for
BridgeStrategy. These files are no longer relevant to
the current implementation and have been replaced by
updated versions in other modules.
# ↑ 각 줄이 100자 이하로 줄바꿈 처리
```

**Tip**: 긴 설명은 줄바꿈으로 나눠서 작성

## Related Documentation

### Frontend Architecture
- 📖 [Frontend Overview](./frontend.md) - Frontend 프로젝트 구조 및 아키텍처

### Code Style
- 📖 [TypeScript Config](../../packages/typescript-config/) - 공유 TypeScript 설정
- 📖 [ESLint Config](../../packages/eslint-config/) - 공유 ESLint 설정

## Version History

| Version | Date | Changes |
|---------|------|---------|
| 1.0 | 2025-01-22 | Initial documentation |
