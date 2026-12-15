"""13 — Egg art direction (Meadow Egg first; other documented eggs as future direction)."""

from __future__ import annotations

from art import EGGS, egg, roblox_avatar
from ev import (
    AMBER, AMBER_300, CREAM, CREAM_200, CREAM_50, INK, MUTED, MYSTIC_300, WHITE, circle, display, document, ellipse, group, line, paragraph, path,
    rarity_shape, rect, sheet_header, status_tag, text, write,
)

INFO = {
    "EGG-MEADOW": ("Meadows, Sprout Path (slice: Egg Meadow spawns)", "Cream shell, green zig-zag band, peach base, sprout tip", "C (slice: the 3 starters)"),
    "EGG-BROOK": ("Babbling Brook, Mirror Lake shore; quests", "Pale blue, wave bands", "C · U · R · E"),
    "EGG-BURROW": ("Pebble Quarry, Ancient Ruins; quests, Egg Storm", "Sandy brown, cracked-stone pattern", "C · U · R · E"),
    "EGG-GLIMMER": ("Hidden Glimmer Nests (12); Q-006", "Iridescent, softly glowing (pulse ≤ 1 Hz)", "U · R · E · L"),
    "EGG-GUARDIAN": ("Thornroot Colossus clears", "Bark-and-gold, slow heartbeat pulse", "R · E · L"),
}


def _panel(x, y, w, h, title):
    return rect(x, y, w, h, 22, CREAM_50, INK, 3) + display(x + 24, y + 44, title, size=24)


def family():
    W, H = 2400, 1800
    b = sheet_header(W, "Egg art direction", "One shared egg silhouette; identity comes from shell colour + motif + tip (never colour alone)", "DIRECTION", "EGG")
    b += _panel(40, 140, 2320, 640, "Egg family (EGG_SYSTEM §3)")
    for i, (eid, d) in enumerate(EGGS.items()):
        cx = 270 + i * 460
        b += ellipse(cx, 470, 90, 16, CREAM_200) + egg(eid, cx, 360, 190)
        b += display(cx, 540, d["name"], size=26, anchor="middle")
        b += group(status_tag(0, 0, "IMPLEMENTED" if d["status"] == "IMPLEMENTED" else "FUTURE"), f"translate({cx - 150} 556) scale(0.85)")
        src, look, pool = INFO[eid]
        b += paragraph(cx - 200, 630, "Source: " + src, size=15, max_chars=50) + paragraph(cx - 200, 690, look, size=15, fill=MUTED, max_chars=50)
        b += text(cx - 200, 752, "Pool tiers: " + pool, size=14, weight=900)
    # Meadow construction
    b += _panel(40, 810, 760, 560, "Meadow Egg construction")
    b += egg("EGG-MEADOW", 260, 1110, 330)
    for y, lab in [(965, "Sprout tip (2 leaves) — reads at 30 studs"), (1080, "Zig-zag band #5DBB4F, 3 peaks per face"), (1190, "Cream shell #FFF1D6 + speckles"), (1260, "Peach base #FFD9B8 (grounding)")]:
        b += circle(440, y, 6, AMBER, INK, 2) + line(446, y, 470, y, INK, 1.5) + text(480, y + 6, lab, size=15, weight=900)
    b += paragraph(64, 1320, "Proportion 1 : 1.3 (w:h). Height 2.2 studs in world (AssetManifest heightStuds), 1.0 in UI cards. Outline only in 2D UI art; in 3D use a darker base rim instead.", size=14, fill=MUTED, max_chars=95)
    # World states
    b += _panel(830, 810, 1530, 560, "World presentation & states")
    states = [("Idle", "bob 0.25 stud, 2.4 s, slow sparkle", lambda cx: egg("EGG-MEADOW", cx, 1030, 120) + ellipse(cx, 1110, 60, 12, "#FFE08A", opacity=0.6)),
              ("In range", "ring brightens, prompt appears", lambda cx: circle(cx, 1030, 90, AMBER_300, opacity=0.25) + egg("EGG-MEADOW", cx, 1030, 120) + ellipse(cx, 1110, 70, 14, "none", AMBER, 4)),
              ("Collected", "pop 0.25 s + sparkle, flies to egg chip", lambda cx: group(egg("EGG-MEADOW", cx + 20, 990, 80), opacity="0.6") + "".join(circle(cx + dx, 1040 + dy, 6, AMBER) for dx, dy in [(-50, -20), (40, 30), (-20, 50), (60, -40)])),
              ("Bag full", "stays in world; grey ring + 'Bag full'", lambda cx: egg("EGG-MEADOW", cx, 1030, 120) + ellipse(cx, 1110, 60, 12, "#AAB2AD", opacity=0.7) + rect(cx - 52, 930, 104, 30, 15, INK) + text(cx, 951, "Bag full", size=14, fill=WHITE, weight=900, anchor="middle")),
              ("Respawn", "fades in over 0.6 s at its spot", lambda cx: group(egg("EGG-MEADOW", cx, 1030, 120), opacity="0.35"))]
    for i, (nm, desc, art) in enumerate(states):
        cx = 980 + i * 290
        b += art(cx) + display(cx, 1180, nm, size=20, anchor="middle") + paragraph(cx - 125, 1210, desc, size=14, fill=MUTED, max_chars=34)
    b += text(860, 1340, "Reduced motion: no bob, static sparkle; collect uses a 0.2 s fade.", size=15, fill=MUTED, weight=800)
    # Hatch states
    b += _panel(40, 1400, 1180, 360, "Hatch sequence states (see hatch storyboard)")
    for i, (nm, cr, wb) in enumerate([("Rest", 0, 0), ("Wobble", 0, 12), ("Crack 1", 0.5, 0), ("Crack 2", 1, 0)]):
        cx = 180 + i * 270
        b += circle(cx, 1580, 80, AMBER_300, opacity=0.25 * cr) + egg("EGG-MEADOW", cx, 1580, 150, crack=cr, wobble=wb) + text(cx, 1720, nm, size=16, weight=900, anchor="middle")
    # Rarity & scale
    b += _panel(1250, 1400, 560, 360, "Odds display & rarity")
    for i, r in enumerate(["Common", "Uncommon", "Rare", "Epic", "Legendary"]):
        y = 1490 + i * 50
        b += rarity_shape(r, 1290, y, 12) + text(1316, y + 6, r, size=16, weight=900)
    b += paragraph(1490, 1490, "Odds are always shown before hatching, as % with tier shape + label. Crack light stays neutral; only the burst shows the real rarity (EGG-R-006).", size=15, max_chars=36)
    b += _panel(1840, 1400, 520, 360, "Scale")
    b += roblox_avatar(1940, 1720, 1.4) + egg("EGG-MEADOW", 2090, 1680, 80) + ellipse(2090, 1720, 40, 8, CREAM_200)
    b += text(1940, 1746, "Avatar 5", size=13, weight=900, anchor="middle") + text(2090, 1746, "Egg 2.2", size=13, weight=900, anchor="middle")
    b += paragraph(2160, 1520, "Eggs sit at hip height of the avatar so they read as pick-ups, not props.", size=14, fill=MUTED, max_chars=20)
    return write("eggs/egg-art-direction.svg", document(W, H, b, "EggVerse egg art direction", bg=CREAM))


def build():
    return [family()]
