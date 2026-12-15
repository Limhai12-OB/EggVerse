"""EGG-MEADOW — Meadow Egg test asset (EGG_ART_GUIDE.md; proof of concept, not final art).

Shell: one smooth lathe mesh, width : height = 1 : 1.3, 2.2 studs tall, base-centre pivot, ≤ 400 tris.
Colour zones come from the palette atlas: darker base rim, peach underside, cream shell and a
leaf-green zig-zag band whose edges are real geometry (6 peaks around = 3 per visible face).
Sprout: a separate small mesh (stem + two leaves, ≤ 120 tris) so it can sway in Roblox; its sway
pivot is the stem base at Roblox (0, 2.2, 0).
"""

import math

from mathutils import Vector

from evblend import geo

H = 2.2
W = H / 1.3
SEGMENTS = 24  # 6 zig-zag peaks x 4 segments
PEAKS = 6


def radius(t: float) -> float:
    """Egg profile: an ellipse made egg-shaped (wider below the middle, narrower crown)."""
    u = 2 * min(max(t, 0.0), 1.0) - 1
    return (W / 2) * math.sqrt(max(0.0, 1 - u * u)) * (1 - 0.16 * u)


def tri_wave(seg: int) -> float:
    return (1, 0, -1, 0)[seg % 4]


def shell(builder):
    # Ring heights as fractions of H; "zig" rings follow the zig-zag (±amp around a centre).
    rings = [("flat", 0.045), ("flat", 0.15), ("flat", 0.29), ("zig", 0.415), ("zig", 0.525), ("flat", 0.68), ("flat", 0.84), ("flat", 0.95)]
    amp = 0.06
    verts = [Vector((0, 0, 0))]
    ring_idx = []
    for kind, t0 in rings:
        idx = []
        for s in range(SEGMENTS):
            t = t0 + (amp * tri_wave(s) if kind == "zig" else 0.0)
            # normalise peak radius to exactly W/2
            r = radius(t) / max(radius(x / 200) for x in range(201)) * (W / 2)
            a = s / SEGMENTS * math.tau
            idx.append(len(verts))
            verts.append(Vector((math.cos(a) * r, math.sin(a) * r, t * H)))
        ring_idx.append(idx)
    top = len(verts)
    verts.append(Vector((0, 0, H)))

    faces, swatches = [], []
    zone = ["shell.rim", "shell.peach", "shell.cream", "shell.cream", "shell.meadowBand", "shell.cream", "shell.cream", "shell.cream", "shell.cream"]
    for s in range(SEGMENTS):  # bottom fan = darker base rim
        faces.append((0, ring_idx[0][(s + 1) % SEGMENTS], ring_idx[0][s]))
        swatches.append(zone[0])
    for k in range(len(ring_idx) - 1):
        lo, hi = ring_idx[k], ring_idx[k + 1]
        for s in range(SEGMENTS):
            n = (s + 1) % SEGMENTS
            faces.append((lo[s], lo[n], hi[n], hi[s]))
            swatches.append(zone[k + 1])
    for s in range(SEGMENTS):
        faces.append((ring_idx[-1][s], ring_idx[-1][(s + 1) % SEGMENTS], top))
        swatches.append(zone[-1])
    # Add as one component, then fix the per-face swatches.
    start = len(builder.face_swatch)
    builder.add((verts, faces), "shell.cream", smooth=True)
    for i, sw in enumerate(swatches):
        builder.face_swatch[start + i] = sw


def sprout(builder):
    base = H - 0.04  # sunk into the crown so there is no visible gap
    stem_pts = [Vector((0, 0, base)), Vector((0, 0.02, base + 0.14)), Vector((0, 0.05, base + 0.27))]
    builder.add(geo.tube(stem_pts, [0.055, 0.05, 0.04], sides=5), "foliage.stem", smooth=True)
    tip = stem_pts[-1]
    for side in (-1, 1):
        shape = geo.leaf(0.42, 0.22, 0.05, curl=0.18, segments=6, rings=4)
        m = geo.trs((tip.x - side * 0.03, tip.y, tip.z - 0.02), rotation=(0, -20, 90 + side * 90 + 10 * side), scale=(1, 1, 1))
        builder.add(shape, "foliage.leaf", m, smooth=True)


def build(ctx):
    shell_b = geo.MeshBuilder(ctx.names["mesh"] + "_Shell")
    shell(shell_b)
    sprout_b = geo.MeshBuilder(ctx.names["mesh"] + "_Sprout")
    sprout(sprout_b)
    atlas, mat = ctx.material([shell_b, sprout_b])
    objs = [ctx.mesh(shell_b, atlas, mat), ctx.mesh(sprout_b, atlas, mat)]
    ctx.attachments()
    return {"meshes": objs, "ref_avatar": 2.4, "notes": ["sprout sway pivot: stem base, Roblox (0, 2.2, 0)"]}
