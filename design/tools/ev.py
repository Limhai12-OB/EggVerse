"""EggVerse design generator — core helpers.

Every SVG in design/ is generated from design/tokens/eggverse.tokens.json by these scripts, so the
token file stays the single source of truth. The SVGs are plain, editable vector files (open them in
Figma via drag-and-drop, Inkscape or Illustrator). Text uses the bundled OFL fonts in design/fonts.

Run: python3 design/tools/build.py   (see design/README.md)
"""

from __future__ import annotations

import json
import math
import os
import re
from xml.sax.saxutils import escape

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))  # design/
TOKENS_PATH = os.path.join(ROOT, "tokens", "eggverse.tokens.json")

with open(TOKENS_PATH, encoding="utf-8") as fh:
    TOKENS = json.load(fh)


def _lookup(path: str):
    node = TOKENS
    for part in path.split("."):
        node = node[part]
    return node


def tok(path: str):
    """Resolve a token path (following {references}) to its raw value."""
    value = _lookup(path)["$value"] if "$value" in _lookup(path) else _lookup(path)
    while isinstance(value, str) and value.startswith("{") and value.endswith("}"):
        value = _lookup(value[1:-1])["$value"]
    return value


def c(path: str) -> str:
    return tok("color." + path) if not path.startswith(("palette.", "element.", "rarity.")) else tok(path)


# Frequently used colours -------------------------------------------------------------------------
INK = tok("palette.deep.900")
INK_SOFT = tok("palette.deep.800")
MUTED = tok("palette.deep.600")
CREAM = tok("palette.cream.100")
CREAM_50 = tok("palette.cream.50")
CREAM_200 = tok("palette.cream.200")
CREAM_300 = tok("palette.cream.300")
FOREST = tok("palette.forest.500")
FOREST_600 = tok("palette.forest.600")
FOREST_700 = tok("palette.forest.700")
FOREST_100 = tok("palette.forest.100")
MEADOW = tok("palette.meadow.500")
MEADOW_300 = tok("palette.meadow.300")
AMBER = tok("palette.amber.500")
AMBER_300 = tok("palette.amber.300")
AMBER_700 = tok("palette.amber.700")
SKY = tok("palette.sky.500")
SKY_300 = tok("palette.sky.300")
SKY_700 = tok("palette.sky.700")
MYSTIC = tok("palette.mystic.500")
MYSTIC_300 = tok("palette.mystic.300")
MYSTIC_700 = tok("palette.mystic.700")
CORAL = tok("palette.coral.500")
CORAL_300 = tok("palette.coral.300")
CORAL_700 = tok("palette.coral.700")
NEUTRAL_300 = tok("palette.neutral.300")
WHITE = "#FFFFFF"

ELEMENTS = ["Nature", "Fire", "Water", "Ice", "Earth", "Electric", "Air", "Light", "Shadow", "Cosmic"]
RARITIES = ["Common", "Uncommon", "Rare", "Epic", "Legendary"]


def el_fill(element: str) -> str:
    return tok(f"element.{element}.fill")


def el_ink(element: str) -> str:
    return tok(f"element.{element}.ink")


def rar_fill(rarity: str) -> str:
    return tok(f"rarity.{rarity}.fill")


def rar_ink(rarity: str) -> str:
    return tok(f"rarity.{rarity}.ink")


DISPLAY = "Fredoka, 'Fredoka One', 'Arial Rounded MT Bold', sans-serif"
BODY = "Nunito, 'Arial Rounded MT Bold', 'Helvetica Neue', sans-serif"


# SVG document ------------------------------------------------------------------------------------
def font_faces(depth: int = 1) -> str:
    up = "../" * depth
    return (
        "<style>"
        f"@font-face{{font-family:'Fredoka';src:url('{up}fonts/Fredoka-Variable.ttf') format('truetype');font-weight:300 700;}}"
        f"@font-face{{font-family:'Nunito';src:url('{up}fonts/Nunito-Variable.ttf') format('truetype');font-weight:200 1000;}}"
        "text{font-kerning:normal;}"
        "</style>"
    )


def document(width: int, height: int, body: str, title: str, bg: str | None = None, depth: int = 1) -> str:
    background = f'<rect width="{width}" height="{height}" fill="{bg}"/>' if bg else ""
    return (
        f'<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" '
        f'width="{width}" height="{height}" viewBox="0 0 {width} {height}">'
        f"<title>{escape(title)}</title>{font_faces(depth)}{background}{body}</svg>"
    )


def write(rel_path: str, svg: str) -> str:
    path = os.path.join(ROOT, rel_path)
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(svg)
    return path


# Primitives --------------------------------------------------------------------------------------
def attrs(**kw) -> str:
    out = []
    for key, value in kw.items():
        if value is None:
            continue
        key = key.rstrip("_").replace("_", "-")
        out.append(f'{key}="{value}"')
    return " ".join(out)


def rect(x, y, w, h, r=0, fill="none", stroke=None, sw=None, opacity=None, extra="") -> str:
    return f'<rect {attrs(x=x, y=y, width=w, height=h, rx=r, fill=fill, stroke=stroke, stroke_width=sw, opacity=opacity)} {extra}/>'


def circle(cx, cy, r, fill="none", stroke=None, sw=None, opacity=None, extra="") -> str:
    return f'<circle {attrs(cx=cx, cy=cy, r=r, fill=fill, stroke=stroke, stroke_width=sw, opacity=opacity)} {extra}/>'


def ellipse(cx, cy, rx, ry, fill="none", stroke=None, sw=None, opacity=None, extra="") -> str:
    return f'<ellipse {attrs(cx=cx, cy=cy, rx=rx, ry=ry, fill=fill, stroke=stroke, stroke_width=sw, opacity=opacity)} {extra}/>'


def path(d, fill="none", stroke=None, sw=None, opacity=None, extra="") -> str:
    return f'<path {attrs(d=d, fill=fill, stroke=stroke, stroke_width=sw, opacity=opacity)} stroke-linecap="round" stroke-linejoin="round" {extra}/>'


def line(x1, y1, x2, y2, stroke=INK, sw=2, opacity=None, dash=None) -> str:
    return f'<line {attrs(x1=x1, y1=y1, x2=x2, y2=y2, stroke=stroke, stroke_width=sw, opacity=opacity, stroke_dasharray=dash)} stroke-linecap="round"/>'


def group(content: str, transform: str | None = None, opacity=None, extra="") -> str:
    return f"<g {attrs(transform=transform, opacity=opacity)} {extra}>{content}</g>"


def text(x, y, s, size=20, fill=INK, family=BODY, weight=700, anchor="start", opacity=None, stroke=None, sw=None, ls=None, italic=False) -> str:
    style = "font-style:italic;" if italic else ""
    paint = f'stroke="{stroke}" stroke-width="{sw}" paint-order="stroke" stroke-linejoin="round"' if stroke else ""
    return (
        f'<text x="{x}" y="{y}" font-family="{family}" font-size="{size}" font-weight="{weight}" '
        f'fill="{fill}" text-anchor="{anchor}" {attrs(opacity=opacity, letter_spacing=ls)} {paint} style="{style}">{escape(str(s))}</text>'
    )


def display(x, y, s, size=28, fill=INK, **kw) -> str:
    return text(x, y, s, size=size, fill=fill, family=DISPLAY, weight=kw.pop("weight", 600), **kw)


def wrap(s: str, max_chars: int) -> list[str]:
    words, lines, cur = s.split(), [], ""
    for word in words:
        if len(cur) + len(word) + (1 if cur else 0) > max_chars:
            lines.append(cur)
            cur = word
        else:
            cur = f"{cur} {word}" if cur else word
    if cur:
        lines.append(cur)
    return lines


def paragraph(x, y, s, size=18, fill=INK, max_chars=48, lh=1.35, **kw) -> str:
    return "".join(text(x, y + i * size * lh, ln, size=size, fill=fill, **kw) for i, ln in enumerate(wrap(s, max_chars)))


def shadow_rect(x, y, w, h, r, fill, stroke=INK, sw=3, dy=4, shadow_opacity=0.22) -> str:
    return rect(x, y + dy, w, h, r, fill=INK, opacity=shadow_opacity) + rect(x, y, w, h, r, fill=fill, stroke=stroke, sw=sw)


def polygon_points(cx, cy, r, n, rot=-90, inner=None) -> str:
    pts = []
    total = n * 2 if inner else n
    for i in range(total):
        rr = (inner if (inner and i % 2) else r)
        a = math.radians(rot + i * 360 / total)
        pts.append(f"{cx + rr * math.cos(a):.2f},{cy + rr * math.sin(a):.2f}")
    return " ".join(pts)


def polygon(cx, cy, r, n, fill, stroke=None, sw=None, rot=-90, inner=None, extra="") -> str:
    return f'<polygon points="{polygon_points(cx, cy, r, n, rot, inner)}" {attrs(fill=fill, stroke=stroke, stroke_width=sw)} stroke-linejoin="round" {extra}/>'


# Icons (filled, thick outline, two-colour — ART_DIRECTION §7) -----------------------------------
def rarity_shape(rarity: str, cx, cy, r, fill=None, stroke=INK, sw=2.5) -> str:
    shape = tok(f"rarity.{rarity}.shape")
    fill = fill or rar_fill(rarity)
    if shape == "circle":
        return circle(cx, cy, r * 0.9, fill, stroke, sw)
    if shape == "roundedSquare":
        s = r * 1.6
        return rect(cx - s / 2, cy - s / 2, s, s, r * 0.45, fill, stroke, sw)
    if shape == "diamond":
        return polygon(cx, cy, r * 1.05, 4, fill, stroke, sw)
    if shape == "hexagon":
        return polygon(cx, cy, r, 6, fill, stroke, sw, rot=0)
    if shape == "star":
        return polygon(cx, cy, r * 1.1, 5, fill, stroke, sw, inner=r * 0.52)
    raise ValueError(shape)


def element_icon(element: str, cx, cy, s=1.0, fill=None, stroke=INK, sw=2.4) -> str:
    """24-unit icons centred on (cx, cy), scaled by s."""
    f = fill or el_fill(element)
    t = f"translate({cx},{cy}) scale({s})"
    if element == "Nature":
        g = path("M0,11 C-11,4 -9,-9 0,-12 C9,-9 11,4 0,11 Z", f, stroke, sw) + path("M0,9 L0,-7 M0,1 L-4,-3 M0,-3 L4,-6", "none", stroke, sw * 0.8)
    elif element == "Fire":
        g = path("M0,12 C-9,12 -10,3 -6,-3 C-5,1 -2,2 -2,2 C-3,-5 1,-10 4,-12 C3,-6 10,-2 9,5 C8,10 4,12 0,12 Z", f, stroke, sw) + path("M0,10 C-3,10 -4,6 -1,3 C0,6 3,6 2,9 Z", AMBER, None)
    elif element == "Water":
        g = path("M0,-12 C6,-4 9,1 9,5 C9,10 5,12 0,12 C-5,12 -9,10 -9,5 C-9,1 -6,-4 0,-12 Z", f, stroke, sw) + path("M-4,4 C-4,7 -2,8 0,8", "none", WHITE, sw * 0.8)
    elif element == "Ice":
        g = "".join(line(0, 0, 11 * math.cos(math.radians(a)), 11 * math.sin(math.radians(a)), stroke, sw * 1.6) for a in range(0, 360, 60)) + "".join(line(0, 0, 11 * math.cos(math.radians(a)), 11 * math.sin(math.radians(a)), f, sw * 0.7) for a in range(0, 360, 60))
    elif element == "Earth":
        g = path("M-12,10 L-4,-6 L0,0 L4,-9 L12,10 Z", f, stroke, sw)
    elif element == "Electric":
        g = path("M3,-12 L-7,2 L-1,2 L-4,12 L7,-3 L1,-3 Z", f, stroke, sw)
    elif element == "Air":
        g = path("M-11,-3 C-2,-3 8,-4 8,-9 C8,-12 3,-12 3,-9 M-11,3 C0,3 10,2 10,7 C10,11 5,11 5,8", "none", stroke, sw * 1.6) + path("M-11,-3 C-2,-3 8,-4 8,-9 M-11,3 C0,3 10,2 10,7", "none", f, sw * 0.6)
    elif element == "Light":
        g = polygon(0, 0, 12, 8, f, stroke, sw, inner=6) + circle(0, 0, 4, WHITE)
    elif element == "Shadow":
        g = path("M4,-11 C-8,-11 -12,4 -4,10 C2,14 10,10 11,5 C3,8 -4,2 4,-11 Z", f, stroke, sw)
    elif element == "Cosmic":
        g = circle(0, 0, 7, f, stroke, sw) + ellipse(0, 0, 13, 4, "none", stroke, sw, extra='transform="rotate(-20)"')
    else:
        raise ValueError(element)
    return group(g, t)


def coin_icon(cx, cy, r=14) -> str:
    return circle(cx, cy, r, AMBER, INK, 2.5) + circle(cx, cy, r * 0.62, "none", AMBER_700, 2) + path(f"M{cx - r*0.25},{cy - r*0.35} L{cx + r*0.1},{cy - r*0.35}", "none", WHITE, 2.5, 0.8)


def egg_shape_d(cx, cy, w, h) -> str:
    """Egg silhouette: narrower top, fuller bottom (centre at (cx, cy))."""
    t, b = cy - h / 2, cy + h / 2
    return (
        f"M{cx},{t} C{cx + w*0.42},{t} {cx + w*0.5},{cy + h*0.05} {cx + w*0.5},{cy + h*0.14} "
        f"C{cx + w*0.5},{b - h*0.08} {cx + w*0.27},{b} {cx},{b} "
        f"C{cx - w*0.27},{b} {cx - w*0.5},{b - h*0.08} {cx - w*0.5},{cy + h*0.14} "
        f"C{cx - w*0.5},{cy + h*0.05} {cx - w*0.42},{t} {cx},{t} Z"
    )


def egg_icon(cx, cy, s=1.0, fill=CREAM_50, band=MEADOW, stroke=INK) -> str:
    w, h = 22 * s, 28 * s
    zig = " ".join(f"L{cx - w/2 + i * w/6:.1f},{cy + (2 if i % 2 else -2) * s:.1f}" for i in range(7))
    return path(egg_shape_d(cx, cy, w, h), fill, stroke, 2.2) + path(f"M{cx - w/2 + 1},{cy} {zig}", "none", band, 3 * s)


def key_cap(x, y, label, size=30) -> str:
    return rect(x, y + 2, size, size, 8, INK, None) + rect(x, y, size, size, 8, CREAM_50, INK, 2) + text(x + size / 2, y + size * 0.68, label, size=size * 0.55, fill=INK, family=DISPLAY, weight=600, anchor="middle")


def gamepad_glyph(x, y, label, color, size=30) -> str:
    r = size / 2
    return circle(x + r, y + r + 2, r, INK) + circle(x + r, y + r, r, color, INK, 2) + text(x + r, y + r * 1.38, label, size=size * 0.55, fill=INK, family=DISPLAY, weight=600, anchor="middle")


def simple_icon(name: str, cx, cy, s=1.0, color=INK, fill=CREAM_50) -> str:
    t = f"translate({cx},{cy}) scale({s})"
    sw = 2.6
    if name == "gear":
        g = polygon(0, 0, 12, 8, fill, color, sw, inner=9.5) + circle(0, 0, 4, color)
    elif name == "book":
        g = path("M-11,-9 C-6,-11 -2,-10 0,-7 C2,-10 6,-11 11,-9 L11,10 C6,8 2,9 0,11 C-2,9 -6,8 -11,10 Z", fill, color, sw) + line(0, -7, 0, 10, color, sw)
    elif name == "map":
        g = path("M-12,-8 L-4,-11 L4,-8 L12,-11 L12,8 L4,11 L-4,8 L-12,11 Z", fill, color, sw) + line(-4, -11, -4, 8, color, 2) + line(4, -8, 4, 11, color, 2)
    elif name == "paw":
        g = ellipse(0, 4, 7, 6, fill, color, sw) + "".join(circle(px, py, 3, fill, color, 2) for px, py in [(-8, -4), (-3, -9), (3, -9), (8, -4)])
    elif name == "close":
        g = path("M-7,-7 L7,7 M7,-7 L-7,7", "none", color, 3.4)
    elif name == "back":
        g = path("M6,-8 L-3,0 L6,8", "none", color, 3.4)
    elif name == "lock":
        g = path("M-6,-2 L-6,-6 C-6,-12 6,-12 6,-6 L6,-2", "none", color, sw) + rect(-9, -2, 18, 13, 3, fill, color, sw)
    elif name == "check":
        g = path("M-8,0 L-2,6 L9,-6", "none", color, 3.6)
    elif name == "search":
        g = circle(-2, -2, 7, fill, color, sw) + line(3, 3, 9, 9, color, 3.4)
    elif name == "filter":
        g = path("M-10,-8 L10,-8 L3,1 L3,9 L-3,6 L-3,1 Z", fill, color, sw)
    elif name == "sort":
        g = path("M-6,-9 L-6,9 M-10,5 L-6,9 L-2,5 M6,9 L6,-9 M2,-5 L6,-9 L10,-5", "none", color, 2.6)
    elif name == "star":
        g = polygon(0, 0, 11, 5, AMBER, color, 2.2, inner=5.5)
    elif name == "sparkle":
        g = path("M0,-11 C1,-3 3,-1 11,0 C3,1 1,3 0,11 C-1,3 -3,1 -11,0 C-3,-1 -1,-3 0,-11 Z", AMBER, color, 2)
    elif name == "wifi":
        g = path("M-11,-2 C-5,-8 5,-8 11,-2 M-7,2 C-3,-2 3,-2 7,2", "none", color, 2.8) + circle(0, 7, 2.6, color)
    elif name == "warning":
        g = path("M0,-11 L11,9 L-11,9 Z", AMBER, color, 2.4) + line(0, -3, 0, 2, color, 2.8) + circle(0, 6, 1.6, color)
    elif name == "info":
        g = circle(0, 0, 11, SKY_300, color, 2.4) + line(0, -1, 0, 6, color, 2.8) + circle(0, -5, 1.6, color)
    elif name == "plus":
        g = path("M0,-8 L0,8 M-8,0 L8,0", "none", color, 3.4)
    elif name == "hand":
        g = path("M-4,10 L-8,0 C-9,-3 -5,-4 -4,-1 L-3,1 L-3,-9 C-3,-12 1,-12 1,-9 L1,-2 L1,-5 C1,-8 5,-8 5,-5 L5,-1 C5,-4 9,-4 9,-1 L9,5 C9,9 6,11 3,11 Z", fill, color, 2.2)
    elif name == "eye":
        g = path("M-12,0 C-6,-8 6,-8 12,0 C6,8 -6,8 -12,0 Z", fill, color, 2.4) + circle(0, 0, 3.5, color)
    elif name == "heart":
        g = path("M0,9 C-12,1 -10,-9 -4,-9 C-1,-9 0,-6 0,-5 C0,-6 1,-9 4,-9 C10,-9 12,1 0,9 Z", CORAL, color, 2.2)
    elif name == "chest":
        g = rect(-11, -3, 22, 13, 3, "#C98A4B", color, 2.4) + path("M-11,-3 C-11,-11 11,-11 11,-3 Z", "#D99B5A", color, 2.4) + rect(-3, -3, 6, 6, 1.5, AMBER, color, 1.8)
    elif name == "bag":
        g = path("M-10,-2 C-10,-6 10,-6 10,-2 L9,10 L-9,10 Z", fill, color, 2.4) + path("M-5,-5 C-5,-11 5,-11 5,-5", "none", color, 2.4)
    else:
        raise ValueError(name)
    return group(g, t)


# Status chips used on every sheet --------------------------------------------------------------
def status_tag(x, y, status: str) -> str:
    """Labels each design as implemented / redesign / future concept (Prompt 05 §7)."""
    palette = {
        "IMPLEMENTED": (FOREST_100, FOREST_600, "IMPLEMENTED IN ROBLOX"),
        "REDESIGN": (SKY_300, SKY_700, "REDESIGN OF IMPLEMENTED UI"),
        "FUTURE": (MYSTIC_300, MYSTIC_700, "FUTURE CONCEPT · NOT IN GAME"),
        "DIRECTION": (AMBER_300, AMBER_700, "ART DIRECTION · NOT A FINAL ASSET"),
    }
    bg, ink, label = palette[status]
    w = len(label) * 10.5 + 36
    return rect(x, y, w, 34, 17, bg, ink, 2) + circle(x + 18, y + 17, 5, ink) + text(x + 30, y + 23, label, size=15, fill=ink, weight=900, ls=0.8)


def sheet_header(width, title: str, subtitle: str, status: str, code: str) -> str:
    out = rect(0, 0, width, 110, 0, INK)
    out += display(48, 64, title, size=40, fill=CREAM_50)
    out += text(48, 94, subtitle, size=18, fill=MEADOW_300, weight=700)
    out += status_tag(width - 48 - (len({"IMPLEMENTED": "IMPLEMENTED IN ROBLOX", "REDESIGN": "REDESIGN OF IMPLEMENTED UI", "FUTURE": "FUTURE CONCEPT · NOT IN GAME", "DIRECTION": "ART DIRECTION · NOT A FINAL ASSET"}[status]) * 10.5 + 36), 22, status)
    out += text(width - 48, 92, code, size=14, fill=MEADOW_300, anchor="end", weight=800, ls=1)
    return out


def slug(s: str) -> str:
    return re.sub(r"[^a-z0-9]+", "-", s.lower()).strip("-")
