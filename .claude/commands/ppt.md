---
description: KB 문서 기반 PPT 자동 생성
argument-hint: <주제> <슬라이드수> [스타일] [옵션]
allowed-tools: Read, Glob, Grep, Write, Bash, Task
---

# /ppt - KB 기반 PPT 생성

$ARGUMENTS 를 파싱하여 **주제**, **슬라이드 수**, **스타일**, **옵션**을 추출하라.

## 인자 파싱 규칙

| 요소 | 패턴 | 예시 |
|------|------|------|
| **주제** | 첫 번째 텍스트 | `nodit vaas`, `clair investigation` |
| **슬라이드 수** | `N장` 또는 숫자 | `6장`, `8` |
| **스타일 (프리셋)** | 프리셋 이름/별명 | `다크`, `미니멀`, `파스텔`, `ocean` |
| **스타일 (자연어)** | 자유 텍스트 | `밝은 톤 파란색 계열`, `Pretendard 폰트` |
| **언어** | `영문` / `english` | 슬라이드 텍스트 영어로 작성 |

## 스타일 결정 로직

### 1단계: 프리셋 매칭

아래 키워드가 인자에 포함되어 있으면 해당 프리셋을 사용한다.

| 프리셋 | 키워드 (한글/영문) | 설명 |
|--------|------------------|------|
| `DARK_TECH` | `다크`, `dark` | 짙은 네이비 배경, 테크 느낌 **(기본값)** |
| `LIGHT_CORPORATE` | `라이트`, `기업`, `corporate`, `light` | 밝은 배경, 기업 보고서 |
| `MINIMAL_GRAY` | `미니멀`, `모노`, `minimal` | 밝은 회색, 흑백 톤, Arial |
| `OCEAN_BLUE` | `오션`, `바다`, `ocean` | 딥블루 배경, 시원한 톤 |
| `WARM_EARTH` | `웜`, `어스`, `warm` | 어두운 갈색, 앰버/레드 액센트 |
| `SOFT_PASTEL` | `파스텔`, `소프트`, `pastel`, `soft` | 흰 배경, 파스텔 액센트 |

### 2단계: 자연어 스타일 해석

프리셋에 매칭되지 않는 스타일 텍스트가 있으면, `PPTTheme`을 직접 구성한다:

- 색상 키워드 → `RGBColor`로 변환 (예: "파란색" → blue 계열 accent)
- 톤 키워드 → bg/card 색상 결정 (예: "밝은" → 흰 배경, "어두운" → 다크 배경)
- 폰트 키워드 → font_heading/font_body 변경 (예: "Pretendard" → Pretendard)
- 가장 가까운 프리셋을 base로 삼고 지정된 속성만 오버라이드

### 3단계: 기본값

스타일 지정이 없으면 `DARK_TECH`를 사용한다.

## 실행 절차

### Step 1: KB 탐색

1. CLAUDE.md의 **작업별 라우팅** 테이블에서 주제 관련 Hub 문서를 찾는다.
2. Hub 문서를 읽고, 관련 Node 문서 3~5개를 선택한다.
3. 선택한 문서들을 읽어 핵심 내용을 파악한다.

### Step 2: 구조화

슬라이드 수에 맞게 내용을 구조화한다:
- **1장**: 표지 (title_slide)
- **2~N-1장**: 본문 (timeline, card_grid, comparison, kpi 중 적절한 레이아웃)
- **N장**: 마무리/Next Steps

각 슬라이드에 대해 다음을 결정:
- 레이아웃 타입 (timeline_slide / card_grid_slide / comparison_slide / kpi_slide)
- 헤더 (category, title)
- 데이터 구조

### Step 3: 스크립트 생성 및 실행

`tools/ppt-generator/` 모듈을 사용하여 PPT 생성 스크립트를 작성한다.

**프리셋 사용 시:**

```python
import sys
sys.path.insert(0, "/Users/jake.lim/lambda256-akb/tools/ppt-generator")

from theme import get_theme
from builders import PPTBuilder
import layouts

b = PPTBuilder(theme=get_theme("미니멀"))  # 프리셋 이름 또는 별명
t = b.theme

# 슬라이드 생성 ...
```

**자연어 커스텀 시 (프리셋 base + 오버라이드):**

```python
from theme import get_theme, PPTTheme
from pptx.dml.color import RGBColor
import copy

base = get_theme("light")
custom = copy.deepcopy(base)
custom.name = "custom"
custom.accent_colors[0] = RGBColor(0x00, 0x66, 0xCC)  # 파란색 계열로 변경
custom.font_heading = "Pretendard"
custom.font_body = "Pretendard"

b = PPTBuilder(theme=custom)
```

**저장 경로:**

```python
output = "/Users/jake.lim/lambda256-akb/output/ppt/{파일명}.pptx"
b.prs.save(output)
print(f"PPT 생성 완료: {output}")
```

### Step 4: 실행

작성한 스크립트를 `/tmp/gen_ppt.py`에 저장하고 실행한다:

```bash
python3 /tmp/gen_ppt.py
```

## 사용 가능한 레이아웃

| 레이아웃 | 용도 | 데이터 |
|----------|------|--------|
| `title_slide` | 표지 | title, subtitle, tagline, date |
| `timeline_slide` | 타임라인/로드맵 | items: [{period, desc, impact, color}] |
| `card_grid_slide` | 모듈/기능 소개 | cards: [{title, items, color}], cols |
| `comparison_slide` | 좌우 비교 | left_rows, right_rows: [{cells, widths, colors}] |
| `kpi_slide` | KPI 지표 | kpis: [{value, label, color}] |

## 테마 프리셋 목록

| 프리셋 | 배경 | 톤 | 용도 |
|--------|------|-----|------|
| `DARK_TECH` | 네이비 `#0F172A` | 다크+컬러풀 | 기술 제안서, 기본값 |
| `LIGHT_CORPORATE` | 흰색 `#FFFFFF` | 밝은+블루 | 기업 보고서 |
| `MINIMAL_GRAY` | 연회색 `#FAFAFA` | 모노크롬 | 깔끔한 프레젠테이션 |
| `OCEAN_BLUE` | 딥블루 `#0C1E3A` | 블루+시안 | 해양/인프라/글로벌 |
| `WARM_EARTH` | 다크브라운 `#1C1510` | 따뜻한+앰버 | 투자/금융/고급 |
| `SOFT_PASTEL` | 흰색 `#FFFFFF` | 파스텔+부드러운 | 세미나/교육/발표 |

## 테마 색상 접근

```python
b.theme.accent_blue    # accent_colors[0]
b.theme.accent_cyan    # accent_colors[1]
b.theme.accent_green   # accent_colors[2]
b.theme.accent_orange  # accent_colors[3]
b.theme.accent_purple  # accent_colors[4]
```

## 예시

```
/ppt nodit vaas 6장
/ppt clair investigation 8장 미니멀
/ppt scope stablecoin 10장 영문 파스텔
/ppt nodit vaas 6장 밝은 톤 파란색 계열
/ppt clair business 8장 ocean Pretendard 폰트
```
