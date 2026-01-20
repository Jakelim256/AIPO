---
title: AKB 2.0 Templates Guide
akb_type: hub
status: active
tags:
  - "type/hub"
  - "domain/templates"
---

# AKB 2.0 Templates

> AKB 방법론 기반 템플릿 | [원본 방법론](../methodologies/agentic-knowledge-base.md)

> 이 Hub는 사람을 위한 TOC입니다.

## TL;DR

- **용도**: AKB 2.0 스타일 문서 작성을 위한 **템플릿**
- **종류**: Hub Template, Node Template
- **핵심 변화**: Frontmatter 간소화, 본문 맥락 링크, 키워드 최적화

---

## 템플릿 목록

| 템플릿 | 용도 | 사용 시점 |
|--------|------|----------|
| [hub-template.md](./hub-template.md) | 폴더 진입점 (사람용 TOC) | 새 폴더 생성 시 |
| [node-template.md](./node-template.md) | 일반 문서 | 새 문서 작성 시 |
| [task-template.md](./task-template.md) | 작업 추적 (TODO) | 새 작업 추가 시 |

---

## 사용 방법

### Step 1: 템플릿 복사

```bash
# Hub (폴더 진입점)
cp .templates/hub-template.md [folder]/[folder].md

# Node (일반 문서)
cp .templates/node-template.md [folder]/[name].md
```

### Step 2: Frontmatter 작성 (간소화)

**AKB 2.0 필수 필드**:

```yaml
---
title: "문서 제목"
akb_type: hub|node
status: active|draft|deprecated
tags:
  - "type/..."
  - "domain/..."
---
```

| 필드 | 설명 | 예시 |
|------|------|------|
| `title` | 문서 제목 | "FIFO 추적 전략" |
| `akb_type` | AKB 계층 | `hub` 또는 `node` |
| `status` | 문서 상태 | `active`, `draft`, `deprecated` |
| `tags` | 분류 태그 | `["type/how-to", "domain/investigation"]` |

**폐기된 필드** (AKB 2.0에서 사용 안 함):

| 필드 | 폐기 이유 | 대체 방법 |
|------|----------|-----------|
| `triggers` | AI가 안 읽음 | TL;DR에 키워드 포함 |
| `related` | AI가 안 따라감 | 본문 맥락 링크 |
| `prerequisite` | AI가 안 따라감 | 본문 맥락 링크 |
| `next_steps` | AI가 안 따라감 | 본문 맥락 링크 |

### Step 3: TL;DR 작성 (키워드 최적화)

```markdown
## TL;DR

- **AutoTrace**: FIFO 기반 추적 전략 구현
- **DEX/Swap**: 거래 Routing 패턴 처리
- **Bridge**: 크로스체인 추적 로직
```

**규칙:**
- 3-5개 bullet points
- **핵심 키워드 볼드** (Grep 검색 대상)
- 한 줄 이내

### Step 4: 본문 맥락 링크 추가

```markdown
## 다음 단계

- DEX 처리가 필요하다면 → [dex-handling.md](./dex-handling.md)
- Bridge 크로스체인이라면 → [bridge-patterns.md](./bridge-patterns.md)
- 에러 디버깅이 필요하다면 → [debugging.md](./debugging.md)
```

**규칙:**
- Frontmatter가 아닌 **본문에** 배치
- **맥락과 함께** 링크 (왜 따라가야 하는지)
- 상대 경로 사용 (`./`, `../`)

### Step 5: Task Template 사용

**용도**: 진행 중인 작업 추적 (Relationship Entity Migration 등)

**위치**: `tasks/active/`

**특징**:
- 마크다운 체크리스트 기반
- Phase별 작업 분해
- 블로킹 이슈 추적
- 진행 노트 기록

**사용법**:
1. `task-template.md` 복사
2. `tasks/active/[task-name].md` 생성
3. Frontmatter 수정 (title, tags, depends_on)
4. 체크리스트 작성
5. `tasks/tasks.md` Hub에 링크 추가

---

## AKB 2.0 vs 1.0 비교

| 구분 | AKB 1.0 | AKB 2.0 |
|------|---------|---------|
| Frontmatter | triggers, related 등 많음 | 4개 필드만 |
| 링크 | Frontmatter에 배치 | 본문 맥락 링크 |
| TL;DR | 요약 | 키워드 최적화 포함 |
| Hub 역할 | AI 필수 중계소 | 사람용 TOC |

---

## Best Practices

### DO

- Frontmatter는 4개 필드만 (title, akb_type, status, tags)
- TL;DR에 **핵심 키워드 볼드**
- 본문에 **맥락과 함께** 링크
- 파일명에 **키워드 포함** (grep-friendly)
- 200줄 이하 유지

### DON'T

- ~~triggers, related 등 Frontmatter 필드 사용~~
- ~~Obsidian `[[]]` 형식~~ → 마크다운 링크 사용
- ~~맥락 없이 링크 나열~~
- ~~모호한 파일명~~ (예: `strategy.md`)

---

## 다음 단계

- AKB 2.0 원칙을 자세히 보려면 → [agentic-knowledge-base.md](../methodologies/agentic-knowledge-base.md)
- 태그 시스템 상세 → [tag-system.md](../methodologies/tag-system.md)
- 네이밍 컨벤션 → [naming-convention.md](../methodologies/naming-convention.md)
