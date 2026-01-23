---
name: clair-kg-trigger
description: |
  Clair KG/NEXY 서비스 관리 요청 자동 감지 → /clair-kg Command 호출.
  트리거: "KG 시작", "NEXY 재시작", "kg-be 로그", "서버 상태"
allowed-tools: Bash(bash:*), Read
---

# Clair KG/NEXY Service Manager

KG 및 NEXY 서비스를 관리하는 Skill입니다.

## 사용법

```bash
cd ~/.claude/skills/clair-kg
./clair-kg.sh <action> [service]
```

## Actions

| Action | 설명 |
|--------|------|
| `start` | 서비스 시작 |
| `stop` | 서비스 중지 |
| `restart` | 재시작 (stop → start) |
| `status` | 상태 확인 |
| `logs` | 최근 로그 50줄 |

## Services

| 서비스 | 포트 | 타입 |
|--------|------|------|
| `nexy-be` | 8005 | Python |
| `nexy-fe` | 4001 | Next.js |
| `kg-ai` | 8004 | Python |
| `kg-be` | 8003 | Spring Boot (local-prd) |
| `kg-fe` | 4000 | React |

## Groups

| 그룹 | 포함 |
|------|------|
| `all` | 전체 5개 |
| `nexy` | nexy-be, nexy-fe |
| `kg` | kg-ai, kg-be, kg-fe |
| `be` | nexy-be, kg-ai, kg-be |
| `fe` | nexy-fe, kg-fe |

## 예시

```bash
./clair-kg.sh restart kg-be
./clair-kg.sh logs nexy-be
./clair-kg.sh status be
```

## 자연어 매핑

- "KG API 재시작" → `./clair-kg.sh restart kg-be`
- "NEXY 켜줘" → `./clair-kg.sh start nexy-be`
- "백엔드 상태" → `./clair-kg.sh status be`
