---
name: claude-code-maker
description: Create slash command, skill, or agent with official documentation knowledge. Use when user asks to create/make a new command, skill, or agent. (user)
---

# Claude Code Maker

사용자가 command, skill, agent 생성을 요청하면 이 가이드를 따르세요.

---

## Official Documentation Reference

### 1. SLASH COMMANDS (.claude/commands/*.md)

**Location:**
- Project: `.claude/commands/command-name.md`
- Personal: `~/.claude/commands/command-name.md`

**Frontmatter Options:**
```yaml
---
description: Short description shown in autocomplete
argument-hint: [arg1] [arg2] <required-arg>
allowed-tools: Bash(git:*), Read, Write, Grep, Glob
model: claude-sonnet-4-20250514
---
```

**Dynamic Context (Bash execution):**
```markdown
## Context
- Git status: !`git status`
- Current branch: !`git branch --show-current`
```

**Arguments:**
- `$ARGUMENTS` - All arguments as single string
- `$1`, `$2`, `$3` - Individual arguments

---

### 2. SKILLS (.claude/skills/*/SKILL.md)

**Location:**
- Personal: `~/.claude/skills/skill-name/SKILL.md`
- Project: `.claude/skills/skill-name/SKILL.md`

**Directory Structure:**
```
.claude/skills/my-skill/
├── SKILL.md          # Required
├── reference.md      # Optional docs
└── scripts/          # Optional utilities
```

**SKILL.md Frontmatter:**
```yaml
---
name: skill-name                    # Required, lowercase/hyphens only
description: "When to use this..."  # Required, triggers auto-detection
allowed-tools: Read, Grep, Bash     # Optional
model: sonnet                       # Optional
---
```

**Auto-trigger:** Claude reads description and automatically suggests skill when relevant.

---

### 3. AGENTS (.claude/agents/*.md)

**Location:**
- Project: `.claude/agents/agent-name.md`
- Personal: `~/.claude/agents/agent-name.md`

**Frontmatter:**
```yaml
---
name: agent-name                     # Required, unique
description: "When to delegate..."   # Required, auto-delegation trigger
tools: Read, Edit, Bash, Grep        # Optional, defaults to all
model: sonnet                        # sonnet/opus/haiku/inherit
permissionMode: default              # default/acceptEdits/bypassPermissions/plan
skills: skill1, skill2               # Optional, auto-load skills
---
```

**Permission Modes:**
- `default` - Standard permission requests
- `acceptEdits` - Auto-approve file edits
- `bypassPermissions` - Auto-approve all
- `plan` - Plan mode only (no execution)

---

## Comparison Table

| Feature | Slash Command | Skill | Agent |
|---------|--------------|-------|-------|
| **Trigger** | `/command` (explicit) | Auto (semantic) | Auto (semantic) |
| **Structure** | Single .md | Directory + SKILL.md | Single .md |
| **Context** | Main conversation | Main conversation | Separate context |
| **Use case** | Repeated prompts | Auto-discovered abilities | Complex multi-step |

---

## Task

1. **Determine type:**
   - `command` → Create `.claude/commands/{name}.md`
   - `skill` → Create `.claude/skills/{name}/SKILL.md`
   - `agent` → Create `.claude/agents/{name}.md`

2. **Ask user for details if not provided:**
   - What does it do?
   - What tools does it need?
   - Any special arguments or triggers?

3. **Create the file with proper structure** following the documentation above.

4. **Default to project location (`.claude/`)** unless user specifies global (`~/.claude/`).

5. **Show the created file content and explain how to use it.**

If type is unclear, ask: "Command(명시적 /명령), Skill(자동감지), Agent(별도컨텍스트) 중 어떤 것을 만들까요?"
