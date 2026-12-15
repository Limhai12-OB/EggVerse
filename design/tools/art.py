"""Original EggVerse character, egg and prop drawings (vector concept art, not final assets).

All drawings sit on a ground line: draw_x(view, cx, ground_y, s) where s = 1 → ≈ 100 px tall baby
creature. Views: "front", "side" (facing right), "back", "threeq" (three-quarter, facing right).
"""

from __future__ import annotations

import math

from ev import (
    AMBER, AMBER_300, AMBER_700, CORAL, CORAL_300, CREAM, CREAM_50, CREAM_200, CREAM_300, FOREST,
    FOREST_600, FOREST_700, INK, INK_SOFT, MEADOW, MEADOW_300, MYSTIC, MYSTIC_300, SKY, SKY_300,
    SKY_700, WHITE, circle, egg_shape_d, ellipse, group, line, path, polygon, rect,
)

OUT = 3.2  # outline width at s = 1

# Creature palettes (CREATURE_ART_GUIDE §palettes) -------------------------------------------------
SPROUT = {"body": MEADOW, "shade": "#86BF5B", "belly": "#EEF7D9", "leaf": FOREST, "leafVein": MEADOW_300, "feet": "#7DB04F", "cheek": CORAL}
EMBER = {"body": "#F28C68", "shade": "#D9694A", "fluff": CREAM, "ear": "#E5734F", "tip": AMBER, "glow": "#FFD48A", "feet": "#B8543A", "cheek": "#F7B38F"}
PUDDLE = {"body": SKY, "shade": "#4FAFDD", "belly": SKY_300, "fin": "#3DA5FF", "gloss": WHITE, "cheek": "#F5A3B5"}


def _eye(cx, cy, s, rx=8, ry=10, look=0.0, expression="happy"):
    if expression == "sleepy":
        return path(f"M{cx - rx*s},{cy} Q{cx},{cy + ry*0.7*s} {cx + rx*s},{cy}", "none", INK, 3 * s)
    out = ellipse(cx, cy, rx * s, ry * s, INK)
    out += circle(cx + (look * 2 - 2.5) * s, cy - ry * 0.42 * s, rx * 0.42 * s, WHITE)
    out += circle(cx + (look * 2 + 2.5) * s, cy + ry * 0.35 * s, rx * 0.2 * s, WHITE, opacity=0.8)
    return out


def _mouth(cx, cy, s, expression="happy", width=8):
    w = width * s
    if expression == "curious":
        return ellipse(cx, cy + 1 * s, 3.2 * s, 4 * s, INK)
    if expression == "determined":
        return path(f"M{cx - w},{cy - 1*s} Q{cx},{cy + 9*s} {cx + w},{cy - 1*s} Z", CORAL_300 if False else "#7A3B2E", INK, 2.2 * s)
    if expression == "sleepy":
        return path(f"M{cx - w*0.5},{cy + 1*s} Q{cx},{cy + 4*s} {cx + w*0.5},{cy + 1*s}", "none", INK, 2.4 * s)
    return path(f"M{cx - w},{cy - 1*s} Q{cx - w/2},{cy + 5*s} {cx},{cy} Q{cx + w/2},{cy + 5*s} {cx + w},{cy - 1*s}", "none", INK, 2.6 * s)


def _brows(cx, cy, s, spread, expression):
    if expression == "determined":
        return path(f"M{cx - spread - 8*s},{cy - 3*s} L{cx - spread + 7*s},{cy + 2*s} M{cx + spread + 8*s},{cy - 3*s} L{cx + spread - 7*s},{cy + 2*s}", "none", INK, 3 * s)
    if expression == "curious":
        return path(f"M{cx + spread - 7*s},{cy - 2*s} Q{cx + spread},{cy - 7*s} {cx + spread + 7*s},{cy - 2*s}", "none", INK, 2.6 * s)
    return ""


def _leaf(x, y, s, angle, length=26, width=13, fill=FOREST, vein=MEADOW_300):
    d = f"M0,0 C{width*0.9},{-length*0.25} {width*0.8},{-length*0.85} 0,{-length} C{-width*0.8},{-length*0.85} {-width*0.9},{-length*0.25} 0,0 Z"
    v = f"M0,-2 L0,{-length*0.8}"
    return group(path(d, fill, INK, OUT * 0.8) + path(v, "none", vein, 2.2), f"translate({x},{y}) rotate({angle}) scale({s})")


def _shadow(cx, gy, s, w=48):
    return ellipse(cx, gy + 2 * s, w * s, 7 * s, INK, opacity=0.14)


# Sproutling (CRT-001) ----------------------------------------------------------------------------
def sproutling(view="front", cx=0.0, gy=0.0, s=1.0, expression="happy", aura=False):
    P = SPROUT
    out = _shadow(cx, gy, s, 50)
    if aura:
        out += leaf_swirl(cx, gy - 45 * s, s)
    by = gy - 42 * s
    if view == "front":
        for fx in (-22, 22):  # back feet peeking
            out += ellipse(cx + fx * 1.25 * s, gy - 9 * s, 9 * s, 6 * s, P["shade"], INK, OUT * s)
        out += path(f"M{cx - 46*s},{by} C{cx - 46*s},{by - 46*s} {cx + 46*s},{by - 46*s} {cx + 46*s},{by} C{cx + 46*s},{by + 34*s} {cx + 30*s},{by + 40*s} {cx},{by + 40*s} C{cx - 30*s},{by + 40*s} {cx - 46*s},{by + 34*s} {cx - 46*s},{by} Z", P["body"], INK, OUT * s)
        out += path(f"M{cx - 40*s},{by + 14*s} C{cx - 30*s},{by + 36*s} {cx + 30*s},{by + 36*s} {cx + 40*s},{by + 14*s} C{cx + 30*s},{by + 30*s} {cx - 30*s},{by + 30*s} {cx - 40*s},{by + 14*s} Z", P["shade"], opacity=0.55)
        out += ellipse(cx, by + 18 * s, 22 * s, 15 * s, P["belly"])
        for fx in (-18, 18):
            out += ellipse(cx + fx * s, gy - 5 * s, 11 * s, 7 * s, P["feet"], INK, OUT * s)
        out += _eye(cx - 17 * s, by - 6 * s, s, expression=expression) + _eye(cx + 17 * s, by - 6 * s, s, expression=expression, look=0.3 if expression == "curious" else 0)
        out += _brows(cx, by - 20 * s, s, 17 * s, expression)
        out += ellipse(cx - 30 * s, by + 5 * s, 7 * s, 4.5 * s, P["cheek"], opacity=0.55) + ellipse(cx + 30 * s, by + 5 * s, 7 * s, 4.5 * s, P["cheek"], opacity=0.55)
        out += _mouth(cx, by + 6 * s, s, expression)
        top = by - 34 * s
        out += path(f"M{cx},{top + 2*s} L{cx},{top - 12*s}", "none", FOREST_700, 4 * s)
        perk = -8 if expression == "sleepy" else 0
        out += _leaf(cx - 1 * s, top - 11 * s, s, -52 + perk * -3, 28, 14) + _leaf(cx + 1 * s, top - 11 * s, s, 48 + perk * 3, 30, 15)
    elif view == "side":
        out += ellipse(cx - 26 * s, gy - 7 * s, 9 * s, 6 * s, P["shade"], INK, OUT * s) + ellipse(cx + 20 * s, gy - 7 * s, 9 * s, 6 * s, P["shade"], INK, OUT * s)
        out += path(f"M{cx - 50*s},{by - 6*s} C{cx - 60*s},{by - 14*s} {cx - 66*s},{by - 30*s} {cx - 54*s},{by - 34*s} C{cx - 46*s},{by - 36*s} {cx - 46*s},{by - 26*s} {cx - 52*s},{by - 24*s}", "none", FOREST, 4.5 * s)
        out += _leaf(cx - 52 * s, by - 26 * s, s * 0.55, -30, 24, 13)
        out += ellipse(cx, by + 2 * s, 52 * s, 38 * s, P["body"], INK, OUT * s)
        out += path(f"M{cx - 46*s},{by + 16*s} C{cx - 20*s},{by + 44*s} {cx + 30*s},{by + 42*s} {cx + 48*s},{by + 16*s} C{cx + 20*s},{by + 32*s} {cx - 20*s},{by + 32*s} {cx - 46*s},{by + 16*s} Z", P["shade"], opacity=0.5)
        out += ellipse(cx + 24 * s, by + 18 * s, 18 * s, 12 * s, P["belly"])
        out += ellipse(cx - 18 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s) + ellipse(cx + 28 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s)
        out += _eye(cx + 30 * s, by - 6 * s, s, rx=6.5, ry=9.5, look=0.6, expression=expression)
        out += ellipse(cx + 38 * s, by + 6 * s, 5 * s, 3.5 * s, P["cheek"], opacity=0.55)
        out += path(f"M{cx + 42*s},{by + 6*s} Q{cx + 47*s},{by + 10*s} {cx + 51*s},{by + 4*s}", "none", INK, 2.6 * s)
        top = by - 35 * s
        out += path(f"M{cx + 6*s},{top + 2*s} L{cx + 4*s},{top - 12*s}", "none", FOREST_700, 4 * s)
        out += _leaf(cx + 3 * s, top - 11 * s, s, -40, 28, 13) + _leaf(cx + 5 * s, top - 11 * s, s, 58, 30, 9)
    elif view == "back":
        for fx in (-18, 18):
            out += ellipse(cx + fx * s, gy - 5 * s, 11 * s, 7 * s, P["feet"], INK, OUT * s)
        out += path(f"M{cx - 46*s},{by} C{cx - 46*s},{by - 46*s} {cx + 46*s},{by - 46*s} {cx + 46*s},{by} C{cx + 46*s},{by + 34*s} {cx + 30*s},{by + 40*s} {cx},{by + 40*s} C{cx - 30*s},{by + 40*s} {cx - 46*s},{by + 34*s} {cx - 46*s},{by} Z", P["body"], INK, OUT * s)
        out += path(f"M{cx - 40*s},{by + 14*s} C{cx - 30*s},{by + 36*s} {cx + 30*s},{by + 36*s} {cx + 40*s},{by + 14*s} C{cx + 30*s},{by + 30*s} {cx - 30*s},{by + 30*s} {cx - 40*s},{by + 14*s} Z", P["shade"], opacity=0.55)
        for lx, ly, la in [(-14, -10, -20), (8, -16, 15), (2, 4, -5)]:  # leaf-shaped back markings
            out += group(path("M0,0 C6,-3 6,-12 0,-16 C-6,-12 -6,-3 0,0 Z", P["shade"]), f"translate({cx + lx*s},{by + ly*s}) rotate({la}) scale({s})")
        out += path(f"M{cx},{by + 30*s} C{cx + 4*s},{by + 44*s} {cx + 22*s},{by + 46*s} {cx + 24*s},{by + 34*s} C{cx + 25*s},{by + 26*s} {cx + 15*s},{by + 26*s} {cx + 16*s},{by + 33*s}", "none", FOREST, 4.5 * s)
        top = by - 34 * s
        out += path(f"M{cx},{top + 2*s} L{cx},{top - 12*s}", "none", FOREST_700, 4 * s)
        out += _leaf(cx - 1 * s, top - 11 * s, s, -52, 28, 14) + _leaf(cx + 1 * s, top - 11 * s, s, 48, 30, 15)
    else:  # threeq
        out += ellipse(cx - 32 * s, gy - 8 * s, 9 * s, 6 * s, P["shade"], INK, OUT * s)
        out += path(f"M{cx - 44*s},{by + 4*s} C{cx - 58*s},{by - 2*s} {cx - 62*s},{by - 20*s} {cx - 52*s},{by - 24*s} C{cx - 44*s},{by - 26*s} {cx - 44*s},{by - 16*s} {cx - 50*s},{by - 14*s}", "none", FOREST, 4.5 * s)
        out += path(f"M{cx - 48*s},{by + 2*s} C{cx - 48*s},{by - 46*s} {cx + 46*s},{by - 46*s} {cx + 48*s},{by + 2*s} C{cx + 48*s},{by + 34*s} {cx + 30*s},{by + 40*s} {cx},{by + 40*s} C{cx - 30*s},{by + 40*s} {cx - 48*s},{by + 34*s} {cx - 48*s},{by + 2*s} Z", P["body"], INK, OUT * s)
        out += path(f"M{cx - 42*s},{by + 16*s} C{cx - 30*s},{by + 36*s} {cx + 30*s},{by + 36*s} {cx + 42*s},{by + 16*s} C{cx + 30*s},{by + 30*s} {cx - 30*s},{by + 30*s} {cx - 42*s},{by + 16*s} Z", P["shade"], opacity=0.55)
        out += ellipse(cx + 10 * s, by + 18 * s, 20 * s, 14 * s, P["belly"])
        out += ellipse(cx - 8 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s) + ellipse(cx + 26 * s, gy - 5 * s, 11 * s, 7 * s, P["feet"], INK, OUT * s)
        out += _eye(cx - 2 * s, by - 6 * s, s, rx=6.5, ry=9.5, look=0.5, expression=expression) + _eye(cx + 26 * s, by - 6 * s, s, rx=7.8, ry=10, look=0.6, expression=expression)
        out += ellipse(cx + 38 * s, by + 5 * s, 6 * s, 4 * s, P["cheek"], opacity=0.55) + ellipse(cx - 14 * s, by + 5 * s, 5 * s, 3.5 * s, P["cheek"], opacity=0.45)
        out += _mouth(cx + 13 * s, by + 6 * s, s * 0.9, expression)
        top = by - 34 * s
        out += path(f"M{cx + 6*s},{top + 2*s} L{cx + 5*s},{top - 12*s}", "none", FOREST_700, 4 * s)
        out += _leaf(cx + 4 * s, top - 11 * s, s, -48, 28, 12) + _leaf(cx + 6 * s, top - 11 * s, s, 52, 30, 15)
    return out


# Emberpup (CRT-002) ------------------------------------------------------------------------------
def _scallop(cx, cy, rx, ry, bumps, depth, s, rot=0.0):
    pts = []
    for i in range(bumps):
        a0 = math.radians(rot + i * 360 / bumps)
        a1 = math.radians(rot + (i + 0.5) * 360 / bumps)
        a2 = math.radians(rot + (i + 1) * 360 / bumps)
        p0 = (cx + rx * math.cos(a0), cy + ry * math.sin(a0))
        pc = (cx + (rx + depth) * math.cos(a1), cy + (ry + depth) * math.sin(a1))
        p2 = (cx + rx * math.cos(a2), cy + ry * math.sin(a2))
        if i == 0:
            pts.append(f"M{p0[0]:.1f},{p0[1]:.1f}")
        pts.append(f"Q{pc[0]:.1f},{pc[1]:.1f} {p2[0]:.1f},{p2[1]:.1f}")
    return " ".join(pts) + " Z"


def _ember_tail(x, y, s, flip=1):
    d = f"M{x},{y} C{x - 26*s*flip},{y + 4*s} {x - 40*s*flip},{y - 18*s} {x - 30*s*flip},{y - 36*s}"
    out = path(d, "none", INK, 17 * s) + path(d, "none", EMBER["body"], 11 * s)
    tx, ty = x - 30 * s * flip, y - 38 * s
    out += circle(tx, ty, 15 * s, EMBER["glow"], opacity=0.35)
    out += path(f"M{tx - 9*s},{ty + 4*s} C{tx - 12*s},{ty - 6*s} {tx - 4*s},{ty - 12*s} {tx},{ty - 16*s} C{tx + 3*s},{ty - 9*s} {tx + 11*s},{ty - 6*s} {tx + 9*s},{ty + 4*s} C{tx + 6*s},{ty + 10*s} {tx - 6*s},{ty + 10*s} {tx - 9*s},{ty + 4*s} Z", EMBER["tip"], INK, OUT * s * 0.8)
    out += circle(tx, ty - 1 * s, 3.5 * s, WHITE, opacity=0.7)
    return out


def _ear(x, y, s, angle):
    d = "M-9,0 C-8,-14 -3,-24 2,-28 C6,-20 10,-10 9,0 Z"
    tip = "M-1,-17 C1,-22 2,-25 2,-28 C5,-22 7,-17 6,-14 C3,-13 1,-14 -1,-17 Z"
    return group(path(d, EMBER["ear"], INK, OUT * 0.8) + path(tip, EMBER["tip"]), f"translate({x},{y}) rotate({angle}) scale({s})")


def emberpup(view="front", cx=0.0, gy=0.0, s=1.0, expression="happy", aura=False):
    P = EMBER
    out = _shadow(cx, gy, s, 48)
    if aura:
        out += leaf_swirl(cx, gy - 45 * s, s)
    by = gy - 42 * s
    if view in ("front", "back"):
        if view == "front":
            out += _ember_tail(cx + 38 * s, by + 18 * s, s * 0.8, flip=-1)
        out += _ear(cx - 24 * s, by - 26 * s, s, -24) + _ear(cx + 24 * s, by - 26 * s, s, 24)
        out += path(_scallop(cx, by, 42 * s, 36 * s, 14, 7 * s, s), P["body"], INK, OUT * s)
        out += path(_scallop(cx, by + 18 * s, 30 * s, 14 * s, 9, 4 * s, s, rot=10), P["shade"], opacity=0.45)
        for fx in (-17, 17):
            out += ellipse(cx + fx * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s)
        if view == "front":
            out += path(_scallop(cx, by + 14 * s, 18 * s, 13 * s, 8, 4 * s, s), P["fluff"], INK, 1.6 * s)
            out += path(f"M{cx - 5*s},{by - 30*s} C{cx - 8*s},{by - 40*s} {cx - 2*s},{by - 44*s} {cx},{by - 50*s} C{cx + 3*s},{by - 42*s} {cx + 9*s},{by - 40*s} {cx + 5*s},{by - 30*s} Z", P["tip"], INK, 2.4 * s)
            out += _eye(cx - 16 * s, by - 6 * s, s, rx=7.5, ry=9.5, expression=expression) + _eye(cx + 16 * s, by - 6 * s, s, rx=7.5, ry=9.5, expression=expression)
            out += _brows(cx, by - 19 * s, s, 16 * s, expression)
            out += ellipse(cx, by + 3 * s, 4.5 * s, 3.2 * s, INK)
            out += _mouth(cx, by + 8 * s, s * 0.8, expression)
            out += ellipse(cx - 28 * s, by + 4 * s, 6 * s, 4 * s, P["cheek"], opacity=0.7) + ellipse(cx + 28 * s, by + 4 * s, 6 * s, 4 * s, P["cheek"], opacity=0.7)
        else:
            out += _ember_tail(cx + 6 * s, by + 22 * s, s * 0.9, flip=-1)
            for ex, ey in [(-12, -14), (10, -6), (-4, 4)]:
                out += circle(cx + ex * s, by + ey * s, 3 * s, AMBER, opacity=0.8)
    elif view == "side":
        out += _ember_tail(cx - 36 * s, by + 10 * s, s, flip=1)
        out += ellipse(cx - 22 * s, gy - 7 * s, 9 * s, 6 * s, P["shade"], INK, OUT * s)
        out += _ear(cx + 6 * s, by - 28 * s, s, 12)
        out += path(_scallop(cx, by, 44 * s, 35 * s, 14, 7 * s, s), P["body"], INK, OUT * s)
        out += path(_scallop(cx + 24 * s, by + 14 * s, 14 * s, 12 * s, 7, 4 * s, s), P["fluff"], INK, 1.6 * s)
        out += ellipse(cx - 14 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s) + ellipse(cx + 26 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s)
        out += _eye(cx + 26 * s, by - 6 * s, s, rx=6.5, ry=9, look=0.6, expression=expression)
        out += ellipse(cx + 45 * s, by + 2 * s, 4.5 * s, 3.4 * s, INK)
        out += path(f"M{cx + 36*s},{by + 10*s} Q{cx + 41*s},{by + 14*s} {cx + 46*s},{by + 9*s}", "none", INK, 2.4 * s)
        out += path(f"M{cx + 12*s},{by - 30*s} C{cx + 8*s},{by - 40*s} {cx + 14*s},{by - 44*s} {cx + 16*s},{by - 50*s} C{cx + 19*s},{by - 42*s} {cx + 25*s},{by - 40*s} {cx + 21*s},{by - 30*s} Z", P["tip"], INK, 2.4 * s)
    else:  # threeq
        out += _ember_tail(cx - 34 * s, by + 12 * s, s * 0.9, flip=1)
        out += _ear(cx - 16 * s, by - 28 * s, s * 0.9, -20) + _ear(cx + 22 * s, by - 26 * s, s, 26)
        out += path(_scallop(cx, by, 43 * s, 36 * s, 14, 7 * s, s), P["body"], INK, OUT * s)
        out += path(_scallop(cx + 10 * s, by + 15 * s, 17 * s, 12 * s, 8, 4 * s, s), P["fluff"], INK, 1.6 * s)
        out += ellipse(cx - 10 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s) + ellipse(cx + 22 * s, gy - 5 * s, 10 * s, 7 * s, P["feet"], INK, OUT * s)
        out += path(f"M{cx + 2*s},{by - 30*s} C{cx - 1*s},{by - 40*s} {cx + 5*s},{by - 44*s} {cx + 7*s},{by - 50*s} C{cx + 10*s},{by - 42*s} {cx + 16*s},{by - 40*s} {cx + 12*s},{by - 30*s} Z", P["tip"], INK, 2.4 * s)
        out += _eye(cx - 4 * s, by - 6 * s, s, rx=6.5, ry=9, look=0.5, expression=expression) + _eye(cx + 24 * s, by - 6 * s, s, rx=7.5, ry=9.5, look=0.6, expression=expression)
        out += ellipse(cx + 12 * s, by + 3 * s, 4.5 * s, 3.2 * s, INK)
        out += _mouth(cx + 12 * s, by + 8 * s, s * 0.8, expression)
        out += ellipse(cx + 36 * s, by + 5 * s, 6 * s, 4 * s, P["cheek"], opacity=0.7)
    return out


# Puddlet (CRT-003) -------------------------------------------------------------------------------
def _droplet_body(cx, gy, s, w=46, h=88, tilt=0.0):
    top = gy - h * s
    return (
        f"M{cx + tilt*s},{top} C{cx + 10*s + tilt*s},{top + 18*s} {cx + w*s},{gy - 40*s} {cx + w*s},{gy - 24*s} "
        f"C{cx + w*s},{gy - 4*s} {cx + 24*s},{gy} {cx},{gy} C{cx - 24*s},{gy} {cx - w*s},{gy - 4*s} {cx - w*s},{gy - 24*s} "
        f"C{cx - w*s},{gy - 40*s} {cx - 10*s + tilt*s},{top + 18*s} {cx + tilt*s},{top} Z"
    )


def puddlet(view="front", cx=0.0, gy=0.0, s=1.0, expression="happy", aura=False):
    P = PUDDLE
    out = _shadow(cx, gy, s, 46)
    if aura:
        out += leaf_swirl(cx, gy - 45 * s, s)
    base = gy - 3 * s
    if view in ("front", "back"):
        if view == "back":
            out += path(f"M{cx},{base - 14*s} C{cx + 10*s},{base - 6*s} {cx + 30*s},{base + 2*s} {cx + 44*s},{base - 10*s} C{cx + 34*s},{base - 22*s} {cx + 14*s},{base - 24*s} {cx},{base - 14*s} Z", P["fin"], INK, OUT * s)
        out += path(_droplet_body(cx, base, s, tilt=4), P["body"], INK, OUT * s, opacity=0.95)
        out += path(f"M{cx - 40*s},{base - 22*s} C{cx - 30*s},{base + 2*s} {cx + 30*s},{base + 2*s} {cx + 40*s},{base - 22*s} C{cx + 26*s},{base - 8*s} {cx - 26*s},{base - 8*s} {cx - 40*s},{base - 22*s} Z", P["shade"], opacity=0.6)
        out += path(f"M{cx - 26*s},{base - 52*s} C{cx - 30*s},{base - 40*s} {cx - 30*s},{base - 30*s} {cx - 24*s},{base - 22*s}", "none", WHITE, 5 * s, opacity=0.75)
        out += circle(cx + 4 * s, base - 76 * s, 3.5 * s, WHITE, opacity=0.8)
        for fx in (-16, 16):
            out += ellipse(cx + fx * s, gy - 4 * s, 9 * s, 5.5 * s, P["shade"], INK, OUT * s * 0.9)
        if view == "front":
            out += ellipse(cx, base - 18 * s, 22 * s, 12 * s, P["belly"], opacity=0.85)
            for ex in (-20, 20):
                out += circle(cx + ex * s, base - 50 * s, 15 * s, P["body"], INK, OUT * s)
            out += _eye(cx - 20 * s, base - 50 * s, s, rx=8, ry=9, expression=expression) + _eye(cx + 20 * s, base - 50 * s, s, rx=8, ry=9, expression=expression)
            out += _brows(cx, base - 64 * s, s, 20 * s, expression)
            out += path(f"M{cx - 14*s},{base - 32*s} Q{cx},{base - 22*s} {cx + 14*s},{base - 32*s}", "none", INK, 2.8 * s) if expression not in ("curious", "determined") else _mouth(cx, base - 32 * s, s, expression)
            out += ellipse(cx - 30 * s, base - 34 * s, 6 * s, 3.5 * s, P["cheek"], opacity=0.7) + ellipse(cx + 30 * s, base - 34 * s, 6 * s, 3.5 * s, P["cheek"], opacity=0.7)
        else:
            for ex in (-20, 20):
                out += circle(cx + ex * s, base - 50 * s, 15 * s, P["body"], INK, OUT * s)
            out += path(f"M{cx - 8*s},{base - 70*s} Q{cx},{base - 64*s} {cx + 8*s},{base - 70*s}", "none", P["shade"], 3 * s)
    elif view == "side":
        out += path(f"M{cx - 30*s},{base - 14*s} C{cx - 42*s},{base - 10*s} {cx - 58*s},{base - 2*s} {cx - 66*s},{base - 18*s} C{cx - 56*s},{base - 30*s} {cx - 42*s},{base - 30*s} {cx - 30*s},{base - 24*s} Z", P["fin"], INK, OUT * s)
        out += path(_droplet_body(cx, base, s, w=44, tilt=-6), P["body"], INK, OUT * s, opacity=0.95)
        out += path(f"M{cx - 38*s},{base - 22*s} C{cx - 30*s},{base + 2*s} {cx + 30*s},{base + 2*s} {cx + 40*s},{base - 22*s} C{cx + 26*s},{base - 8*s} {cx - 26*s},{base - 8*s} {cx - 38*s},{base - 22*s} Z", P["shade"], opacity=0.6)
        out += ellipse(cx + 16 * s, base - 18 * s, 18 * s, 11 * s, P["belly"], opacity=0.85)
        out += circle(cx + 22 * s, base - 52 * s, 15 * s, P["body"], INK, OUT * s)
        out += _eye(cx + 25 * s, base - 52 * s, s, rx=7, ry=8.5, look=0.6, expression=expression)
        out += path(f"M{cx + 30*s},{base - 30*s} Q{cx + 40*s},{base - 26*s} {cx + 44*s},{base - 34*s}", "none", INK, 2.8 * s)
        out += path(f"M{cx - 20*s},{base - 54*s} C{cx - 26*s},{base - 42*s} {cx - 26*s},{base - 32*s} {cx - 20*s},{base - 24*s}", "none", WHITE, 5 * s, opacity=0.7)
        out += ellipse(cx - 12 * s, gy - 4 * s, 9 * s, 5.5 * s, P["shade"], INK, OUT * s * 0.9) + ellipse(cx + 22 * s, gy - 4 * s, 9 * s, 5.5 * s, P["shade"], INK, OUT * s * 0.9)
    else:
        out += path(f"M{cx - 26*s},{base - 12*s} C{cx - 40*s},{base - 6*s} {cx - 56*s},{base} {cx - 62*s},{base - 16*s} C{cx - 52*s},{base - 28*s} {cx - 38*s},{base - 28*s} {cx - 26*s},{base - 22*s} Z", P["fin"], INK, OUT * s)
        out += path(_droplet_body(cx, base, s, w=46, tilt=-2), P["body"], INK, OUT * s, opacity=0.95)
        out += path(f"M{cx - 40*s},{base - 22*s} C{cx - 30*s},{base + 2*s} {cx + 30*s},{base + 2*s} {cx + 40*s},{base - 22*s} C{cx + 26*s},{base - 8*s} {cx - 26*s},{base - 8*s} {cx - 40*s},{base - 22*s} Z", P["shade"], opacity=0.6)
        out += ellipse(cx + 8 * s, base - 18 * s, 20 * s, 12 * s, P["belly"], opacity=0.85)
        out += circle(cx - 8 * s, base - 50 * s, 13 * s, P["body"], INK, OUT * s) + circle(cx + 24 * s, base - 50 * s, 15 * s, P["body"], INK, OUT * s)
        out += _eye(cx - 7 * s, base - 50 * s, s, rx=6.5, ry=8, look=0.5, expression=expression) + _eye(cx + 25 * s, base - 50 * s, s, rx=7.8, ry=9, look=0.6, expression=expression)
        out += path(f"M{cx - 2*s},{base - 32*s} Q{cx + 12*s},{base - 22*s} {cx + 28*s},{base - 32*s}", "none", INK, 2.8 * s)
        out += ellipse(cx + 36 * s, base - 34 * s, 6 * s, 3.5 * s, P["cheek"], opacity=0.7)
        out += path(f"M{cx - 28*s},{base - 50*s} C{cx - 32*s},{base - 40*s} {cx - 32*s},{base - 30*s} {cx - 26*s},{base - 22*s}", "none", WHITE, 5 * s, opacity=0.7)
        out += ellipse(cx - 10 * s, gy - 4 * s, 9 * s, 5.5 * s, P["shade"], INK, OUT * s * 0.9) + ellipse(cx + 22 * s, gy - 4 * s, 9 * s, 5.5 * s, P["shade"], INK, OUT * s * 0.9)
    return out


CREATURES = {
    "CRT-001": ("Sproutling", "Nature", sproutling),
    "CRT-002": ("Emberpup", "Fire", emberpup),
    "CRT-003": ("Puddlet", "Water", puddlet),
}


def creature(species_id, view="front", cx=0.0, gy=0.0, s=1.0, expression="happy", aura=False):
    return CREATURES[species_id][2](view, cx, gy, s, expression, aura)


def silhouette(species_id, cx, gy, s, color=INK):
    """Flat silhouette (readability test): draw, then force every fill/stroke to one colour."""
    import re

    svg = creature(species_id, "threeq", cx, gy, s)
    svg = re.sub(r'fill="(?!none)[^"]*"', f'fill="{color}"', svg)
    svg = re.sub(r'stroke="[^"]*"', f'stroke="{color}"', svg)
    svg = re.sub(r'opacity="[^"]*"', 'opacity="1"', svg)
    # drop the ground shadow (first ellipse)
    return svg.split("/>", 1)[1] if svg.startswith("<ellipse") else svg


def leaf_swirl(cx, cy, s):
    """CSM-011 Leaf Swirl aura: three leaves on a tilted orbit (front leaves drawn by caller order)."""
    out = ellipse(cx, cy, 60 * s, 16 * s, "none", MEADOW, 2 * s, opacity=0.5, extra=f'stroke-dasharray="{6*s} {8*s}"')
    for i, a in enumerate((200, 320, 80)):
        r = math.radians(a)
        x, y = cx + 60 * s * math.cos(r), cy + 16 * s * math.sin(r)
        out += _leaf(x, y + 6 * s, s * 0.55, a + 90, 26, 14, fill=MEADOW if i != 1 else FOREST, vein=CREAM_50)
    return out


# Eggs (EGG_SYSTEM §4) ----------------------------------------------------------------------------
EGGS = {
    "EGG-MEADOW": {"name": "Meadow Egg", "shell": "#FFF1D6", "base": "#FFD9B8", "accent": "#5DBB4F", "motif": "zigzag", "status": "IMPLEMENTED"},
    "EGG-BROOK": {"name": "Brook Egg", "shell": "#D9F1FB", "base": "#B6E1F4", "accent": "#3DA5FF", "motif": "waves", "status": "FUTURE"},
    "EGG-BURROW": {"name": "Burrow Egg", "shell": "#EBD3A8", "base": "#D7B480", "accent": "#8C6239", "motif": "cracks", "status": "FUTURE"},
    "EGG-GLIMMER": {"name": "Glimmer Egg", "shell": "#EFE7FF", "base": "#D6C8F7", "accent": MYSTIC, "motif": "glimmer", "status": "FUTURE"},
    "EGG-GUARDIAN": {"name": "Guardian Egg", "shell": "#9C6B45", "base": "#7C5233", "accent": AMBER, "motif": "guardian", "status": "FUTURE"},
}


def egg(egg_id, cx, cy, h=120, crack=0.0, wobble=0.0, show_sprout=True):
    """Egg centred at (cx, cy) with height h. crack 0–1 draws hatch cracks (neutral colour)."""
    e = EGGS[egg_id]
    w = h * 0.78
    clip = f"eggclip-{egg_id}-{int(cx)}-{int(cy)}-{int(h)}"
    d = egg_shape_d(cx, cy, w, h)
    inner = rect(cx - w, cy + h * 0.18, w * 2, h, 0, e["base"])
    inner += ellipse(cx - w * 0.2, cy - h * 0.18, w * 0.16, h * 0.2, WHITE, opacity=0.5)
    m = e["motif"]
    if m == "zigzag":
        pts = " ".join(f"L{cx - w/2 + i * w/8:.1f},{cy - h*0.02 + (h*0.07 if i % 2 else -h*0.07):.1f}" for i in range(9))
        inner += path(f"M{cx - w/2},{cy - h*0.02} {pts}", "none", e["accent"], h * 0.1)
        for sx, sy in [(-0.28, -0.3), (0.22, -0.26), (0.05, -0.38), (-0.18, 0.26), (0.26, 0.22)]:
            inner += ellipse(cx + sx * w, cy + sy * h, w * 0.04, h * 0.025, e["accent"], opacity=0.7, extra=f'transform="rotate(-30 {cx + sx*w} {cy + sy*h})"')
    elif m == "waves":
        for k, yy in enumerate((-0.12, 0.08)):
            inner += path(" ".join([f"M{cx - w/2},{cy + yy*h}"] + [f"Q{cx - w/2 + (i + 0.5) * w/4:.1f},{cy + yy*h + (-1) ** i * h*0.06:.1f} {cx - w/2 + (i + 1) * w/4:.1f},{cy + yy*h}" for i in range(4)]), "none", e["accent"], h * (0.07 if k == 0 else 0.05))
    elif m == "cracks":
        inner += path(f"M{cx - w*0.3},{cy - h*0.25} L{cx - w*0.1},{cy - h*0.1} L{cx - w*0.22},{cy + h*0.05} M{cx + w*0.25},{cy - h*0.05} L{cx + w*0.05},{cy + h*0.12} L{cx + w*0.18},{cy + h*0.3}", "none", e["accent"], h * 0.035)
        for sx, sy, r in [(-0.2, 0.32, 0.07), (0.28, -0.3, 0.05), (0.1, -0.05, 0.04)]:
            inner += circle(cx + sx * w, cy + sy * h, r * h, e["accent"], opacity=0.45)
    elif m == "glimmer":
        inner += path(f"M{cx - w/2},{cy - h*0.3} C{cx},{cy - h*0.1} {cx},{cy + h*0.1} {cx + w/2},{cy + h*0.25}", "none", SKY_300, h * 0.14, opacity=0.8)
        inner += path(f"M{cx - w/2},{cy + h*0.05} C{cx - w*0.1},{cy + h*0.25} {cx + w*0.1},{cy + h*0.3} {cx + w/2},{cy + h*0.45}", "none", AMBER_300, h * 0.1, opacity=0.8)
        for sx, sy, r in [(-0.2, -0.28, 0.06), (0.22, -0.05, 0.045), (-0.05, 0.25, 0.05)]:
            inner += polygon(cx + sx * w, cy + sy * h, r * h, 4, WHITE, None, None, inner=r * h * 0.3)
    elif m == "guardian":
        inner += rect(cx - w, cy - h * 0.07, w * 2, h * 0.12, 0, e["accent"])
        inner += path(f"M{cx - w*0.32},{cy - h*0.2} C{cx - w*0.3},{cy - h*0.4} {cx - w*0.1},{cy - h*0.42} {cx - w*0.1},{cy - h*0.3}", "none", "#5F3F27", h * 0.025)
        inner += path(f"M{cx + w*0.08},{cy + h*0.22} C{cx + w*0.2},{cy + h*0.38} {cx + w*0.32},{cy + h*0.3} {cx + w*0.3},{cy + h*0.2}", "none", "#5F3F27", h * 0.025)
        inner += path(f"M{cx - w*0.13},{cy - h*0.01} L{cx - w*0.05},{cy - h*0.01} L{cx - w*0.01},{cy - h*0.05} L{cx + w*0.04},{cy + h*0.03} L{cx + w*0.08},{cy - h*0.01} L{cx + w*0.14},{cy - h*0.01}", "none", INK, h * 0.018)
    if crack > 0:
        n = max(1, int(crack * 4))
        zig = [(-0.45, -0.12), (-0.25, -0.2), (-0.1, -0.06), (0.08, -0.22), (0.22, -0.08), (0.45, -0.16)][: n + 2]
        inner += path("M" + " L".join(f"{cx + x * w:.1f},{cy + y * h:.1f}" for x, y in zig), "none", INK, h * 0.022)
        inner += path("M" + " L".join(f"{cx + x * w:.1f},{cy + y * h:.1f}" for x, y in zig), "none", "#FFF8E6", h * 0.01)
    body = f'<clipPath id="{clip}"><path d="{d}"/></clipPath>' + path(d, e["shell"]) + f'<g clip-path="url(#{clip})">{inner}</g>' + path(d, "none", INK, max(2.2, h * 0.028))
    if egg_id == "EGG-MEADOW" and show_sprout:
        top = cy - h / 2
        body = path(f"M{cx},{top + 3} L{cx},{top - h*0.08}", "none", FOREST_700, h * 0.03) + _leaf(cx - 1, top - h * 0.07, h / 220, -60, 28, 15) + _leaf(cx + 1, top - h * 0.07, h / 220, 60, 28, 15) + body
    return group(body, f"rotate({wobble} {cx} {cy + h/2})") if wobble else body


# Props (ENVIRONMENT_ART_GUIDE) -------------------------------------------------------------------
def oak(cx, gy, s=1.0, tint=0):
    greens = [("#4E9A5C", "#3E7F4B"), ("#5FAE62", "#4A8F50"), ("#6FB86A", "#579A55")][tint % 3]
    out = ellipse(cx, gy, 52 * s, 9 * s, INK, opacity=0.12)
    out += path(f"M{cx - 9*s},{gy} C{cx - 7*s},{gy - 30*s} {cx - 10*s},{gy - 52*s} {cx - 3*s},{gy - 70*s} L{cx + 5*s},{gy - 70*s} C{cx + 9*s},{gy - 50*s} {cx + 8*s},{gy - 30*s} {cx + 11*s},{gy} Z", "#8A5A3B", INK, 2.6 * s)
    out += path(f"M{cx + 2*s},{gy - 50*s} L{cx + 20*s},{gy - 66*s}", "none", "#8A5A3B", 6 * s)
    canopy = (
        f"M{cx - 58*s},{gy - 74*s} C{cx - 72*s},{gy - 92*s} {cx - 56*s},{gy - 118*s} {cx - 36*s},{gy - 112*s} "
        f"C{cx - 34*s},{gy - 140*s} {cx - 2*s},{gy - 150*s} {cx + 12*s},{gy - 130*s} C{cx + 30*s},{gy - 146*s} {cx + 62*s},{gy - 130*s} {cx + 54*s},{gy - 104*s} "
        f"C{cx + 74*s},{gy - 96*s} {cx + 70*s},{gy - 70*s} {cx + 48*s},{gy - 68*s} C{cx + 30*s},{gy - 60*s} {cx - 40*s},{gy - 58*s} {cx - 58*s},{gy - 74*s} Z"
    )
    out += path(canopy, greens[0], INK, 2.8 * s)
    out += path(f"M{cx - 50*s},{gy - 74*s} C{cx - 20*s},{gy - 66*s} {cx + 30*s},{gy - 66*s} {cx + 50*s},{gy - 74*s} C{cx + 40*s},{gy - 86*s} {cx - 30*s},{gy - 88*s} {cx - 50*s},{gy - 74*s} Z", greens[1], opacity=0.8)
    out += path(f"M{cx - 30*s},{gy - 116*s} C{cx - 20*s},{gy - 128*s} {cx},{gy - 132*s} {cx + 10*s},{gy - 124*s}", "none", MEADOW_300, 4 * s, opacity=0.8)
    return out


def pine(cx, gy, s=1.0):
    out = ellipse(cx, gy, 34 * s, 7 * s, INK, opacity=0.12) + rect(cx - 6 * s, gy - 26 * s, 12 * s, 26 * s, 3 * s, "#7A4E33", INK, 2.4 * s)
    for i, (w, y) in enumerate([(44, 22), (36, 56), (27, 86), (18, 112)]):
        d = f"M{cx - w*s},{gy - y*s} L{cx},{gy - (y + 46)*s} L{cx + w*s},{gy - y*s} Q{cx},{gy - (y - 8)*s} {cx - w*s},{gy - y*s} Z"
        out += path(d, ["#2F7A4B", "#3A8A55", "#46985F", "#52A468"][i], INK, 2.6 * s)
    return out


def birch(cx, gy, s=1.0):
    out = ellipse(cx, gy, 30 * s, 6 * s, INK, opacity=0.12)
    out += path(f"M{cx - 5*s},{gy} L{cx - 3*s},{gy - 96*s} L{cx + 3*s},{gy - 96*s} L{cx + 5*s},{gy} Z", "#F4EFE6", INK, 2.4 * s)
    for y in (18, 40, 66):
        out += line(cx - 3 * s, gy - y * s, cx + 2 * s, gy - y * s, INK, 2.2 * s)
    out += ellipse(cx, gy - 112 * s, 30 * s, 40 * s, "#9ACD6B", INK, 2.6 * s)
    out += ellipse(cx + 12 * s, gy - 100 * s, 18 * s, 22 * s, "#B4DB86", opacity=0.8)
    return out


def bush(cx, gy, s=1.0, berries=False):
    d = f"M{cx - 34*s},{gy} C{cx - 44*s},{gy - 18*s} {cx - 26*s},{gy - 34*s} {cx - 12*s},{gy - 28*s} C{cx - 8*s},{gy - 44*s} {cx + 16*s},{gy - 44*s} {cx + 18*s},{gy - 28*s} C{cx + 34*s},{gy - 32*s} {cx + 44*s},{gy - 14*s} {cx + 34*s},{gy} Z"
    out = ellipse(cx, gy, 38 * s, 6 * s, INK, opacity=0.12) + path(d, "#5FAE62", INK, 2.6 * s)
    out += path(f"M{cx - 20*s},{gy - 26*s} C{cx - 14*s},{gy - 32*s} {cx - 4*s},{gy - 34*s} {cx + 4*s},{gy - 32*s}", "none", MEADOW_300, 3 * s, opacity=0.8)
    if berries:
        for bx, by in [(-18, -14), (6, -20), (20, -10), (-4, -8)]:
            out += circle(cx + bx * s, gy + by * s, 4 * s, CORAL, INK, 1.6 * s)
    return out


def flower(cx, gy, s=1.0, color=CORAL):
    out = line(cx, gy, cx, gy - 18 * s, FOREST, 2.6 * s)
    for a in range(0, 360, 72):
        r = math.radians(a)
        out += ellipse(cx + 5 * s * math.cos(r), gy - 20 * s + 5 * s * math.sin(r), 4.5 * s, 4.5 * s, color, INK, 1.4 * s)
    return out + circle(cx, gy - 20 * s, 3.2 * s, AMBER, INK, 1.2 * s)


def mushroom(cx, gy, s=1.0, cap=MYSTIC):
    out = path(f"M{cx - 6*s},{gy} C{cx - 5*s},{gy - 10*s} {cx - 5*s},{gy - 16*s} {cx - 4*s},{gy - 20*s} L{cx + 4*s},{gy - 20*s} C{cx + 5*s},{gy - 16*s} {cx + 5*s},{gy - 10*s} {cx + 6*s},{gy} Z", CREAM_50, INK, 2 * s)
    out += path(f"M{cx - 18*s},{gy - 18*s} C{cx - 16*s},{gy - 36*s} {cx + 16*s},{gy - 36*s} {cx + 18*s},{gy - 18*s} Z", cap, INK, 2.2 * s)
    for dx, dy in [(-8, -26), (6, -28), (0, -21)]:
        out += circle(cx + dx * s, gy + dy * s, 2.5 * s, CREAM_50)
    return out


def rock(cx, gy, s=1.0, moss=True):
    d = f"M{cx - 36*s},{gy} L{cx - 30*s},{gy - 22*s} L{cx - 10*s},{gy - 34*s} L{cx + 16*s},{gy - 30*s} L{cx + 34*s},{gy - 12*s} L{cx + 32*s},{gy} Z"
    out = ellipse(cx, gy, 38 * s, 6 * s, INK, opacity=0.12) + path(d, "#A7A096", INK, 2.6 * s)
    out += path(f"M{cx - 10*s},{gy - 34*s} L{cx - 4*s},{gy - 14*s} L{cx + 34*s},{gy - 12*s} L{cx + 16*s},{gy - 30*s} Z", "#8F897F")
    if moss:
        out += path(f"M{cx - 30*s},{gy - 22*s} L{cx - 10*s},{gy - 34*s} L{cx + 16*s},{gy - 30*s} C{cx + 6*s},{gy - 26*s} {cx - 14*s},{gy - 24*s} {cx - 30*s},{gy - 22*s} Z", "#7DB65E")
    return out


def lantern_post(cx, gy, s=1.0, lit=True):
    out = rect(cx - 3 * s, gy - 70 * s, 6 * s, 70 * s, 2 * s, "#6B4A33", INK, 2 * s)
    out += path(f"M{cx},{gy - 70*s} C{cx + 10*s},{gy - 80*s} {cx + 20*s},{gy - 74*s} {cx + 20*s},{gy - 66*s}", "none", "#6B4A33", 4 * s)
    if lit:
        out += circle(cx + 20 * s, gy - 54 * s, 16 * s, AMBER_300, opacity=0.35)
    out += rect(cx + 13 * s, gy - 64 * s, 14 * s, 18 * s, 4 * s, AMBER if lit else CREAM_200, INK, 2 * s)
    out += path(f"M{cx + 11*s},{gy - 64*s} L{cx + 20*s},{gy - 70*s} L{cx + 29*s},{gy - 64*s} Z", FOREST_700, INK, 2 * s)
    return out


def signboard(cx, gy, s=1.0, label="Hatchery", fill="#E8C690"):
    out = rect(cx - 44 * s, gy - 36 * s, 6 * s, 36 * s, 2 * s, "#7A5236", INK, 2 * s) + rect(cx + 38 * s, gy - 36 * s, 6 * s, 36 * s, 2 * s, "#7A5236", INK, 2 * s)
    out += path(f"M{cx - 54*s},{gy - 62*s} L{cx + 50*s},{gy - 64*s} L{cx + 54*s},{gy - 34*s} L{cx - 52*s},{gy - 32*s} Z", fill, INK, 2.6 * s)
    out += f'<text x="{cx}" y="{gy - 41*s}" font-family="Fredoka, sans-serif" font-weight="600" font-size="{15*s}" fill="#4A2E1A" text-anchor="middle">{label}</text>'
    return out


def reward_chest(cx, gy, s=1.0, open_=False):
    out = ellipse(cx, gy, 40 * s, 7 * s, INK, opacity=0.14)
    out += rect(cx - 34 * s, gy - 34 * s, 68 * s, 34 * s, 6 * s, "#B8794A", INK, 2.6 * s)
    out += rect(cx - 34 * s, gy - 22 * s, 68 * s, 6 * s, 0, "#9A5F37")
    if open_:
        out += circle(cx, gy - 40 * s, 30 * s, AMBER_300, opacity=0.4)
        out += path(f"M{cx - 34*s},{gy - 34*s} L{cx - 30*s},{gy - 64*s} L{cx + 30*s},{gy - 64*s} L{cx + 34*s},{gy - 34*s} Z", "#C98A55", INK, 2.6 * s)
        out += polygon(cx, gy - 44 * s, 9 * s, 5, AMBER, INK, 2 * s, inner=4.5 * s)
    else:
        out += path(f"M{cx - 34*s},{gy - 34*s} C{cx - 34*s},{gy - 58*s} {cx + 34*s},{gy - 58*s} {cx + 34*s},{gy - 34*s} Z", "#C98A55", INK, 2.6 * s)
    for bx in (-22, 22):
        out += rect(cx + bx * s - 4 * s, gy - (64 if open_ else 52) * s, 8 * s, (64 if open_ else 52) * s, 2 * s, AMBER, INK, 2 * s) if not open_ else rect(cx + bx * s - 4 * s, gy - 34 * s, 8 * s, 34 * s, 2 * s, AMBER, INK, 2 * s)
    out += rect(cx - 7 * s, gy - 38 * s, 14 * s, 12 * s, 3 * s, AMBER, INK, 2 * s)
    return out


def bramble_knot(cx, gy, s=1.0, cleared=0.0):
    """P-01 Bramble Knot: purple-thorned knot (ART_DIRECTION §6 visual grammar)."""
    out = ""
    op = 1.0 - cleared
    vines = [
        f"M{cx - 60*s},{gy} C{cx - 40*s},{gy - 70*s} {cx + 30*s},{gy - 20*s} {cx + 50*s},{gy - 90*s}",
        f"M{cx + 60*s},{gy} C{cx + 30*s},{gy - 60*s} {cx - 40*s},{gy - 30*s} {cx - 50*s},{gy - 96*s}",
        f"M{cx - 40*s},{gy} C{cx - 20*s},{gy - 40*s} {cx + 20*s},{gy - 60*s} {cx + 10*s},{gy - 110*s}",
        f"M{cx + 30*s},{gy} C{cx + 10*s},{gy - 50*s} {cx - 30*s},{gy - 70*s} {cx - 14*s},{gy - 112*s}",
        f"M{cx - 56*s},{gy - 50*s} C{cx - 10*s},{gy - 30*s} {cx + 20*s},{gy - 80*s} {cx + 58*s},{gy - 50*s}",
    ]
    for d in vines:
        out += path(d, "none", INK, 15 * s) + path(d, "none", "#6E4E8E", 10 * s) + path(d, "none", "#9274D9", 3 * s, opacity=0.6)
    for i in range(16):
        a = i * 137.5
        r = math.radians(a)
        x = cx + (18 + (i * 7) % 40) * s * math.cos(r)
        y = gy - 55 * s + (14 + (i * 5) % 36) * s * math.sin(r)
        out += polygon(x, y, 5 * s, 3, "#D9C9F5", INK, 1.4 * s, rot=a)
    for bx, by in [(-24, -40), (26, -70), (-8, -86), (34, -30)]:
        out += circle(cx + bx * s, gy + by * s, 4.5 * s, CORAL, INK, 1.5 * s)
    return group(out, opacity=f"{op:.2f}") if cleared else out


def hatchery(cx, gy, s=1.0):
    """The Hatchery landmark: round pavilion, eggshell-crown roof with a sprout finial, crystal incubator."""
    out = ellipse(cx, gy, 170 * s, 24 * s, INK, opacity=0.14)
    out += ellipse(cx, gy - 6 * s, 160 * s, 26 * s, "#E3D5BC", INK, 2.6 * s)
    out += ellipse(cx, gy - 12 * s, 140 * s, 20 * s, "#EFE4CF", INK, 2 * s)
    for px in (-120, -60, 60, 120):
        out += rect(cx + px * s - 7 * s, gy - 150 * s, 14 * s, 140 * s, 4 * s, "#F7F0E2", INK, 2.4 * s)
        out += path(f"M{cx + px*s - 7*s},{gy - 120*s} C{cx + px*s + 10*s},{gy - 100*s} {cx + px*s - 10*s},{gy - 70*s} {cx + px*s + 7*s},{gy - 50*s}", "none", FOREST, 4 * s)
        out += _leaf(cx + px * s + 4 * s, gy - 96 * s, s * 0.5, 50, 24, 13)
    out += ellipse(cx, gy - 56 * s, 44 * s, 10 * s, "#B9A27E", INK, 2 * s)
    out += circle(cx, gy - 110 * s, 64 * s, SKY_300, opacity=0.25)
    out += path(egg_shape_d(cx, gy - 108 * s, 70 * s, 96 * s), "#CFEFF9", INK, 2.6 * s, opacity=0.9)
    out += path(egg_shape_d(cx, gy - 108 * s, 70 * s, 96 * s), "none", WHITE, 4 * s, opacity=0.6, extra=f'stroke-dasharray="{20*s} {200*s}"')
    out += egg("EGG-MEADOW", cx, gy - 98 * s, 50 * s, show_sprout=False)
    roof = f"M{cx - 160*s},{gy - 150*s} C{cx - 150*s},{gy - 250*s} {cx + 150*s},{gy - 250*s} {cx + 160*s},{gy - 150*s} Z"
    out += path(roof, "#FFF1D6", INK, 3 * s)
    zz = " ".join(f"L{cx - 156*s + i * 26*s:.1f},{gy - (164 if i % 2 else 178)*s:.1f}" for i in range(13))
    out += path(f"M{cx - 158*s},{gy - 170*s} {zz}", "none", "#5DBB4F", 9 * s)
    out += path(f"M{cx - 160*s},{gy - 150*s} L{cx + 160*s},{gy - 150*s}", "none", INK, 3 * s)
    out += path(f"M{cx - 166*s},{gy - 150*s} Q{cx},{gy - 132*s} {cx + 166*s},{gy - 150*s}", "#E9CFA6", INK, 2.4 * s)
    out += path(f"M{cx},{gy - 228*s} L{cx},{gy - 262*s}", "none", FOREST_700, 5 * s)
    out += _leaf(cx - 1, gy - 258 * s, s * 1.1, -58, 30, 16) + _leaf(cx + 1, gy - 258 * s, s * 1.1, 58, 30, 16)
    for fx in (-130, 130):
        out += path(f"M{cx + fx*s},{gy - 196*s} l{(-1 if fx < 0 else 1) * 28*s},{8*s} l{(-1 if fx < 0 else 1) * -28*s},{10*s} Z", CORAL if fx < 0 else SKY, INK, 2 * s)
        out += line(cx + fx * s, gy - 196 * s, cx + fx * s, gy - 170 * s, INK, 2.4 * s)
    return out


def roblox_avatar(cx, gy, s=1.0):
    """Neutral blocky player silhouette for scale comparison (≈ 5 studs tall)."""
    col = "#B9C2BD"
    out = rect(cx - 13 * s, gy - 60 * s, 12 * s, 60 * s, 3 * s, col, INK, 2 * s) + rect(cx + 1 * s, gy - 60 * s, 12 * s, 60 * s, 3 * s, col, INK, 2 * s)
    out += rect(cx - 22 * s, gy - 122 * s, 44 * s, 62 * s, 5 * s, col, INK, 2 * s)
    out += rect(cx - 34 * s, gy - 120 * s, 11 * s, 58 * s, 4 * s, col, INK, 2 * s) + rect(cx + 23 * s, gy - 120 * s, 11 * s, 58 * s, 4 * s, col, INK, 2 * s)
    out += rect(cx - 15 * s, gy - 152 * s, 30 * s, 30 * s, 8 * s, col, INK, 2 * s)
    return out
