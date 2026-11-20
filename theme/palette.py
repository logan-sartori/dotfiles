"""mono — pure-neutral gray palette and ANSI slot mapping.

Colours are authored as CIELAB L* stops and converted to sRGB, so the ladder
keeps even perceptual steps. Every emitted colour is neutral: R == G == B.

The ANSI slots intentionally alias: there are 16 slots but only ~11 authored
tones, so some bright/dim variants resolve to the same gray as a normal slot.
That is the design, not a mistake.
"""

from __future__ import annotations

from dataclasses import dataclass
from functools import lru_cache

NAME = "mono"

# Authored ladder, ordered darkest -> lightest.
LADDER: list[tuple[str, float]] = [
    ("void", 6.0),    # terminal background
    ("ink", 16.0),    # ANSI black / panels
    ("faint", 30.0),  # barely-there borders
    ("dim", 42.0),    # comments, ANSI bright.black
    ("low", 50.0),    # ANSI blue / punctuation
    ("low+", 57.0),   # ANSI cyan / types
    ("mid", 64.0),    # ANSI magenta / keywords
    ("mid+", 70.0),   # ANSI green / strings
    ("high", 78.0),   # ANSI red / errors
    ("high+", 84.0),  # ANSI yellow / warnings
    ("fg", 90.0),     # body text
    ("peak", 97.0),   # emphasis
]

# ANSI normal slots -> ladder tier, ordered by terminal convention.
NORMAL_SLOTS: dict[str, str] = {
    "black": "ink",
    "red": "high",
    "green": "mid+",
    "yellow": "high+",
    "blue": "low",
    "magenta": "mid",
    "cyan": "low+",
    "white": "fg",
}

BRIGHT_OFFSET = 8.0
DIM_OFFSET = -14.0
BRIGHT_BLACK_TIER = "dim"  # comments must stay below every normal colour
DIM_BLACK_L = 10.0

L_BY_NAME: dict[str, float] = dict(LADDER)
VOID_L = L_BY_NAME["void"]
INK_L = L_BY_NAME["ink"]
PEAK_L = L_BY_NAME["peak"]

# Minimum contrast against the background for slots used as body text.
MIN_NORMAL_CONTRAST = 4.0
MIN_FG_CONTRAST = 12.0
MIN_DIM_CONTRAST = 2.5


# --------------------------------------------------------------------------
# Colour math: CIELAB L* -> Y -> sRGB, and back for contrast checks.
# --------------------------------------------------------------------------

def lstar_to_y(lstar: float) -> float:
    if lstar > 8.0:
        return ((lstar + 16.0) / 116.0) ** 3
    return lstar / 903.3


def y_to_lstar(y: float) -> float:
    if y > 0.008856:
        return 116.0 * y ** (1.0 / 3.0) - 16.0
    return 903.3 * y


def y_to_srgb(y: float) -> float:
    if y <= 0.0031308:
        return 12.92 * y
    return 1.055 * y ** (1.0 / 2.4) - 0.055


def channel_to_linear(c: float) -> float:
    """c is 0..1."""
    if c <= 0.04045:
        return c / 12.92
    return ((c + 0.055) / 1.055) ** 2.4


@lru_cache(maxsize=None)
def hex_at(lstar: float) -> str:
    """Neutral gray for a CIELAB L* value."""
    lstar = max(0.0, min(100.0, lstar))
    value = round(max(0.0, min(1.0, y_to_srgb(lstar_to_y(lstar)))) * 255)
    return f"#{value:02x}{value:02x}{value:02x}"


def tone(name: str) -> str:
    return hex_at(L_BY_NAME[name])


def hex_to_rgb(hex_color: str) -> tuple[int, int, int]:
    h = hex_color.lstrip("#")
    return int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16)


def luminance_rgb(r: int, g: int, b: int) -> float:
    return (
        0.2126 * channel_to_linear(r / 255)
        + 0.7152 * channel_to_linear(g / 255)
        + 0.0722 * channel_to_linear(b / 255)
    )


def luminance(hex_color: str) -> float:
    return luminance_rgb(*hex_to_rgb(hex_color))


def contrast(a: str, b: str) -> float:
    ya, yb = luminance(a), luminance(b)
    hi, lo = max(ya, yb), min(ya, yb)
    return (hi + 0.05) / (lo + 0.05)


# --------------------------------------------------------------------------
# Slots
# --------------------------------------------------------------------------

def normal_l() -> dict[str, float]:
    return {slot: L_BY_NAME[tier] for slot, tier in NORMAL_SLOTS.items()}


def bright_l() -> dict[str, float]:
    out = {}
    for slot, tier in NORMAL_SLOTS.items():
        if slot == "black":
            out[slot] = L_BY_NAME[BRIGHT_BLACK_TIER]
        else:
            out[slot] = min(PEAK_L, L_BY_NAME[tier] + BRIGHT_OFFSET)
    return out


def dim_l() -> dict[str, float]:
    out = {}
    for slot, tier in NORMAL_SLOTS.items():
        if slot == "black":
            out[slot] = DIM_BLACK_L
        else:
            out[slot] = max(0.0, L_BY_NAME[tier] + DIM_OFFSET)
    return out


def slots() -> dict[str, dict[str, str]]:
    return {
        board: {slot: hex_at(l) for slot, l in levels.items()}
        for board, levels in (
            ("normal", normal_l()),
            ("bright", bright_l()),
            ("dim", dim_l()),
        )
    }


def tokens() -> dict[str, str]:
    """Semantic tokens shared by every emitter."""
    return {
        "bg": tone("void"),
        "panel": tone("ink"),
        "faint": tone("faint"),
        "dim": tone("dim"),
        "muted": tone("mid"),
        "text": tone("fg"),
        "emphasis": tone("peak"),
        "border.focus": tone("high"),
        "selection.bg": tone("high+"),
        "selection.fg": tone("void"),
        "match": tone("peak"),
        "comment": tone("dim"),
        "string": tone("mid+"),
        "keyword": tone("mid"),
        "type": tone("low+"),
        "function": tone("high"),
        "constant": tone("high+"),
        "punctuation": tone("low"),
    }


@dataclass(frozen=True)
class SlotRow:
    band: str
    slot: str
    color: str
    lstar: float
    contrast: float


def slot_rows() -> list[SlotRow]:
    rows = []
    for band, levels in (("normal", normal_l()), ("bright", bright_l()), ("dim", dim_l())):
        for slot in NORMAL_SLOTS:
            color = hex_at(levels[slot])
            rows.append(
                SlotRow(
                    band=band,
                    slot=slot,
                    color=color,
                    lstar=levels[slot],
                    contrast=contrast(color, tone("void")),
                )
            )
    return rows


def duplicates(bands: tuple[str, ...] = ("normal", "bright")) -> dict[str, list[str]]:
    groups: dict[str, list[str]] = {}
    all_slots = slots()
    for band in bands:
        for slot, color in all_slots[band].items():
            groups.setdefault(color, []).append(f"{band}.{slot}")
    return {color: names for color, names in groups.items() if len(names) > 1}


# --------------------------------------------------------------------------
# Validation
# --------------------------------------------------------------------------

def validate() -> list[str]:
    errors: list[str] = []

    ladder = [l for _, l in LADDER]
    if any(b <= a for a, b in zip(ladder, ladder[1:])):
        errors.append("ladder L* values must be strictly increasing")

    for band, colors in slots().items():
        for slot, color in colors.items():
            r, g, b = hex_to_rgb(color)
            if not (r == g == b):
                errors.append(f"{band}.{slot} is not neutral: {color}")

    # The one invariant that actually matters: comments stay dimmer than code.
    # normal.black is a background slot, so only text slots are compared.
    bblack = bright_l()["black"]
    darkest_text = min(
        level for slot, level in normal_l().items() if slot != "black"
    )
    if bblack >= darkest_text:
        errors.append(
            f"bright.black L*{bblack:g} must stay below every normal text slot "
            f"(darkest is L*{darkest_text:g})"
        )

    # Body-text slots must be readable on the background.
    bg = tone("void")
    for slot, color in slots()["normal"].items():
        if slot == "black":
            continue  # used for cell backgrounds, not text
        if contrast(color, bg) < MIN_NORMAL_CONTRAST:
            errors.append(
                f"normal.{slot} {color} is only "
                f"{contrast(color, bg):.1f}:1 against the background"
            )

    if contrast(tone("fg"), bg) < MIN_FG_CONTRAST:
        errors.append(f"foreground {tone('fg')} has insufficient contrast")

    if contrast(tone(BRIGHT_BLACK_TIER), bg) < MIN_DIM_CONTRAST:
        errors.append(
            f"bright.black {tone(BRIGHT_BLACK_TIER)} is too dark for comments"
        )

    return errors
