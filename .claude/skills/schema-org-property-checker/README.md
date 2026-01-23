# Schema.org Property/Class 검색 Skill

온톨로지 설계 시 schema.org에 이미 있는 속성/클래스를 벡터 검색으로 찾는 도구입니다.

---

## 용도

- **새 predicate 정의 전** → 기존 schema.org 속성 확인
- **새 Entity 타입 정의 전** → 기존 schema.org 클래스 확인
- **유사도 높으면** (≥0.6) → schema.org 재사용
- **유사도 낮으면** → clair: 네임스페이스로 새로 정의

---

## 사용법

### 기본 검색

```bash
# 개념으로 검색
./schema-org-property-checker.sh "user id"
./schema-org-property-checker.sh "membership"
./schema-org-property-checker.sh "organization"
```

### 타입 필터

```bash
# property만 검색
./schema-org-property-checker.sh "membership" -t property

# class만 검색
./schema-org-property-checker.sh "organization" -t class
```

### 옵션

| 옵션 | 짧은 형식 | 설명 | 기본값 |
|------|----------|------|--------|
| `--n-results` | `-n` | 검색 결과 개수 | 5 |
| `--type` | `-t` | 필터: `property` 또는 `class` | (전체) |
| `--json` | `-j` | JSON 형식 출력 | false |
| `--help` | `-h` | 도움말 | - |

---

## 출력 예시

```
🔍 Query: "membership"

======================================================================

1. schema:memberOf (0.72) [🔗 Property]
   A relationship between an individual and an organization...
   Domain: schema:Person, schema:Organization
   Range: schema:Organization, schema:ProgramMembership

2. schema:member (0.68) [🔗 Property]
   A member of an Organization or a ProgramMembership...
   Domain: schema:Organization, schema:ProgramMembership
   Range: schema:Person, schema:Organization

3. schema:MemberProgram (0.61) [📦 Class]
   A MemberProgram defines a loyalty (or membership)...
```

---

## 설계 워크플로우

```
1. 새 predicate 필요
   ↓
2. 이 도구로 schema.org 검색
   ↓
3. 유사도 확인
   ├── ≥0.6: schema.org 재사용 (예: schema:memberOf)
   └── <0.6: clair: 정의 (예: clair:operatesExchange)
```

---

## 요구사항

### 시스템
- Python 3.9+
- ChromaDB Vector DB (tools/schema-org/.chromadb)

### Vector DB 초기화 (최초 1회)

```bash
cd ~/agentic-knowledge-base-by-seongsu/tools/schema-org
python3 schema_indexer.py
```

---

## 관련 문서

- 📖 [Ontology Design Philosophy](../../../projects/clair/domain/ontology/ontology-design-philosophy.md)
- 📖 [Ontology Hub](../../../projects/clair/domain/ontology/ontology.md)

---

*작성일: 2026-01-13*
