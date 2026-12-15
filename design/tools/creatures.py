"""12 — Starter creature concept sheets (Sproutling, Emberpup, Puddlet).

2D concept direction for Blender production. NOT final models: no rig, no mesh exists yet.
"""

from __future__ import annotations

from art import creature, leaf_swirl, roblox_avatar, silhouette
from ev import (
    AMBER, AMBER_300, CORAL, CORAL_300, CREAM, CREAM_200, CREAM_50, FOREST_600, INK, MEADOW_300, MUTED, MYSTIC, SKY, SKY_300, WHITE, circle, display,
    document, el_fill, element_icon, ellipse, group, line, paragraph, path, rarity_shape, rect, sheet_header, text, write,
)

SW, SH = 2400, 1700

SPECIES = {
    "CRT-001": {
        "name": "Sproutling", "element": "Nature", "ability": "Vine Call", "cd": "6 s · 12 studs",
        "personality": "Sunny, curious, a little clumsy. Leans toward light; the sprout perks up when happy and droops when sleepy.",
        "shape": "Round bean body (circle family) + pointed leaves. Soft base, sharp accents only at the leaf tips.",
        "palette": [("Body", "#A8D879"), ("Belly", "#E9F6D6"), ("Leaf", "#438B59"), ("Vein", "#CDEBAE"), ("Feet", "#5DAA4F"), ("Outline", "#293D35")],
        "materials": "SmoothPlastic body with a soft gradient texture (512²); leaves: single-sided cards with a vein mask; no PBR metalness.",
        "anim": [("Idle", "sprout sways ±6°, 2.4 s loop, slow blink every 3–5 s"), ("Follow hop", "squash 0.9 / stretch 1.1 per hop, 0.35 s"),
                 ("Vine Call", "plants feet, sprout glows, vines spiral out — 0.8 s"), ("Happy", "spin + leaf flutter, 0.6 s"), ("Sleepy", "sprout droops, 'zz' petals")],
        "vfx": "Leaf petals + soft green sparkles; ground ring of tiny sprouts on cast. Max 20 particles; no glow bloom.",
        "attach": [("HeadAttachment", 0, -96), ("BackAttachment", 26, -40), ("RootAttachment", 0, 0), ("Trail0 / Trail1", -40, -20)],
        "evolution": "Juvenile: longer legs, leafy mane · Adult: sturdy quadruped, flowering vine tail (catalog §CRT-001).",
    },
    "CRT-002": {
        "name": "Emberpup", "element": "Fire", "ability": "Ember Snap", "cd": "5 s · 10 studs",
        "personality": "Loyal, bouncy, brave for its size. Hums when it naps; its tail coal brightens when excited.",
        "shape": "Scalloped puffball (cloud family) + triangular ear flames. Triangles only at the ears, tuft and tail tip.",
        "palette": [("Fur", "#F28C68"), ("Muzzle", "#FFF3DC"), ("Ear flame", "#F6C453"), ("Coal", "#FFB347"), ("Paws", "#B8463A"), ("Outline", "#293D35")],
        "materials": "Matte fur read via scallop silhouette (no hair cards); tail coal uses Neon only on a tiny core part (< 5 % of surface).",
        "anim": [("Idle", "fluff breathing scale 1.0↔1.03, tail wag, 1.8 s"), ("Follow trot", "4-beat waddle, ears bounce"),
                 ("Ember Snap", "crouch 0.2 s → snap jaw → spark arc, 0.7 s"), ("Happy", "tail helicopter, 0.6 s"), ("Sleepy", "curl into a ball, coal dims")],
        "vfx": "Warm embers + one stylised spark arc; smoke is soft cream puffs, never black. No screen-filling fire.",
        "attach": [("HeadAttachment", 0, -100), ("BackAttachment", 20, -46), ("RootAttachment", 0, 0), ("Trail0 / Trail1", -58, -34)],
        "evolution": "Juvenile: flame-tipped ears · Adult: lean, soft flame-coloured mane (stylised embers).",
    },
    "CRT-003": {
        "name": "Puddlet", "element": "Water", "ability": "Splash Jet", "cd": "5 s · 14 studs",
        "personality": "Gentle, wobbly, easily delighted. Leaves tiny puddles; startles into a jelly jiggle.",
        "shape": "Droplet (teardrop) — one point up, round bottom. Big raised eye bumps make it read as frog-ish.",
        "palette": [("Jelly", "#79C9EE"), ("Belly", "#BDE5F7"), ("Fin", "#3DA5FF"), ("Shine", "#FFFFFF"), ("Feet", "#4FAADB"), ("Outline", "#293D35")],
        "materials": "Glass-like read without real transparency: Transparency 0.15 max on an outer shell, opaque inner body, painted highlight.",
        "anim": [("Idle", "jelly wobble (squash 0.95), 1.6 s"), ("Follow hop", "low hop + puddle decal 1.5 s fade"),
                 ("Splash Jet", "inflate 0.2 s → arc jet → recoil wobble, 0.8 s"), ("Happy", "double hop + droplets"), ("Sleepy", "flattens into a puddle-shape")],
        "vfx": "Droplets + ripple rings; a single arcing water ribbon (Beam). Mist kept below 30 % opacity.",
        "attach": [("HeadAttachment", 0, -112), ("BackAttachment", 18, -50), ("RootAttachment", 0, 0), ("Trail0 / Trail1", -48, -16)],
        "evolution": "Juvenile: legs + fin crest · Adult: sleek frog-like, flowing fin ribbons.",
    },
}


def _panel(x, y, w, h, title):
    return rect(x, y, w, h, 22, CREAM_50, INK, 3) + display(x + 24, y + 44, title, size=24)


def sheet(sid):
    d = SPECIES[sid]
    el = d["element"]
    b = sheet_header(SW, f"{d['name']} — concept sheet", f"{sid} · {el} · Common · Starter · {d['ability']} ({d['cd']})", "DIRECTION", "CREATURE")
    # Turnaround
    b += _panel(40, 140, 1480, 560, "Turnaround (Baby stage)")
    for i, (view, lab) in enumerate([("front", "Front"), ("threeq", "Three-quarter"), ("side", "Side"), ("back", "Rear")]):
        cx = 220 + i * 360
        b += ellipse(cx, 610, 120, 16, CREAM_200) + creature(sid, view, cx, 600, 2.3)
        b += text(cx, 670, lab, size=18, weight=900, anchor="middle")
    b += line(60, 600, 1500, 600, MUTED, 1.5, dash="6 6") + text(1500, 590, "ground", size=13, fill=MUTED, weight=800, anchor="end")
    # Personality / shape
    b += _panel(1560, 140, 800, 560, "Personality & shape language")
    b += paragraph(1584, 220, d["personality"], size=19, max_chars=62)
    b += paragraph(1584, 340, d["shape"], size=19, max_chars=62)
    b += display(1584, 470, "Silhouette test", size=20)
    for i, sz in enumerate([1.4, 0.7, 0.35]):
        x = 1700 + i * 220
        b += silhouette(sid, x, 640, sz) + text(x, 680, ["128 px", "64 px", "32 px"][i], size=14, fill=MUTED, weight=900, anchor="middle")
    # Expressions
    b += _panel(40, 730, 1000, 420, "Expressions")
    for i, ex in enumerate(["happy", "curious", "sleepy", "determined"]):
        cx = 160 + i * 240
        b += circle(cx, 940, 100, el_fill(el), opacity=0.12) + creature(sid, "front", cx, 1030, 1.45, expression=ex)
        b += text(cx, 1110, ex.capitalize(), size=18, weight=900, anchor="middle")
    # Palette & materials
    b += _panel(1070, 730, 620, 420, "Palette & materials")
    for i, (nm, col) in enumerate(d["palette"]):
        x = 1094 + (i % 3) * 196
        y = 780 + (i // 3) * 110
        b += rect(x, y, 180, 62, 12, col, INK, 2) + text(x, y + 86, nm, size=15, weight=900) + text(x + 180, y + 86, col, size=14, fill=MUTED, weight=800, anchor="end")
    b += paragraph(1094, 1020, d["materials"], size=16, max_chars=64)
    # Scale
    b += _panel(1720, 730, 640, 420, "Scale (studs)")
    gy = 1100
    for k in range(0, 6):
        y = gy - k * 56
        b += line(1750, y, 1770, y, INK, 2) + text(1744, y + 5, str(k), size=13, weight=900, anchor="end")
    b += line(1760, gy, 1760, gy - 280, INK, 2)
    b += roblox_avatar(1850, gy, 1.6) + text(1850, gy + 26, "Avatar ≈ 5", size=14, weight=900, anchor="middle")
    for i, (lab, s_, h) in enumerate([("Baby 2.4", 1.0, 2.4), ("Juvenile*", 1.25, 3.0), ("Adult*", 1.5, 3.6)]):
        x = 1990 + i * 130
        b += group(creature(sid, "front", 0, 0, 1.3), f"translate({x} {gy})") if i == 0 else rect(x - 40 * s_, gy - h * 56, 80 * s_, h * 56, 18, el_fill(el), INK, 2, opacity=0.25, extra='stroke-dasharray="6 5"')
        b += text(x, gy + 26, lab, size=13, weight=900, anchor="middle")
    b += text(1744, 800, "* Juvenile/Adult are future stages; ratios per ASSET_PIPELINE (1.0 / 1.25 / 1.5).", size=12, fill=MUTED, weight=800)
    # Attachments
    b += _panel(40, 1180, 760, 480, "Attachment points (proposed unified set)")
    b += ellipse(300, 1600, 110, 14, CREAM_200) + creature(sid, "side", 300, 1590, 2.0)
    for nm, dx, dy in d["attach"]:
        x, y = 300 + dx * 2.0, 1590 + dy * 2.0
        b += circle(x, y, 9, AMBER, INK, 2.5) + line(x + 9, y, 560, y, INK, 1.5, dash="4 4") + text(570, y + 6, nm, size=16, weight=900)
    b += text(64, 1648, "Live slice names: Aura (= Root), Overhead (= Head + 1 stud), Mouth (ability). See owner decision.", size=13, fill=MUTED, weight=800)
    # Cosmetic
    b += _panel(830, 1180, 440, 480, "Cosmetic fit: Leaf Swirl")
    b += creature(sid, "threeq", 1050, 1560, 1.7, aura=True)
    b += text(854, 1640, "CSM-011 Aura · orbits RootAttachment, r ≈ 1.6 studs", size=14, fill=MUTED, weight=800)
    # Animation & VFX
    b += _panel(1300, 1180, 1060, 480, "Animation & element VFX")
    for i, (nm, desc) in enumerate(d["anim"]):
        y = 1250 + i * 46
        b += rect(1324, y - 24, 150, 34, 17, el_fill(el), INK, 2) + text(1399, y - 1, nm, size=15, fill=WHITE if el != "Nature" else INK, weight=900, anchor="middle")
        b += text(1490, y, desc, size=16, weight=800)
    b += element_icon(el, 1350, 1505, 1.0) + paragraph(1380, 1510, d["vfx"], size=16, max_chars=80)
    b += text(1324, 1590, "Reduced motion: no squash/stretch on UI previews; VFX particle counts halved, no flashes.", size=15, fill=MUTED, weight=800)
    b += text(1324, 1622, "Evolution direction: " + d["evolution"], size=15, fill=MUTED, weight=800)
    return write(f"creatures/{d['name'].lower()}-concept.svg", document(SW, SH, b, f"EggVerse {d['name']} concept", bg=CREAM))


def lineup():
    W, H = 1920, 900
    b = sheet_header(W, "Starter line-up", "Three readable silhouettes: circle (Nature) · cloud (Fire) · drop (Water)", "DIRECTION", "CREATURE")
    for i, sid in enumerate(SPECIES):
        cx = 360 + i * 600
        b += circle(cx, 480, 220, el_fill(SPECIES[sid]["element"]), opacity=0.15) + ellipse(cx, 700, 170, 22, CREAM_200)
        b += creature(sid, "threeq", cx, 690, 3.2)
        b += display(cx, 770, SPECIES[sid]["name"], size=34, anchor="middle") + text(cx, 806, f"{SPECIES[sid]['element']} · {SPECIES[sid]['ability']}", size=18, fill=MUTED, weight=900, anchor="middle")
        b += rarity_shape("Common", cx - 90, 840, 9) + text(cx - 74, 846, "Common", size=15, weight=900)
    return write("creatures/starter-lineup.svg", document(W, H, b, "EggVerse starter line-up", bg=CREAM))


def build():
    return [sheet(s) for s in SPECIES] + [lineup()]
