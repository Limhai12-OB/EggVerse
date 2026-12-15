"""04–11, 15 — Screen designs (desktop 1920×1080 drawn in 1280×720 logical px × 1.5; phone in points × 2).

Every screen is tagged IMPLEMENTED / REDESIGN / FUTURE. HOTSPOTS records clickable areas (in output
pixels) for the HTML prototype (design/prototype/index.html).
"""

from __future__ import annotations

import json
import os

from art import bramble_knot, birch, bush, creature, egg, emberpup, flower, hatchery, lantern_post, leaf_swirl, mushroom, oak, pine, puddlet, reward_chest, rock, roblox_avatar, signboard, sproutling
from ev import (
    AMBER, AMBER_300, AMBER_700, CORAL, CORAL_700, CREAM, CREAM_50, CREAM_200, CREAM_300, DISPLAY, FOREST, FOREST_100, FOREST_600, FOREST_700, INK,
    MEADOW, MEADOW_300, MUTED, MYSTIC, MYSTIC_300, MYSTIC_700, ROOT, SKY, SKY_300, SKY_700, WHITE, circle, display, document, egg_shape_d, el_fill,
    el_ink, element_icon, ellipse, gamepad_glyph, group, key_cap, line, paragraph, path, polygon, rar_ink, rarity_shape, rect, simple_icon, status_tag, text, write,
)
from ui import (
    HUD_BG, ability_button, button, close_button, creature_card, currency, egg_card, element_chip, empty_state, focus_ring, hud_pill, icon_button,
    interaction_prompt, item_slot, lock_overlay, marker, objective_card, panel, progress_bar, rarity_badge, reward_card, scrim, tabs, toast, xp_bar,
)

W, H = 1920, 1080
K = 1.5  # logical → output scale for desktop screens
HOTSPOTS: dict[str, list[dict]] = {}

# Ability descriptions are the live Strings.luau values (ability.ABL-00x.desc).
STARTERS = [("CRT-001", "Sproutling", "Nature", "Vine Call", "Grows vines that untangle brambles."),
            ("CRT-002", "Emberpup", "Fire", "Ember Snap", "Snaps embers that burn away brambles."),
            ("CRT-003", "Puddlet", "Water", "Splash Jet", "Sprays water that wilts brambles.")]


def hot(screen, x, y, w, h, target, label):
    """Register a hotspot in LOGICAL coordinates (converted to output px)."""
    HOTSPOTS.setdefault(screen, []).append({"x": x * K, "y": y * K, "w": w * K, "h": h * K, "to": target, "label": label})


# World backdrop --------------------------------------------------------------------------------
def world(variant="meadow", dim=False):
    b = '<defs><linearGradient id="sky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FD3F2"/><stop offset="0.55" stop-color="#D8F0F8"/><stop offset="1" stop-color="#F4FBF4"/></linearGradient></defs>'
    b += rect(0, 0, W, H, 0, "url(#sky)")
    for cx, cy, s in [(260, 150, 1.0), (1500, 110, 1.3), (980, 210, 0.8)]:
        b += group(ellipse(0, 0, 90, 26, WHITE, opacity=0.85) + ellipse(-50, 8, 60, 20, WHITE, opacity=0.85) + ellipse(56, 6, 64, 22, WHITE, opacity=0.85), f"translate({cx} {cy}) scale({s})")
    b += path("M0,520 C220,420 420,470 640,430 C860,390 1080,460 1300,420 C1520,380 1720,440 1920,410 L1920,700 L0,700 Z", "#BFDDB0")
    b += path("M0,560 C260,500 520,540 760,505 C1000,470 1260,540 1500,500 C1700,470 1820,500 1920,490 L1920,760 L0,760 Z", "#9CCB82")
    b += path("M0,610 C300,580 600,620 960,590 C1320,560 1620,610 1920,590 L1920,1080 L0,1080 Z", "#86C06A")
    b += path("M760,1080 C820,900 900,780 960,640 C1010,780 1100,900 1180,1080 Z", "#EAD6A8", opacity=0.9)
    for x, s in [(80, 0.9), (220, 1.2), (1680, 1.1), (1820, 0.85)]:
        b += oak(x, 640 + s * 20, s, tint=int(x) % 3)
    b += pine(400, 600, 0.8) + pine(1540, 600, 0.9) + birch(330, 630, 0.9) + birch(1600, 640, 0.8)
    b += bush(560, 690, 1.2, True) + bush(1380, 700, 1.3) + rock(640, 720, 1.2) + rock(1290, 730, 1.0)
    for x, y, col in [(520, 760, CORAL), (600, 790, MYSTIC_300), (1330, 780, AMBER), (1420, 800, CORAL), (700, 820, SKY_300)]:
        b += flower(x, y, 1.4, col)
    if variant == "meadow":
        b += hatchery(1240, 610, 0.42) + egg("EGG-MEADOW", 640, 820, 64) + ellipse(640, 856, 46, 10, "#FFE08A", opacity=0.5)
        b += egg("EGG-MEADOW", 1380, 760, 44) + ellipse(1380, 784, 30, 7, "#FFE08A", opacity=0.5)
        b += signboard(500, 640, 1.2, "Egg Meadow")
    elif variant == "hatchery":
        b += hatchery(1180, 760, 0.95) + lantern_post(860, 760, 1.4) + signboard(1530, 780, 1.4, "Hatchery")
    elif variant == "knot":
        b += path("M0,300 L520,330 L700,760 L0,760 Z", "#8C8A9E") + path("M1920,300 L1400,330 L1220,760 L1920,760 Z", "#8C8A9E")
        b += bramble_knot(960, 760, 2.0) + signboard(640, 800, 1.3, "Bramble Knot")
    b += roblox_avatar(960, 900, 1.25)
    if dim:
        b += rect(0, 0, W, H, 0, "#1C2B25", opacity=0.55)
    return b


def coregui(note=True):
    """Roblox CoreGui reserved areas (top bar + chat) drawn as an annotation layer, logical px."""
    b = rect(12, 10, 44, 44, 12, "#0B0F0D", opacity=0.55) + rect(64, 10, 44, 44, 12, "#0B0F0D", opacity=0.55)
    b += path("M24,26 L44,26 M24,32 L44,32 M24,38 L44,38", "none", WHITE, 2.4) + simple_icon("info", 86, 32, 0.6, WHITE, "#0B0F0D")
    if note:
        b += rect(8, 6, 330, 230, 14, "none", CORAL, 1.6, extra='stroke-dasharray="6 6"') + text(16, 228, "Roblox top bar + chat (reserved)", size=11, fill=CORAL_700, weight=900)
    return b


def screen(name, title, status, body_logical, backdrop="", flow=None, note=None):
    tag = group(status_tag(0, 0, status), f"translate({W / 2 - 190} 14)")
    meta = ""
    if note:
        nw = len(note) * 9.0 + 40
        meta += rect(W / 2 - nw / 2, 58, nw, 32, 16, INK, opacity=0.82) + text(W / 2, 80, note, size=15, fill=CREAM_50, weight=800, anchor="middle")
    svg = document(W, H, backdrop + group(body_logical, f"scale({K})") + tag + meta, f"EggVerse — {title}")
    return write(f"screens/{name}.svg", svg)


# HUD -----------------------------------------------------------------------------------------
def hud_core(coins=0, eggs=0, follower=None, ability="none", objective=None, step=None, marker_text=None, highlight=None, extra_buttons=False, xp=None, toasts=(), creatures_button=True):
    b = coregui()
    b += currency(24, 532, coins) + currency(24, 590, eggs, "egg", 50)
    if follower:
        sid, nm, el = follower
        b += hud_pill(24, 648, 236) + circle(52, 672, 17, el_fill(el), INK, 2) + element_icon(el, 52, 672, 0.6, WHITE) + text(78, 680, f"{nm} is with you", size=17, fill=CREAM_50, weight=900)
    if xp:
        b += hud_pill(24, 474, 236) + xp_bar(30, 480, 220, xp[0], xp[1])
    if objective:
        b += objective_card(1280 - 16 - 340, 70, 340, objective, marker=marker_text, highlight=highlight == "objective", step=step)
    for i, (msg, kind, sub) in enumerate(toasts):
        b += toast(1280 - 16 - 340, 200 + i * 78, 340, msg, kind, sub=sub)
    if ability != "hidden":
        sid = follower[0] if follower else None
        el = follower[2] if follower else None
        nm = {"CRT-001": "Vine Call", "CRT-002": "Ember Snap", "CRT-003": "Splash Jet"}.get(sid or "", "No creature")
        b += ability_button(1280 - 24 - 112, 720 - 24 - 112, sid, el, nm, ability if follower else "none")
    if creatures_button:
        b += icon_button(1280 - 24 - 112 - 92, 720 - 24 - 72, 72, "paw", label="Creatures", dark=True, hint="C", badge="!" if highlight == "creatures" else None)
    if highlight == "creatures":
        b += rect(1280 - 24 - 112 - 98, 720 - 24 - 78, 84, 84, 26, "none", AMBER, 4)
    if extra_buttons:
        for i, (ic, lb, hk) in enumerate([("book", "Index", "I"), ("map", "Map", "M"), ("gear", "Settings", "")]):
            b += icon_button(1280 - 24 - 112 - 92 - (i + 1) * 84, 720 - 24 - 72, 72, ic, label=lb, dark=True, hint=hk or None)
    return b


def hud_screens():
    files = []
    b = hud_core(0, 0, objective="Pick up a Meadow Egg in the meadow.", step="1 of 7", marker_text="Meadow Egg · 6 m", ability="hidden", creatures_button=False)
    b += interaction_prompt(150, 470, "Pick up", "Meadow Egg", "E") + marker(426, 520, "Meadow Egg", 6)
    b += rect(450, 150, 380, 92, 16, CREAM_50, INK, 2.5, opacity=0.96) + text(470, 184, "Tip", size=14, fill=FOREST_600, weight=900) + paragraph(470, 210, "Walk to the glowing ring and hold E.", size=17, max_chars=40)
    hot("hud-new-player", 150, 470, 230, 64, "hatchery-panel", "Pick up the egg, then go to the Hatchery")
    files.append(screen("hud-new-player", "New-player HUD", "REDESIGN", b, world("meadow"), note="New player: only goal, coins, eggs and the contextual prompt — no ability or menus until earned."))

    b = hud_core(1250, 12, ("CRT-003", "Puddlet", "Water"), "ready", objective="Find 3 Brook Eggs along Babbling Brook.", step="Field Task", marker_text="Babbling Brook · 140 m", extra_buttons=True, xp=(6, 0.55),
                 toasts=[("New species discovered!", "discovery", "Emberpup joined your Index")])
    hot("hud-established", 1280 - 24 - 112 - 92, 720 - 24 - 72, 72, 72, "creature-inventory", "Open Creatures (C)")
    files.append(screen("hud-established", "Established-player HUD", "FUTURE", b, world("meadow"), note="Index, Map, Settings, player level and Field Tasks are future features (MVP scope)."))

    b = hud_core(105, 0, ("CRT-003", "Puddlet", "Water"), "target", objective="Go to the Bramble Knot and use Splash Jet on it.", step="5 of 7", marker_text="Bramble Knot · 4 m", highlight="objective")
    b += text(640, 330, "", size=1)
    files.append(screen("hud-puzzle", "HUD at the Bramble Knot", "REDESIGN", b, world("knot"), note="Ability ring glows only when a valid target is in range; the goal names the equipped ability."))

    b = hud_core(1250, 12, ("CRT-001", "Sproutling", "Nature"), "ready", objective="Explore Blossom Meadows: find the windmill puzzle.", step="Region goal", marker_text="Windmill · 85 m", extra_buttons=True, xp=(6, 0.55))
    files.append(screen("hud-exploration", "Exploration objective (flow D end)", "FUTURE", b, world("meadow"), note="Objective set from the World Map region panel; marker and distance follow the destination."))
    return files


# Creature inventory & details ------------------------------------------------------------------
def inventory_body(selected=None, equipped="CRT-003", aura=True):
    b = scrim(1280, 720, 0.0) + panel(150, 60, 980, 610, "My Creatures", subtitle="3 / 100 · Slice: 1 creature can follow you")
    b += tabs(180, 150, ["All", "Nature", "Fire", "Water"], 0, w=120, counts=["3", "1", "1", "1"])
    b += rect(740, 146, 230, 54, 27, CREAM_50, INK, 2.5) + simple_icon("sort", 766, 173, 0.8) + text(790, 180, "Newest", size=17, weight=900)
    b += rect(984, 146, 120, 54, 27, CREAM_50, INK, 2.5) + simple_icon("filter", 1010, 173, 0.8) + text(1032, 180, "Filter", size=17, weight=900)
    for i, (sid, nm, el, ab, desc) in enumerate(STARTERS):
        st = "equipped" if sid == equipped else ("selected" if sid == selected else "default")
        b += creature_card(186 + i * 226, 230, sid, nm, el, "Common", 1, st, w=206, h=262, xp=0.15, aura=aura and sid == equipped, new=sid == "CRT-002")
    b += empty_state(864, 230, 236, 262, "", "", art=egg("EGG-MEADOW", 982, 320, 70) + display(982, 410, "Hatch more", size=20, anchor="middle") + text(982, 436, "Find eggs in", size=15, fill=MUTED, anchor="middle") + text(982, 456, "the meadow", size=15, fill=MUTED, anchor="middle"))
    b += rect(180, 520, 920, 120, 18, CREAM_200, INK, 2)
    b += text(204, 556, "Tip: select a creature to see details, equip it or change its aura.", size=17, weight=800)
    b += key_cap(204, 580, "C", 28) + text(240, 600, "close", size=15, fill=MUTED, weight=800) + gamepad_glyph(320, 580, "B", CORAL, 28) + text(356, 600, "back", size=15, fill=MUTED, weight=800)
    b += gamepad_glyph(440, 580, "LB", CREAM_200, 28) + gamepad_glyph(472, 580, "RB", CREAM_200, 28) + text(510, 600, "element tabs", size=15, fill=MUTED, weight=800)
    return b


def details_body(sid="CRT-003", equipped=False):
    _, nm, el, ab, desc = next(s for s in STARTERS if s[0] == sid)
    b = panel(110, 50, 1060, 630, nm, subtitle="Baby · Lv 1 · obtained from a Meadow Egg")
    b += close_button(1110 - 140, 68).replace("", "") if False else ""
    b += rect(140, 140, 420, 420, 24, "#E4F2F8" if el == "Water" else ("#EAF5DE" if el == "Nature" else "#FBE6DA"), INK, 3)
    b += circle(350, 360, 160, el_fill(el), opacity=0.18) + creature(sid, "threeq", 350, 520, 2.7, aura=equipped)
    b += rect(158, 156, 120, 34, 17, CREAM_50, INK, 2) + simple_icon("eye", 180, 173, 0.6) + text(200, 179, "Rotate", size=14, weight=900)
    b += rarity_badge(590, 144, "Common") + element_chip(724, 144, el)
    b += text(590, 214, "Level 1 → 2", size=17, weight=900) + progress_bar(590, 226, 540, 0.15, SKY, 16) + text(1130, 218, "3 / 20 XP", size=14, fill=MUTED, weight=800, anchor="end")
    b += rect(590, 262, 540, 128, 18, CREAM_50, INK, 2.5) + circle(632, 304, 24, el_fill(el), INK, 2.5) + element_icon(el, 632, 304, 0.9, WHITE)
    b += display(668, 300, ab, size=22) + text(668, 324, "Active · Rank 1 · cooldown 5 s", size=14, fill=MUTED, weight=900) + paragraph(610, 358, desc, size=16, max_chars=58)
    b += rect(590, 404, 260, 80, 16, CREAM_200, INK, 2) + text(606, 432, "Passive (Adult)", size=14, fill=MUTED, weight=900) + simple_icon("lock", 610, 458, 0.6) + text(624, 464, "Unlocks at Adult", size=15, weight=800)
    b += rect(870, 404, 260, 80, 16, CREAM_200, INK, 2) + text(886, 432, "Aura", size=14, fill=MUTED, weight=900) + text(886, 464, "Leaf Swirl" if equipped else "None", size=17, weight=900)
    b += text(590, 512, "Stats  P 8 · A 10 · S 12", size=16, fill=MUTED, weight=900)
    if equipped:
        b += button(590, 580, 260, 64, "Following you", "secondary", "disabled") + button(870, 580, 260, 64, "Unequip", "secondary")
        b += toast(800, 2, 340, f"{nm} is now following you!", "success")
    else:
        b += button(590, 580, 260, 64, f"Equip {nm}", "primary", icon="paw") + button(870, 580, 260, 64, "Style", "secondary", icon="sparkle")
    b += button(140, 580, 420, 64, "Evolve (future)", "secondary", "disabled")
    return b


def inventory_screens():
    files = []
    b = inventory_body(selected="CRT-003")
    hot("creature-inventory", 186 + 2 * 226, 230, 206, 262, "creature-details", "Open Puddlet")
    files.append(screen("creature-inventory", "Creature inventory", "REDESIGN", b, world("meadow", dim=True), note="Implemented: list, equip/unequip, aura. Future: tabs, sort, filter, levels/XP, stage pips."))
    b = details_body("CRT-003", equipped=False)
    hot("creature-details", 590, 580, 260, 64, "creature-details-equipped", "Equip")
    hot("creature-details", 870, 580, 260, 64, "customization", "Style")
    files.append(screen("creature-details", "Creature details", "FUTURE", b, world("meadow", dim=True), note="Large preview, ability, XP and stats use existing creature data; Evolve and passive are future."))
    b = details_body("CRT-003", equipped=True)
    files.append(screen("creature-details-equipped", "Creature details — equipped", "FUTURE", b, world("meadow", dim=True), note="Equip confirmed by the server → toast + 'Following you' state (no optimistic success)."))
    # flow C starting point = inventory with style hotspot handled above
    return files


# Eggs & hatching -------------------------------------------------------------------------------
def egg_inventory_body():
    b = panel(110, 50, 1060, 630, "My Eggs", subtitle="3 / 50 in your bag · hatch them at the Hatchery")
    b += egg_card(140, 130, "EGG-MEADOW", "Meadow Egg", 3, state="selected")
    b += egg_card(340, 130, "EGG-BROOK", "Brook Egg", 0) + egg_card(540, 130, "EGG-BURROW", "Burrow Egg", 0)
    b += egg_card(140, 370, "EGG-GLIMMER", "Glimmer Egg", 0) + egg_card(340, 370, "EGG-GUARDIAN", "Guardian Egg", 0)
    b += rect(760, 130, 380, 520, 22, CREAM_50, INK, 3) + egg("EGG-MEADOW", 950, 250, 150)
    b += display(784, 370, "Meadow Egg", size=26) + text(784, 398, "Found in the meadows and on Sprout Path", size=15, fill=MUTED, weight=800)
    b += text(784, 438, "Can hatch (slice odds)", size=16, weight=900)
    for i, (sid, nm, el, *_r) in enumerate(STARTERS):
        y = 456 + i * 40
        b += circle(800, y + 14, 14, el_fill(el), INK, 2) + element_icon(el, 800, y + 14, 0.5, WHITE) + text(824, y + 20, nm, size=16, weight=900) + rarity_shape("Common", 960, y + 14, 7)
        b += text(1110, y + 20, ["40%", "40%", "20%"][i], size=16, weight=900, anchor="end")
    b += text(784, 594, "New-species bias favours creatures you don't own.", size=13, fill=MUTED, weight=800)
    b += button(784, 606, 330, 56, "Go to the Hatchery", "primary", icon="map")
    return b


def hatchery_body(phase="idle"):
    b = panel(260, 40, 760, 640, "Hatchery", subtitle="Hatching is free · no timers")
    b += rect(290, 130, 700, 90, 18, CREAM_50, INK, 2.5) + egg("EGG-MEADOW", 340, 175, 60) + display(384, 168, "Meadow Egg", size=22) + text(384, 196, "You have 3", size=16, fill=AMBER_700, weight=900)
    b += tabs(640, 152, ["Meadow ×3", "Brook ×0"], 0, w=160)
    b += rect(290, 236, 700, 300, 22, "#2F4A3E", INK, 3)
    b += ellipse(640, 470, 160, 30, "#3F6152") + ellipse(640, 466, 120, 20, "#4F7564")
    b += circle(640, 380, 110, AMBER_300, opacity=0.18) + egg("EGG-MEADOW", 640, 380, 150)
    b += text(310, 520, "Can hatch: Sproutling 40% · Emberpup 40% · Puddlet 20%", size=15, fill=CREAM_50, weight=900)
    b += button(290, 560, 440, 66, "Hatch a Meadow Egg", "primary", icon="sparkle") + button(750, 560, 240, 66, "Close", "secondary")
    b += key_cap(280, 548, "E", 28)
    return b


def hatch_confirm_body():
    b = hatchery_body() + scrim(1280, 720, 0.45)
    b += panel(380, 200, 520, 320, "Hatch this egg?", close=False)
    b += egg("EGG-MEADOW", 470, 330, 100) + text(540, 300, "1 Meadow Egg will be used.", size=18, weight=900) + text(540, 328, "You'll get one creature.", size=16, fill=MUTED) + text(540, 352, "Free · no timer.", size=16, fill=FOREST_600, weight=900)
    b += rect(540, 370, 330, 40, 12, CREAM_200, INK, 1.5) + rect(552, 382, 16, 16, 4, CREAM_50, INK, 2) + text(578, 396, "Don't ask again", size=15, weight=800)
    b += button(410, 440, 220, 60, "Not now", "secondary") + button(650, 440, 220, 60, "Hatch!", "primary")
    return b


def reveal_body(sid="CRT-003", duplicate=False):
    _, nm, el, ab, desc = next(s for s in STARTERS if s[0] == sid)
    b = ""
    for i in range(12):
        import math

        a = i * 30
        b += path(f"M640,330 L{640 + 700 * math.cos(math.radians(a - 4)):.0f},{330 + 700 * math.sin(math.radians(a - 4)):.0f} L{640 + 700 * math.cos(math.radians(a + 4)):.0f},{330 + 700 * math.sin(math.radians(a + 4)):.0f} Z", el_fill(el) if not duplicate else CREAM_300, opacity=0.13)
    b += circle(640, 320, 170, CREAM_50, opacity=0.35) + ellipse(640, 470, 140, 24, INK, opacity=0.2)
    b += group(egg("EGG-MEADOW", 0, 0, 90).replace("", ""), "translate(470 470) rotate(-28) scale(0.9)", opacity=0.9)
    b += creature(sid, "front", 640, 452, 2.1)
    b += rect(390, 500, 500, 190, 26, CREAM, INK, 3)
    b += display(640, 548, nm, size=36, anchor="middle")
    b += rarity_badge(500, 566, "Common") + element_chip(640, 566, el)
    b += paragraph(430, 624, f"{ab}: {desc}", size=16, max_chars=60)
    if duplicate:
        b += rect(560, 470, 160, 34, 17, CREAM_50, INK, 2.5) + text(640, 494, "You have 2", size=16, weight=900, anchor="middle")
        b += rect(910, 520, 300, 120, 18, CREAM_50, INK, 2.5) + text(930, 552, "Duplicate", size=16, fill=MUTED, weight=900) + paragraph(930, 580, "Kept in your collection. (Essence conversion is a future option.)", size=15, max_chars=30)
        b += button(420, 702 - 60, 210, 54, "Continue", "secondary") + button(650, 642, 210, 54, f"Equip {nm}", "primary")
    else:
        b += rect(790, 482, 120, 40, 20, AMBER, INK, 3) + text(850, 510, "NEW!", size=22, family=DISPLAY, weight=600, anchor="middle")
        b += rect(880, 84, 360, 64, 18, HUD_BG, MYSTIC_300, 3) + simple_icon("book", 912, 116, 0.9, MYSTIC_300, HUD_BG) + text(940, 112, "New species discovered!", size=17, fill=CREAM_50, weight=900) + text(940, 134, "Added to your Index", size=14, fill=MYSTIC_300, weight=800)
        b += button(420, 642, 210, 54, "Continue", "secondary") + button(650, 642, 210, 54, f"Equip {nm}", "reward")
    b += rect(1090, 20, 160, 46, 23, CREAM_50, INK, 2.5) + text(1170, 50, "Skip ▸▸", size=17, weight=900, anchor="middle")
    return b


def storyboard():
    """Hatching storyboard (EGG_SYSTEM §8.3 beats) + reduced-motion alternative, one sheet."""
    SW, SH = 1920, 1180
    b = rect(0, 0, SW, 110, 0, INK) + display(48, 64, "Hatching storyboard", size=40, fill=CREAM_50) + text(48, 94, "≈ 4 s total · skippable · no fake-outs (EGG-R-006) · crack glow is neutral until the burst", size=18, fill=MEADOW_300)
    b += group(status_tag(0, 0, "REDESIGN"), f"translate({SW - 440} 30)")
    frames = [
        ("1 · Ready", "0.0 s", "Egg on the pedestal, owned count, odds visible.", lambda cx, cy: egg("EGG-MEADOW", cx, cy, 120)),
        ("2 · Wobble", "0 – 1.0 s", "Three growing wobbles (±6°→±14°), soft dust puffs.", lambda cx, cy: egg("EGG-MEADOW", cx, cy, 120, wobble=12) + "".join(circle(cx + dx, cy + 60, 8, CREAM_300, opacity=0.8) for dx in (-60, 56))),
        ("3 · Crack", "1.0 – 2.5 s", "Cracks spread; warm NEUTRAL light leaks (same for all rarities).", lambda cx, cy: circle(cx, cy, 90, AMBER_300, opacity=0.35) + egg("EGG-MEADOW", cx, cy, 120, crack=1)),
        ("4 · Burst", "2.5 – 3.0 s", "Shell pieces pop outward; light colour = ACTUAL rarity.", lambda cx, cy: circle(cx, cy, 100, "#E8ECEF", opacity=0.9) + "".join(group(path("M-20,0 L0,-24 L20,0 L8,10 L-8,10 Z", "#FFF1D6", INK, 2.5), f"translate({cx + dx} {cy + dy}) rotate({r})") for dx, dy, r in [(-90, -40, -30), (80, -60, 25), (-70, 60, 200), (90, 50, 160)])),
        ("5 · Reveal", "3.0 – 4.0 s", "Creature scales 0.4→1.0 with one hop; name card slides up.", lambda cx, cy: creature("CRT-003", "front", cx, cy + 60, 1.5)),
        ("6 · Card", "until dismissed", "Name, rarity (shape+label), element, ability, NEW!, Equip / Continue.", lambda cx, cy: rect(cx - 120, cy - 90, 240, 190, 20, CREAM, INK, 3) + creature("CRT-003", "front", cx, cy + 10, 0.9) + text(cx, cy + 50, "Puddlet", size=22, family=DISPLAY, weight=600, anchor="middle") + rect(cx - 55, cy + 62, 110, 28, 14, FOREST_600) + text(cx, cy + 82, "Equip", size=15, fill=WHITE, weight=900, anchor="middle")),
    ]
    for i, (t, dur, d, art) in enumerate(frames):
        x = 48 + i * 308
        b += rect(x, 150, 290, 420, 22, "#2F4A3E", INK, 3) + ellipse(x + 145, 460, 110, 20, "#3F6152") + art(x + 145, 360)
        b += display(x + 16, 610, t, size=22) + text(x + 16, 638, dur, size=15, fill=FOREST_600, weight=900) + paragraph(x + 16, 668, d, size=15, fill=MUTED, max_chars=34)
    b += rect(48, 770, 1824, 4, 2, CREAM_300)
    b += display(48, 830, "Reduced motion (GuiService.ReducedMotionEnabled / in-game setting)", size=26)
    rm = [("Ready", lambda cx, cy: egg("EGG-MEADOW", cx, cy, 100)), ("Cross-fade 0.3 s", lambda cx, cy: group(egg("EGG-MEADOW", cx, cy, 100), opacity="0.4") + group(creature("CRT-003", "front", cx, cy + 50, 1.2), opacity="0.6")),
          ("Card (no shake, no flash, no rays)", lambda cx, cy: rect(cx - 120, cy - 80, 240, 170, 20, CREAM, INK, 3) + creature("CRT-003", "front", cx, cy + 20, 0.9) + text(cx, cy + 60, "Puddlet · NEW", size=18, family=DISPLAY, weight=600, anchor="middle"))]
    for i, (t, art) in enumerate(rm):
        x = 48 + i * 420
        b += rect(x, 860, 380, 240, 22, CREAM_50, INK, 3) + art(x + 190, 970) + text(x + 190, 1136, t, size=16, weight=900, anchor="middle")
        if i < 2:
            b += path(f"M{x + 390},980 l22,0 m-8,-8 l8,8 l-8,8", "none", MUTED, 3)
    b += rect(1320, 860, 552, 240, 22, CREAM_50, INK, 3) + display(1344, 900, "Rules", size=22)
    for i, r in enumerate(["No flashing faster than 3 Hz (UX-R-009).", "Skip appears after 0.5 s once a rarity was seen.", "Sound sting scales with real rarity; no near-miss.", "Server result arrives first; animation never waits", "on the network after the crack beat."]):
        b += text(1344, 940 + i * 30, r, size=16, weight=800)
    return write("screens/hatch-storyboard.svg", document(SW, SH, b, "EggVerse hatching storyboard", bg=CREAM))


def hatch_screens():
    files = []
    b = egg_inventory_body()
    files.append(screen("egg-inventory", "Egg inventory & details", "FUTURE", b, world("meadow", dim=True), note="Egg bag (G). Odds shown before hatching; hatching itself happens only at the Hatchery."))
    b = hatchery_body()
    hot("hatchery-panel", 290, 560, 440, 66, "hatch-confirm", "Hatch")
    files.append(screen("hatchery-panel", "Hatchery panel", "REDESIGN", b, world("hatchery", dim=True), note="Implemented: count, odds, single hatch, server-selected result. Egg tabs are future."))
    b = hatch_confirm_body()
    hot("hatch-confirm", 650, 440, 220, 60, "hatch-reveal", "Hatch!")
    files.append(screen("hatch-confirm", "Hatch confirmation", "FUTURE", b, world("hatchery", dim=True), note="Optional confirm for future multi-egg types; one tap to dismiss forever. Not required for the slice."))
    b = reveal_body("CRT-003")
    hot("hatch-reveal", 650, 642, 210, 54, "creature-details-equipped", "Equip Puddlet")
    files.append(screen("hatch-reveal", "Creature reveal — new discovery", "REDESIGN", b, world("hatchery", dim=True), note="Rays tinted by element; NEW! and Index toast only for a first discovery."))
    b = reveal_body("CRT-001", duplicate=True)
    files.append(screen("hatch-reveal-duplicate", "Creature reveal — duplicate", "FUTURE", b, world("hatchery", dim=True), note="Duplicates: calmer neutral rays, count shown; conversion is future (EGG_SYSTEM §10)."))
    files.append(storyboard())
    return files


# Customization, evolution, index, map ---------------------------------------------------------
def customization_body(preview=None, equipped=None):
    b = panel(80, 40, 1120, 650, "Style Studio", subtitle="Cosmetics are visual only — they never change power")
    b += tabs(110, 128, ["Skins", "Auras", "Trails", "Head", "Back"], 1, w=128)
    b += rect(110, 200, 480, 460, 24, "#EAF5DE", INK, 3) + ellipse(350, 600, 150, 24, "#CFE3BF")
    b += creature("CRT-003", "threeq", 350, 600, 2.4, aura=bool(preview or equipped))
    b += rect(128, 214, 150, 36, 18, CREAM_50, INK, 2) + text(203, 238, "Previewing" if preview and not equipped else "Equipped", size=15, weight=900, anchor="middle")
    b += icon_button(130, 590, 52, "back") + icon_button(528, 590, 52, "back").replace("M6,-8 L-3,0 L6,8", "M-6,-8 L3,0 L-6,8")
    b += text(350, 640, "drag / right stick to rotate", size=14, fill=MUTED, weight=900, anchor="middle")
    b += display(620, 222, "Auras", size=24) + text(1170, 222, "1 / 3 collected", size=16, fill=MUTED, weight=900, anchor="end") + progress_bar(620, 236, 550, 1 / 3, MEADOW, 12)
    items = [("Leaf Swirl", "Owned", leaf_swirl(0, 0, 1.7), "owned"), ("Ember Halo", "Reach Adult with Emberpup", circle(0, 0, 28, "none", AMBER, 5), "locked"), ("Bubble Ring", "Complete the Brook quests", circle(0, -6, 12, SKY_300, INK, 2) + circle(16, 10, 8, SKY_300, INK, 2), "locked")]
    for i, (nm, req, art, st) in enumerate(items):
        x = 620 + i * 186
        sel = (preview == nm) or (equipped == nm)
        b += rect(x, 262, 170, 210, 18, CREAM_50 if st == "owned" else "#EDE6D8", AMBER if sel else INK, 4 if sel else 2.5)
        b += group(art, f"translate({x + 85} 340)")
        if st == "locked":
            b += circle(x + 85, 340, 24, CREAM_50, INK, 2) + simple_icon("lock", x + 85, 340, 0.9)
        b += display(x + 14, 420, nm, size=18) + paragraph(x + 14, 444, req, size=13, fill=MUTED, max_chars=22)
        if equipped == nm:
            b += rect(x + 10, 272, 96, 26, 13, FOREST_600, INK, 2) + text(x + 58, 290, "Equipped", size=13, fill=WHITE, weight=900, anchor="middle")
    b += rect(620, 492, 550, 92, 18, CREAM_200, INK, 2) + display(640, 526, "Leaf Swirl", size=20) + text(640, 554, "Orbiting leaves around your creature. From the Bramble Knot chest.", size=14, fill=MUTED, weight=800)
    if equipped:
        b += button(620, 604, 270, 64, "Remove", "secondary") + button(900, 604, 270, 64, "Equipped ✓", "primary", "disabled")
    else:
        b += button(620, 604, 270, 64, "Cancel preview", "secondary") + button(900, 604, 270, 64, "Equip aura", "primary", icon="sparkle")
    return b


def evolution_body():
    b = panel(80, 40, 1120, 650, "Evolution Shrine", subtitle="Sproutling · Baby → Juvenile  (EVOLUTION_SYSTEM §4.1)")
    b += rect(110, 130, 500, 330, 24, "#EAF5DE", INK, 3) + creature("CRT-001", "front", 240, 400, 1.7)
    b += path("M330,300 l60,0 m-14,-14 l14,14 l-14,14", "none", INK, 5)
    juvenile = creature("CRT-001", "side", 0, 0, 2.2)
    import re

    juvenile = re.sub(r'fill="(?!none)[^"]*"', 'fill="#3E5A4B"', juvenile)
    b += group(juvenile, "translate(490 420)") + text(490, 448, "Juvenile — revealed on evolve", size=14, fill=MUTED, weight=900, anchor="middle")
    b += text(240, 440, "Baby · Lv 10", size=16, weight=900, anchor="middle")
    b += rect(640, 130, 530, 330, 24, CREAM_50, INK, 3) + display(664, 170, "Requirements", size=22)
    reqs = [("Level 10", True, "10 / 10"), ("300 Coins", True, "1,250 owned"), ("5 Evolution Essence", False, "3 / 5 · Where to get ›")]
    for i, (r, ok, prog) in enumerate(reqs):
        y = 200 + i * 74
        b += rect(664, y, 482, 60, 14, FOREST_100 if ok else CREAM_200, INK, 2) + circle(696, y + 30, 16, FOREST_600 if ok else CREAM_50, INK, 2)
        b += simple_icon("check" if ok else "lock", 696, y + 30, 0.6, WHITE if ok else INK) + text(724, y + 36, r, size=18, weight=900) + text(1130, y + 36, prog, size=15, fill=MUTED if ok else SKY_700, weight=900, anchor="end")
    b += rect(110, 480, 1060, 100, 18, CREAM_200, INK, 2) + display(134, 516, "Vine Call → Rank 2", size=20) + text(134, 546, "Ladder height ×2 and untangles Thick Brambles (a new capability, EVO-R-006).", size=16, weight=800)
    b += button(110, 604, 520, 64, "Evolve (needs 2 more Essence)", "primary", "disabled") + button(650, 604, 520, 64, "Close", "secondary")
    return b


def index_body(mode="grid"):
    b = panel(60, 30, 1160, 670, "Creature Index", subtitle="3 / 15 species discovered in Green Valley")
    b += tabs(90, 120, ["Green Valley", "Volcano Kingdom"], 0, w=200) + progress_bar(560, 140, 360, 3 / 15, MYSTIC, 16, label="20 %")
    b += rect(950, 118, 240, 52, 26, CREAM_50, INK, 2.5) + simple_icon("filter", 976, 144, 0.8) + text(998, 151, "Element · Rarity", size=16, weight=900)
    names = ["Sproutling", "Emberpup", "Puddlet", "Pebblit", "Breezle", "Glowcap", "Mossback", "Frostling", "Zappip", "Gliderwing", "Rivertail", "Cindermole", "Lumiwisp", "Voltstag", "Verdantis"]
    rar = ["Common"] * 5 + ["Uncommon"] * 4 + ["Rare"] * 3 + ["Epic"] * 2 + ["Legendary"]
    for i, nm in enumerate(names):
        x = 90 + (i % 8) * 140
        y = 196 + (i // 8) * 200
        known = i < 3
        sid = ["CRT-001", "CRT-002", "CRT-003"][i] if known else "CRT-00" + str(i % 3 + 1)
        b += rect(x, y, 128, 184, 16, CREAM_50 if known else "#E3DACA", AMBER if (mode != "grid" and i == 0) else INK, 4 if (mode != "grid" and i == 0) else 2)
        art = creature(sid, "threeq", x + 64, y + 118, 0.95)
        if not known:
            import re

            art = re.sub(r'fill="(?!none)[^"]*"', 'fill="#5C6B63"', art)
            art = re.sub(r'stroke="[^"]*"', 'stroke="#4A5650"', art)
            art = group(art, opacity="0.55")
        b += art + rarity_shape(rar[i], x + 108, y + 20, 8)
        b += text(x + 64, y + 150, nm if known else "???", size=15, weight=900, anchor="middle")
        b += text(x + 64, y + 172, f"#{i + 1:03d}", size=12, fill=MUTED, weight=900, anchor="middle")
    b += rect(90, 600, 1100, 80, 18, CREAM_200, INK, 2) + display(114, 634, "Milestones", size=18)
    for i, (n, rw) in enumerate([(3, "200 Coins"), (6, "400 Coins + 3 Essence"), (9, "600 Coins + 5 Essence"), (12, "800 Coins + Glimmer Stone")]):
        x = 260 + i * 230
        done = n <= 3
        b += circle(x, 640, 16, FOREST_600 if done else CREAM_50, INK, 2) + text(x, 646, str(n), size=14, fill=WHITE if done else INK, weight=900, anchor="middle") + text(x + 24, 646, rw, size=14, weight=900 if done else 800, fill=INK if done else MUTED)
    if mode == "species":
        b += scrim(1280, 720, 0.4) + panel(240, 90, 800, 560, "#001 Sproutling", subtitle="Nature · Common · Starter")
        b += rect(270, 180, 300, 300, 22, "#EAF5DE", INK, 3) + creature("CRT-001", "front", 420, 450, 2.2)
        b += paragraph(600, 210, "A seedling pup with a two-leaf sprout on its head that perks up when it's happy. Loves sunbeams.", size=17, max_chars=44)
        b += text(600, 320, "Found in: Meadow Egg", size=16, weight=900) + text(600, 350, "Stages seen: Baby ● Juvenile ○ Adult ○", size=16, weight=900)
        b += text(600, 380, "Mastery: 3 / 25 Vine Calls", size=16, weight=900) + progress_bar(600, 394, 400, 3 / 25, MEADOW, 12)
        b += button(270, 560, 360, 60, "Collection progress", "secondary", icon="star") + button(650, 560, 360, 60, "Close", "secondary")
    if mode == "progress":
        b += scrim(1280, 720, 0.4) + panel(240, 90, 800, 560, "Collection progress", subtitle="Encourages exploring — never daily pressure")
        for i, (z, n, t) in enumerate([("Sunrise Village & Sprout Path", 3, 3), ("Blossom Meadows", 0, 4), ("Babbling Brook", 0, 4), ("Pebble Quarry", 0, 3), ("Whisperwood Hollow", 0, 2)]):
            y = 190 + i * 70
            b += text(270, y, z, size=17, weight=900) + text(1010, y, f"{n} / {t}", size=16, weight=900, anchor="end") + progress_bar(270, y + 14, 740, n / t, MYSTIC if n else MYSTIC, 14)
        b += text(270, 560, "Counts are illustrative; species-per-zone comes from CREATURE_CATALOG.", size=14, fill=MUTED, weight=800)
        b += button(270, 580, 740, 56, "Back to Index", "secondary", icon="back")
    return b


def world_map_body(region=False):
    b = panel(40, 24, 1200, 676, "World Map", subtitle="Green Valley · 1 of 5 worlds")
    worlds = [("Green Valley", "Open", MEADOW, None), ("Volcano Kingdom", "Q-010 · Lv 20 · 10 species", CORAL, 0.3), ("Frozen Realm", "World 2 boss · Lv 30", SKY_300, 0), ("Sky Kingdom", "World 3 boss · Lv 40", "#C9F2E8", 0), ("Cosmic Universe", "World 4 boss · Lv 50", MYSTIC_300, 0)]
    for i, (nm, req, col, prog) in enumerate(worlds):
        y = 110 + i * 112
        open_ = prog is None
        b += rect(70, y, 300, 100, 18, col if open_ else "#E3DACA", AMBER if open_ else INK, 4 if open_ else 2)
        b += display(90, y + 38, nm, size=19) + text(90, y + 64, req, size=13, fill=INK if open_ else MUTED, weight=900)
        if not open_:
            b += simple_icon("lock", 344, y + 30, 0.7) + progress_bar(90, y + 76, 250, prog, MEADOW, 10)
    mx, my = 400, 110
    b += '<clipPath id="mapclip"><rect x="%d" y="%d" width="810" height="560" rx="22"/></clipPath><g clip-path="url(#mapclip)">' % (mx, my)
    b += rect(mx, my, 810, 560, 22, "#9CCB82")
    b += path(f"M{mx + 60},{my + 470} C{mx + 200},{my + 420} {mx + 260},{my + 330} {mx + 400},{my + 300} C{mx + 520},{my + 280} {mx + 600},{my + 180} {mx + 700},{my + 120}", "none", "#EAD6A8", 18)
    b += path(f"M{mx + 560},{my + 560} C{mx + 600},{my + 470} {mx + 700},{my + 420} {mx + 810},{my + 400}", "none", SKY, 22)
    zones = [("Sunrise Village", 120, 460, MEADOW_300, True), ("Sprout Path", 260, 380, "#D9EDC4", True), ("Blossom Meadows", 420, 270, "#F3D6E6", True), ("Babbling Brook", 660, 460, SKY_300, False),
             ("Pebble Quarry", 220, 170, "#E7D0A6", False), ("Whisperwood", 560, 140, "#9FC7B7", False), ("Ancient Ruins", 730, 240, "#CFCBC0", False), ("Windy Cliffs", 90, 260, "#E2DDF2", False), ("Thornroot Grove", 700, 80, "#B9A5D8", False)]
    for nm, zx, zy, col, found in zones:
        x, y = mx + zx, my + zy
        if region and nm == "Blossom Meadows":
            b += ellipse(x, y, 84, 54, "none", AMBER, 5)
        b += ellipse(x, y, 74, 44, col if found else "#7FA77A", INK, 2, opacity=1 if found else 0.85)
        if not found:
            b += simple_icon("lock", x, y - 6, 0.6, INK, "#E3DACA")
        b += text(x, y + (20 if not found else 6), nm, size=13, weight=900, anchor="middle")
    b += group(hatchery(0, 0, 0.08), f"translate({mx + 150} {my + 506})") + circle(mx + 66, my + 500, 12, AMBER, INK, 2.5) + text(mx + 66, my + 528, "You", size=12, weight=900, anchor="middle")
    b += "</g>" + rect(mx, my, 810, 560, 22, "none", INK, 3)
    b += rect(mx + 16, my + 16, 250, 40, 12, CREAM_50, INK, 2) + text(mx + 30, my + 42, "3 of 9 zones discovered", size=15, weight=900)
    if region:
        px = mx + 506
        b += rect(px, my + 270, 290, 280, 20, CREAM, INK, 3)
        b += display(px + 18, my + 308, "Blossom Meadows", size=21) + text(px + 18, my + 334, "Z-03 · first open zone", size=14, fill=MUTED, weight=900)
        b += text(px + 18, my + 366, "Eggs: Meadow · Puzzles 1/4", size=14, weight=900) + text(px + 18, my + 390, "Discoveries: 1 / 4 species", size=14, weight=900)
        b += text(px + 18, my + 416, "Windmills, berry bushes,", size=14, weight=800) + text(px + 18, my + 436, "Sprout Soil", size=14, weight=800)
        b += button(px + 18, my + 470, 254, 56, "Set as objective", "primary", icon="map", size=18)
        b += path(f"M{mx + 420},{my + 270} L{mx + 420 + 0},{my + 270}", "none", INK, 1)
    return b


def future_screens():
    files = []
    b = customization_body()
    hot("customization", 620, 262, 170, 210, "customization-preview", "Preview Leaf Swirl")
    files.append(screen("customization", "Style Studio", "FUTURE", b, world("meadow", dim=True), note="Leaf Swirl is implemented (Creatures panel → Aura). Style Studio itself is a future screen."))
    b = customization_body(preview="Leaf Swirl")
    hot("customization-preview", 900, 604, 270, 64, "customization-equipped", "Equip aura")
    files.append(screen("customization-preview", "Style Studio — preview", "FUTURE", b, world("meadow", dim=True), note="Preview is local; Equip sends a request and waits for the server."))
    b = customization_body(equipped="Leaf Swirl")
    files.append(screen("customization-equipped", "Style Studio — equipped", "FUTURE", b, world("meadow", dim=True)))
    files.append(screen("evolution", "Evolution Shrine", "FUTURE", evolution_body(), world("meadow", dim=True), note="Not implemented. Values from EVOLUTION_SYSTEM §4 (Proposed); no new currencies introduced."))
    b = index_body()
    hot("collection-index", 90, 196, 128, 184, "species-details", "Sproutling")
    files.append(screen("collection-index", "Creature Index", "FUTURE", b, world("meadow", dim=True), note="Undiscovered species are silhouettes; rarity shape is visible so collectors can plan."))
    b = index_body("species")
    hot("species-details", 270, 560, 360, 60, "collection-progress", "Collection progress")
    files.append(screen("species-details", "Species details", "FUTURE", b, world("meadow", dim=True)))
    files.append(screen("collection-progress", "Collection progress", "FUTURE", index_body("progress"), world("meadow", dim=True)))
    b = world_map_body()
    hot("world-map", 400 + 420 - 74, 110 + 270 - 44, 148, 88, "world-map-region", "Blossom Meadows")
    files.append(screen("world-map", "World map", "FUTURE", b, world("meadow", dim=True), note="World names and unlocks from WORLD_DESIGN §4; locked worlds show requirements, never Robux."))
    b = world_map_body(region=True)
    hot("world-map-region", 400 + 524, 110 + 470, 254, 56, "hud-exploration", "Set as objective")
    files.append(screen("world-map-region", "World map — region details", "FUTURE", b, world("meadow", dim=True)))
    return files


# Feedback / tutorial sheet ---------------------------------------------------------------------
def feedback_sheet():
    SW, SH = 1920, 1300
    b = rect(0, 0, SW, 110, 0, INK) + display(48, 64, "Tutorial & feedback moments", size=40, fill=CREAM_50) + text(48, 94, "One concept per prompt · pictogram + ≤ 10 words · celebrate success, soften failure", size=18, fill=MEADOW_300)
    b += group(status_tag(0, 0, "REDESIGN"), f"translate({SW - 440} 30)")
    moments = [
        ("Egg collected", "Pop + sparkle at the egg, toast, egg chip bumps.", toast(0, 0, 400, "+1 Meadow Egg · +5 Coins", "success")),
        ("Bag full", "Prompt reads 'Bag full'; no silent failure.", toast(0, 0, 400, "Bag full! Hatch some eggs.", "error")),
        ("Hatched", "Reveal card; Index toast only when new.", toast(0, 0, 400, "New species discovered!", "discovery", sub="Puddlet added to your Index")),
        ("Equipped", "Follower hops in beside the player; toast.", toast(0, 0, 400, "Puddlet is now following you!", "success")),
        ("Ability used", "Element burst at the target; ring cooldown.", toast(0, 0, 400, "Puddlet used Splash Jet!", "info", icon="sparkle")),
        ("Puzzle solved", "Bramble dissolves (0.8 s); goal advances.", toast(0, 0, 400, "The path is open!", "success", sub="Open the reward chest")),
        ("Reward", "Chest lid opens; coins fly to the chip.", toast(0, 0, 400, "+100 Coins · Leaf Swirl unlocked!", "reward")),
        ("Cosmetic", "Aura fades in on the follower.", toast(0, 0, 400, "Leaf Swirl equipped.", "success")),
        ("Locked", "Soft lock toast; no request sent.", toast(0, 0, 400, "Clear the Bramble Knot first.", "info", icon="lock")),
        ("Error", "Plain words, what to do next.", toast(0, 0, 400, "Couldn't hatch. Try again.", "error")),
        ("Reconnecting", "Badge + toast; inputs paused.", toast(0, 0, 400, "Reconnecting…", "info", icon="wifi")),
        ("Back online", "State refreshed from the server.", toast(0, 0, 400, "You're back! Progress saved.", "success")),
    ]
    for i, (t, d, art) in enumerate(moments):
        x = 48 + (i % 4) * 462
        y = 150 + (i // 4) * 220
        b += rect(x, y, 440, 200, 20, "#3E5A4B", INK, 3) + display(x + 20, y + 40, t, size=22, fill=CREAM_50) + text(x + 20, y + 68, d, size=15, fill=MEADOW_300, weight=800)
        b += group(art, f"translate({x + 20} {y + 100})")
    y = 840
    b += display(48, y, "First-session guidance (7 goals, from Objectives.luau)", size=26)
    goals = [("1", "Pick up a Meadow Egg", "egg"), ("2", "Hatch it at the Hatchery", "hatch"), ("3", "Equip your new friend", "paw"), ("4", "Use its ability on the Knot", "ability"), ("5", "Open the reward chest", "chest"), ("6", "Equip Leaf Swirl", "sparkle"), ("7", "Keep collecting!", "star")]
    for i, (n, t, ic) in enumerate(goals):
        x = 48 + i * 262
        b += rect(x, y + 30, 244, 170, 20, CREAM_50, INK, 3) + circle(x + 36, y + 66, 20, FOREST_600, INK, 2) + text(x + 36, y + 73, n, size=18, fill=WHITE, weight=900, anchor="middle")
        if ic == "egg":
            b += egg("EGG-MEADOW", x + 180, y + 90, 60)
        elif ic == "hatch":
            b += group(hatchery(0, 0, 0.2), f"translate({x + 180} {y + 130})")
        elif ic == "ability":
            b += bramble_knot(x + 180, y + 120, 0.5)
        else:
            b += simple_icon(ic, x + 180, y + 90, 1.6)
        b += paragraph(x + 20, y + 156, t, size=17, max_chars=24)
        if i < 6:
            b += path(f"M{x + 248},{y + 115} l10,0", "none", MUTED, 3)
    b += rect(48, 1090, 1824, 170, 20, CREAM_50, INK, 3) + display(72, 1130, "Guidance rules", size=22)
    rules = ["Goal card top-right, clear of chat; marker + distance in the world (Hatchery · 12 m).", "Never block input for > 3 s; tips disappear after the action is done.",
             "After reset or rejoin the goal is recomputed from saved state (Objectives.current).", "Returning players: tutorial tips are skipped; the goal card stays."]
    for i, r in enumerate(rules):
        b += circle(84 + (i % 2) * 900, 1162 + (i // 2) * 40, 5, FOREST_600) + text(100 + (i % 2) * 900, 1168 + (i // 2) * 40, r, size=17, weight=800)
    return write("screens/feedback-tutorial.svg", document(SW, SH, b, "EggVerse feedback and tutorial", bg=CREAM))


# Mobile & responsive ---------------------------------------------------------------------------
def phone_hud():
    PW, PH = 844, 390  # iPhone-class landscape, points
    S = 2
    b = '<defs><linearGradient id="psky" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#8FD3F2"/><stop offset="1" stop-color="#F4FBF4"/></linearGradient></defs>'
    b += rect(0, 0, PW, PH, 0, "url(#psky)") + path(f"M0,230 C200,200 400,240 {PW},210 L{PW},{PH} L0,{PH} Z", "#86C06A")
    b += path("M360,390 C390,330 410,290 422,240 C436,290 460,330 490,390 Z", "#EAD6A8") + group(hatchery(0, 0, 0.22), "translate(640 236)") + egg("EGG-MEADOW", 300, 300, 30)
    b += oak(60, 250, 0.55) + pine(780, 240, 0.45) + roblox_avatar(422, 350, 0.6) + puddlet("threeq", 470, 350, 0.42)
    inner = ""
    inner += rect(0, 0, 47, PH, 0, "#000", opacity=0.12) + text(24, 380, "safe", size=9, fill=INK, weight=900, anchor="middle")
    inner += rect(54, 6, 34, 34, 10, "#0B0F0D", opacity=0.5) + rect(94, 6, 34, 34, 10, "#0B0F0D", opacity=0.5)
    inner += objective_card(PW - 20 - 250, 46, 250, "Hatch your egg at the Hatchery.", marker="Hatchery · 12 m").replace('font-size="19"', 'font-size="15"')
    inner += group(currency(0, 0, 105) + currency(160, 0, 1, "egg", 50), "translate(140 6) scale(0.72)")
    inner += circle(130, 330, 50, WHITE, opacity=0.18) + circle(130, 330, 22, WHITE, opacity=0.35) + text(130, 394, "", size=1)
    inner += circle(PW - 70, PH - 62, 36, WHITE, opacity=0.3) + text(PW - 70, PH - 56, "Jump", size=11, fill=INK, weight=900, anchor="middle")
    inner += group(ability_button(0, 0, "CRT-003", "Water", "Splash Jet", "ready", hint=None, size=112), f"translate({PW - 168} {PH - 190}) scale(0.64)")
    inner += group(icon_button(0, 0, 64, "paw", label="Creatures", dark=True), f"translate({PW - 230} {PH - 82}) scale(0.78)")
    inner += interaction_prompt(0, 0, "Hatch", "Hatchery", device="touch").replace("", "")
    inner = inner.replace(interaction_prompt(0, 0, "Hatch", "Hatchery", device="touch"), group(interaction_prompt(0, 0, "Hatch", "Hatchery", device="touch"), "translate(250 150) scale(0.8)"))
    b += inner
    b += rect(PW - 47, 0, 47, PH, 0, "#000", opacity=0.05)
    return document(PW * S, PH * S, group(b, f"scale({S})"), "EggVerse phone HUD")


def responsive_sheet():
    SW, SH = 1920, 1500
    b = rect(0, 0, SW, 110, 0, INK) + display(48, 64, "Responsive layouts", size=40, fill=CREAM_50) + text(48, 94, "Anchors + scale, not fixed pixels · desktop · laptop · phone · tablet · controller", size=18, fill=MEADOW_300)
    b += group(status_tag(0, 0, "REDESIGN"), f"translate({SW - 440} 30)")

    def frame(x, y, w, h, label, sub, layout):
        out = rect(x, y, w, h, 14, "#A9D39A", INK, 3) + rect(x, y, w, h * 0.45, 14, "#CDEBF5")
        out += layout(x, y, w, h)
        out += display(x, y + h + 34, label, size=22) + text(x, y + h + 60, sub, size=15, fill=MUTED, weight=800)
        return out

    def desktop(x, y, w, h, s=1.0):
        o = rect(x + 6, y + 6, 70 * s, 26 * s, 6, "#0B0F0D", opacity=0.45)
        o += rect(x + w - 8 - 200 * s, y + 36 * s, 200 * s, 56 * s, 10, HUD_BG)
        o += rect(x + 10, y + h - 96 * s, 90 * s, 24 * s, 12 * s, HUD_BG) + rect(x + 10, y + h - 66 * s, 90 * s, 24 * s, 12 * s, HUD_BG) + rect(x + 10, y + h - 36 * s, 120 * s, 24 * s, 12 * s, HUD_BG)
        o += circle(x + w - 50 * s, y + h - 50 * s, 36 * s, el_fill("Water"), INK, 2) + rect(x + w - 140 * s, y + h - 70 * s, 50 * s, 50 * s, 14 * s, HUD_BG)
        o += rect(x + w / 2 - 140 * s, y + h / 2 - 110 * s, 280 * s, 220 * s, 14, CREAM, INK, 2) + text(x + w / 2, y + h / 2, "Panel ≤ 620 wide", size=13 * s + 3, weight=900, anchor="middle")
        return o

    b += frame(48, 160, 800, 450, "Desktop 1920 × 1080", "UIScale 1.5 of the 1280×720 reference; panels max 620 logical px", lambda x, y, w, h: desktop(x, y, w, h, 1.4))
    b += frame(900, 160, 560, 315, "Laptop 1280 × 720", "Reference size (UIScale 1.0); guide column 340 wide", lambda x, y, w, h: desktop(x, y, w, h, 1.0))

    def phone(x, y, w, h):
        o = rect(x, y, 22, h, 0, "#000", opacity=0.15)
        o += rect(x + w - 8 - 150, y + 26, 150, 44, 10, HUD_BG)
        o += rect(x + 30, y + h - 74, 70, 20, 10, HUD_BG) + rect(x + 30, y + h - 48, 70, 20, 10, HUD_BG)
        o += circle(x + 90, y + h - 80, 34, WHITE, opacity=0.25) + circle(x + w - 46, y + h - 40, 26, WHITE, opacity=0.35) + circle(x + w - 108, y + h - 96, 36, el_fill("Water"), INK, 2)
        o += rect(x + w - 168, y + h - 52, 42, 42, 12, HUD_BG)
        return o

    b += frame(1500, 160, 372, 172, "Phone landscape 844 × 390 pt", "Compact: touch-first sizes (see phone HUD)", phone)

    def tablet(x, y, w, h):
        o = rect(x + w - 8 - 190, y + 30, 190, 58, 10, HUD_BG)
        o += rect(x + 12, y + h - 80, 90, 24, 12, HUD_BG) + rect(x + 12, y + h - 50, 90, 24, 12, HUD_BG)
        o += circle(x + w - 56, y + h - 56, 40, el_fill("Water"), INK, 2) + rect(x + w - 156, y + h - 80, 56, 56, 14, HUD_BG) + circle(x + 110, y + h - 110, 50, WHITE, opacity=0.2)
        return o

    b += frame(900, 560, 560, 420, "Tablet landscape 1180 × 820 pt", "Regular: desktop layout + touch controls; 2 inventory columns more", tablet)

    def controller(x, y, w, h):
        o = desktop(x, y, w, h, 1.0)
        o += rect(x + w / 2 - 128, y + h / 2 - 80, 80, 90, 10, CREAM_50, INK, 2) + focus_ring(x + w / 2 - 128, y + h / 2 - 80, 80, 90, 10)
        o += gamepad_glyph(x + 20, y + 20, "A", MEADOW, 26) + gamepad_glyph(x + 52, y + 20, "B", CORAL, 26)
        return o

    b += frame(48, 700, 800, 450, "Controller (TV, 10-ft)", "Focus ring + glyphs; text +10 %; B always backs out; no hover-only info", lambda x, y, w, h: controller(x, y, w, h))
    b += rect(1500, 440, 372, 700, 20, CREAM_50, INK, 3) + display(1524, 484, "Adaptation rules", size=22)
    rules = ["Anchor HUD to corners with AnchorPoint; never absolute centre-offsets.", "UIScale = clamp(viewportHeight / 720, 0.75, 1.6); compact uses its own touch-sized tokens.",
             "Touch targets ≥ 44 pt physical; ability ≥ 72 pt on phones.", "Respect ScreenInsets.CoreUISafeInsets and device notches.", "Panels: width = min(620, 90 % of screen); scroll content, not panels.",
             "Inventory columns: 4 compact · 6 regular · 8 wide (UIGridLayout + AspectRatio).", "Text uses AutomaticSize + TextWrapped; test at 150 % text scale.", "Only the active input's hints are drawn (PreferredInput)."]
    yy = 524
    for r in rules:
        b += circle(1532, yy - 6, 5, FOREST_600) + paragraph(1546, yy, r, size=15, max_chars=36)
        yy += 22 * (len(r) // 36 + 1) + 20
    b += text(48, 1260, "Representative only: exact phone safe areas vary by device; verify on real phones (outstanding owner test).", size=16, fill=MUTED, weight=800)
    return write("screens/responsive-layouts.svg", document(SW, SH, b, "EggVerse responsive layouts", bg=CREAM))


def build():
    HOTSPOTS.clear()
    files = []
    files += hud_screens()
    files += inventory_screens()
    files += hatch_screens()
    files += future_screens()
    files.append(feedback_sheet())
    files.append(write("screens/hud-phone.svg", phone_hud()))
    files.append(responsive_sheet())
    files.append(comparison())
    with open(os.path.join(ROOT, "prototype", "hotspots.json"), "w", encoding="utf-8") as fh:
        json.dump(HOTSPOTS, fh, indent=1)
    return files


# Before / after ---------------------------------------------------------------------------------
def comparison():
    """Schematic of the CURRENT slice (redrawn from Theme.luau + Studio captures P5_Current_View / P5_Aerial_Valley,
    2026-12-15; the raw captures are not stored in the repo) next to the proposed direction."""
    SW, SH = 2400, 1500
    b = rect(0, 0, SW, 110, 0, INK) + display(48, 64, "Quality review — current slice vs. proposed direction", size=40, fill=CREAM_50)
    b += text(48, 94, "Left: schematic of what Studio shows today (not a screenshot). Right: Prompt 05 direction. Gameplay unchanged.", size=18, fill=MEADOW_300)
    # current HUD schematic
    x0, y0 = 48, 150
    b += rect(x0, y0, 1120, 630, 18, "#9CC9E6", INK, 3) + rect(x0, y0 + 330, 1120, 300, 0, "#6FA35A") + rect(x0 + 160, y0 + 330, 800, 40, 0, "#8FA6B5")
    for i in range(6):
        b += rect(x0 + 120 + i * 150, y0 + 300 - (i % 2) * 30, 110, 60 + (i % 2) * 30, 8, "#7F9EB0", INK, 1.5)  # cube rocks
    b += circle(x0 + 620, y0 + 470, 26, "#5CC85C", INK, 2) + text(x0 + 620, y0 + 520, "ball follower", size=13, weight=900, anchor="middle")
    b += rect(x0 + 20, y0 + 470, 200, 50, 12, "#1B2635") + text(x0 + 40, y0 + 503, "Coins 125", size=18, fill=WHITE, family=DISPLAY, weight=400)
    b += rect(x0 + 20, y0 + 530, 200, 50, 12, "#1B2635") + text(x0 + 40, y0 + 563, "Eggs 0/50", size=18, fill=WHITE, family=DISPLAY, weight=400)
    b += rect(x0 + 760, y0 + 20, 340, 100, 12, "#1B2635") + text(x0 + 780, y0 + 60, "Objective", size=16, fill="#C9D4E3") + text(x0 + 780, y0 + 92, "Go to the Bramble Knot…", size=18, fill=WHITE)
    b += rect(x0 + 960, y0 + 500, 130, 110, 14, "#3B4A5E", "#0E151F", 2) + text(x0 + 1025, y0 + 565, "Ability", size=16, fill=WHITE, anchor="middle")
    b += rect(x0 + 40, y0 + 20, 260, 36, 18, CORAL) + text(x0 + 56, y0 + 45, "CURRENT (schematic)", size=16, fill=WHITE, weight=900)
    # proposed (scaled screen render)
    b += f'<image href="../previews/screens__hud-established.png" x="{1232}" y="{y0}" width="1120" height="630"/>'
    b += rect(1232, y0, 1120, 630, 18, "none", INK, 3) + rect(1272, y0 + 20 + 50, 230, 36, 18, FOREST_600) + text(1288, y0 + 95, "PROPOSED", size=16, fill=WHITE, weight=900)
    rows = [
        ("HUD panels", "Dark slate #1B2635 with white text; generic", "Deep-forest HUD chips + cream panels (ART_DIRECTION §7 restored)"),
        ("Typography", "Fredoka One everywhere, one weight", "Fredoka (display) + Nunito (body); 9 type styles, body ≥ 18"),
        ("Buttons", "Flat rounded rectangles; default Roblox selection only", "Primary / secondary / reward; 7 states incl. focus + loading"),
        ("Ability", "Rectangular button with text + countdown", "112 px round button, element icon, cooldown ring + seconds, key hint"),
        ("Rarity", "Text label (rarity · element); no shape icon", "Shape + label + colour (circle, rounded square, diamond, hexagon, star)"),
        ("Creature", "Ball-shaped follower", "Species silhouettes: bean, puffball, droplet (concept sheets)"),
        ("Environment", "Square island edge, uniform hills, slab cliffs, blue-grey cubes", "Organic shoreline, layered hills, rounded strata, mossy rocks"),
        ("Brand", "None in game", "Hatch Orbit emblem + EggVerse wordmark + game icon"),
    ]
    y = 840
    b += rect(48, y, 2304, 620, 18, CREAM_50, INK, 3)
    b += text(80, y + 50, "Area", size=18, weight=900) + text(420, y + 50, "Today", size=18, weight=900, fill=CORAL_700) + text(1300, y + 50, "Proposed", size=18, weight=900, fill=FOREST_600)
    for i, (a, c, p) in enumerate(rows):
        yy = y + 110 + i * 62
        b += line(72, yy - 36, 2328, yy - 36, CREAM_300, 1.5) + text(80, yy, a, size=18, weight=900) + text(420, yy, c, size=17, weight=800) + text(1300, yy, p, size=17, weight=800)
    return write("screens/before-after.svg", document(SW, SH, b, "EggVerse before/after", bg=CREAM))
