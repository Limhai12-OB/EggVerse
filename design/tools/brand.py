"""Brand identity: three logo concepts, the selected logo family and usage guidelines."""

from __future__ import annotations

from art import _leaf, egg, sproutling, emberpup, puddlet
from ev import (
    AMBER, AMBER_300, AMBER_700, CORAL, CREAM, CREAM_50, CREAM_200, DISPLAY, FOREST, FOREST_600, FOREST_700, INK, MEADOW,
    MEADOW_300, MUTED, MYSTIC, MYSTIC_300, SKY, SKY_300, WHITE, circle, display, document, egg_shape_d, ellipse, group, line,
    paragraph, path, polygon, rect, sheet_header, text, write,
)


def wordmark(x, y, size=96, anchor="middle", egg_fill=CREAM_50, verse_fill=AMBER, outline=INK, shadow=True):
    """'EggVerse' wordmark: Fredoka SemiBold, cream 'Egg' + amber 'Verse', thick ink outline, soft drop.
    Final artwork must be converted to outlines (FIGMA_HANDOFF §5)."""
    sw = size * 0.14
    tspan = f'<tspan fill="{egg_fill}">Egg</tspan><tspan fill="{verse_fill}">Verse</tspan>'
    common = f'x="{x}" font-family="{DISPLAY}" font-weight="600" font-size="{size}" text-anchor="{anchor}" letter-spacing="{size*0.01}"'
    out = ""
    if shadow:
        out += f'<text {common} y="{y + size*0.08}" fill="{outline}" stroke="{outline}" stroke-width="{sw}" stroke-linejoin="round">EggVerse</text>'
    out += f'<text {common} y="{y}" stroke="{outline}" stroke-width="{sw}" stroke-linejoin="round" paint-order="stroke">{tspan}</text>'
    return out


def sparkle(cx, cy, r, fill=AMBER, stroke=INK, sw=2.5):
    return path(f"M{cx},{cy - r} C{cx + r*0.12},{cy - r*0.2} {cx + r*0.2},{cy - r*0.12} {cx + r},{cy} C{cx + r*0.2},{cy + r*0.12} {cx + r*0.12},{cy + r*0.2} {cx},{cy + r} C{cx - r*0.12},{cy + r*0.2} {cx - r*0.2},{cy + r*0.12} {cx - r},{cy} C{cx - r*0.2},{cy - r*0.12} {cx - r*0.12},{cy - r*0.2} {cx},{cy - r} Z", fill, stroke, sw)


def emblem_orbit(cx, cy, r=120, mono=None):
    """Concept B (selected): 'Hatch Orbit' — a hatching egg circled by a discovery orbit."""
    k = r / 120
    ink = mono or INK
    shell = mono and (CREAM_50 if mono == INK else INK) or "#FFF1D6"
    band = mono or "#5DBB4F"
    ring = mono or AMBER
    out = ""
    if not mono:
        out += circle(cx, cy, r * 1.02, FOREST_700) + circle(cx, cy, r * 0.94, "none", MEADOW, 3 * k, opacity=0.6)
        out += circle(cx, cy - r * 0.05, r * 0.6, AMBER_300, opacity=0.35)
    # back half of the orbit
    out += path(f"M{cx - r*0.95},{cy + r*0.12} C{cx - r*0.95},{cy - r*0.34} {cx + r*0.95},{cy - r*0.44} {cx + r*0.95},{cy - r*0.02}", "none", ink, 16 * k)
    out += path(f"M{cx - r*0.95},{cy + r*0.12} C{cx - r*0.95},{cy - r*0.34} {cx + r*0.95},{cy - r*0.44} {cx + r*0.95},{cy - r*0.02}", "none", ring, 8 * k)
    w, h = r * 0.9, r * 1.16
    ey = cy + r * 0.04
    d = egg_shape_d(cx, ey, w, h)
    out += path(d, shell, ink, 7 * k)
    zz = " ".join(f"L{cx - w/2 + i*w/8:.1f},{ey + (r*0.07 if i % 2 else -r*0.07):.1f}" for i in range(9))
    out += f'<clipPath id="eo{int(cx)}{int(cy)}{int(r)}"><path d="{d}"/></clipPath>'
    inner = path(f"M{cx - w/2},{ey} {zz} L{cx + w/2},{ey + h} L{cx - w/2},{ey + h} Z", (mono and shell) or "#FFD9B8")
    inner += path(f"M{cx - w/2},{ey} {zz}", "none", band, 13 * k)
    if not mono:
        inner += ellipse(cx - w * 0.2, ey - h * 0.22, w * 0.12, h * 0.16, WHITE, opacity=0.6)
    out += f'<g clip-path="url(#eo{int(cx)}{int(cy)}{int(r)})">{inner}</g>' + path(d, "none", ink, 7 * k)
    top = ey - h / 2
    out += path(f"M{cx},{top + 4*k} L{cx},{top - 18*k}", "none", mono or FOREST_700, 7 * k)
    out += _leaf(cx - 2 * k, top - 16 * k, k * 1.25, -58, 30, 16, fill=mono or FOREST, vein=(mono and shell) or MEADOW_300)
    out += _leaf(cx + 2 * k, top - 16 * k, k * 1.25, 58, 32, 17, fill=mono or FOREST, vein=(mono and shell) or MEADOW_300)
    # front half of the orbit
    out += path(f"M{cx + r*0.95},{cy - r*0.02} C{cx + r*0.95},{cy + r*0.42} {cx - r*0.95},{cy + r*0.56} {cx - r*0.95},{cy + r*0.12}", "none", ink, 16 * k)
    out += path(f"M{cx + r*0.95},{cy - r*0.02} C{cx + r*0.95},{cy + r*0.42} {cx - r*0.95},{cy + r*0.56} {cx - r*0.95},{cy + r*0.12}", "none", ring, 8 * k)
    out += sparkle(cx + r * 0.72, cy + r * 0.3, 22 * k, mono and shell or CREAM_50, ink, 3.5 * k)
    out += circle(cx - r * 0.62, cy - r * 0.18, 7 * k, mono and shell or SKY, ink, 2.5 * k) + circle(cx + r * 0.5, cy - r * 0.3, 5 * k, mono and shell or CORAL, ink, 2 * k)
    return out


def emblem_world_egg(cx, cy, r=120):
    """Concept A: 'World Egg' — an egg-shaped window onto a tiny valley."""
    k = r / 120
    w, h = r * 1.3, r * 1.7
    d = egg_shape_d(cx, cy, w, h)
    clip = f'<clipPath id="we{int(cx)}"><path d="{d}"/></clipPath>'
    inner = rect(cx - w, cy - h, w * 2, h * 2, 0, SKY_300)
    inner += circle(cx + w * 0.18, cy - h * 0.12, r * 0.18, AMBER, INK, 3 * k)
    inner += path(f"M{cx - w},{cy + h*0.12} C{cx - w*0.4},{cy - h*0.08} {cx},{cy + h*0.1} {cx + w},{cy - h*0.02} L{cx + w},{cy + h} L{cx - w},{cy + h} Z", MEADOW, INK, 3 * k)
    inner += path(f"M{cx - w},{cy + h*0.3} C{cx - w*0.2},{cy + h*0.14} {cx + w*0.2},{cy + h*0.32} {cx + w},{cy + h*0.2} L{cx + w},{cy + h} L{cx - w},{cy + h} Z", FOREST, INK, 3 * k)
    inner += path(f"M{cx - w*0.05},{cy + h*0.5} C{cx},{cy + h*0.36} {cx + w*0.12},{cy + h*0.3} {cx + w*0.08},{cy + h*0.2}", "none", "#F2DDB0", 10 * k)
    inner += egg("EGG-MEADOW", cx - w * 0.2, cy + h * 0.24, r * 0.3, show_sprout=False)
    out = clip + path(d, CREAM_50) + f'<g clip-path="url(#we{int(cx)})">{inner}</g>' + path(d, "none", INK, 8 * k)
    out += path(d, "none", AMBER, 3 * k, extra=f'transform="translate(0 0)" stroke-dasharray="{8*k} {10*k}" opacity="0.0"')
    top = cy - h / 2
    out += _leaf(cx - 2 * k, top + 4 * k, k * 1.3, -58, 30, 16) + _leaf(cx + 2 * k, top + 4 * k, k * 1.3, 58, 32, 17)
    return out


def wordmark_shell(x, y, size=110):
    """Concept C: shell wordmark — the 'V' becomes a cracked half-shell holding a spark."""
    sw = size * 0.14
    out = f'<text x="{x}" y="{y + size*0.08}" font-family="{DISPLAY}" font-weight="600" font-size="{size}" fill="{INK}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round">Egg</text>'
    out += f'<text x="{x}" y="{y}" font-family="{DISPLAY}" font-weight="600" font-size="{size}" fill="{CREAM_50}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round" paint-order="stroke">Egg</text>'
    vx = x + size * 1.78
    cup = f"M{vx},{y - size*0.62} L{vx + size*0.12},{y - size*0.74} L{vx + size*0.24},{y - size*0.6} L{vx + size*0.36},{y - size*0.76} L{vx + size*0.48},{y - size*0.6} L{vx + size*0.6},{y - size*0.74} L{vx + size*0.72},{y - size*0.62} C{vx + size*0.72},{y - size*0.1} {vx + size*0.5},{y + size*0.04} {vx + size*0.36},{y + size*0.04} C{vx + size*0.22},{y + size*0.04} {vx},{y - size*0.1} {vx},{y - size*0.62} Z"
    out += path(cup, INK, INK, sw, extra=f'transform="translate(0 {size*0.08})"') + path(cup, "#FFF1D6", INK, sw * 0.6)
    out += sparkle(vx + size * 0.36, y - size * 0.86, size * 0.2, AMBER, INK, size * 0.035)
    ex = vx + size * 0.8
    out += f'<text x="{ex}" y="{y + size*0.08}" font-family="{DISPLAY}" font-weight="600" font-size="{size}" fill="{INK}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round">erse</text>'
    out += f'<text x="{ex}" y="{y}" font-family="{DISPLAY}" font-weight="600" font-size="{size}" fill="{AMBER}" stroke="{INK}" stroke-width="{sw}" stroke-linejoin="round" paint-order="stroke">erse</text>'
    return out


def concept_sheet(letter, name, rationale, pros, cons, art, selected=False):
    W, H = 1600, 900
    b = sheet_header(W, f"Logo concept {letter} — {name}", "EggVerse brand exploration · Prompt 05", "DIRECTION", f"BRAND/LOGO-{letter}")
    b += rect(48, 150, 900, 700, 24, CREAM_50, INK, 3) + art
    if selected:
        b += rect(980, 150, 300, 48, 24, FOREST_600) + text(1130, 182, "SELECTED DIRECTION", size=20, fill=WHITE, weight=900, anchor="middle")
    yy = 250 if selected else 190
    b += display(980, yy, "Idea", size=28)
    b += paragraph(980, yy + 36, rationale, size=19, max_chars=50)
    b += display(980, yy + 230, "Strengths", size=24, fill=FOREST_700)
    for i, p in enumerate(pros):
        b += text(1000, yy + 268 + i * 30, "• " + p, size=18)
    b += display(980, yy + 400, "Risks", size=24, fill="#B8463A")
    for i, p in enumerate(cons):
        b += text(1000, yy + 438 + i * 30, "• " + p, size=18)
    return document(W, H, b, f"EggVerse logo concept {letter}", bg=CREAM)


def build():
    files = []
    # Concepts ----------------------------------------------------------------------------------
    a_art = emblem_world_egg(500, 430, 150) + wordmark(500, 790, 84)
    files.append(write("brand/logo-concept-a-world-egg.svg", concept_sheet(
        "A", "World Egg",
        "An egg-shaped window onto a tiny valley: every egg holds a world to discover. Storybook, calm, very readable for children.",
        ["Tells 'eggs + exploration' instantly", "Warm landscape matches Green Valley", "Strong egg silhouette"],
        ["Detailed interior blurs below 64 px", "Landscape ties the brand to one world", "Less sense of 'magic'"], a_art)))
    b_art = emblem_orbit(500, 400, 190) + wordmark(500, 790, 84)
    files.append(write("brand/logo-concept-b-hatch-orbit.svg", concept_sheet(
        "B", "Hatch Orbit",
        "A hatching Meadow Egg with a sprout, circled by a golden discovery orbit and a spark. Egg = collecting; orbit = the 'Verse' of worlds; spark = magic and adventure.",
        ["Reads at 32 px (egg + ring)", "Scales to future worlds (orbit)", "Uses the in-game Meadow Egg band"],
        ["Ring must stay amber, not rarity gold", "Needs outlined final art", "Busy if the spark is enlarged"], b_art, selected=True)))
    c_art = wordmark_shell(110, 470, 150) + text(500, 640, "Wordmark-only system; the icon would be the shell 'V' alone.", size=20, fill=MUTED, anchor="middle")
    files.append(write("brand/logo-concept-c-shell-wordmark.svg", concept_sheet(
        "C", "Shell Wordmark",
        "A typographic logo: the 'V' of Verse is a cracked half-shell catching a spark. Playful and compact for horizontal placements.",
        ["Distinctive in a title bar", "One-colour friendly", "No separate emblem to maintain"],
        ["Weak square app icon", "'V' shell reads as a cup at small size", "Less character for children"], c_art)))

    # Selected family -----------------------------------------------------------------------------
    files.append(write("brand/logo-primary.svg", document(1000, 1000, emblem_orbit(500, 400, 230) + wordmark(500, 860, 130), "EggVerse primary logo")))
    files.append(write("brand/logo-secondary.svg", document(1400, 400, emblem_orbit(200, 200, 150) + wordmark(390, 250, 140, anchor="start"), "EggVerse secondary logo (horizontal)")))
    icon = '<clipPath id="iconclip"><rect width="512" height="512" rx="112"/></clipPath><g clip-path="url(#iconclip)">' + rect(0, 0, 512, 512, 112, "url(#iconbg)") + (
        '<defs><linearGradient id="iconbg" x1="0" y1="0" x2="0" y2="1">'
        f'<stop offset="0" stop-color="{SKY}"/><stop offset="0.62" stop-color="{SKY_300}"/><stop offset="0.63" stop-color="{MEADOW}"/><stop offset="1" stop-color="{FOREST}"/></linearGradient></defs>'
    )
    icon += path("M0,330 C120,290 220,350 512,300 L512,512 L0,512 Z", FOREST, opacity=0.6) + "</g>"
    icon += emblem_orbit(256, 262, 200) + rect(6, 6, 500, 500, 108, "none", INK, 12)
    files.append(write("brand/logo-icon.svg", document(512, 512, icon, "EggVerse game icon")))
    files.append(write("brand/wordmark.svg", document(1100, 260, wordmark(550, 180, 160), "EggVerse wordmark")))
    mono = rect(0, 0, 700, 600, 0, CREAM) + emblem_orbit(180, 230, 130, mono=INK) + rect(350, 0, 350, 600, 0, INK) + emblem_orbit(525, 230, 130, mono=CREAM_50)
    mono += wordmark(180, 520, 56, egg_fill=INK, verse_fill=INK, outline=CREAM, shadow=False) + wordmark(525, 520, 56, egg_fill=CREAM_50, verse_fill=CREAM_50, outline=INK, shadow=False)
    files.append(write("brand/logo-mono.svg", document(700, 600, mono, "EggVerse one-colour logos")))

    # Usage guidelines sheet --------------------------------------------------------------------
    W, H = 1920, 1400
    b = sheet_header(W, "Brand identity — Hatch Orbit", "Logo family, clear space, minimum sizes, backgrounds and misuse", "DIRECTION", "01 · BRAND IDENTITY")
    b += rect(48, 140, 620, 620, 28, CREAM_50, INK, 3) + emblem_orbit(358, 380, 170) + wordmark(358, 700, 70)
    b += display(64, 800, "Primary (stacked)", size=22)
    b += rect(700, 140, 760, 300, 28, CREAM_50, INK, 3) + emblem_orbit(830, 290, 110) + wordmark(960, 320, 92, anchor="start")
    b += display(716, 470, "Secondary (horizontal)", size=22)
    b += rect(1490, 140, 380, 300, 28, CREAM_50, INK, 3) + group(document(512, 512, icon, "icon").replace('<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="512" height="512" viewBox="0 0 512 512">', "").replace("</svg>", ""), "translate(1560 170) scale(0.47)")
    b += display(1506, 470, "Game icon (512 × 512)", size=22)
    # clear space
    b += rect(700, 500, 570, 260, 28, CREAM_50, INK, 3)
    b += rect(780, 540, 180, 180, 0, "none", CORAL, 2, extra='stroke-dasharray="8 6"') + emblem_orbit(870, 630, 60)
    b += rect(805, 565, 130, 130, 0, "none", INK, 1, extra='stroke-dasharray="3 5"')
    b += text(990, 580, "Clear space = ¼ of emblem", size=18) + text(990, 606, "width on every side.", size=18)
    b += text(990, 650, "Minimum sizes:", size=18, weight=900) + text(990, 676, "emblem 32 px · wordmark 120 px", size=16) + text(990, 702, "stacked logo 96 px wide", size=17)
    # backgrounds
    b += rect(1290, 500, 580, 260, 28, CREAM_50, INK, 3)
    for i, (bg, mono_) in enumerate([(CREAM, None), (INK, None), (SKY_300, None), (FOREST, None)]):
        x = 1310 + i * 140
        b += rect(x, 520, 120, 150, 16, bg, INK, 2) + emblem_orbit(x + 60, 595, 48)
    b += text(1310, 704, "Approved backgrounds: cream, deep forest,", size=17) + text(1310, 728, "sky and forest. Always keep the ink outline.", size=17)
    # misuse
    b += display(48, 880, "Don't", size=30, fill="#B8463A")
    donts = [
        ("Stretch or squash", f'<g transform="translate(150 1060) scale(1.5 0.8)">{emblem_orbit(0, 0, 60)}</g>'),
        ("Recolour to rarity tiers", emblem_orbit(450, 1060, 60).replace(AMBER, "#9B51E0").replace("#5DBB4F", "#2F80ED")),
        ("Remove the outline", emblem_orbit(750, 1060, 60).replace(f'stroke="{INK}"', 'stroke="none"')),
        ("Rotate", f'<g transform="rotate(28 1050 1060)">{emblem_orbit(1050, 1060, 60)}</g>'),
        ("Add neon glow", circle(1350, 1060, 90, "#7CFF4F", opacity=0.55) + circle(1350, 1060, 72, "#B6FF5F", opacity=0.6) + emblem_orbit(1350, 1060, 60)),
        ("Busy photo backgrounds", rect(1570, 970, 200, 180, 12, "url(#busy)") + '<defs><pattern id="busy" width="24" height="24" patternUnits="userSpaceOnUse"><rect width="12" height="12" fill="#F28C68"/><rect x="12" y="12" width="12" height="12" fill="#79C9EE"/><rect x="12" width="12" height="12" fill="#A8D879"/></pattern></defs>' + emblem_orbit(1670, 1060, 60)),
    ]
    for i, (label, art) in enumerate(donts):
        x = 60 + i * 300
        b += rect(x, 920, 280, 280, 20, CREAM_50, "#B8463A", 3) + art
        b += path(f"M{x + 230},{940} L{x + 262},{972} M{x + 262},{940} L{x + 230},{972}", "none", "#B8463A", 6)
        b += text(x + 140, 1236, label, size=18, anchor="middle", weight=800)
    b += display(48, 1300, "Character of the brand", size=24)
    b += text(48, 1336, "Warm wonder · storybook premium · collect, discover, adventure. Never neon, never pushy, never a copy of an existing franchise.", size=19, fill=MUTED)
    files.append(write("brand/brand-guidelines-sheet.svg", document(W, H, b, "EggVerse brand guidelines", bg=CREAM)))
    return files
