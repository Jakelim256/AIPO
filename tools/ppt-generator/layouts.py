"""PPT 레이아웃 - 재사용 가능한 슬라이드 패턴"""

from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN

try:
    from .builders import PPTBuilder
except ImportError:
    from builders import PPTBuilder


def title_slide(b: PPTBuilder, slide, title, subtitle="", tagline="",
                date="", org="Lambda256"):
    """표지 슬라이드.

    Args:
        title: 메인 타이틀 (e.g. "VaultX")
        subtitle: 서브타이틀 (e.g. "Secure Institutional Asset Exchange")
        tagline: 태그라인 (여러 줄 가능)
        date: 날짜 텍스트 (e.g. "2026. 02")
        org: 조직명
    """
    # 상단 액센트 라인
    b.shape(slide, Inches(0), Inches(0), b.prs.slide_width, Pt(4),
            b.theme.accent_blue)

    # 조직명
    b.text(slide, Inches(0.8), Inches(0.6), Inches(4), Inches(0.5),
           org, font_size=14, color=b.theme.text_muted)

    # 메인 타이틀
    b.text(slide, Inches(0.8), Inches(2.0), Inches(8), Inches(0.8),
           title, font_size=44, bold=True)

    # 서브타이틀
    if subtitle:
        b.text(slide, Inches(0.8), Inches(2.9), Inches(8), Inches(0.5),
               subtitle, font_size=20, color=b.theme.accent_cyan)

    # 태그라인
    if tagline:
        b.text(slide, Inches(0.8), Inches(3.6), Inches(8), Inches(0.7),
               tagline, font_size=14, color=b.theme.text_secondary)

    # 구분선
    b.shape(slide, Inches(0.8), Inches(4.8), Inches(2), Pt(2),
            b.theme.accent_blue)

    # 하단 정보
    if date:
        b.text(slide, Inches(7.0), Inches(5.0), Inches(2.5), Inches(0.4),
               date, font_size=11, color=b.theme.text_muted,
               alignment=PP_ALIGN.RIGHT)


def timeline_slide(b: PPTBuilder, slide, header, items, bottom_msg=""):
    """타임라인 슬라이드.

    Args:
        header: (category, title) 튜플
        items: [{period, desc, impact, color}] 리스트 (최대 4~5개)
        bottom_msg: 하단 메시지 (optional)
    """
    b.slide_header(slide, header[0], header[1])

    x_start = Inches(0.6)
    y_pos = Inches(1.35)
    n = len(items)
    total_w = Inches(9.0)
    gap = Inches(0.15)
    box_w = (total_w - gap * (n - 1)) / n if n > 1 else total_w
    box_h = Inches(1.1)

    for i, item in enumerate(items):
        x = x_start + (box_w + gap) * i
        color = item.get("color", b.theme.accent_blue)

        b.shape(slide, x, y_pos, box_w, box_h, b.theme.card_bg)
        b.shape(slide, x, y_pos, Pt(3), box_h, color)

        b.text(slide, x + Pt(12), y_pos + Pt(8), box_w - Pt(16), Pt(18),
               item["period"], font_size=12, color=color, bold=True)
        b.text(slide, x + Pt(12), y_pos + Pt(30), box_w - Pt(16), Pt(18),
               item["desc"], font_size=11)
        if "impact" in item:
            b.text(slide, x + Pt(12), y_pos + Pt(52), box_w - Pt(16), Pt(18),
                   item["impact"], font_size=10, color=b.theme.text_secondary)

        # 화살표
        if i < n - 1:
            b.text(slide, x + box_w - Pt(4), y_pos + Pt(28),
                   Inches(0.3), Pt(18),
                   "\u2192", font_size=14, color=b.theme.text_muted, bold=True)

    if bottom_msg:
        b.bottom_bar(slide, bottom_msg)


def card_grid_slide(b: PPTBuilder, slide, header, cards, cols=4,
                    bottom_msg=""):
    """카드 그리드 슬라이드.

    Args:
        header: (category, title) 튜플
        cards: [{title, items, color}] 리스트
        cols: 한 줄당 카드 수
        bottom_msg: 하단 메시지 (optional)
    """
    b.slide_header(slide, header[0], header[1])

    x_start = Inches(0.6)
    y_start = Inches(1.3)
    gap = Inches(0.13)
    total_w = Inches(9.0)
    card_w = (total_w - gap * (cols - 1)) / cols if cols > 1 else total_w
    card_h = Inches(2.1)

    for i, c in enumerate(cards):
        col = i % cols
        row = i // cols
        x = x_start + (card_w + gap) * col
        y = y_start + (card_h + gap) * row
        color = c.get("color", b.theme.accent_colors[i % len(b.theme.accent_colors)])
        b.card(slide, x, y, card_w, card_h, c["title"], c["items"], color)

    if bottom_msg:
        b.bottom_message(slide, bottom_msg)


def comparison_slide(b: PPTBuilder, slide, header, left_title, right_title,
                     left_rows, right_rows=None, bottom_msg=""):
    """좌우 비교 슬라이드.

    Args:
        header: (category, title) 튜플
        left_title: 왼쪽 섹션 제목
        right_title: 오른쪽 섹션 제목
        left_rows: [{cells: [...], widths: [...], colors: [...]}] 리스트
        right_rows: 오른쪽 행 데이터 (left_rows와 동일 형식). None이면 left_rows 사용.
        bottom_msg: 하단 메시지 (optional)
    """
    b.slide_header(slide, header[0], header[1])

    # 왼쪽 섹션
    b.text(slide, Inches(0.6), Inches(1.25), Inches(4), Inches(0.3),
           left_title, font_size=13, color=b.theme.accent_orange, bold=True)

    y_base = Inches(1.65)
    row_h = Pt(24)
    row_gap = Inches(0.36)

    for i, row in enumerate(left_rows):
        y = y_base + row_gap * i
        b.table_row(slide, Inches(0.6), y, Inches(4.2), row_h,
                    row["cells"],
                    widths=row.get("widths"),
                    colors=row.get("colors"),
                    row_index=i)

    # 오른쪽 섹션
    b.text(slide, Inches(5.2), Inches(1.25), Inches(4), Inches(0.3),
           right_title, font_size=13, color=b.theme.accent_green, bold=True)

    rows_r = right_rows if right_rows is not None else left_rows
    for i, row in enumerate(rows_r):
        y = y_base + row_gap * i
        b.table_row(slide, Inches(5.2), y, Inches(4.2), row_h,
                    row["cells"],
                    widths=row.get("widths"),
                    colors=row.get("colors"),
                    row_index=i)

    if bottom_msg:
        b.bottom_message(slide, bottom_msg, y=Inches(4.6))


def kpi_slide(b: PPTBuilder, slide, header, kpis, bottom_msg=""):
    """KPI 지표 슬라이드.

    Args:
        header: (category, title) 튜플
        kpis: [{value, label}] 리스트 (최대 5~6개)
        bottom_msg: 하단 메시지 (optional)
    """
    b.slide_header(slide, header[0], header[1])

    n = len(kpis)
    total_w = Inches(9.0)
    gap = Inches(0.1)
    kpi_w = (total_w - gap * (n - 1)) / n if n > 1 else total_w
    x_start = Inches(0.6)
    y_pos = Inches(1.8)
    kpi_h = Inches(1.2)

    for i, kpi in enumerate(kpis):
        x = x_start + (kpi_w + gap) * i
        color = kpi.get("color", b.theme.accent_cyan)
        b.shape(slide, x, y_pos, kpi_w, kpi_h, b.theme.card_bg)
        b.text(slide, x, y_pos + Pt(12), kpi_w, Pt(30),
               kpi["value"], font_size=24, color=color,
               bold=True, alignment=PP_ALIGN.CENTER)
        b.text(slide, x, y_pos + Pt(48), kpi_w, Pt(20),
               kpi["label"], font_size=11, color=b.theme.text_secondary,
               alignment=PP_ALIGN.CENTER)

    if bottom_msg:
        b.bottom_message(slide, bottom_msg)
