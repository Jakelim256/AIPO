"""PPT 테마 정의 - 색상 팔레트, 폰트 프리셋"""

from dataclasses import dataclass, field
from pptx.dml.color import RGBColor


@dataclass
class PPTTheme:
    """PPT 테마 프리셋"""
    name: str
    bg: RGBColor
    text: RGBColor
    text_secondary: RGBColor
    text_muted: RGBColor
    card_bg: RGBColor
    card_bg_alt: RGBColor
    accent_colors: list = field(default_factory=list)  # 5개 액센트 색상
    font_heading: str = "맑은 고딕"
    font_body: str = "맑은 고딕"

    @property
    def accent_blue(self):
        return self.accent_colors[0]

    @property
    def accent_cyan(self):
        return self.accent_colors[1]

    @property
    def accent_green(self):
        return self.accent_colors[2]

    @property
    def accent_orange(self):
        return self.accent_colors[3]

    @property
    def accent_purple(self):
        return self.accent_colors[4]


# ── 프리셋 ──────────────────────────────────────────

DARK_TECH = PPTTheme(
    name="dark_tech",
    bg=RGBColor(0x0F, 0x17, 0x2A),
    text=RGBColor(0xFF, 0xFF, 0xFF),
    text_secondary=RGBColor(0x94, 0xA3, 0xB8),
    text_muted=RGBColor(0x64, 0x74, 0x8B),
    card_bg=RGBColor(0x1E, 0x29, 0x3B),
    card_bg_alt=RGBColor(0x15, 0x20, 0x33),
    accent_colors=[
        RGBColor(0x3B, 0x82, 0xF6),  # blue
        RGBColor(0x06, 0xB6, 0xD4),  # cyan
        RGBColor(0x10, 0xB9, 0x81),  # green
        RGBColor(0xF5, 0x9E, 0x0B),  # orange
        RGBColor(0x8B, 0x5C, 0xF6),  # purple
    ],
)

LIGHT_CORPORATE = PPTTheme(
    name="light_corporate",
    bg=RGBColor(0xFF, 0xFF, 0xFF),
    text=RGBColor(0x1E, 0x29, 0x3B),
    text_secondary=RGBColor(0x64, 0x74, 0x8B),
    text_muted=RGBColor(0x94, 0xA3, 0xB8),
    card_bg=RGBColor(0xF1, 0xF5, 0xF9),
    card_bg_alt=RGBColor(0xE2, 0xE8, 0xF0),
    accent_colors=[
        RGBColor(0x25, 0x63, 0xEB),  # blue
        RGBColor(0x05, 0x91, 0xB2),  # cyan
        RGBColor(0x0D, 0x9A, 0x6B),  # green
        RGBColor(0xD9, 0x77, 0x06),  # orange
        RGBColor(0x7C, 0x3A, 0xED),  # purple
    ],
)

MINIMAL_GRAY = PPTTheme(
    name="minimal_gray",
    bg=RGBColor(0xFA, 0xFA, 0xFA),
    text=RGBColor(0x18, 0x18, 0x1B),
    text_secondary=RGBColor(0x52, 0x52, 0x5B),
    text_muted=RGBColor(0xA1, 0xA1, 0xAA),
    card_bg=RGBColor(0xF4, 0xF4, 0xF5),
    card_bg_alt=RGBColor(0xE4, 0xE4, 0xE7),
    accent_colors=[
        RGBColor(0x18, 0x18, 0x1B),  # black (primary)
        RGBColor(0x52, 0x52, 0x5B),  # dark gray
        RGBColor(0x16, 0xA3, 0x4A),  # green
        RGBColor(0xEA, 0x58, 0x0C),  # orange
        RGBColor(0x71, 0x71, 0x7A),  # gray
    ],
    font_heading="Arial",
    font_body="Arial",
)

OCEAN_BLUE = PPTTheme(
    name="ocean_blue",
    bg=RGBColor(0x0C, 0x1E, 0x3A),
    text=RGBColor(0xF0, 0xF9, 0xFF),
    text_secondary=RGBColor(0x7D, 0xD3, 0xFC),
    text_muted=RGBColor(0x38, 0xBD, 0xF8),
    card_bg=RGBColor(0x0E, 0x2A, 0x4F),
    card_bg_alt=RGBColor(0x0A, 0x21, 0x40),
    accent_colors=[
        RGBColor(0x38, 0xBD, 0xF8),  # sky blue
        RGBColor(0x2D, 0xD4, 0xBF),  # teal
        RGBColor(0x4A, 0xDE, 0x80),  # emerald
        RGBColor(0xFB, 0xBF, 0x24),  # amber
        RGBColor(0xA7, 0x8B, 0xFA),  # violet
    ],
)

WARM_EARTH = PPTTheme(
    name="warm_earth",
    bg=RGBColor(0x1C, 0x15, 0x10),
    text=RGBColor(0xFE, 0xF3, 0xC7),
    text_secondary=RGBColor(0xD6, 0xD3, 0xD1),
    text_muted=RGBColor(0x87, 0x83, 0x7E),
    card_bg=RGBColor(0x29, 0x21, 0x1A),
    card_bg_alt=RGBColor(0x21, 0x1A, 0x14),
    accent_colors=[
        RGBColor(0xF5, 0x9E, 0x0B),  # amber
        RGBColor(0xEF, 0x44, 0x44),  # red
        RGBColor(0x84, 0xCC, 0x16),  # lime
        RGBColor(0xFB, 0x92, 0x3C),  # orange
        RGBColor(0xA1, 0x6A, 0x07),  # brown gold
    ],
)

SOFT_PASTEL = PPTTheme(
    name="soft_pastel",
    bg=RGBColor(0xFF, 0xFF, 0xFF),
    text=RGBColor(0x33, 0x33, 0x47),
    text_secondary=RGBColor(0x6B, 0x6B, 0x80),
    text_muted=RGBColor(0xA3, 0xA3, 0xB5),
    card_bg=RGBColor(0xF8, 0xF7, 0xFF),
    card_bg_alt=RGBColor(0xF0, 0xED, 0xFF),
    accent_colors=[
        RGBColor(0x81, 0x8C, 0xF8),  # periwinkle
        RGBColor(0x67, 0xE8, 0xF9),  # light cyan
        RGBColor(0x6E, 0xE7, 0xB7),  # mint
        RGBColor(0xFD, 0xBA, 0x74),  # peach
        RGBColor(0xC4, 0xB5, 0xFD),  # lavender
    ],
)


# ── 테마 룩업 ──────────────────────────────────────

THEMES = {
    # 정식 이름
    "dark_tech": DARK_TECH,
    "light_corporate": LIGHT_CORPORATE,
    "minimal_gray": MINIMAL_GRAY,
    "ocean_blue": OCEAN_BLUE,
    "warm_earth": WARM_EARTH,
    "soft_pastel": SOFT_PASTEL,
    # 짧은 별명 (한글/영문)
    "다크": DARK_TECH,
    "dark": DARK_TECH,
    "기업": LIGHT_CORPORATE,
    "corporate": LIGHT_CORPORATE,
    "라이트": LIGHT_CORPORATE,
    "light": LIGHT_CORPORATE,
    "미니멀": MINIMAL_GRAY,
    "minimal": MINIMAL_GRAY,
    "모노": MINIMAL_GRAY,
    "오션": OCEAN_BLUE,
    "ocean": OCEAN_BLUE,
    "바다": OCEAN_BLUE,
    "웜": WARM_EARTH,
    "warm": WARM_EARTH,
    "어스": WARM_EARTH,
    "파스텔": SOFT_PASTEL,
    "pastel": SOFT_PASTEL,
    "소프트": SOFT_PASTEL,
    "soft": SOFT_PASTEL,
}


def get_theme(name: str) -> PPTTheme:
    """이름 또는 별명으로 테마를 찾는다. 없으면 DARK_TECH 반환."""
    return THEMES.get(name.lower().strip(), DARK_TECH)
