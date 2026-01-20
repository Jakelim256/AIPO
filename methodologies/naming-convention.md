---
title: AKB Naming Convention
akb_type: node
status: active
tags:
  - type/reference
  - domain/akb
---

# AKB Naming Convention

> **언제 읽나요?**: 새 서비스/모듈 문서 추가 시, 파일명 고민될 때

## TL;DR

- **목적**: 서비스별 일관된 문서 구조로 AI 탐색 예측 가능성 향상
- **원칙**: 표준 파일명 + 접미사 패턴 + 폴더 구조 표준화
- **Hub 파일명**: `{폴더명}.md` (README.md 대신)
- **핵심**: AI가 "testing-guide.md"를 찾으면 어느 서비스든 테스트 가이드

---

## 왜 필요한가?

서비스가 늘어나면 비슷한 주제의 문서가 반복 생성됩니다:

```
❌ 일관성 없는 구조
investigation/
├── how-to-test.md
├── debug-tools.md
└── api-docs.md

autotrace/
├── testing.md
├── debugging-guide.md
└── api-usage.md

# AI: "테스트 문서가 어디지...? 이름이 다 다르네?"
```

```
✅ 일관된 구조
investigation/
├── investigation.md       # Hub (폴더명과 동일)
├── testing-guide.md
├── debugging.md
└── api-usage.md

autotrace/
├── autotrace.md           # Hub (폴더명과 동일)
├── testing-guide.md
├── debugging.md
└── api-usage.md

# AI: "testing-guide.md 찾으면 됨, Hub는 폴더명.md"
```

---

## Hub 파일명 규칙

### `{폴더명}.md` 사용 (README.md 대신)

| 위치 | 파일명 | 이유 |
|------|--------|------|
| 최상위 | `README.md` | GitHub 규칙 (유일한 예외) |
| 하위 폴더 | `{폴더명}.md` | 파일명만으로 Hub 구분 가능 |

```
✅ 올바른 예시
methodologies/
├── methodologies.md        # Hub (README.md 대신)
├── agentic-knowledge-base.md
└── naming-convention.md

profile/
├── profile.md              # Hub
├── linkedin/
│   ├── linkedin.md         # Sub-Hub
│   └── profile.md          # Node
└── evaluations/
    └── evaluations.md      # Sub-Hub
```

**장점**:
- Obsidian/VS Code 탭에서 어떤 Hub인지 바로 구분
- 파일 검색 시 "methodologies" 치면 Hub 바로 찾음
- README.md 중복 문제 해결

---

## 표준 파일명

### 필수 파일 (모든 서비스/모듈)

| 파일명 | 용도 | 예시 |
|--------|------|------|
| `{폴더명}.md` | Hub 진입점, 개요 | 서비스 소개, 하위 문서 링크 |
| `architecture.md` | 아키텍처, 설계 | 시스템 구조, 컴포넌트 관계 |

### 선택 파일 (필요시)

| 파일명 | 용도 | 예시 |
|--------|------|------|
| `api-usage.md` | API 사용법 | curl 예시, 파라미터 설명 |
| `testing-guide.md` | 테스트 가이드 | 테스트 실행, 케이스 작성법 |
| `debugging.md` | 디버깅 도구/방법 | 로그 위치, 디버그 스크립트 |
| `troubleshooting.md` | 문제 해결 | FAQ, 흔한 에러 해결법 |
| `data-model.md` | 데이터 모델 | 스키마, 엔티티 관계 |
| `performance.md` | 성능 최적화 | 튜닝 가이드, 벤치마크 |
| `deployment.md` | 배포 가이드 | 배포 절차, 환경 설정 |

---

## 접미사 패턴

일관된 접미사로 문서 유형을 표현합니다.

| 접미사 | 의미 | 예시 |
|--------|------|------|
| `-guide.md` | 가이드, 튜토리얼 | `testing-guide.md`, `migration-guide.md` |
| `-usage.md` | 사용법 | `api-usage.md`, `cli-usage.md` |
| `-model.md` | 데이터 모델 | `data-model.md`, `entity-model.md` |
| `-flow.md` | 흐름, 프로세스 | `execution-flow.md`, `auth-flow.md` |
| `-strategy.md` | 전략, 정책 | `fifo-strategy.md`, `cache-strategy.md` |

---

## 폴더 구조 표준

### 서비스 폴더 구조

```
{service-name}/
├── {service-name}.md      # [필수] Hub 진입점
├── architecture.md        # [필수] 아키텍처
│
├── api-usage.md           # [선택] API 사용법
├── testing-guide.md       # [선택] 테스트 가이드
├── debugging.md           # [선택] 디버깅
├── troubleshooting.md     # [선택] 문제 해결
│
└── {sub-feature}/         # [선택] 하위 기능
    ├── {sub-feature}.md   # Sub-Hub
    └── ...
```

### 예시: Investigation 서비스

```
investigation/
├── investigation.md       # Investigation 서비스 개요
├── architecture.md        # 전체 아키텍처
│
├── autotrace/             # AutoTrace 기능
│   ├── autotrace.md       # Sub-Hub
│   ├── fifo-strategy.md
│   ├── execution-flow.md
│   └── testing-guide.md
│
├── search/                # 검색 기능
│   ├── search.md          # Sub-Hub
│   ├── api-usage.md
│   └── performance.md
│
└── tag/                   # 태그 시스템
    ├── tag.md             # Sub-Hub
    ├── architecture.md
    └── enrichment-flow.md
```

---

## 새 서비스 추가 체크리스트

새 서비스 문서 추가 시:

1. [ ] `{service}/{service}.md` 생성 (Hub)
2. [ ] `{service}/architecture.md` 생성 (필수)
3. [ ] 표준 파일명 사용 (`testing-guide.md`, `api-usage.md` 등)
4. [ ] 접미사 패턴 준수 (`-guide.md`, `-usage.md` 등)
5. [ ] 상위 Hub에 링크 추가

---

## Anti-Patterns

### ❌ 피해야 할 파일명

```
# 모호한 이름
docs.md          → api-usage.md
notes.md         → troubleshooting.md
info.md          → architecture.md

# 불필요한 접두사
my-testing.md    → testing-guide.md
the-api-doc.md   → api-usage.md

# 번호 붙이기 (순서 변경 시 문제)
01-intro.md      → {폴더명}.md
02-setup.md      → setup-guide.md
```

### ❌ 서비스별 다른 이름

```
# 같은 내용인데 다른 이름
investigation/how-to-test.md
autotrace/testing.md
search/test-guide.md

# 통일해야 함
investigation/testing-guide.md
autotrace/testing-guide.md
search/testing-guide.md
```

### ❌ README.md 중복 (하위 폴더에서)

```
# 탭에서 구분 안 됨
methodologies/README.md
profile/README.md
.templates/README.md

# 폴더명.md로 해결
methodologies/methodologies.md
profile/profile.md
.templates/templates.md
```

---

## 다음 단계

- AKB 원칙을 확인하려면 → [./agentic-knowledge-base.md](./agentic-knowledge-base.md)
- 템플릿 사용법을 보려면 → [../.templates/templates.md](../.templates/templates.md)
- Node 템플릿이 필요하다면 → [../.templates/node-template.md](../.templates/node-template.md)
