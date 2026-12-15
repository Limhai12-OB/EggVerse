"""03 — UI component library: every reusable component with its interaction states."""

from __future__ import annotations

from art import egg, leaf_swirl
from ev import (
    AMBER, CREAM, CREAM_50, CREAM_200, FOREST_600, INK, MUTED, RARITIES, display, document, element_icon, gamepad_glyph,
    key_cap, path, rect, sheet_header, simple_icon, text, write, ELEMENTS, MEADOW, SKY, MYSTIC,
)
from ui import (
    ability_button, button, close_button, creature_card, currency, egg_card, element_chip, empty_state, focus_ring, icon_button,
    interaction_prompt, item_slot, lock_overlay, marker, objective_card, panel, progress_bar, rarity_badge, reward_card, spinner,
    tabs, toast, tooltip, xp_bar,
)

STATES = ["default", "hover", "pressed", "focused", "selected", "disabled", "loading"]


def actions_sheet():
    W, H = 1920, 1500
    b = sheet_header(W, "Components — actions & navigation", "Buttons, icon buttons, tabs, key hints · every interaction state", "DIRECTION", "03 · UI COMPONENTS / ACTIONS")
    b += rect(0, 110, W, 1390, 0, CREAM)
    y = 170
    for col, st in enumerate(STATES):
        b += text(330 + col * 228, y, st, size=16, fill=MUTED, weight=900, anchor="middle")
    for row, (kind, label) in enumerate([("primary", "Hatch"), ("secondary", "Close"), ("reward", "Claim"), ("danger", "Release")]):
        yy = y + 40 + row * 110
        b += display(48, yy + 36, f"Button / {kind}", size=20)
        for col, st in enumerate(STATES):
            b += button(240 + col * 228, yy, 180, 56, "Hatching…" if st == "loading" else label, kind, st)
    yy = y + 500
    b += display(48, yy, "Icon buttons (≥ 44 px; HUD 64 px; labelled)", size=22)
    for i, st in enumerate(["default", "hover", "pressed", "focused", "disabled"]):
        b += icon_button(60 + i * 120, yy + 30, 64, "paw", st, label="Creatures", dark=True)
        b += text(92 + i * 120, yy + 124, st, size=14, fill=MUTED, weight=900, anchor="middle")
    b += icon_button(700, yy + 30, 64, "book", "default", label="Index", dark=True, badge="3")
    b += icon_button(790, yy + 30, 64, "gear", "default", label="Settings", dark=True)
    b += icon_button(880, yy + 30, 64, "map", "default", label="Map", dark=True, hint="M")
    b += close_button(990, yy + 38) + close_button(1060, yy + 38, "focused")
    b += text(1040, yy + 124, "Close (48) + focus", size=14, fill=MUTED, weight=900, anchor="middle")
    b += icon_button(1160, yy + 38, 48, "back") + text(1184, yy + 124, "Back", size=14, fill=MUTED, weight=900, anchor="middle")
    yy += 190
    b += display(48, yy, "Tabs / segmented navigation (LB / RB on gamepad)", size=22)
    b += tabs(60, yy + 30, ["All", "Nature", "Fire", "Water"], 0, w=140)
    b += tabs(720, yy + 30, ["Skins", "Auras", "Trails", "Hats"], 1, w=130)
    b += gamepad_glyph(1300, yy + 34, "LB", CREAM_200, 36) + gamepad_glyph(1344, yy + 34, "RB", CREAM_200, 36)
    yy += 140
    b += display(48, yy, "Input hints — shown only for the active device (UserInputService.PreferredInput)", size=22)
    b += key_cap(60, yy + 30, "E", 40) + key_cap(110, yy + 30, "Q", 40) + key_cap(160, yy + 30, "C", 40) + key_cap(210, yy + 30, "Esc", 40).replace('font-size="22.0"', 'font-size="15"')
    b += text(150, yy + 104, "Keyboard: key caps", size=15, fill=MUTED, weight=900, anchor="middle")
    for i, (g, col) in enumerate([("A", MEADOW), ("B", "#F28C68"), ("X", SKY), ("Y", AMBER)]):
        b += gamepad_glyph(330 + i * 52, yy + 30, g, col, 40)
    b += text(430, yy + 104, "Gamepad: face buttons", size=15, fill=MUTED, weight=900, anchor="middle")
    b += text(560, yy + 60, "Touch: no hints; larger targets (56 px primary).", size=17, fill=INK, weight=800)
    b += interaction_prompt(1100, yy + 20, "Pick up", "Meadow Egg", "E", "keyboard", hold=0.6)
    b += interaction_prompt(1360, yy + 20, "Hatch", "Hatchery", "A", "gamepad")
    b += interaction_prompt(1620, yy + 20, "Open", "Reward Chest", device="touch").replace('width="230"', 'width="230"')
    yy += 150
    b += display(48, yy, "Focus order (controller): visible ring, logical left→right, top→bottom; B always backs out", size=22)
    for i in range(4):
        b += rect(60 + i * 200, yy + 30, 170, 60, 14, CREAM_50, INK, 2.5) + text(145 + i * 200, yy + 68, f"Item {i + 1}", size=18, anchor="middle")
        if i < 3:
            b += path(f"M{235 + i*200},{yy + 60} l20,0 m-8,-8 l8,8 l-8,8", "none", MUTED, 3)
    b += focus_ring(260, yy + 30, 170, 60, 14)
    return document(W, H, b, "EggVerse components — actions")


def data_sheet():
    W, H = 1920, 1560
    b = sheet_header(W, "Components — data & collection", "Currency, XP & progress, rarity, cards, slots, grids, locked and reward states", "DIRECTION", "03 · UI COMPONENTS / DATA")
    b += rect(0, 110, W, 1450, 0, CREAM)
    y = 160
    b += display(48, y, "Currency indicators (HUD chips)", size=22)
    b += currency(60, y + 24, 1250) + currency(260, y + 24, 105, delta="+100") + currency(560, y + 24, 12, "egg", 50) + currency(760, y + 24, 50, "egg", 50, state="full")
    b += display(1100, y, "Experience & progress", size=22)
    b += xp_bar(1110, y + 34, 360, 4, 0.62, dark=False) + progress_bar(1520, y + 38, 340, 0.45, MEADOW, 16, label="Collection 3 / 15")
    b += progress_bar(1110, y + 90, 360, 0.8, MYSTIC, 12, label="Hatch Luck (future)") + progress_bar(1520, y + 90, 340, 1, AMBER, 12, label="Ready to evolve! (future)")
    y = 330
    b += display(48, y, "Rarity badges · element chips", size=22)
    for i, r in enumerate(RARITIES):
        b += rarity_badge(60 + i * 170, y + 24, r)
        b += rarity_badge(60 + i * 60, y + 74, r, compact=True)
    for i, e in enumerate(["Nature", "Fire", "Water", "Ice", "Earth"]):
        b += element_chip(940 + i * 150, y + 24, e)
    for i, e in enumerate(["Nature", "Fire", "Water"]):
        b += element_chip(940 + i * 150, y + 74, e, dark=True)
    y = 470
    b += display(48, y, "Creature card — default · selected · equipped · focused · new · locked (silhouette)", size=22)
    specs = [("default", "CRT-001", "Sproutling", "Nature", False), ("selected", "CRT-002", "Emberpup", "Fire", False), ("equipped", "CRT-003", "Puddlet", "Water", True),
             ("focused", "CRT-001", "Sproutling", "Nature", False), ("new", "CRT-002", "Emberpup", "Fire", False), ("disabled", "CRT-003", "???", "Water", False)]
    for i, (st, sid, nm, el, aura) in enumerate(specs):
        b += creature_card(60 + i * 300, y + 30, sid, nm, el, "Common", 4 + i, "default" if st == "new" else st, aura=aura, new=st == "new")
        b += text(160 + i * 300, y + 310, st, size=15, fill=MUTED, weight=900, anchor="middle")
    y = 830
    b += display(48, y, "Egg card · item slots · inventory grid", size=22)
    b += egg_card(60, y + 30, "EGG-MEADOW", "Meadow Egg", 3, state="selected") + egg_card(270, y + 30, "EGG-BROOK", "Brook Egg", 0)
    slots = [("default", egg("EGG-MEADOW", 542, y + 72, 52)), ("selected", leaf_swirl(642, y + 72, 0.45)), ("empty", ""), ("locked", egg("EGG-GLIMMER", 842, y + 72, 52)), ("focused", egg("EGG-BURROW", 942, y + 72, 52))]
    for i, (st, art) in enumerate(slots):
        b += item_slot(500 + i * 100, y + 30, 84, art, st, label=st)
    gx, gy = 1040, y + 30
    b += rect(gx - 16, gy - 12, 820, 300, 18, CREAM_200, INK, 2)
    for r_ in range(2):
        for c_ in range(6):
            b += item_slot(gx + c_ * 132, gy + r_ * 140, 116, egg("EGG-MEADOW", gx + c_ * 132 + 58, gy + r_ * 140 + 58, 66) if (r_ * 6 + c_) < 7 else "", "default" if (r_ * 6 + c_) < 7 else "empty")
    b += rect(gx + 800, gy, 10, 270, 5, CREAM_50, INK, 1.5) + rect(gx + 800, gy, 10, 100, 5, INK)
    b += text(gx, gy + 300, "Grid: UIGridLayout, 6 columns desktop / 4 mobile, scrolls vertically; scrollbar always visible.", size=14, fill=MUTED, weight=800)
    y = 1180
    b += display(48, y, "Locked content · reward card · tooltip", size=22)
    b += lock_overlay(60, y + 30, 260, 240, "Evolve 3 creatures to Adult", 0.33)
    b += reward_card(350, y + 30) + reward_card(600, y + 30, title="100 Coins", sub="Reward Chest", art=simple_icon("chest", 710, y + 122, 3.2), claimed=True)
    b += tooltip(870, y + 40, "Splash Jet", "Sprays water that wilts brambles. Cooldown 5 s, range 14 studs.", w=330)
    b += display(1260, y + 40, "Rules", size=20)
    for i, r in enumerate(["Locked items always state the requirement + progress.", "No Robux price tags anywhere in MVP UI.", "Tooltips never hold the only copy of information", "(controller/touch have no hover)."]):
        b += text(1260, y + 76 + i * 28, r, size=16, fill=INK, weight=800)
    return document(W, H, b, "EggVerse components — data")


def feedback_sheet():
    W, H = 1920, 1380
    b = sheet_header(W, "Components — feedback, dialogs & HUD controls", "Ability buttons, cooldowns, objective cards, toasts, dialogs, empty / loading / error", "DIRECTION", "03 · UI COMPONENTS / FEEDBACK")
    b += rect(0, 110, W, 1270, 0, "#3E5A4B")
    y = 160
    b += display(48, y, "Ability button (112 px) — none · ready · target in range · cooldown 70 % · 30 % · gamepad", size=22, fill=CREAM_50)
    states = [(None, None, "No creature", "none", 0), ("CRT-001", "Nature", "Vine Call", "ready", 0), ("CRT-003", "Water", "Splash Jet", "target", 0),
              ("CRT-002", "Fire", "Ember Snap", "cooldown", 0.7), ("CRT-002", "Fire", "Ember Snap", "cooldown", 0.3)]
    for i, (sid, el, nm, st, cd) in enumerate(states):
        b += ability_button(80 + i * 190, y + 40, sid, el, nm, st, cd)
    b += ability_button(80 + 5 * 190, y + 40, "CRT-001", "Nature", "Vine Call", "ready", device="gamepad")
    b += objective_card(1260, y + 30, 600, "Go to the Bramble Knot and use Splash Jet on it.", marker="Bramble Knot · 24 m", highlight=True, step="Step 5 of 7")
    y = 400
    b += display(48, y, "Notifications (max 2 visible, newest on top, errors first, 3.2 s)", size=22, fill=CREAM_50)
    b += toast(60, y + 30, 440, "+1 Meadow Egg · +5 Coins", "success")
    b += toast(60, y + 110, 440, "Bag full! Hatch some eggs.", "error")
    b += toast(540, y + 30, 460, "Leaf Swirl unlocked!", "reward", sub="Equip it in Creatures")
    b += toast(540, y + 130, 460, "New species discovered!", "discovery", sub="Puddlet added to your Index")
    b += toast(1040, y + 30, 420, "Reconnecting…", "info", icon="wifi")
    b += toast(1040, y + 110, 420, "Clear the Bramble Knot first.", "info", icon="lock")
    b += marker(1640, y + 160, "Hatchery", 12)
    y = 680
    b += display(48, y, "Dialogs — panel · confirmation", size=22, fill=CREAM_50)
    b += panel(60, y + 30, 620, 380, "My Creatures (3/100)", subtitle="Sort: Newest · Filter: All")
    b += rect(90, y + 140, 560, 230, 16, CREAM_200, INK, 2) + text(370, y + 260, "content area (ScrollingFrame)", size=18, fill=MUTED, anchor="middle")
    cx = 740
    b += panel(cx, y + 30, 560, 380, "Hatch this egg?", close=False)
    b += egg("EGG-MEADOW", cx + 110, y + 190, 110) + text(cx + 200, y + 160, "Meadow Egg (you have 3)", size=19) + text(cx + 200, y + 190, "Sproutling 40% · Emberpup 40%", size=16, fill=MUTED) + text(cx + 200, y + 214, "Puddlet 20%", size=16, fill=MUTED)
    b += text(cx + 200, y + 250, "Free · no timer · 1 egg is used", size=16, fill=FOREST_600, weight=900)
    b += button(cx + 30, y + 320, 240, 60, "Not now", "secondary") + button(cx + 290, y + 320, 240, 60, "Hatch!", "primary")
    b += text(cx + 280, y + 446, "Confirmation only where an action consumes something.", size=15, fill=CREAM_50, weight=800, anchor="middle")
    y = 1130
    b += display(48, y, "Empty · loading · error states", size=22, fill=CREAM_50)
    b += empty_state(60, y + 30, 520, 200, "No creatures yet", "Hatch your first egg at the Hatchery.", art=egg("EGG-MEADOW", 320, y + 80, 60))
    b += rect(620, y + 30, 520, 200, 20, CREAM_50, tok_border(), 3) + spinner(880, y + 100, 22, FOREST_600) + text(880, y + 170, "Loading your creatures…", size=18, anchor="middle")
    b += rect(1180, y + 30, 640, 200, 20, CREAM_50, "#B8463A", 3) + simple_icon("warning", 1230, y + 90, 1.6) + text(1270, y + 98, "Couldn't reach the server.", size=20, weight=900)
    b += text(1270, y + 126, "Your progress is safe. Try again in a moment.", size=16, fill=MUTED) + button(1270, y + 150, 200, 52, "Try again", "secondary")
    return document(W, H, b, "EggVerse components — feedback")


def tok_border():
    return "#E6D3AE"


def build():
    return [
        write("components/components-actions.svg", actions_sheet()),
        write("components/components-data.svg", data_sheet()),
        write("components/components-feedback.svg", feedback_sheet()),
    ]
