---
name: ascii-box
description: "ASCII 박스 다이어그램 생성. 한글 포함 텍스트의 박스를 그릴 때 사용. 트리거: 'ASCII 박스', '다이어그램 그려', 'box diagram', '플로우차트'"
allowed-tools: Read, Edit, Write, Bash
---

# ASCII Box Diagram Generator

한글/영문 혼합 텍스트를 위한 정렬된 ASCII 박스 다이어그램 생성기 (Obsidian 기준)

## ⚠️ CRITICAL: 반드시 Python 스크립트 실행

> **머리로 계산하면 100% 틀림. 반드시 Python으로 계산 후 출력하라.**

한글 1.4칸 계산은 소수점 때문에 실수하기 쉬움. 아래 검증 스크립트를 **반드시 실행**해서 결과를 복사-붙여넣기하라.

## 핵심 규칙

### 폭 계산

```
코드 블록 (```) 안: 한글 1자 = 1.4칸 (monospace font)
일반 마크다운:      한글 1자 = 1.5칸

영문/숫자/특수문자 = 1칸
```

### Python 폭 계산 함수

```python
def kr_width(s, in_code_block=True):
    """한글 폭 계산 (Obsidian 기준)
    - 코드 블록: 한글 1.4칸
    - 일반 마크다운: 한글 1.5칸
    """
    kr_ratio = 1.4 if in_code_block else 1.5
    w = 0
    for c in s:
        if '\uac00' <= c <= '\ud7a3':  # 한글 범위
            w += kr_ratio
        else:
            w += 1
    return w
```

---

## 단순 박스

```python
def make_simple_box(contents, box_width):
    """단순 박스 생성"""
    def make_line(content):
        cw = kr_width(content)
        pad = int(box_width - cw + 0.5)
        return f"│{content}{' ' * pad}│"

    lines = [f"┌{'─' * box_width}┐"]
    for c in contents:
        lines.append(make_line(c))
    lines.append(f"└{'─' * box_width}┘")
    return "\n".join(lines)
```

---

## 제목이 있는 박스

```python
def make_titled_box(title, contents, box_width):
    """제목이 있는 박스"""
    title_w = kr_width(title)
    dashes = int(box_width - title_w - 3 + 0.5)

    lines = [f"┌─ {title} {'─' * dashes}┐"]
    for c in contents:
        cw = kr_width(c)
        pad = int(box_width - cw + 0.5)
        lines.append(f"│{c}{' ' * pad}│")
    lines.append(f"└{'─' * box_width}┘")
    return "\n".join(lines)
```

---

## 중첩 박스 (Nested Box)

외부 박스 안에 내부 박스가 있을 때, **외부 패딩도 한글 폭 고려** 필요:

```python
def make_nested_box(title, contents, inner_dash, outer_dash):
    """중첩 박스 생성"""

    # 내부 박스 상단 (제목 포함)
    def make_inner_top(title):
        title_w = kr_width(title)
        n = int(inner_dash - title_w - 3 + 0.5)
        return f"┌─ {title} {'─' * n}┐"

    # 내부 박스 하단
    def make_inner_bottom():
        return f"└{'─' * inner_dash}┘"

    # 내부 박스 내용 라인
    def make_inner_line(content):
        cw = kr_width(content)
        pad = int(inner_dash - cw + 0.5)
        return f"│{content}{' ' * pad}│"

    # 외부 박스 라인 (내부 라인 감싸기)
    def make_outer_line(inner_line):
        inner_w = kr_width(inner_line)  # 한글 폭 고려!
        right_pad = int(outer_dash - inner_w - 1 + 0.5)
        return f"│ {inner_line}{' ' * right_pad}│"

    lines = [f"┌{'─' * outer_dash}┐"]
    lines.append(make_outer_line(make_inner_top(title)))
    for c in contents:
        lines.append(make_outer_line(make_inner_line(c)))
    lines.append(make_outer_line(make_inner_bottom()))
    lines.append(f"└{'─' * outer_dash}┘")
    return "\n".join(lines)
```

---

## 나란히 있는 박스 (Side by Side)

```python
def make_side_boxes(contents1, contents2, box_w, gap=2):
    """나란히 있는 두 박스"""
    lines = []
    max_lines = max(len(contents1), len(contents2))

    # 상단
    lines.append(f"┌{'─' * box_w}┐{' ' * gap}┌{'─' * box_w}┐")

    # 내용
    for i in range(max_lines):
        c1 = contents1[i] if i < len(contents1) else ""
        c2 = contents2[i] if i < len(contents2) else ""

        pad1 = int(box_w - kr_width(c1) + 0.5)
        pad2 = int(box_w - kr_width(c2) + 0.5)

        lines.append(f"│{c1}{' ' * pad1}│{' ' * gap}│{c2}{' ' * pad2}│")

    # 하단
    lines.append(f"└{'─' * box_w}┘{' ' * gap}└{'─' * box_w}┘")
    return "\n".join(lines)
```

---

## 박스 문자

| 용도 | 문자 |
|------|------|
| 상단 좌 | ┌ |
| 상단 우 | ┐ |
| 하단 좌 | └ |
| 하단 우 | ┘ |
| 수평선 | ─ |
| 수직선 | │ |
| 굵은 수평선 | ━ |
| 화살표 | ↓ → ← ↑ |

---

## 주의사항

1. **Obsidian 기준**: 코드 블록 한글 1.4칸, 일반 마크다운 1.5칸 (터미널은 2칸으로 다름)
2. **반올림**: `int(x + 0.5)` 사용
3. **테스트**: `test-cases.md` 참고

---

## 🔧 실용 검증 스크립트

**반드시 이 스크립트를 실행해서 결과를 복사하라:**

```python
#!/usr/bin/env python3
"""ASCII Box Generator with Korean width calculation"""

def kr_width(s):
    """한글 1.4칸, 나머지 1칸"""
    w = 0
    for c in s:
        if '\uac00' <= c <= '\ud7a3':
            w += 1.4
        else:
            w += 1
    return w

def make_box(contents, box_width):
    """박스 생성 및 검증 출력"""
    print(f"=== Box (width={box_width}) ===")
    print(f"┌{'─' * box_width}┐")

    for content in contents:
        cw = kr_width(content)
        pad = int(box_width - cw + 0.5)
        line = f"│{content}{' ' * pad}│"
        # 디버그: 각 라인의 계산값 출력
        print(f"{line}  # width={cw:.1f}, pad={pad}")

    print(f"└{'─' * box_width}┘")
    print()

# 사용 예시
contents = [
    " Cache Layer          ",
    " (Caffeine in-memory) ",
    " TTL: 5분              ",
]
make_box(contents, 24)
```

### 3개 박스 나란히 (검증용)

```python
def make_3_boxes(box_contents_list, box_width, gap=2):
    """3개 박스를 나란히 생성"""
    max_lines = max(len(c) for c in box_contents_list)
    gap_str = ' ' * gap

    # 상단
    top = gap_str.join([f"┌{'─' * box_width}┐" for _ in box_contents_list])
    print(top)

    # 내용
    for i in range(max_lines):
        parts = []
        for contents in box_contents_list:
            content = contents[i] if i < len(contents) else ""
            cw = kr_width(content)
            pad = int(box_width - cw + 0.5)
            parts.append(f"│{content}{' ' * pad}│")
        print(gap_str.join(parts))

    # 하단
    bottom = gap_str.join([f"└{'─' * box_width}┘" for _ in box_contents_list])
    print(bottom)

# 사용 예시
box1 = [" Cache Layer          ", " (Caffeine in-memory) ", " TTL: 5분              "]
box2 = [" Storage Layer        ", " (PostgreSQL)         ", " 영구 저장              "]
box3 = [" API Layer            ", " (/kya/labels)        ", " 실시간 조회             "]
make_3_boxes([box1, box2, box3], 24, gap=2)
```

---

## ❌ 흔한 실수

| 실수 | 결과 | 해결 |
|------|------|------|
| 머리로 계산 | 1-2칸 어긋남 | Python 실행 |
| 공백 포함 안함 | 앞뒤 공백 누락 | content에 공백 포함 |
| 반올림 안함 | 소수점 오차 | `int(x + 0.5)` |
| 테스트 안함 | Obsidian에서 어긋남 | 반드시 Obsidian 확인 |

---

## 테스트

테스트 케이스는 `test-cases.md` 참조
