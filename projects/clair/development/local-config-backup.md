# Local Config 백업 가이드

> **TL;DR**: `application-local-prd.yml` 파일들은 PRD 환경 연결 정보를 담고 있어 git에 커밋하면 안됨. 홈 디렉토리에 백업하고, skip-worktree로 git에서 숨김.

---

## 백업 위치

```
~/.config/clair-local-configs/
├── batch-application-local-prd.yml
├── investigation-application-local-prd.yml
└── kg-application-local-prd.yml
```

## 원본 위치

| 앱 | 경로 |
|----|------|
| Batch | `apps/batch/src/main/resources/application-local-prd.yml` |
| Investigation | `apps/investigation/api/src/main/resources/application-local-prd.yml` |
| Knowledge Graph | `apps/knowledge-graph/api/src/main/resources/application-local-prd.yml` |

---

## 백업 명령어

```bash
cd /Users/ethan.kang/IdeaProjects/clair/clair-service-api-v2

mkdir -p ~/.config/clair-local-configs

cp apps/batch/src/main/resources/application-local-prd.yml \
   ~/.config/clair-local-configs/batch-application-local-prd.yml

cp apps/investigation/api/src/main/resources/application-local-prd.yml \
   ~/.config/clair-local-configs/investigation-application-local-prd.yml

cp apps/knowledge-graph/api/src/main/resources/application-local-prd.yml \
   ~/.config/clair-local-configs/kg-application-local-prd.yml
```

## 복구 명령어

```bash
cd /Users/ethan.kang/IdeaProjects/clair/clair-service-api-v2

cp ~/.config/clair-local-configs/batch-application-local-prd.yml \
   apps/batch/src/main/resources/application-local-prd.yml

cp ~/.config/clair-local-configs/investigation-application-local-prd.yml \
   apps/investigation/api/src/main/resources/application-local-prd.yml

cp ~/.config/clair-local-configs/kg-application-local-prd.yml \
   apps/knowledge-graph/api/src/main/resources/application-local-prd.yml
```

---

## Git Skip-Worktree 설정

로컬 수정사항이 git status에 안 보이도록 설정:

```bash
cd /Users/ethan.kang/IdeaProjects/clair/clair-service-api-v2

# 적용
git update-index --skip-worktree apps/batch/src/main/resources/application-local-prd.yml
git update-index --skip-worktree apps/investigation/api/src/main/resources/application-local-prd.yml
git update-index --skip-worktree apps/knowledge-graph/api/src/main/resources/application-local-prd.yml

# 확인
git ls-files -v | grep '^S'
```

### 해제 (필요시)

```bash
git update-index --no-skip-worktree apps/batch/src/main/resources/application-local-prd.yml
```

---

## 주의사항

1. **git reset --hard** 실행 시 로컬 수정사항 날라감 → 백업에서 복구 필요
2. **브랜치 전환** 시에도 날라갈 수 있음
3. 백업 파일에는 PRD ES/DB 크리덴셜 포함 → 외부 노출 금지

---

## Related

- `projects/clair/clair.md` - Clair 프로젝트 개요
- `projects/clair/development/tools.md` - 개발 도구
