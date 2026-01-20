# lambda-add

**Lambda AI-Driven Development** | Agentic Knowledge Base

Lambda256 전사 지식 관리 시스템

## Overview

Lambda256의 제품/기술 지식을 AI가 자율 탐색할 수 있도록 구조화한 지식 베이스입니다.

- **GitHub Repo**: `lambda-add` (Lambda AI-Driven Development)
- **통칭**: AKB (Agentic Knowledge Base)
- **Local Alias**: `lakb`

### 제품

| 제품 | 설명 |
|------|------|
| **Nodit** | Web3 인프라 플랫폼 (20+ 메인넷, 노드 서비스, 데이터 API) |
| **Scope** | 스테이블코인 금융스택 (발행, 커스터디, 결제, 정산, 컴플라이언스) |
| **Clair** | 블록체인 리스크 엔진 (온톨로지, AI 분석, FDS/AML) |

## AKB란?

> **AKB** = AI가 **검색(Grep/Glob)**으로 찾고, **맥락 링크**로 탐색하는 파일 기반 지식 시스템

### 핵심 원칙

1. **Root → Hub → Node** 계층 구조
2. **AI 우선**: 검색과 탐색에 최적화된 문서 구조
3. **Hub 우선 확인**: 작업 전 Hub 문서에서 기존 도구/가이드 확인

상세 방법론: `methodologies/agentic-knowledge-base.md`

## 폴더 구조

```
lambda256-akb/
├── CLAUDE.md                    # [Root] AI 진입점
├── .templates/                  # 문서 템플릿
├── methodologies/               # 방법론
├── projects/                    # 제품별 지식
│   ├── nodit/                   # Nodit
│   ├── scope/                   # Scope
│   └── clair/                   # Clair
├── learnings/                   # 공통 기술 지식
├── ideas/                       # 아이디어
└── tasks/                       # 팀별 작업 추적
    ├── data-service-team/
    └── data-platform-team/
```

## 시작하기

1. `CLAUDE.md`를 읽고 전체 구조 파악
2. 필요한 제품의 Hub 문서 확인 (`projects/{product}/{product}.md`)
3. 새 문서 작성 시 `.templates/` 참고

## 기여

새 문서 작성 시 반드시 `.templates/templates.md`의 템플릿을 사용하세요.

---

*Lambda256 Data Service Team*
