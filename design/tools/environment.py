"""14 — Green Valley environment art direction (slice area top-down + player-perspective concepts).

Direction only: Studio world is not modified by this milestone.
"""

from __future__ import annotations

import math
import random

from art import bramble_knot, birch, bush, egg, emberpup, flower, hatchery, lantern_post, mushroom, oak, pine, puddlet, reward_chest, roblox_avatar, rock, signboard, sproutling
from ev import (
    AMBER, AMBER_300, CORAL, CREAM, CREAM_200, CREAM_50, FOREST, FOREST_600, INK, MEADOW, MEADOW_300, MUTED, MYSTIC, MYSTIC_300, SKY, SKY_300, WHITE, circle,
    display, document, ellipse, group, line, paragraph, path, rect, sheet_header, text, write,
)


def _blob(cx, cy, r, n=14, jitter=0.22, seed=1):
    rnd = random.Random(seed)
    pts = []
    for i in range(n):
        a = 2 * math.pi * i / n
        rr = r * (1 + rnd.uniform(-jitter, jitter))
        pts.append((cx + rr * math.cos(a), cy + rr * 0.8 * math.sin(a)))
    d = f"M{(pts[0][0] + pts[-1][0]) / 2:.1f},{(pts[0][1] + pts[-1][1]) / 2:.1f} "
    for i, p in enumerate(pts):
        q = pts[(i + 1) % n]
        d += f"Q{p[0]:.1f},{p[1]:.1f} {(p[0] + q[0]) / 2:.1f},{(p[1] + q[1]) / 2:.1f} "
    return d + "Z"


def _tree_top(x, y, r, col="#5E9E5A"):
    return circle(x + 3, y + 4, r, "#2F5A3A", opacity=0.35) + circle(x, y, r, col, INK, 2) + circle(x - r * 0.3, y - r * 0.3, r * 0.35, "#86C06A")


def _label(x, y, s, num=None):
    out = ""
    if num:
        out += circle(x - 6, y - 6, 16, AMBER, INK, 2.5) + text(x - 6, y, str(num), size=15, weight=900, anchor="middle")
        x += 18
    w = len(s) * 9.5 + 24
    return out + rect(x, y - 22, w, 32, 16, CREAM_50, INK, 2) + text(x + 12, y, s, size=16, weight=900)


def top_down():
    W, H = 2400, 1700
    b = sheet_header(W, "Green Valley — slice area top-down", "Sunrise Village · Egg Meadow · Sprout Path · Bramble Knot · reward glade — organic edges, no square boundary", "DIRECTION", "ENV")
    mx, my, mw, mh = 40, 140, 1600, 1520
    b += rect(mx, my, mw, mh, 24, "#7FB0C8", INK, 3)  # far water / mist
    b += path(_blob(840, 900, 700, 22, 0.12, 7), "#E9DDB4") + path(_blob(840, 900, 660, 22, 0.12, 7), "#8DC66F", INK, 3)
    # cliffs / ridges (north)
    b += path("M300,420 C480,300 760,280 1000,330 C1200,370 1360,330 1460,420 L1400,520 C1220,460 1000,470 820,440 C620,410 460,470 360,560 Z", "#B8B0A0", INK, 2.5)
    b += path("M360,560 C460,470 620,410 820,440 C1000,470 1220,460 1400,520", "none", "#8F887A", 6)
    # river (east)
    b += path("M1500,520 C1380,700 1460,880 1330,1040 C1240,1150 1260,1320 1180,1500", "none", SKY, 46) + path("M1500,520 C1380,700 1460,880 1330,1040 C1240,1150 1260,1320 1180,1500", "none", SKY_300, 16)
    # paths
    pth = "M620,1380 C640,1250 600,1150 700,1060 C800,980 900,960 980,880 C1060,800 1060,700 1120,620"
    b += path(pth, "none", "#C9B07D", 44) + path(pth, "none", "#EAD6A8", 32)
    b += path("M700,1060 C600,1020 520,960 450,900", "none", "#EAD6A8", 26)
    # village plaza
    b += ellipse(640, 1300, 170, 110, "#E6D8B6", INK, 2.5) + ellipse(640, 1300, 60, 40, "#D8C79C", INK, 2)
    b += group(hatchery(0, 0, 0.32), "translate(560 1290)")
    for i, (hx, hy) in enumerate([(780, 1220), (790, 1360), (500, 1390)]):
        b += rect(hx - 34, hy - 26, 68, 52, 10, "#F3E2C0", INK, 2.5) + path(f"M{hx - 40},{hy - 22} L{hx},{hy - 52} L{hx + 40},{hy - 22} Z", CORAL, INK, 2.5)
    b += circle(650, 1440, 18, AMBER, INK, 2.5)  # spawn
    # meadow
    b += path(_blob(420, 880, 190, 14, 0.2, 3), MEADOW_300, INK, 2) + path(_blob(420, 880, 120, 10, 0.2, 5), "#BFE39A")
    for i, (ex, ey) in enumerate([(360, 820), (450, 800), (520, 900), (390, 950), (300, 900), (470, 980)]):
        b += ellipse(ex, ey + 14, 18, 6, "#FFE08A", opacity=0.8) + egg("EGG-MEADOW", ex, ey, 30)
    for fx, fy, col in [(330, 760, CORAL), (540, 830, MYSTIC_300), (280, 980, AMBER), (560, 980, CORAL)]:
        b += circle(fx, fy, 7, col, INK, 1.5)
    # bramble knot gate (in a gorge)
    b += path("M1010,760 C1040,700 1060,650 1060,600 L1000,560 C990,620 960,690 930,740 Z", "#9A9385", INK, 2) + path("M1180,770 C1160,700 1170,650 1190,600 L1250,600 C1240,660 1240,720 1260,780 Z", "#9A9385", INK, 2)
    b += circle(1100, 700, 40, "#7D4E8C", INK, 3) + path("M1070,690 l20,-18 l10,22 l16,-20 l14,24", "none", MYSTIC_300, 4)
    # reward glade
    b += path(_blob(1150, 520, 120, 12, 0.18, 9), "#A7D88A", INK, 2) + rect(1125, 495, 50, 36, 8, "#C98A4B", INK, 2.5) + rect(1125, 495, 50, 12, 6, AMBER, INK, 2)
    # trees (organic clusters, varied)
    rnd = random.Random(11)
    for cx, cy, n, rad in [(320, 600, 7, 90), (1180, 1180, 7, 90), (980, 1280, 6, 80), (330, 1200, 6, 80), (1250, 420, 5, 70), (880, 560, 4, 60), (1000, 1150, 4, 50)]:
        for _ in range(n):
            a = rnd.uniform(0, 2 * math.pi)
            r = rnd.uniform(0, rad)
            b += _tree_top(cx + r * math.cos(a), cy + r * 0.7 * math.sin(a), rnd.uniform(24, 40), rnd.choice(["#5E9E5A", "#4F8F52", "#76B064", "#8FC277"]))
    for rx, ry in [(560, 760), (760, 820), (900, 1120), (1080, 940), (330, 1080)]:
        b += path(_blob(rx, ry, 16, 7, 0.25, int(rx)), "#B5ADA0", INK, 2)
    # lanterns along the path
    for t in [(680, 1180), (770, 1010), (930, 900), (1050, 780)]:
        b += circle(*t, 8, AMBER_300, INK, 2)
    # labels
    for x, y, s, n in [(690, 1470, "Spawn", 1), (430, 1180, "Sunrise Village + Hatchery", 2), (220, 720, "Egg Meadow (6 egg spots)", 3), (730, 990, "Sprout Path", 4),
                       (1150, 690, "Bramble Knot gate", 5), (1210, 450, "Reward glade", 6), (1360, 860, "Babbling Brook (future)", 7), (520, 360, "Windy ridge (backdrop)", 8)]:
        b += _label(x, y, s, n)
    b += text(mx + 30, my + mh - 30, "Edge: shore + mist ring, not a square; distant hills / islands sell scale. North ridge blocks; river is a soft limit.", size=16, fill=INK, weight=900)
    # notes column
    b += rect(1680, 140, 680, 1520, 22, CREAM_50, INK, 3) + display(1704, 190, "Layout intent", size=26)
    notes = [
        ("1 → 2", "Spawn faces the Hatchery roof and the meadow sign: the first goal is visible on arrival (no UI needed)."),
        ("3", "Meadow is a soft bowl, slightly below the path, so eggs glint against grass. Spots are irregular, never a grid."),
        ("4", "Sprout Path curves (S-bend) with lantern posts every ~30 studs as breadcrumbs; one long sight-line to the Knot."),
        ("5", "Bramble Knot sits in a narrow rock gate: clearly 'blocking', obviously the only way through. Purple thorns read at range."),
        ("6", "Reward glade is a sunlit clearing: warmer light, flowers, chest on a stump pedestal — a visual 'payoff'."),
        ("7–8", "Brook and ridge are visible future spaces that promise more without being reachable in the slice."),
        ("Edges", "Replace the square island edge with shoreline, reed beds, mist and distant silhouettes. Hills use 3+ varied radii."),
        ("Rocks", "Mossy, irregular rocks (no blue-grey cubes). Slab cliffs become stacked, rounded strata with grass caps."),
        ("Budget", "Instance trees/rocks from 4–6 variants each; ≤ 150 visible props in the slice view (PERFORMANCE_STRATEGY)."),
    ]
    y = 240
    for k, v in notes:
        b += rect(1704, y - 22, 92, 32, 16, FOREST_600) + text(1750, y, k, size=15, fill=WHITE, weight=900, anchor="middle")
        b += paragraph(1810, y, v, size=16, max_chars=50)
        y += 26 * (len(v) // 50 + 1) + 40
    return write("environment/green-valley-top-down.svg", document(W, H, b, "EggVerse Green Valley top-down", bg=CREAM))


def _sky(W, H, warm=False):
    top, bot = ("#9AD6F0", "#FFF1D8") if warm else ("#8FD3F2", "#EAF7F4")
    return f'<defs><linearGradient id="vsky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="{top}"/><stop offset="1" stop-color="{bot}"/></linearGradient></defs>' + rect(0, 0, W, H, 0, "url(#vsky)")


def view_arrival():
    W, H = 1920, 1080
    b = _sky(W, H, True)
    b += path("M0,470 C200,420 380,450 560,410 C760,370 900,430 1100,400 C1300,370 1500,420 1700,390 L1920,400 L1920,600 L0,600 Z", "#B9D6C8", opacity=0.9)  # far hills
    b += path("M1250,520 C1350,420 1480,400 1600,430 C1700,450 1800,420 1920,440 L1920,620 L1250,620 Z", "#A4C7B5")
    b += path("M0,560 C300,520 560,560 840,540 C1100,520 1400,560 1920,540 L1920,1080 L0,1080 Z", "#9CCB82")
    b += path("M0,640 C400,610 800,650 1200,620 C1500,600 1700,640 1920,620 L1920,1080 L0,1080 Z", "#86C06A")
    b += path("M760,1080 C800,920 880,820 940,700 C980,640 1020,610 1060,590 C1070,640 1060,720 1100,820 C1140,920 1220,1000 1300,1080 Z", "#EAD6A8")
    b += hatchery(1040, 620, 0.9)
    for x, y, s in [(140, 760, 1.6), (330, 700, 1.2), (1640, 720, 1.4), (1820, 760, 1.6)]:
        b += oak(x, y, s, tint=int(x) % 3)
    b += pine(500, 640, 1.0) + birch(1500, 680, 1.0) + pine(1420, 620, 0.8)
    for x in [640, 860, 1240, 1380]:
        b += lantern_post(x, 760 + (x % 3) * 20, 1.2)
    for i in range(18):
        b += flower(80 + i * 105, 880 + (i * 37) % 120, 1.3, [CORAL, AMBER, MYSTIC_300, SKY_300][i % 4])
    b += bush(560, 820, 1.4, True) + rock(1330, 860, 1.4) + signboard(740, 870, 1.4, "Egg Meadow ←") + signboard(1180, 880, 1.4, "Hatchery")
    b += roblox_avatar(960, 1060, 1.6) + group(sproutling("threeq", 0, 0, 0.8), "translate(1080 1060)")
    b += rect(0, 0, W, 90, 0, INK, opacity=0.85) + display(40, 58, "Player view — arrival in Sunrise Village", size=34, fill=CREAM_50)
    b += text(W - 40, 56, "ART DIRECTION · NOT A FINAL ASSET", size=18, fill=AMBER_300, weight=900, anchor="end")
    b += rect(40, 110, 1260, 60, 16, CREAM_50, INK, 2, opacity=0.95) + text(60, 148, "Warm morning light · Hatchery as the landmark on the axis · lanterns lead the eye · layered hills replace the square edge.", size=18, weight=800)
    return write("environment/view-arrival.svg", document(W, H, b, "EggVerse arrival view"))


def view_knot():
    W, H = 1920, 1080
    b = _sky(W, H)
    b += path("M0,500 C300,460 600,480 960,450 C1300,420 1600,470 1920,450 L1920,700 L0,700 Z", "#B9D6C8")
    b += path("M0,300 C120,260 300,280 460,340 C560,380 640,520 700,760 L0,820 Z", "#B4AA98", INK, 3) + path("M120,420 C260,400 400,440 520,500", "none", "#8F887A", 6) + path("M60,580 C220,560 420,600 600,640", "none", "#8F887A", 6)
    b += path("M1920,280 C1800,250 1620,270 1460,330 C1360,380 1280,520 1220,760 L1920,820 Z", "#B4AA98", INK, 3) + path("M1800,420 C1660,400 1520,440 1400,500", "none", "#8F887A", 6)
    for x, y in [(80, 330), (300, 300), (1700, 300), (1860, 320)]:
        b += path(_blob(x, y, 60, 9, 0.2, x), "#7FB46A", INK, 2)
    b += path("M0,760 C400,720 800,760 1200,740 C1500,730 1700,760 1920,750 L1920,1080 L0,1080 Z", "#86C06A")
    b += path("M640,1080 C720,940 840,860 900,790 C960,780 1000,780 1040,790 C1100,860 1200,960 1280,1080 Z", "#EAD6A8")
    b += bramble_knot(960, 820, 2.6)
    b += reward_chest(1170, 700, 0.8)
    b += mushroom(560, 900, 1.6) + mushroom(1400, 920, 1.3, CORAL) + rock(420, 940, 1.6) + rock(1500, 960, 1.4) + bush(300, 980, 1.6) + bush(1640, 1000, 1.5, True)
    b += roblox_avatar(820, 1060, 1.6) + group(puddlet("threeq", 0, 0, 0.85), "translate(700 1060)")
    b += path("M720,960 C780,880 860,860 920,860", "none", SKY, 10, opacity=0.7)
    b += rect(0, 0, W, 90, 0, INK, opacity=0.85) + display(40, 58, "Player view — the Bramble Knot gate", size=34, fill=CREAM_50)
    b += text(W - 40, 56, "ART DIRECTION · NOT A FINAL ASSET", size=18, fill=AMBER_300, weight=900, anchor="end")
    b += rect(40, 110, 1500, 60, 16, CREAM_50, INK, 2, opacity=0.95) + text(60, 148, "Rounded strata cliffs frame the gate · purple thorns contrast the greens · the reward is visible through the gap · ability VFX stays small.", size=18, weight=800)
    return write("environment/view-bramble-knot.svg", document(W, H, b, "EggVerse Bramble Knot view"))


def kit():
    W, H = 2400, 900
    b = sheet_header(W, "Environment kit — Green Valley", "Shape language: rounded, layered, hand-made; materials: Grass, Ground, Rock, Wood (Roblox materials + 2–3 custom variants)", "DIRECTION", "ENV")
    items = [("Oak ×3 tints", lambda x: oak(x, 520, 1.6, 0) + oak(x + 120, 540, 1.1, 1)), ("Pine / birch", lambda x: pine(x, 520, 1.4) + birch(x + 110, 540, 1.3)),
             ("Bushes", lambda x: bush(x, 520, 1.6, True) + bush(x + 110, 540, 1.2)), ("Mossy rocks", lambda x: rock(x, 520, 1.8) + rock(x + 110, 540, 1.2, False)),
             ("Flowers / fungi", lambda x: flower(x - 20, 520, 1.8, CORAL) + flower(x + 30, 530, 1.6, MYSTIC_300) + mushroom(x + 110, 540, 1.6)),
             ("Lantern post", lambda x: lantern_post(x + 50, 540, 1.6)), ("Signboard", lambda x: signboard(x + 50, 540, 1.6, "Egg Meadow")),
             ("Reward chest", lambda x: reward_chest(x + 50, 520, 1.2)), ("Bramble Knot", lambda x: bramble_knot(x + 50, 540, 1.3))]
    for i, (nm, art) in enumerate(items):
        x = 110 + i * 255
        b += rect(x - 70, 160, 240, 520, 20, CREAM_50, INK, 3) + art(x) + display(x + 50, 620, nm, size=20, anchor="middle")
    b += paragraph(40, 740, "Rules: every prop has a darker base and a soft top highlight; no photoreal textures; saturation highest on interactables (eggs, chest, knot, lanterns) and lower on set dressing; ≤ 4 shades per material family; avoid repeating the same prop more than 3× in one view without rotation/scale variation.", size=18, max_chars=200)
    b += text(40, 840, "Bramble Knot: purple thorns per ART_DIRECTION (live slice uses brown/red — owner decision to align).", size=16, fill=MUTED, weight=900)
    return write("environment/environment-kit.svg", document(W, H, b, "EggVerse environment kit", bg=CREAM))


def build():
    return [top_down(), view_arrival(), view_knot(), kit()]
