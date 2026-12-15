"""Reusable UI components (UI_DESIGN_SYSTEM §5). Each function draws one component at (x, y).

States: default · hover · pressed · focused · selected · disabled · loading. Focus = 3 px amber ring
+ 2 px ink inner ring (visible on light and dark). Sizes are logical px at the 1280×720 reference.
"""

from __future__ import annotations

import math

from art import creature, egg, leaf_swirl
from ev import (
    AMBER, AMBER_300, AMBER_700, CORAL_300, CORAL_700, CREAM, CREAM_50, CREAM_200, CREAM_300, DISPLAY, FOREST, FOREST_100,
    FOREST_600, FOREST_700, INK, MEADOW, MEADOW_300, MUTED, MYSTIC, MYSTIC_300, MYSTIC_700, NEUTRAL_300, SKY, SKY_300, SKY_700,
    WHITE, circle, coin_icon, display, egg_icon, el_fill, el_ink, element_icon, ellipse, gamepad_glyph, group, key_cap, line,
    paragraph, path, polygon, rar_fill, rar_ink, rarity_shape, rect, simple_icon, text, tok,
)

HUD_BG = tok("color.surface.hud")


def focus_ring(x, y, w, h, r):
    return rect(x - 6, y - 6, w + 12, h + 12, r + 6, "none", AMBER, 3) + rect(x - 2.5, y - 2.5, w + 5, h + 5, r + 2.5, "none", INK, 2)


def spinner(cx, cy, r=10, color=INK):
    return circle(cx, cy, r, "none", color, 3, opacity=0.25) + path(f"M{cx},{cy - r} A{r},{r} 0 0 1 {cx + r},{cy}", "none", color, 3.4)


BUTTON = {
    "primary": {"bg": FOREST_600, "hover": FOREST, "pressed": FOREST_700, "text": WHITE, "border": INK},
    "secondary": {"bg": CREAM_50, "hover": CREAM_200, "pressed": CREAM_300, "text": INK, "border": INK},
    "reward": {"bg": AMBER, "hover": AMBER_300, "pressed": "#E2AE3B", "text": INK, "border": INK},
    "danger": {"bg": CREAM_50, "hover": CORAL_300, "pressed": CORAL_300, "text": CORAL_700, "border": CORAL_700},
}


def button(x, y, w, h, label, kind="primary", state="default", icon=None, hint=None, size=None):
    k = BUTTON[kind]
    size = size or (22 if h >= 52 else 19)
    r = min(16, h / 2)
    if state == "disabled":
        bg, fg, border = NEUTRAL_300, MUTED, MUTED
    else:
        bg = {"hover": k["hover"], "pressed": k["pressed"]}.get(state, k["bg"])
        fg, border = k["text"], k["border"]
    dy = 2 if state == "pressed" else 0
    out = ""
    if state != "pressed" and state != "disabled":
        out += rect(x, y + 5, w, h, r, INK, opacity=0.9)
    out += rect(x, y + dy, w, h, r, bg, border, 3)
    if state not in ("disabled", "pressed"):
        out += rect(x + 8, y + dy + 6, w - 16, h * 0.28, h * 0.14, WHITE, opacity=0.18)
    cx = x + w / 2
    if state == "loading":
        out += spinner(cx - len(label) * size * 0.27 - 14, y + h / 2 + dy, 9, fg)
    if icon:
        out += simple_icon(icon, x + 30, y + h / 2 + dy, 0.85, fg if kind != "secondary" else INK, bg)
        cx += 14
    out += text(cx, y + h / 2 + size * 0.36 + dy, label, size=size, fill=fg, family=DISPLAY, weight=600, anchor="middle")
    if hint:
        out += key_cap(x - 10, y - 12 + dy, hint, 28) if len(hint) <= 3 else ""
    if state == "focused":
        out += focus_ring(x, y, w, h, r)
    if state == "selected":
        out += rect(x - 4, y - 4 + dy, w + 8, h + 8, r + 4, "none", AMBER, 4)
    return out


def icon_button(x, y, size, icon, state="default", label=None, dark=False, badge=None, hint=None):
    bg = HUD_BG if dark else CREAM_50
    fg = CREAM_50 if dark else INK
    if state == "disabled":
        bg, fg = NEUTRAL_300, MUTED
    if state == "hover":
        bg = "#3B5248" if dark else CREAM_200
    dy = 2 if state == "pressed" else 0
    out = rect(x, y + 4, size, size, size * 0.3, INK, opacity=0.5 if dark else 0.85) if state != "pressed" else ""
    out += rect(x, y + dy, size, size, size * 0.3, bg, INK, 3, opacity=0.94 if dark else None)
    out += simple_icon(icon, x + size / 2, y + size / 2 + dy - (7 if label else 0), size / 44, fg, "#4A6A5A" if dark else CREAM_200)
    if label:
        out += text(x + size / 2, y + size - 9 + dy, label, size=13, fill=fg, weight=900, anchor="middle")
    if badge:
        out += circle(x + size - 4, y + 4, 11, CORAL_700, CREAM_50, 2.5) + text(x + size - 4, y + 9, badge, size=13, fill=WHITE, weight=900, anchor="middle")
    if hint:
        out += key_cap(x - 8, y - 10, hint, 26)
    if state == "focused":
        out += focus_ring(x, y, size, size, size * 0.3)
    return out


def close_button(x, y, state="default"):
    return icon_button(x, y, 48, "close", state)


def hud_pill(x, y, w, h=48):
    return rect(x, y + 3, w, h, h / 2, INK, opacity=0.35) + rect(x, y, w, h, h / 2, HUD_BG, "#1A2822", 2.5, opacity=0.9)


def currency(x, y, amount, kind="coin", cap=None, w=None, state="default", delta=None):
    label = f"{amount:,}" if cap is None else f"{amount}/{cap}"
    if state == "full":
        label += "  Full"
    w = w or max(120, 64 + len(label) * 15)
    out = hud_pill(x, y, w)
    if kind == "coin":
        out += coin_icon(x + 25, y + 24, 14)
    else:
        out += egg_icon(x + 25, y + 24, 0.95)
    full = cap is not None and amount >= cap
    out += text(x + 48, y + 33, label, size=24, fill=CORAL_300 if full else CREAM_50, weight=900)
    if delta:
        out += rect(x + w - 6, y - 14, 70, 30, 15, AMBER, INK, 2) + text(x + w + 29, y + 6, delta, size=17, fill=INK, weight=900, anchor="middle")
    return out


def progress_bar(x, y, w, frac, color=SKY, h=14, track=CREAM_200, label=None, dark=False):
    out = rect(x, y, w, h, h / 2, "#1A2822" if dark else track, INK, 2)
    if frac > 0:
        out += rect(x + 2, y + 2, max(h - 4, (w - 4) * min(1, frac)), h - 4, (h - 4) / 2, color)
        out += rect(x + 4, y + 3, max(0, (w - 8) * min(1, frac)), (h - 4) * 0.3, 2, WHITE, opacity=0.35)
    if label:
        out += text(x + w, y - 6, label, size=14, fill=CREAM_50 if dark else MUTED, weight=800, anchor="end")
    return out


def xp_bar(x, y, w, level, frac, dark=True):
    out = circle(x + 18, y + 10, 20, SKY, INK, 3) + text(x + 18, y + 17, str(level), size=18, fill=INK, weight=900, anchor="middle")
    out += progress_bar(x + 42, y + 4, w - 42, frac, SKY, 14, dark=dark)
    return out


def rarity_badge(x, y, rarity, compact=False):
    """Colour + shape + label (UX-R-007)."""
    if compact:
        return circle(x + 14, y + 14, 15, CREAM_50, INK, 2) + rarity_shape(rarity, x + 14, y + 14, 9)
    w = 34 + len(rarity) * 11
    return rect(x, y, w, 30, 15, CREAM_50, rar_ink(rarity), 2.5) + rarity_shape(rarity, x + 16, y + 15, 8) + text(x + 30, y + 21, rarity, size=15, fill=rar_ink(rarity), weight=900)


def element_chip(x, y, element, dark=False):
    w = 40 + len(element) * 10
    return rect(x, y, w, 30, 15, HUD_BG if dark else CREAM_50, el_ink(element) if not dark else el_fill(element), 2.5) + element_icon(element, x + 17, y + 15, 0.62) + text(x + 32, y + 21, element, size=15, fill=CREAM_50 if dark else el_ink(element), weight=900)


def portrait_frame(x, y, size, rarity, species=None, element=None, aura=False, locked=False, silhouette=False):
    out = rect(x, y, size, size, 18, CREAM_200 if not locked else "#E3DACA", INK, 2.5)
    if element and not locked:
        out += circle(x + size / 2, y + size * 0.58, size * 0.38, el_fill(element), opacity=0.22)
    if species:
        art = creature(species, "threeq", x + size / 2, y + size * 0.9, size / 125, aura=aura)
        if silhouette or locked:
            import re

            art = re.sub(r'fill="(?!none)[^"]*"', f'fill="{"#5C6B63" if silhouette else "#B7AE9C"}"', art)
            art = re.sub(r'stroke="[^"]*"', 'stroke="#4A5650"', art)
        out += art
    out += rect(x + size - 34, y + 6, 28, 28, 14, CREAM_50, INK, 2) + rarity_shape(rarity, x + size - 20, y + 20, 8) if rarity else ""
    return out


def creature_card(x, y, species, name, element, rarity, level, state="default", w=200, h=250, xp=0.4, aura=False, new=False, stage_pips=1):
    sel = state in ("selected", "equipped")
    border = AMBER if sel else INK
    out = rect(x, y + 4, w, h, 18, INK, opacity=0.8) + rect(x, y, w, h, 18, CREAM_50 if state != "disabled" else "#EDE6D8", border, 4 if sel else 2.5)
    out += portrait_frame(x + 12, y + 12, w - 24, rarity, species, element, aura=aura, locked=state == "disabled")
    out += text(x + 14, y + w + 18, name, size=19, fill=INK, family=DISPLAY, weight=600)
    out += element_icon(element, x + w - 26, y + w + 10, 0.65)
    out += text(x + 14, y + w + 42, f"Lv {level}", size=15, fill=MUTED, weight=900)
    for i in range(3):
        out += circle(x + 60 + i * 13, y + w + 37, 4.5, INK if i < stage_pips else CREAM_300, INK, 1.5)
    out += progress_bar(x + 106, y + w + 31, w - 120, xp, SKY, 10)
    if state == "equipped":
        out += rect(x + 12, y + 12, 96, 28, 14, FOREST_600, INK, 2) + text(x + 60, y + 31, "With you", size=14, fill=WHITE, weight=900, anchor="middle")
    if new:
        out += rect(x + w - 70, y + w - 40, 64, 26, 13, AMBER, INK, 2) + text(x + w - 38, y + w - 22, "NEW", size=14, fill=INK, weight=900, anchor="middle")
    if aura:
        out += circle(x + 30, y + w - 20, 15, CREAM_50, INK, 2) + simple_icon("sparkle", x + 30, y + w - 20, 0.7)
    if state == "focused":
        out += focus_ring(x, y, w, h, 18)
    if state == "disabled":
        out += circle(x + w / 2, y + w / 2, 26, CREAM_50, INK, 2.5) + simple_icon("lock", x + w / 2, y + w / 2, 1)
    return out


def egg_card(x, y, egg_id, name, count, w=180, h=210, state="default", cap=None):
    sel = state == "selected"
    out = rect(x, y + 4, w, h, 18, INK, opacity=0.8) + rect(x, y, w, h, 18, CREAM_50 if count else "#EDE6D8", AMBER if sel else INK, 4 if sel else 2.5)
    out += rect(x + 12, y + 12, w - 24, w - 44, 14, CREAM_200, INK, 2)
    art = egg(egg_id, x + w / 2, y + (w - 44) / 2 + 16, (w - 44) * 0.7)
    if not count:
        import re

        art = re.sub(r'fill="(?!none|url)[^"]*"', 'fill="#C9C0AF"', art)
    out += art
    out += text(x + 14, y + w - 6, name, size=18, fill=INK, family=DISPLAY, weight=600)
    out += rect(x + w - 66, y + 20, 52, 28, 14, INK) + text(x + w - 40, y + 40, f"×{count}", size=16, fill=CREAM_50, weight=900, anchor="middle")
    out += text(x + 14, y + w + 18, "Hatch at the Hatchery" if count else "None yet", size=14, fill=MUTED, weight=800)
    if state == "focused":
        out += focus_ring(x, y, w, h, 18)
    return out


def item_slot(x, y, size=84, content="", state="default", label=None):
    out = rect(x, y, size, size, 16, CREAM_200 if state != "selected" else AMBER_300, INK if state != "empty" else CREAM_300, 2.5 if state != "empty" else 2, extra='stroke-dasharray="6 6"' if state == "empty" else "")
    out += content
    if state == "locked":
        out += rect(x, y, size, size, 16, CREAM_50, opacity=0.55) + simple_icon("lock", x + size / 2, y + size / 2, 0.9)
    if state == "focused":
        out += focus_ring(x, y, size, size, 16)
    if label:
        out += text(x + size / 2, y + size + 20, label, size=14, fill=MUTED, weight=800, anchor="middle")
    return out


def tabs(x, y, labels, selected=0, w=150, h=46, counts=None):
    out = rect(x - 6, y - 6, len(labels) * (w + 6) + 6, h + 12, (h + 12) / 2, CREAM_200, INK, 2)
    for i, label in enumerate(labels):
        tx = x + i * (w + 6)
        on = i == selected
        if on:
            out += rect(tx, y, w, h, h / 2, INK)
        out += text(tx + w / 2, y + h / 2 + 7, label + (f"  {counts[i]}" if counts else ""), size=18, fill=CREAM_50 if on else INK, family=DISPLAY, weight=600, anchor="middle")
    return out


def tooltip(x, y, title, body, w=300, arrow="down"):
    lines = paragraph(x + 16, y + 58, body, size=16, fill=CREAM_50, max_chars=int(w / 9))
    h = 76 + 22 * (len(body) // int(w / 9))
    out = rect(x, y, w, h, 14, INK) + text(x + 16, y + 30, title, size=18, fill=AMBER, family=DISPLAY, weight=600) + lines
    if arrow == "down":
        out += path(f"M{x + 30},{y + h - 1} L{x + 42},{y + h + 12} L{x + 54},{y + h - 1} Z", INK)
    return out


def panel(x, y, w, h, title=None, close=True, subtitle=None):
    out = rect(x, y + 8, w, h, 24, INK, opacity=0.35) + rect(x, y, w, h, 24, CREAM, INK, 3)
    if title:
        out += display(x + 28, y + 50, title, size=28)
        if subtitle:
            out += text(x + 28, y + 78, subtitle, size=16, fill=MUTED, weight=800)
    if close:
        out += close_button(x + w - 72, y + 18)
    return out


def scrim(w, h, opacity=0.5):
    return rect(0, 0, w, h, 0, tok("color.surface.scrim"), opacity=opacity)


def toast(x, y, w, message, kind="info", icon=None, sub=None):
    colors = {"info": (HUD_BG, AMBER), "success": (HUD_BG, MEADOW), "error": (HUD_BG, CORAL_300), "reward": (HUD_BG, AMBER), "discovery": (HUD_BG, MYSTIC_300)}
    bg, accent = colors[kind]
    h = 64 if not sub else 84
    out = rect(x, y + 4, w, h, 18, INK, opacity=0.35) + rect(x, y, w, h, 18, bg, accent, 3, opacity=0.95)
    icon = icon or {"info": "info", "success": "check", "error": "warning", "reward": "star", "discovery": "sparkle"}[kind]
    out += circle(x + 34, y + h / 2, 20, CREAM_50, accent, 2.5) + simple_icon(icon, x + 34, y + h / 2, 0.75, INK if kind != "success" else FOREST_700)
    out += text(x + 66, y + (38 if not sub else 36), message, size=18, fill=CREAM_50, weight=900)
    if sub:
        out += text(x + 66, y + 62, sub, size=15, fill=MEADOW_300, weight=800)
    return out


def objective_card(x, y, w, text_, title="Goal", marker=None, progress=None, highlight=False, step=None):
    from ev import wrap

    n_lines = len(wrap(text_, int((w - 40) / 9.6)))
    h = 44 + n_lines * 26 + (30 if marker else 8) + (20 if progress is not None else 0)
    out = rect(x, y + 4, w, h, 18, INK, opacity=0.35) + rect(x, y, w, h, 18, HUD_BG, AMBER if highlight else "#1A2822", 3, opacity=0.94)
    out += text(x + 20, y + 30, title.upper(), size=14, fill=AMBER, weight=900, ls=1.2)
    if step:
        out += text(x + w - 18, y + 30, step, size=14, fill=MEADOW_300, weight=900, anchor="end")
    out += paragraph(x + 20, y + 58, text_, size=19, fill=CREAM_50, max_chars=int((w - 40) / 9.6))
    if marker:
        my = y + 58 + n_lines * 26
        out += simple_icon("map", x + 30, my - 6, 0.55, AMBER, HUD_BG) + text(x + 46, my, marker, size=15, fill=AMBER_300, weight=900)
    if progress is not None:
        out += progress_bar(x + 20, y + h - 22, w - 40, progress, MEADOW, 10, dark=True)
    return out


def ability_button(x, y, species=None, element=None, name="No creature", state="ready", cd=0.0, hint="Q", size=112, device="keyboard"):
    cx, cy, r = x + size / 2, y + size / 2, size / 2
    out = circle(cx, cy + 5, r, INK, opacity=0.6)
    if state == "none":
        out += circle(cx, cy, r, "#56645D", INK, 3) + text(cx, cy + 6, "No creature", size=15, fill=CREAM_200, weight=900, anchor="middle")
    else:
        fill = el_fill(element)
        out += circle(cx, cy, r, fill, INK, 3) + circle(cx, cy, r - 8, "none", WHITE, 3, opacity=0.35)
        if state != "cooldown":
            out += element_icon(element, cx, cy - 14, 1.2, WHITE)
            out += text(cx, cy + 28, name, size=16, fill=INK, weight=900, anchor="middle", stroke=CREAM_50, sw=4)
        if state == "cooldown":
            a = 2 * math.pi * cd
            ex, ey = cx + r * math.sin(a), cy - r * math.cos(a)
            large = 1 if cd > 0.5 else 0
            out += path(f"M{cx},{cy} L{cx},{cy - r} A{r},{r} 0 {large} 1 {ex:.1f},{ey:.1f} Z", INK, opacity=0.62)
            out += text(cx, cy + 10, f"{max(1, round(cd * 5))}s", size=34, fill=CREAM_50, family=DISPLAY, weight=600, anchor="middle", stroke=INK, sw=4)
            out += text(cx, cy + 34, name, size=13, fill=CREAM_50, weight=900, anchor="middle")
        if state == "target":
            out += circle(cx, cy, r + 8, "none", AMBER, 5) + circle(cx, cy, r + 16, "none", AMBER, 2, opacity=0.5)
    if hint and device == "keyboard":
        out += key_cap(x - 4, y - 4, hint, 30)
    elif hint and device == "gamepad":
        out += gamepad_glyph(x - 4, y - 4, "X", SKY_300, 32)
    return out


def empty_state(x, y, w, h, title, body, action=None, art=""):
    out = rect(x, y, w, h, 20, CREAM_50, CREAM_300, 3, extra='stroke-dasharray="10 8"') + art
    out += display(x + w / 2, y + h * 0.62, title, size=24, anchor="middle")
    out += text(x + w / 2, y + h * 0.62 + 30, body, size=17, fill=MUTED, anchor="middle")
    if action:
        out += button(x + w / 2 - 110, y + h - 76, 220, 52, action, "secondary")
    return out


def reward_card(x, y, w=220, h=230, title="Leaf Swirl", sub="Aura · Cosmetic", art=None, claimed=False):
    out = rect(x, y + 5, w, h, 20, INK, opacity=0.8) + rect(x, y, w, h, 20, AMBER_300, INK, 3)
    out += circle(x + w / 2, y + 92, 70, CREAM_50, opacity=0.7)
    out += art if art is not None else leaf_swirl(x + w / 2, y + 92, 0.95)
    out += display(x + w / 2, y + h - 50, title, size=22, anchor="middle") + text(x + w / 2, y + h - 22, sub, size=15, fill=AMBER_700, weight=900, anchor="middle")
    if claimed:
        out += rect(x + w - 92, y + 12, 80, 28, 14, FOREST_600, INK, 2) + text(x + w - 52, y + 31, "Owned", size=14, fill=WHITE, weight=900, anchor="middle")
    return out


def lock_overlay(x, y, w, h, requirement, progress=None):
    out = rect(x, y, w, h, 18, "#EDE6D8", INK, 2.5) + rect(x, y, w, h, 18, "url(#hatch)", opacity=0.25)
    out += '<defs><pattern id="hatch" width="14" height="14" patternUnits="userSpaceOnUse" patternTransform="rotate(45)"><rect width="6" height="14" fill="#B7AE9C"/></pattern></defs>'
    out += circle(x + w / 2, y + h / 2 - 22, 28, CREAM_50, INK, 2.5) + simple_icon("lock", x + w / 2, y + h / 2 - 22, 1.1)
    out += text(x + w / 2, y + h / 2 + 28, requirement, size=16, fill=INK, weight=900, anchor="middle")
    if progress is not None:
        out += progress_bar(x + 24, y + h / 2 + 44, w - 48, progress, MEADOW, 12)
    return out


def interaction_prompt(x, y, action, obj, hint="E", device="keyboard", hold=0.0):
    out = rect(x, y + 3, 230, 64, 18, INK, opacity=0.35) + rect(x, y, 230, 64, 18, HUD_BG, "#1A2822", 2, opacity=0.94)
    if device == "keyboard":
        out += key_cap(x + 14, y + 16, hint, 32)
    elif device == "gamepad":
        out += gamepad_glyph(x + 14, y + 16, "A", MEADOW, 32)
    else:
        out += circle(x + 30, y + 32, 18, CREAM_50, INK, 2) + simple_icon("hand", x + 30, y + 32, 0.75)
    if hold:
        out += path(f"M{x + 30},{y + 6} A26,26 0 0 1 {x + 30 + 26 * math.sin(2 * math.pi * hold):.1f},{y + 32 - 26 * math.cos(2 * math.pi * hold):.1f}", "none", AMBER, 4)
    out += text(x + 62, y + 28, action, size=19, fill=CREAM_50, family=DISPLAY, weight=600) + text(x + 62, y + 50, obj, size=15, fill=MEADOW_300, weight=800)
    return out


def marker(cx, cy, label, dist):
    w = 34 + len(f"{label} · {dist} m") * 9.5
    out = rect(cx - w / 2, cy - 74, w, 36, 18, HUD_BG, AMBER, 2.5, opacity=0.94) + text(cx, cy - 50, f"{label} · {dist} m", size=16, fill=CREAM_50, weight=900, anchor="middle")
    out += polygon(cx, cy - 16, 14, 4, AMBER, INK, 2.5) + line(cx, cy - 2, cx, cy + 14, AMBER, 3, opacity=0.7)
    return out
