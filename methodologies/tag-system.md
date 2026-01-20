---
title: AKB Tag System
akb_type: node
status: active
tags:
  - type/reference
  - domain/akb
---

# AKB Tag System

> **언제 읽나요?**: 태그 사용 규칙 확인, 새 태그 추가 시

## TL;DR

- **원칙**: AI 관리 쉬움 > 완벽한 분류
- **namespace**: 2개 (`type/`, `domain/`)
- **규칙**: `type/` 1개 필수, `domain/` 1~3개 허용
- **도구**: `scripts/tag-registry.py`로 태그 관리

---

## 태그 규칙

### 핵심 규칙

| Namespace | 개수 | 설명 |
|-----------|------|------|
| `type/` | **1개 필수** | 문서 유형 (hub, guide, reference, record, draft) |
| `domain/` | **1~3개** | 주 도메인 1개 필수 + 관련 도메인 최대 2개 |

### 예시

```yaml
# 단일 도메인
tags:
  - type/how-to
  - domain/akb

# 복수 도메인 (교차 도메인 문서)
tags:
  - type/reference
  - domain/investigation    # 주 도메인
  - domain/blockchain       # 관련 도메인
```

### 왜 domain/ 복수 허용?

- **문서 발견성**: 여러 경로로 찾을 수 있음
- **교차 도메인**: AutoTrace는 investigation + blockchain 둘 다 해당
- **Obsidian 태그 검색**: 여러 태그로 필터링 가능

---

## Tag Namespace

### 1. `type/` - 문서 유형

**"이 문서가 뭐야?"** (1개 필수)

| 태그 | 의미 | 예시 |
|------|------|------|
| `type/hub` | Hub 진입점 (하위 연결) | investigation.md, blockchain.md |
| `type/reference` | 일반 참조 문서 | naming-convention.md |
| `type/api-guide` | API 사용 가이드 | api-usage.md, testing-guide.md |
| `type/schema` | 스키마/모델 정의 | ontology-model.md, kyc.md |
| `type/architecture` | 아키텍처/설계 | system-design.md |
| `type/how-to` | 가이드/튜토리얼 | agentic-knowledge-base.md |
| `type/example` | 예시/샘플 데이터 | ethereum-indexes-dataset-examples.md |
| `type/spec` | 명세서/PRD | bitcoin-integration-prd.md |
| `type/record` | 평가/이력/기록 | 2025_Q1_Ethan.md, career-history.md |

### 2. `domain/` - 도메인

**"이 문서가 어떤 분야야?"** (1~3개)

| 태그 | 의미 |
|------|------|
| `domain/investigation` | Investigation API (AutoTrace, Graph, Search, Session) |
| `domain/ontology` | 온톨로지 시스템 |
| `domain/blockchain` | 블록체인 공통 (Bitcoin, Ethereum, Tron 등) |
| `domain/knowledge-graph` | Knowledge Graph / SPARQL |
| `domain/storage` | 저장소 (Elasticsearch, PostgreSQL) |
| `domain/frontend` | Frontend 앱 |
| `domain/nexy` | NEXY AI |
| `domain/ai` | AI 시스템 (Report Generator 등) |
| `domain/akb` | AKB 방법론 |
| `domain/security` | 보안 |
| `domain/planning` | 기획/계획 |
| `domain/profile` | 커리어/이력서/평가 |
| `domain/templates` | 문서 템플릿 |

---

## 태그 관리 도구

### scripts/tag-registry.py

```bash
# 전체 태그 조회
python scripts/tag-registry.py

# namespace별 필터
python scripts/tag-registry.py domain

# 미정의 태그 찾기 (사용됐지만 DEFINED_TAGS에 없음)
python scripts/tag-registry.py --undefined

# 미사용 태그 찾기 (정의됐지만 사용 안 됨)
python scripts/tag-registry.py --unused
```

### scripts/add_akb_frontmatter.py

새 문서에 AKB frontmatter 일괄 추가 (경로 수정 필요시 스크립트 내 수정)

---

## 예시: 문서 작성

### 단일 도메인 문서

```yaml
---
title: Career History
akb_type: node
status: active
tags:
  - type/reference
  - domain/career
---
```

### 교차 도메인 문서

```yaml
---
title: AutoTrace FIFO Strategy
akb_type: node
status: active
tags:
  - type/reference
  - domain/investigation
  - domain/blockchain
---
```

### Hub ({폴더명}.md)

```yaml
---
title: Investigation Hub
akb_type: hub
status: active
tags:
  - type/hub
  - domain/investigation
---
```

---

## 새 태그 추가 규칙

1. **정말 필요한가?** - 기존 태그로 안 되는지 먼저 확인
2. **domain/ 만 추가** - type/은 거의 고정 (5개)
3. **이 문서에 기록** - 위 도메인 테이블 업데이트
4. **스크립트 동기화** - `scripts/tag-registry.py`의 `DEFINED_TAGS` 업데이트

---

## KG 관점

```
┌─────────────────────────────────────────────────────┐
│  AKB = Lightweight Knowledge Graph                  │
│                                                     │
│  Node Classification:                               │
│    - type/   → rdf:type (단일)                      │
│    - domain/ → domain:belongsTo (복수 가능)          │
└─────────────────────────────────────────────────────┘
```

---

## 요약

| 구분 | 규칙 |
|------|------|
| `type/` | 1개 필수 |
| `domain/` | 1~3개 (주 1개 + 관련 최대 2개) |
| Frontmatter | status 등 기본 필드 |
| 도구 | `scripts/tag-registry.py` |

> **철학**: "AI가 쉽게 쓸 수 있는 만큼만 복잡하게"

---

## 다음 단계

- AKB 원칙 확인 → [agentic-knowledge-base.md](./agentic-knowledge-base.md)
- 파일 네이밍 → [naming-convention.md](./naming-convention.md)
