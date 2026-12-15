"""DEV-CAL-001 — coordinate calibration block (dev-only; never referenced by gameplay).

Authored in ROBLOX space (studs, Y up, front = -Z, right = +X) and converted to Blender space with
evpipe.conventions.roblox_to_blender, so the same numbers can be measured after a Studio import.

Known geometry (Roblox space):
- bounds exactly X -2..2 (4 studs), Y 0..3 (3 studs), Z -1..1 (2 studs); bottom on the ground (Y = 0);
- red mast on the RIGHT (+X) side, green cap on top of it (+Y);
- blue arrow on the top face pointing to the FRONT (-Z);
- block letters F / B / R / L on the front / back / right / left faces (readable from outside).
Any import that mirrors, yaws or rescales the model is visible at a glance and measurable.
"""

from evblend import geo

PX = 0.11  # glyph pixel (studs)
GAP = 0.012  # keeps glyph boxes from sharing vertices
GLYPHS = {
    "F": ["###", "#..", "##.", "#..", "#.."],
    "B": ["##.", "#.#", "##.", "#.#", "##."],
    "R": ["##.", "#.#", "##.", "#.#", "#.#"],
    "L": ["#..", "#..", "#..", "#..", "###"],
}
# face: (letter, outward normal, face centre) in Roblox space
FACES = [
    ("F", (0, 0, -1), (0, 0.5, -0.95)),
    ("B", (0, 0, 1), (0, 0.5, 0.95)),
    ("R", (1, 0, 0), (1.95, 0.5, 0)),
    ("L", (-1, 0, 0), (-1.95, 0.5, 0)),
]


def _cross(a, b):
    return (a[1] * b[2] - a[2] * b[1], a[2] * b[0] - a[0] * b[2], a[0] * b[1] - a[1] * b[0])


def _rbx_box(builder, ctx, centre, size, swatch):
    """Axis-aligned box given in Roblox space."""
    cx, cy, cz = ctx.C.roblox_to_blender(centre)
    sx, sy, sz = size
    builder.add(geo.box(sx, sz, sy), swatch, geo.trs((cx, cy, cz)), smooth=False)


def _prism(builder, ctx, tri, y0, y1, swatch):
    """Vertical triangular prism; tri = three (x, z) points in Roblox space."""
    pts = [ctx.C.roblox_to_blender((x, y, z)) for y in (y0, y1) for (x, z) in tri]
    from mathutils import Vector

    verts = [Vector(p) for p in pts]
    faces = [(0, 1, 2), (3, 5, 4), (0, 3, 4, 1), (1, 4, 5, 2), (2, 5, 3, 0)]
    builder.add((verts, faces), swatch, smooth=False)


def build(ctx):
    b = geo.MeshBuilder(ctx.names["mesh"])
    # Slab 3.9 x 1 x 1.9 (letters protrude to the exact 4 x 2 footprint).
    _rbx_box(b, ctx, (0, 0.5, 0), (3.9, 1.0, 1.9), "debug.neutral")
    # Mast on the right (+X), sunk 0.02 into the slab; green cap marks +Y at Y = 3.
    _rbx_box(b, ctx, (1.5, 1.89, 0), (0.5, 1.82, 0.5), "debug.x")
    _rbx_box(b, ctx, (1.5, 2.875, 0), (0.6, 0.25, 0.6), "debug.y")
    # Front arrow on the top face: shaft + head pointing to -Z.
    _rbx_box(b, ctx, (0, 1.04, 0.15), (0.24, 0.1, 0.8), "debug.z")
    _prism(b, ctx, [(-0.36, -0.25), (0.36, -0.25), (0, -0.85)], 0.98, 1.1, "debug.z")

    up = (0, 1, 0)
    for letter, n, centre in FACES:
        d = tuple(-x for x in n)
        right = _cross(d, up)
        rows = GLYPHS[letter]
        for r, row in enumerate(rows):
            c = 0
            while c < 3:
                if row[c] != "#":
                    c += 1
                    continue
                start = c
                while c < 3 and row[c] == "#":
                    c += 1
                run = c - start
                mid = (start + c - 1) / 2 - 1  # columns -1..1
                pos = [centre[i] + right[i] * mid * PX + up[i] * (2 - r) * PX + n[i] * 0.015 for i in range(3)]
                size = [abs(right[i]) * (run * PX - GAP) + abs(up[i]) * (PX - GAP) + abs(n[i]) * 0.07 for i in range(3)]
                _rbx_box(b, ctx, pos, size, "debug.dark")

    atlas, mat = ctx.material([b])
    obj = ctx.mesh(b, atlas, mat)
    ctx.attachments()
    return {"meshes": [obj], "ref_avatar": 4.0, "notes": ["authored in Roblox space; see module docstring for the known geometry"]}
