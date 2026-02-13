"""PPT 빌더 - 텍스트, 도형, 카드 등 기본 요소 생성"""

from pptx import Presentation
from pptx.util import Inches, Pt
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR
from pptx.enum.shapes import MSO_SHAPE

try:
    from .theme import PPTTheme, DARK_TECH
except ImportError:
    from theme import PPTTheme, DARK_TECH


class PPTBuilder:
    """python-pptx 래퍼. 테마 기반으로 슬라이드 요소를 추가한다."""

    def __init__(self, prs: Presentation = None, theme: PPTTheme = None):
        if prs is None:
            prs = Presentation()
            prs.slide_width = Inches(10)
            prs.slide_height = Inches(5.625)  # 16:9
        self.prs = prs
        self.theme = theme or DARK_TECH

    # ── 슬라이드 생성 ──

    def new_slide(self):
        """빈 슬라이드를 생성하고 배경색을 설정한다."""
        slide = self.prs.slides.add_slide(self.prs.slide_layouts[6])
        self.set_bg(slide)
        return slide

    def set_bg(self, slide, color=None):
        """슬라이드 배경색 설정."""
        fill = slide.background.fill
        fill.solid()
        fill.fore_color.rgb = color or self.theme.bg

    # ── 기본 요소 ──

    def text(self, slide, x, y, w, h, content, font_size=14,
             color=None, bold=False, alignment=PP_ALIGN.LEFT, font_name=None):
        """텍스트 박스를 추가한다."""
        txBox = slide.shapes.add_textbox(x, y, w, h)
        tf = txBox.text_frame
        tf.word_wrap = True
        p = tf.paragraphs[0]
        p.text = content
        p.font.size = Pt(font_size)
        p.font.color.rgb = color or self.theme.text
        p.font.bold = bold
        p.font.name = font_name or self.theme.font_body
        p.alignment = alignment
        return txBox

    def shape(self, slide, x, y, w, h, color=None, shape_type=MSO_SHAPE.RECTANGLE):
        """색이 채워진 도형을 추가한다."""
        s = slide.shapes.add_shape(shape_type, x, y, w, h)
        s.fill.solid()
        s.fill.fore_color.rgb = color or self.theme.card_bg
        s.line.fill.background()
        return s

    def card(self, slide, x, y, w, h, title, items, accent=None):
        """카드 컴포넌트: 상단 액센트 라인 + 제목 + 불릿 리스트."""
        accent = accent or self.theme.accent_blue

        # 배경
        bg = self.shape(slide, x, y, w, h, self.theme.card_bg)
        bg.shadow.inherit = False

        # 상단 액센트 라인
        self.shape(slide, x, y, w, Pt(3), accent)

        # 제목
        self.text(slide, x + Inches(0.15), y + Pt(10),
                  w - Inches(0.3), Pt(24),
                  title, font_size=14, color=accent, bold=True)

        # 본문
        txBox = slide.shapes.add_textbox(
            x + Inches(0.15), y + Pt(38),
            w - Inches(0.3), h - Pt(48),
        )
        tf = txBox.text_frame
        tf.word_wrap = True
        self.bullet_list(tf, items)

    def bullet_list(self, text_frame, items, font_size=11, color=None, level=0):
        """텍스트 프레임에 불릿 리스트를 추가한다."""
        color = color or self.theme.text_secondary
        for i, item in enumerate(items):
            if i == 0:
                p = text_frame.paragraphs[0]
            else:
                p = text_frame.add_paragraph()
            p.text = f"  {item}"
            p.font.size = Pt(font_size)
            p.font.color.rgb = color
            p.font.name = self.theme.font_body
            p.level = level
            p.space_before = Pt(3)

    def circle(self, slide, x, y, size, color, label="",
               font_size=9, font_color=None):
        """원형 도형 + 가운데 텍스트."""
        c = self.shape(slide, x, y, size, size, color, MSO_SHAPE.OVAL)
        if label:
            p = c.text_frame.paragraphs[0]
            p.text = label
            p.font.size = Pt(font_size)
            p.font.color.rgb = font_color or self.theme.text
            p.font.bold = True
            p.alignment = PP_ALIGN.CENTER
        return c

    # ── 헤더 패턴 ──

    def slide_header(self, slide, category, title):
        """슬라이드 상단 카테고리 + 타이틀 패턴."""
        self.text(slide, Inches(0.6), Inches(0.3), Inches(8), Inches(0.4),
                  category, font_size=11, color=self.theme.accent_blue, bold=True)
        self.text(slide, Inches(0.6), Inches(0.6), Inches(8), Inches(0.5),
                  title, font_size=24, color=self.theme.text, bold=True)

    def bottom_message(self, slide, message, y=Inches(4.55), color=None):
        """슬라이드 하단 핵심 메시지."""
        self.text(slide, Inches(0.6), y, Inches(8.8), Inches(0.5),
                  message, font_size=13, color=color or self.theme.accent_cyan,
                  bold=True, alignment=PP_ALIGN.CENTER)

    def bottom_bar(self, slide, message, y=Inches(4.25)):
        """배경색 바 + 메시지 (슬라이드 하단 강조 영역)."""
        bar_bg = self.theme.card_bg_alt
        self.shape(slide, Inches(0.6), y, Inches(8.8), Inches(0.7), bar_bg)
        self.text(slide, Inches(0.8), y + Pt(8), Inches(8.4), Inches(0.55),
                  message, font_size=12, color=self.theme.accent_cyan,
                  alignment=PP_ALIGN.CENTER)

    # ── 테이블 행 ──

    def table_row(self, slide, x, y, w, h, cells, widths=None, colors=None,
                  font_size=10, row_index=0):
        """테이블 스타일 행 (배경 + 셀 텍스트)."""
        bg_color = self.theme.card_bg if row_index % 2 == 0 else self.theme.card_bg_alt
        self.shape(slide, x, y, w, h, bg_color)

        if widths is None:
            cell_w = w / len(cells)
            widths = [cell_w] * len(cells)
        if colors is None:
            colors = [self.theme.text_secondary] * len(cells)

        cx = x
        for text_val, cw, cc in zip(cells, widths, colors):
            bold = cc != self.theme.text_secondary
            self.text(slide, cx + Pt(6), y + Pt(2), cw - Pt(12), h,
                      text_val, font_size=font_size, color=cc, bold=bold)
            cx += cw
