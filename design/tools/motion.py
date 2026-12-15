"""15 — Animation & VFX timing sheet (UI motion + world VFX, with reduced-motion alternatives)."""

from __future__ import annotations

from ev import AMBER, AMBER_300, CORAL, CREAM, CREAM_200, CREAM_50, FOREST_600, INK, MEADOW, MUTED, MYSTIC, SKY, WHITE, display, document, line, rect, sheet_header, text, write

ROWS = [
    # (group, name, start_ms, dur_ms, easing, reduced)
    ("UI", "Button press", 0, 100, "Quad.Out · scale 0.96", "colour change only"),
    ("UI", "Button hover / focus", 0, 150, "Quad.Out · lift 2 px + ring", "ring only"),
    ("UI", "Panel open", 0, 220, "Back.Out · scale 0.96→1 + fade", "fade 150 ms"),
    ("UI", "Panel close", 0, 150, "Quad.In · fade", "instant"),
    ("UI", "Toast in / out", 0, 220, "Quad.Out · slide 16 px", "fade"),
    ("UI", "Toast hold", 220, 3000, "—", "same (3 s, longer for errors)"),
    ("UI", "Currency count-up", 0, 600, "Quad.Out · digits roll", "instant value"),
    ("UI", "Ability cooldown ring", 0, 5000, "Linear (ability CD)", "same (information)"),
    ("UI", "Objective advance", 0, 350, "Back.Out · check + slide", "cross-fade"),
    ("World", "Egg pickup pop", 0, 250, "Back.Out · scale 1.2 → 0", "fade 200 ms"),
    ("World", "Egg fly to HUD", 250, 400, "Quad.In · arc", "skipped"),
    ("World", "Follower spawn hop", 0, 350, "Back.Out", "fade in"),
    ("World", "Ability cast", 0, 800, "per species sheet", "particles ×0.5, no shake"),
    ("World", "Bramble clear", 800, 800, "Quad.In · shrink + petals", "fade 300 ms"),
    ("World", "Chest open", 0, 900, "Back.Out lid + coin burst", "lid only"),
    ("Hatch", "Wobble", 0, 1000, "Sine · ±6°→±14°", "cross-fade 300 ms"),
    ("Hatch", "Crack (neutral glow)", 1000, 1500, "Quad.Out", "(merged)"),
    ("Hatch", "Burst & reveal", 2500, 1500, "Back.Out · real-rarity light", "(merged)"),
    ("Hatch", "Card slide up", 3500, 350, "Back.Out", "fade"),
]
COLOR = {"UI": SKY, "World": MEADOW, "Hatch": AMBER}


def sheet():
    W, H = 2400, 1500
    b = sheet_header(W, "Motion & VFX timing", "Tokens: fast 150 · base 220 · slow 350 · celebrate 1500 ms · never > 3 Hz flashing · reduced motion respected everywhere", "DIRECTION", "MOTION")
    x0, scale = 680, 0.2  # px per ms
    b += rect(40, 140, 2320, 1200, 22, CREAM_50, INK, 3)
    b += text(64, 190, "Moment", size=18, weight=900) + text(380, 190, "Easing / motion", size=18, weight=900) + text(1890, 190, "Reduced motion", size=18, weight=900)
    for ms in range(0, 5001, 500):
        x = x0 + ms * scale
        b += line(x, 205, x, 1310, CREAM_200, 1.5) + text(x, 200, f"{ms / 1000:g}s", size=13, fill=MUTED, weight=900, anchor="middle")
    for i, (grp, nm, st, du, ease, red) in enumerate(ROWS):
        y = 240 + i * 56
        b += rect(64, y - 20, 64, 28, 14, COLOR[grp], INK, 1.5) + text(96, y, grp, size=12, weight=900, anchor="middle")
        b += text(140, y, nm, size=16, weight=900) + text(380, y, ease, size=14, fill=MUTED, weight=800)
        w = max(6, min(du, 5000 - st) * scale)
        b += rect(x0 + st * scale, y - 18, w, 24, 8, COLOR[grp], INK, 1.5) + text(x0 + st * scale + w + 8, y, f"{du} ms", size=13, weight=900)
        b += text(1890, y, red, size=14, weight=800)
    b += rect(40, 1360, 2320, 110, 22, CREAM_50, INK, 3)
    rules = "VFX rules: ≤ 20 particles per emitter, ≤ 3 emitters per ability · no full-screen bloom/flash · glow only on interactables · element colours from tokens · camera shake ≤ 0.2 s and off in reduced motion · sounds paired with every celebratory beat."
    cut = rules.index(" · camera")
    b += text(64, 1406, rules[:cut], size=17, weight=800) + text(64, 1440, rules[cut + 3:], size=17, weight=800)
    return write("motion/motion-vfx-timing.svg", document(W, H, b, "EggVerse motion timing", bg=CREAM))


def build():
    return [sheet()]
