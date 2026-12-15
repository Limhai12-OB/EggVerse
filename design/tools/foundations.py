"""02 — Design foundations: colour, typography, iconography and shape language."""

from __future__ import annotations

from art import _leaf, bramble_knot, egg, emberpup, puddlet, rock, sproutling
from ev import (
    AMBER, CREAM, CREAM_50, DISPLAY, ELEMENTS, FOREST_600, INK, MUTED, RARITIES, TOKENS, circle, display, document,
    el_fill, el_ink, element_icon, paragraph, path, rar_fill, rar_ink, rarity_shape, rect, sheet_header, simple_icon, text, tok, write,
)


def luminance(h):
    h = h.lstrip("#")
    r, g, b = (int(h[i:i + 2], 16) / 255 for i in (0, 2, 4))
    f = lambda c: c / 12.92 if c <= 0.03928 else ((c + 0.055) / 1.055) ** 2.4  # noqa: E731
    return 0.2126 * f(r) + 0.7152 * f(g) + 0.0722 * f(b)


def contrast(a, b):
    x, y = sorted([luminance(a), luminance(b)], reverse=True)
    return (x + 0.05) / (y + 0.05)


def swatch(x, y, hexv, name, sub="", w=200, h=120):
    on = INK if luminance(hexv) > 0.35 else CREAM_50
    out = rect(x, y, w, h, 16, hexv, INK, 2.5)
    out += text(x + 14, y + 30, name, size=17, fill=on, weight=900) + text(x + 14, y + h - 16, hexv.upper(), size=15, fill=on, weight=800)
    if sub:
        out += text(x + 14, y + 54, sub, size=13, fill=on, weight=800)
    return out


def palette_sheet():
    W, H = 1920, 1620
    b = sheet_header(W, "Colour system", "Primitive palette → semantic tokens · contrast-checked (WCAG 2.1 AA)", "DIRECTION", "02 · FOUNDATIONS / COLOUR")
    b += display(48, 170, "Brand palette (refined from the provisional palette)", size=26)
    pal = TOKENS["palette"]
    y = 200
    families = ["forest", "meadow", "amber", "cream", "sky", "mystic", "deep", "coral"]
    for i, fam in enumerate(families):
        x = 48 + (i % 4) * 462
        yy = y + (i // 4) * 170
        steps = [k for k in pal[fam].keys()]
        sw = 440 / len(steps)
        for j, step in enumerate(steps):
            v = pal[fam][step]["$value"]
            on = INK if luminance(v) > 0.35 else CREAM_50
            b += rect(x + j * sw, yy, sw - 6, 120, 14, v, INK, 2)
            b += text(x + j * sw + 10, yy + 26, f"{fam}.{step}", size=14, fill=on, weight=900) + text(x + j * sw + 10, yy + 108, v, size=13, fill=on, weight=800)
            desc = pal[fam][step].get("$description")
            if desc and sw >= 140:
                b += text(x + j * sw + 10, yy + 48, desc.split(" (")[0].split(":")[0][:18], size=12, fill=on, weight=800)
    y = 560
    b += display(48, y, "Semantic tokens", size=26)
    sem = [
        ("text.primary", "color.text.primary"), ("text.muted", "color.text.muted"), ("surface.panel", "color.surface.panel"), ("surface.raised", "color.surface.raised"),
        ("surface.sunken", "color.surface.sunken"), ("surface.hud", "color.surface.hud"), ("border.default", "color.border.default"), ("border.focus", "color.border.focus"),
        ("action.primary", "color.action.primary.bg"), ("action.secondary", "color.action.secondary.bg"), ("action.reward", "color.action.reward.bg"), ("action.disabled", "color.action.disabled.bg"),
        ("status.success", "color.status.success"), ("status.warning", "color.status.warning"), ("status.error", "color.status.error"), ("status.info", "color.status.info"),
        ("currency.coin", "color.currency.coin"), ("progress.xp", "color.progress.xp"), ("progress.discovery", "color.progress.discovery"), ("progress.track", "color.progress.track"),
    ]
    for i, (name, p) in enumerate(sem):
        b += swatch(48 + (i % 10) * 184, y + 24 + (i // 10) * 140, tok(p), name, w=170, h=120)
    y = 900
    b += display(48, y, "Elements — fill (decor) + ink (text on cream) + icon", size=26)
    for i, e in enumerate(ELEMENTS):
        x = 48 + (i % 10) * 184
        b += rect(x, y + 24, 170, 150, 16, tok("palette.cream.50"), INK, 2.5) + circle(x + 44, y + 80, 30, el_fill(e), INK, 2.5) + element_icon(e, x + 44, y + 80, 1.15, "#FFFFFF" if e not in ("Ice", "Air", "Light", "Electric") else None)
        b += text(x + 88, y + 74, e, size=17, fill=el_ink(e), weight=900) + text(x + 88, y + 96, el_fill(e), size=12, fill=MUTED, weight=800)
        b += text(x + 14, y + 156, "ink " + el_ink(e) + f"  {contrast(el_ink(e), CREAM):.1f}:1", size=12, fill=el_ink(e), weight=900)
    b += text(48, y + 200, "Fire, Water and Nature are in the slice; the other seven are documented for future worlds (ART_DIRECTION §5.2).", size=15, fill=MUTED, weight=800)
    y = 1140
    b += display(48, y, "Rarity — never colour alone: colour + frame shape + label", size=26)
    for i, r in enumerate(RARITIES):
        x = 48 + i * 300
        b += rect(x, y + 24, 280, 150, 18, tok("palette.cream.50"), rar_ink(r), 3)
        b += rarity_shape(r, x + 56, y + 98, 30)
        b += text(x + 104, y + 92, r, size=22, fill=rar_ink(r), family=DISPLAY, weight=600) + text(x + 104, y + 118, f"{tok(f'rarity.{r}.shape')} · tier {tok(f'rarity.{r}.tier')}", size=14, fill=MUTED, weight=800)
        b += text(x + 104, y + 142, f"ink {rar_ink(r)} {contrast(rar_ink(r), CREAM):.1f}:1", size=12, fill=rar_ink(r), weight=900)
    b += text(1560, y + 70, "Mythical and Secret are", size=15, fill=MUTED, weight=800) + text(1560, y + 92, "future tiers (no tokens yet).", size=15, fill=MUTED, weight=800)
    y = 1360
    b += display(48, y, "Key contrast pairs (computed)", size=26)
    pairs = [
        ("Ink on cream", INK, CREAM), ("Muted on cream", tok("color.text.muted"), CREAM), ("White on primary", "#FFFFFF", tok("color.action.primary.bg")),
        ("Ink on reward", INK, AMBER), ("Cream on HUD", CREAM_50, tok("color.surface.hud")), ("Error ink on cream", tok("color.status.error"), CREAM),
        ("Coin ink on cream", tok("color.currency.coinInk"), CREAM), ("Forest 500 + white", "#FFFFFF", tok("palette.forest.500")),
    ]
    for i, (label, fg, bg) in enumerate(pairs):
        x = 48 + (i % 4) * 462
        yy = y + 24 + (i // 4) * 92
        ratio = contrast(fg, bg)
        ok = "AA" if ratio >= 4.5 else ("AA large" if ratio >= 3 else "FAIL")
        b += rect(x, yy, 440, 76, 14, bg, INK, 2) + text(x + 18, yy + 46, label, size=19, fill=fg, weight=900)
        b += rect(x + 300, yy + 20, 124, 36, 18, CREAM_50, INK, 2) + text(x + 362, yy + 44, f"{ratio:.1f} {ok}", size=15, fill=INK if ok != "FAIL" else "#B8463A", weight=900, anchor="middle")
    return document(W, H, b, "EggVerse colour system", bg=CREAM)


def typography_sheet():
    W, H = 1920, 1180
    b = sheet_header(W, "Typography", "Fredoka (display) + Nunito (body, numbers) — both SIL OFL 1.1, both built into Roblox", "DIRECTION", "02 · FOUNDATIONS / TYPE")
    styles = TOKENS["typography"]["style"]
    samples = {
        "display": "Welcome to Green Valley", "heading": "My Creatures", "title": "Meadow Egg", "button": "Hatch a Meadow Egg",
        "bodyLarge": "Sproutling is now following you!", "body": "Grows a vine ladder or pulls apart a Bramble Knot.", "caption": "Lv 4 · Nature · Common", "number": "1,250",
    }
    y = 190
    for name, spec in styles.items():
        v = spec["$value"]
        fam = DISPLAY if "display" in v["fontFamily"] else None
        size = v["fontSize"]
        b += text(48, y, name, size=16, fill=MUTED, weight=900) + text(48, y + 22, f"{'Fredoka' if fam else 'Nunito'} {v['fontWeight']} · {size}px · lh {v['lineHeight']}", size=14, fill=MUTED, weight=800)
        if fam:
            b += display(360, y + 14, samples[name], size=size)
        else:
            b += text(360, y + 14, samples[name], size=size, weight=v["fontWeight"])
        b += path(f"M48,{y + 44} L1180,{y + 44}", "none", tok("palette.cream.300"), 1.5)
        y += 92
    x0 = 1240
    b += rect(x0, 150, 632, 980, 24, CREAM_50, INK, 3)
    b += display(x0 + 30, 200, "Rules", size=26)
    rules = [
        "Display (Fredoka) for titles, buttons and names; body (Nunito ExtraBold) for everything people read.",
        "Body ≥ 18 px at 1080p-scaled mobile (UX-R-005); buttons ≥ 19 px; captions never below 14 px.",
        "Numbers use Nunito Black with tabular feel: coins, counts and timers never jump width.",
        "Max ~40 characters per line in panels; left-aligned; no ALL CAPS sentences (labels only).",
        "Text scale 100 / 125 / 150 %: layouts wrap instead of clipping (AutomaticSize + TextWrapped).",
        "HUD text sits on HUD chips (deep forest 88 %) or carries a 2 px cream stroke over the world.",
        "Roblox: Font.new('rbxasset://fonts/families/FredokaOne.json') and …/Nunito.json with Enum.FontWeight.",
        "Localized strings may be 30–40 % longer (German, Portuguese): never size a label to English.",
    ]
    yy = 250
    for r in rules:
        b += circle(x0 + 38, yy - 6, 5, FOREST_600)
        b += paragraph(x0 + 56, yy, r, size=18, max_chars=56)
        yy += 22 * (len(r) // 56 + 1) + 34
    b += display(48, 1000, "Aa Bb Cc 0123456789 · Fredoka", size=44) + text(48, 1070, "Aa Bb Cc 0123456789 · Nunito ExtraBold", size=40, weight=800)
    b += text(48, 1120, "Fonts are bundled in design/fonts (OFL text included). They are open-source and cleared for commercial use.", size=16, fill=MUTED, weight=800)
    return document(W, H, b, "EggVerse typography", bg=CREAM)


def iconography_sheet():
    W, H = 1920, 1260
    b = sheet_header(W, "Iconography & shape language", "Filled, thick-outline, two-colour icons · rounded = friendly, thorny = obstacle", "DIRECTION", "02 · FOUNDATIONS / ICONS & SHAPES")
    b += display(48, 170, "UI icon set (24-unit grid, 2.6 px ink outline)", size=26)
    names = ["gear", "book", "map", "paw", "bag", "chest", "star", "sparkle", "heart", "lock", "check", "close", "back", "search", "filter", "sort", "plus", "eye", "hand", "info", "warning", "wifi"]
    for i, n in enumerate(names):
        x = 48 + (i % 11) * 166
        y = 200 + (i // 11) * 150
        b += rect(x, y, 146, 130, 18, CREAM_50, INK, 2.5) + simple_icon(n, x + 73, y + 54, 1.9) + text(x + 73, y + 112, n, size=15, fill=MUTED, weight=900, anchor="middle")
    y = 540
    b += display(48, y, "Element icons", size=26)
    for i, e in enumerate(ELEMENTS):
        x = 48 + i * 184
        b += rect(x, y + 24, 170, 130, 18, CREAM_50, INK, 2.5) + element_icon(e, x + 85, y + 76, 2) + text(x + 85, y + 140, e, size=15, fill=el_ink(e), weight=900, anchor="middle")
    y = 760
    b += display(48, y, "Shape language", size=26)
    cards = [
        ("Collectibles = eggs & circles", "Soft ovals, no corners. Eggs, coins, portraits, the ability button.", lambda x, y: egg("EGG-MEADOW", x + 90, y + 100, 110)),
        ("Creatures = round + one motif", "Bean, puffball, droplet bodies; one element motif (leaf, flame tuft, fin).", lambda x, y: sproutling("threeq", x + 90, y + 160, 1.05)),
        ("UI = rounded rectangles", "Radius 8–24; pills for chips; 2–3 px ink outline; 4 px drop.", lambda x, y: rect(x + 20, y + 50, 160, 70, 18, FOREST_600, INK, 3) + rect(x + 40, y + 130, 120, 36, 18, CREAM_50, INK, 2.5)),
        ("Obstacles = thorns & angles", "Only blockers get sharp points: brambles, thorns, cracked stone.", lambda x, y: bramble_knot(x + 90, y + 170, 0.95)),
        ("Nature props = organic lobes", "Irregular lobed canopies with flat undersides — never plain spheres.", lambda x, y: rock(x + 90, y + 160, 1.6)),
    ]
    for i, (t, d, art) in enumerate(cards):
        x = 48 + i * 370
        b += rect(x, y + 24, 350, 380, 20, CREAM_50, INK, 2.5) + art(x + 80, y + 40)
        b += display(x + 20, y + 290, t, size=20) + paragraph(x + 20, y + 322, d, size=16, fill=MUTED, max_chars=36)
    return document(W, H, b, "EggVerse iconography and shape language", bg=CREAM)


def build():
    return [
        write("foundations/colour-system.svg", palette_sheet()),
        write("foundations/typography.svg", typography_sheet()),
        write("foundations/iconography-shapes.svg", iconography_sheet()),
    ]
