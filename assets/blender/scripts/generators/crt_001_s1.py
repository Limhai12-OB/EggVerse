"""CRT-001_S1 revision 0.2.0 — Sproutling PRODUCTION model ("Sunny Bean", concept A).

Owner-approved direction (Prompt 07.1 approval, 2026-12-16): concept A refined for production. The
generator is self-contained and deterministic: running it again reproduces the mesh, UVs, painted
albedo atlas, skin weights and clips exactly.

  * one mesh SM_Sproutling (10 closed parts), one material M_Sproutling, one 512² albedo atlas
    with a designed UV layout (body front gets the most texels: eyes, blush and mouth read at 64 px);
  * the existing 10-bone skeleton and the published Idle/Walk keys (generators/sproutling_rig.py),
    untouched, so the live animation assets keep working;
  * new one-shot clips Hatch (reveal), Ability (Vine Call, "Cast" marker) and Celebrate, keyed on the
    same bones, every clip starting/ending at rest where gameplay blends into Idle;
  * budget: D-069 Sproutling hero exception, <= 4,000 triangles (manifest "budget").
Blender space: Z up, front = -Y, model's left = +X, base-centre pivot, 1 unit = 1 stud.
"""

from __future__ import annotations

import math

import bmesh
import bpy
import numpy as np
from mathutils import Matrix, Quaternion, Vector
from mathutils.bvhtree import BVHTree

from evblend import paint as P
from evblend import rig
from generators.sproutling_rig import ATTACH_BONES, BONES, animate, cosmetic_test

TEX = 512  # final atlas size
SS = 2  # supersampling factor for painting

PAL = {
    "base": "#8CC663", "body": "#A8D879", "top": "#BDE491", "belly": "#EEF6DA", "bellyLow": "#E3F0CC",
    "mark": "#86BF5B", "markRib": "#B9E08F", "blush": "#F3A69E", "ink": "#293D35", "inkTop": "#1F2D28",
    "inkLow": "#355443", "iris": "#4F7D62", "irisLow": "#7FAE8C", "glint": "#FFFFFF",
    "leaf": "#438B59", "leafTip": "#66B25E", "leafEdge": "#3A7A4E", "vein": "#CDEBAE",
    "leafUnder": "#5E9F69", "leafUnderTip": "#82BD79", "veinUnder": "#B9DDA0",
    "feet": "#5DAA4F", "sole": "#4A8C42", "feetTop": "#72BC5F",
    "stem": "#4E9A55", "stemBase": "#3F8A4C", "tailTip": "#6DB85A",
    "petal": "#F2A08C", "petalTip": "#FAD5C6", "petalSeam": "#DE8A78", "calyx": "#5DAA4F",
}
C = {k: P.hex_rgb(v) for k, v in PAL.items()}

# Atlas layout in pixels of the 512 atlas (x0, y0, x1, y1), v = 0 at the bottom.
REGIONS = {
    "body": (2, 190, 510, 510),
    "leafTop": (4, 4, 164, 84),
    "leafBot": (168, 4, 328, 84),
    "eyeL": (336, 4, 420, 88),
    "eyeR": (424, 4, 508, 88),
    "foot": (4, 92, 132, 182),
    "stem": (136, 92, 200, 182),
    "tail": (204, 92, 380, 140),
    "bud": (384, 92, 508, 182),
}
PARTS = list(REGIONS)

BODY_C = Vector((0.0, 0.0, 0.76))
BODY_R = (0.84, 0.74, 0.74)


def ruv(region: str, a: float, b: float) -> tuple:
    x0, y0, x1, y1 = REGIONS[region]
    return ((x0 + a * (x1 - x0)) / TEX, (y0 + b * (y1 - y0)) / TEX)


class Geo:
    """Mesh under construction: vertices with skin weights; faces with per-corner UV + paint params."""

    def __init__(self):
        self.v, self.w, self.f, self.fuv, self.fprm, self.fpart = [], [], [], [], [], []
        self.components = 0

    def vert(self, co, weights) -> int:
        self.v.append(Vector(co))
        self.w.append(weights)
        return len(self.v) - 1

    def face(self, ids, uvs, prms, part: str) -> None:
        assert len(set(ids)) == len(ids), "face repeats a vertex"
        self.f.append(tuple(ids))
        self.fuv.append([tuple(u) for u in uvs])
        self.fprm.append([tuple(p) + (0.0,) * (3 - len(p)) for p in prms])
        self.fpart.append(PARTS.index(part))


# --- weights ---------------------------------------------------------------------------------------
def body_head(z: float) -> dict:
    s = rig.smoothstep_weight(z, 0.75, 1.15)
    return {"Body": 1 - s, "Head": s} if 0 < s < 1 else ({"Head": 1.0} if s >= 1 else {"Body": 1.0})


def blend(a: str, b: str, s: float) -> dict:
    return {a: 1 - s, b: s} if 0 < s < 1 else ({b: 1.0} if s >= 1 else {a: 1.0})


# --- parts -----------------------------------------------------------------------------------------
def body_point(u: Vector) -> Vector:
    """Unit sphere -> bean body (concept A): rounded seat, wider base, crown leaning forward."""
    p = Vector(u)
    if p.z < -0.62:
        p.z = -0.62 + (p.z + 0.62) * 0.55
    p.x *= 1 + 0.07 * (-p.z)
    p.y *= 1 + 0.05 * (-p.z)
    p.y -= 0.05 * max(p.z, 0) ** 2
    return Vector((p.x * BODY_R[0], p.y * BODY_R[1], p.z * BODY_R[2])) + BODY_C


def body_u(theta: float) -> float:
    """Azimuth (0 = front, +pi/2 = model's left) -> u; the front half gets 68% of the width."""
    a = min(abs(theta) / math.pi, 1.0)
    h = 1.36 * a if a <= 0.5 else 0.68 + 0.64 * (a - 0.5)
    return 0.5 + math.copysign(h, theta) / 2


def lat_long(G, region, part, n_seg, n_ring, point_fn, weight_fn, param_fn, u_fn=None):
    """Closed lat-long surface. point_fn(theta, phi) -> Vector; theta in [-pi, pi), phi in [-pi/2, pi/2].

    Seam at theta = +-pi (u = 0 | 1); single-vertex poles whose fan corners take the segment's mid-u."""
    u_fn = u_fn or (lambda th: (th + math.pi) / (2 * math.pi))
    thetas = [-math.pi + 2 * math.pi * j / n_seg for j in range(n_seg)]
    phis = [-math.pi / 2 + math.pi * i / n_ring for i in range(n_ring + 1)]
    th_at = lambda j: math.pi if j == n_seg else thetas[j]  # noqa: E731
    u_at = lambda j: 1.0 if j == n_seg else u_fn(thetas[j])  # noqa: E731
    rows = []
    for i, ph in enumerate(phis):
        if i in (0, n_ring):
            p = point_fn(0.0, ph)
            rows.append([G.vert(p, weight_fn(p))])
        else:
            rows.append([G.vert(p, weight_fn(p)) for p in (point_fn(th, ph) for th in thetas)])

    def corner(i, j):
        if i in (0, n_ring):  # pole: j is the fan segment
            u, th = (u_at(j) + u_at(j + 1)) / 2, (th_at(j) + th_at(j + 1)) / 2
            return rows[i][0], ruv(region, u, i / n_ring), param_fn(th, phis[i])
        return rows[i][j % n_seg], ruv(region, u_at(j), i / n_ring), param_fn(th_at(j), phis[i])

    for i in range(n_ring):
        for j in range(n_seg):
            if i == 0:
                cs = [corner(0, j), corner(1, j + 1), corner(1, j)]
            elif i == n_ring - 1:
                cs = [corner(i, j), corner(i, j + 1), corner(n_ring, j)]
            else:
                cs = [corner(i, j), corner(i, j + 1), corner(i + 1, j + 1), corner(i + 1, j)]
            G.face([c[0] for c in cs], [c[1] for c in cs], [c[2] for c in cs], part)
    G.components += 1


def unit(th: float, ph: float) -> Vector:
    return Vector((math.sin(th) * math.cos(ph), -math.cos(th) * math.cos(ph), math.sin(ph)))


def build_body(G):
    lat_long(
        G, "body", "body", 36, 22,
        lambda th, ph: body_point(unit(th, ph)),
        lambda p: body_head(p.z),
        lambda th, ph: tuple(unit(th, ph)),
        u_fn=body_u,
    )


class BodySurface:
    def __init__(self, G, first_face, last_face):
        faces = [G.f[i] for i in range(first_face, last_face)]
        self.bvh = BVHTree.FromPolygons([tuple(v) for v in G.v], faces)

    def hit(self, direction, inset=0.0):
        d = Vector(direction).normalized()
        origin = BODY_C + Vector((0, 0, 0.05)) + d * 5
        loc, nrm, _, _ = self.bvh.ray_cast(origin, -d)
        assert loc is not None, f"ray missed the body for {tuple(direction)}"
        if nrm.dot(d) < 0:
            nrm = -nrm
        return loc - nrm * inset, nrm


def frame_from_normal(n: Vector):
    f = n.normalized()
    up = (Vector((0, 0, 1)) - f * f.z).normalized()
    right = up.cross(f).normalized()  # viewer's right (+X for a front-facing feature)
    return right, up, f


def build_eye(G, surf, side, region):
    radii = (0.142, 0.178, 0.078)  # right, up, out (studs)
    p, n = surf.hit((side * 0.36, -1, 0.26), inset=0.075 * 0.35)
    r, u, f = frame_from_normal(n)
    w = body_head(p.z)
    n_seg, n_ring = 14, 8

    def pt(th, ph):
        # pole axis = f: ph = +pi/2 is the front pole (eye centre)
        c, s = math.cos(ph), math.sin(ph)
        return p + f * radii[2] * s + (r * radii[0] * math.cos(th) + u * radii[1] * math.sin(th)) * c

    def prm(th, ph):
        c = math.cos(ph)
        return (c * math.cos(th), c * math.sin(th), math.sin(ph))

    # Planar UV from the eye plane (the hidden back half reuses the same texels).
    start = len(G.f)
    lat_long(G, region, region, n_seg, n_ring, pt, lambda q: w, prm)
    for k in range(start, len(G.f)):
        G.fuv[k] = [ruv(region, (pp[0] + 1) / 2, (pp[1] + 1) / 2) for pp in G.fprm[k]]


def build_foot(G, side):
    """Bean-shaped foot: flat sole, wider toes, slight toe upturn, splayed 10 deg outward.
    The right foot is the exact mirror of the left (shared UV island)."""
    bone = "Foot_L" if side > 0 else "Foot_R"
    yaw = Matrix.Rotation(math.radians(10), 3, "Z")

    def pt(th, ph):
        x, y, z = unit(th, ph)
        x *= 1 + 0.12 * max(-y, 0)
        z = z * 0.55 if z < 0 else z
        z += 0.12 * max(-y - 0.55, 0) * max(z + 0.2, 0)
        q = Vector((0.35, -0.3, 0.0715)) + yaw @ Vector((x * 0.21, y * 0.27, z * 0.13))
        return Vector((q.x * side, q.y, q.z))

    lat_long(G, "foot", "foot", 14, 8, pt, lambda q: {bone: 1.0}, lambda th, ph: tuple(unit(th, ph)))


def tube(G, region, part, pts, radii, sides, weight_fn, tip_len=0.6):
    """Capped tube along pts (parallel-transport frames). Param = (s along 0..1, angle 0..1)."""
    pts = [Vector(p) for p in pts]
    n = len(pts)
    seg = [0.0]
    for a, b in zip(pts, pts[1:]):
        seg.append(seg[-1] + (b - a).length)
    total = seg[-1]
    rings, prev = [], None
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, n - 1)] - pts[max(i - 1, 0)]).normalized()
        if prev is None:
            ref = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
            nn = t.cross(ref).normalized()
        else:
            nn = (prev - t * prev.dot(t)).normalized()
        prev = nn
        bn = t.cross(nn)
        s = seg[i] / total
        ring = []
        for k in range(sides):
            a = 2 * math.pi * k / sides
            q = p + (nn * math.cos(a) + bn * math.sin(a)) * radii[i]
            ring.append(G.vert(q, weight_fn(s, q)))
        rings.append(ring)
    for i in range(n - 1):
        s0, s1 = seg[i] / total, seg[i + 1] / total
        for k in range(sides):
            k1 = k + 1
            ids = [rings[i][k], rings[i + 1][k], rings[i + 1][k1 % sides], rings[i][k1 % sides]]
            uvs = [ruv(region, s0, k / sides), ruv(region, s1, k / sides), ruv(region, s1, k1 / sides), ruv(region, s0, k1 / sides)]
            prm = [(s0, k / sides), (s1, k / sides), (s1, k1 / sides), (s0, k1 / sides)]
            G.face(ids, uvs, prm, part)
    for end in (0, n - 1):
        d = (pts[0] - pts[1]) if end == 0 else (pts[-1] - pts[-2])
        tip = pts[end] + d.normalized() * radii[end] * tip_len
        s = 0.0 if end == 0 else 1.0
        tid = G.vert(tip, weight_fn(s, tip))
        for k in range(sides):
            k1 = (k + 1) % sides
            ids = [rings[end][k1], rings[end][k], tid] if end == 0 else [rings[end][k], rings[end][k1], tid]
            uvs = [ruv(region, s, (k + (1 if end == 0 else 0)) / sides), ruv(region, s, (k + (0 if end == 0 else 1)) / sides), ruv(region, s, (k + 0.5) / sides)]
            G.face(ids, uvs, [(s, (k + 0.5) / sides)] * 3, part)
    G.components += 1
    return pts


def build_stem(G):
    pts = [(0, 0.02, 1.36), (0, 0.012, 1.52), (0, 0.0, 1.66), (0, -0.012, 1.8), (0, -0.01, 1.935)]
    radii = [0.072, 0.066, 0.06, 0.054, 0.05]
    tube(G, "stem", "stem", pts, radii, 8, lambda s, q: blend("Head", "Sprout", rig.smoothstep_weight(q.z, 1.55, 1.68)), tip_len=0.7)


def leaf_shape(s, t, L=0.73, W=0.5):
    """Leaf-local point (blade along +X, top face +Z) and thickness at (s 0..1 base->tip, t -1..1)."""
    side_w = 1.07 if t > 0 else 1.0  # slightly asymmetric halves read as organic
    half = W / 2 * (math.sin(math.pi * min(s, 0.999) ** 0.78) ** 0.85) * (1 - 0.12 * s) * side_w + 0.022 * (1 - s)
    x = s * L + 0.015 * math.sin(math.pi * s)
    y = t * half + 0.035 * math.sin(math.pi * s) * (1 - s)  # gentle S-curve of the midrib
    z = 0.36 * half * t * t + 0.16 * L * s * s - 0.018 * (1 - abs(t)) * math.sin(math.pi * s)
    thick = 0.042 * max(1 - t * t, 0) ** 0.8 * math.sin(math.pi * min(s, 1)) ** 0.5
    return Vector((x, y, z)), thick


def build_leaf(G, side):
    bone = "Leaf_L" if side > 0 else "Leaf_R"
    base = Vector((side * 0.03, 0.0, 1.92))
    # Rest direction of the Leaf bones is ~37 deg above horizontal; leaves splay 10 deg forward.
    m = Matrix.Rotation(math.radians(side * -10), 3, "Z") @ Matrix.Rotation(math.radians(-37), 3, "Y")
    mirror = Matrix.Diagonal((side, 1, 1))
    NU, NV = 11, 6
    ss = [i / NU for i in range(NU + 1)]
    ts = [-1 + 2 * j / NV for j in range(NV + 1)]
    top, bot = {}, {}
    tip = None
    for i, s in enumerate(ss):
        for j, t in enumerate(ts):
            if i == NU:
                if tip is None:
                    p, _ = leaf_shape(1.0, 0.0)
                    tip = G.vert(base + mirror @ (m @ p), {bone: 1.0})
                top[i, j] = bot[i, j] = tip
                continue
            p, th = leaf_shape(s, t)
            if th < 1e-6 or abs(t) == 1 or i == 0:
                vid = G.vert(base + mirror @ (m @ p), {bone: 1.0})
                top[i, j] = bot[i, j] = vid
            else:
                top[i, j] = G.vert(base + mirror @ (m @ (p + Vector((0, 0, th / 2)))), {bone: 1.0})
                bot[i, j] = G.vert(base + mirror @ (m @ (p - Vector((0, 0, th / 2)))), {bone: 1.0})
    for i in range(NU):
        for j in range(NV):
            cs = [(i, j), (i + 1, j), (i + 1, j + 1), (i, j + 1)]
            for grid, region, flip in ((top, "leafTop", False), (bot, "leafBot", True)):
                corners = [c for c in cs]
                ids = [grid[c] for c in corners]
                if i == NU - 1:  # tip row: triangle
                    corners = [cs[0], cs[1], cs[3]]
                    ids = [grid[c] for c in corners]
                if flip:
                    corners, ids = corners[::-1], ids[::-1]
                if side < 0:  # mirrored geometry: restore outward winding
                    corners, ids = corners[::-1], ids[::-1]
                uvs = [ruv(region, ss[a], (ts[b] + 1) / 2) for a, b in corners]
                prm = [(ss[a], ts[b]) for a, b in corners]
                G.face(ids, uvs, prm, region)
    G.components += 1


def build_tail(G):
    pts = [(0.0, 0.5, 0.4)]
    N = 18
    for i in range(N + 1):
        t = i / N
        a = t * 1.6 * math.pi
        rad = 0.25 * (1 - 0.45 * t)
        # out of the seat, up into an open curl that leans to the model's left (reads from behind)
        pts.append((0.06 * math.sin(math.pi * t * 0.9) ** 1.2, 0.62 + 0.3 * t + rad * math.sin(a) * 0.72, 0.38 + 0.24 * t + rad * (1 - math.cos(a))))
    # turn the curl's plane 35 deg about the vertical so the loop opens toward a rear camera
    turn, pivot = Matrix.Rotation(math.radians(35), 3, "Z"), Vector((0.0, 0.6, 0.0))
    pts = [pts[0]] + [tuple(pivot + turn @ (Vector(q) - pivot)) for q in pts[1:]]
    radii = [0.075] + [0.068 * (1 - 0.58 * i / N) for i in range(N + 1)]
    pts = tube(G, "tail", "tail", pts, radii, 8, lambda s, q: blend("Tail_1", "Tail_2", rig.smoothstep_weight(s, 0.3, 0.55)), tip_len=0.3)
    return pts[-1], (pts[-1] - pts[-3]).normalized()


def build_bud(G, base, axis):
    """Closed tulip-like bud on the tail tip: 3 soft petal lobes, pointed tip (Tail_2)."""
    axis = axis.normalized()
    ref = Vector((1, 0, 0)) if abs(axis.x) < 0.9 else Vector((0, 1, 0))
    e1 = axis.cross(ref).normalized()
    e2 = axis.cross(e1)
    start = base - axis * 0.03
    length, rmax = 0.27, 0.088

    def pt(th, ph):
        h = (ph + math.pi / 2) / math.pi  # 0 base -> 1 tip
        prof = math.sin(math.pi * min(h, 0.999) ** 0.72) ** 0.8 * (1 - 0.25 * h)
        lobe = 1 + 0.1 * math.cos(3 * th) * math.sin(math.pi * h)
        r = rmax * prof * lobe
        return start + axis * (h * length) + (e1 * math.cos(th) + e2 * math.sin(th)) * r

    lat_long(G, "bud", "bud", 12, 8, pt, lambda q: {"Tail_2": 1.0}, lambda th, ph: ((th + math.pi) / (2 * math.pi), (ph + math.pi / 2) / math.pi))


# --- painting --------------------------------------------------------------------------------------
def ellipse(x, z, cx, cz, rx, rz, e0=0.82, e1=1.08):
    d = np.sqrt(((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2)
    return 1 - P.smoothstep(e0, e1, d)


def leaf_spot(x, z, cx, cz, angle, rx, rz):
    ca, sa = math.cos(angle), math.sin(angle)
    dx, dz = x - cx, z - cz
    xr, zr = dx * ca + dz * sa, -dx * sa + dz * ca
    t = np.clip(zr / rz, -1, 1)
    w = rx * np.maximum(1 - t * t, 0) ** 0.8
    inside = 1 - P.smoothstep(0.86, 1.0, np.abs(zr / rz))
    shape = (1 - P.smoothstep(0.8, 1.0, np.abs(xr) / np.maximum(w, 1e-4))) * inside
    rib = (1 - P.smoothstep(0.014, 0.026, np.abs(xr))) * (1 - P.smoothstep(0.55, 0.85, t)) * inside
    return shape, rib


def paint_body(F):
    z = F[:, 2]
    ux, uy, uz = F[:, 3], F[:, 4], F[:, 5]
    zt = np.clip((z - 0.15) / (1.48 - 0.15), 0, 1)
    col = P.mix(C["base"], C["body"], P.smoothstep(0.0, 0.5, zt))
    col = P.mix(col, C["top"], P.smoothstep(0.5, 1.0, zt))
    col = col * (1 - 0.14 * (1 - P.smoothstep(0.14, 0.42, z)))[:, None]  # soft occlusion at the seat
    col = col * (1 - 0.12 * P.smoothstep(0.955, 0.995, uz))[:, None]  # where the stem emerges
    front = P.smoothstep(-0.02, -0.3, uy)
    back = P.smoothstep(0.08, 0.3, uy)
    # cream belly: wide soft transition, slightly deeper at the bottom
    belly = ellipse(ux, uz, 0.0, -0.36, 0.5, 0.42, 0.78, 1.1) * front
    bcol = P.mix(C["bellyLow"], C["belly"], P.smoothstep(-0.75, -0.2, uz))
    col = P.mix(col, bcol, belly)
    # back markings: two upper leaves and a lower one, each with a lighter midrib
    mk = np.zeros_like(ux)
    rb = np.zeros_like(ux)
    for cx, cz, ang, rx, rz in ((-0.3, 0.42, 0.55, 0.15, 0.3), (0.3, 0.42, -0.55, 0.15, 0.3), (0.0, 0.06, 0.0, 0.14, 0.28)):
        s, r = leaf_spot(ux, uz, cx, cz, ang, rx, rz)
        mk = np.maximum(mk, s)
        rb = np.maximum(rb, r)
    col = P.mix(col, C["mark"], mk * back * 0.95)
    col = P.mix(col, C["markRib"], rb * mk * back * 0.95)
    # blush
    bl = np.maximum(ellipse(ux, uz, 0.56, 0.04, 0.15, 0.09, 0.35, 1.0), ellipse(ux, uz, -0.56, 0.04, 0.15, 0.09, 0.35, 1.0)) * front
    col = P.mix(col, C["blush"], bl * 0.72)
    # "w" mouth (ink), drawn in the front unit-sphere plane
    near = (np.abs(ux) < 0.16) & (uz > -0.16) & (uz < 0.02) & (uy < 0)
    if near.any():
        ts = np.linspace(-1, 1, 41)
        pts = np.stack([0.1 * ts, -0.035 - 0.055 * (1 - np.abs(np.abs(ts) * 2 - 1) ** 1.3)], axis=1)
        dist, arc = P.polyline_distance(ux[near], uz[near], pts)
        hw = 0.0145 * (0.55 + 0.45 * np.sin(np.pi * arc))
        a = 1 - P.smoothstep(hw - 0.004, hw + 0.004, dist)
        col[near] = P.mix(col[near], C["ink"], a)
    return col


def paint_eye(F):
    ex, ez = F[:, 3], F[:, 4]
    col = P.mix(C["inkLow"], C["inkTop"], P.smoothstep(-0.7, 0.6, ez))
    iris = ellipse(ex, ez, 0.0, -0.5, 0.66, 0.4, 0.6, 1.05) * P.smoothstep(0.0, -0.3, ez)
    col = P.mix(col, P.mix(C["iris"], C["irisLow"], P.smoothstep(-0.45, -0.85, ez)), iris)
    col = col * (1 - 0.25 * P.smoothstep(0.82, 1.0, np.hypot(ex, ez)))[:, None]  # darker rim = depth
    g1 = ellipse(ex, ez, -0.3, 0.36, 0.26, 0.3, 0.86, 1.0)
    g2 = ellipse(ex, ez, 0.36, -0.2, 0.12, 0.12, 0.8, 1.0)
    col = P.mix(col, C["glint"], np.maximum(g1, g2 * 0.92))
    return col


def leaf_veins(s, t):
    at = np.abs(t)
    w = 0.1 * (1 - 0.65 * s)
    rib = (1 - P.smoothstep(w * 0.55, w, at)) * (1 - P.smoothstep(0.86, 0.98, s))
    side = np.zeros_like(s)
    for k in (0.2, 0.4, 0.6, 0.78):
        d = np.abs(s - (k + 0.24 * at))
        side = np.maximum(side, 1 - P.smoothstep(0.01, 0.02, d))
    side *= P.smoothstep(0.08, 0.16, at) * (1 - P.smoothstep(0.7, 0.86, at))
    return rib, side


def paint_leaf_top(F):
    s, t = F[:, 3], F[:, 4]
    col = P.mix(C["leaf"], C["leafTip"], P.smoothstep(0.05, 1.0, s))
    col = P.mix(col, C["leafTip"], (1 - np.abs(t)) * 0.18)
    col = P.mix(col, C["leafEdge"], P.smoothstep(0.72, 1.0, np.abs(t)) * 0.55)
    rib, side = leaf_veins(s, t)
    col = P.mix(col, C["vein"], rib * 0.8)
    return P.mix(col, C["vein"], side * 0.42)


def paint_leaf_bot(F):
    s, t = F[:, 3], F[:, 4]
    col = P.mix(C["leafUnder"], C["leafUnderTip"], P.smoothstep(0.05, 1.0, s))
    rib, side = leaf_veins(s, t)
    col = P.mix(col, C["veinUnder"], rib * 0.9)
    return P.mix(col, C["veinUnder"], side * 0.5)


def paint_foot(F):
    fx, fy, fz = F[:, 3], F[:, 4], F[:, 5]
    col = P.mix(C["sole"], C["feet"], P.smoothstep(-0.6, -0.05, fz))
    col = P.mix(col, C["feetTop"], P.smoothstep(0.2, 0.95, fz) * 0.65)
    crease = np.zeros_like(fx)
    for cx in (-0.3, 0.3):
        crease = np.maximum(crease, 1 - P.smoothstep(0.025, 0.05, np.abs(fx - cx)))
    crease *= P.smoothstep(-0.5, -0.8, fy) * P.smoothstep(-0.35, 0.0, fz) * (1 - P.smoothstep(0.35, 0.6, fz))
    return P.mix(col, C["sole"], crease * 0.7)


def paint_stem(F):
    s = F[:, 3]
    return P.mix(C["stemBase"], C["feet"], P.smoothstep(0.0, 1.0, s))


def paint_tail(F):
    s = F[:, 3]
    col = P.mix(C["stem"], C["tailTip"], P.smoothstep(0.1, 1.0, s))
    return col * (1 - 0.15 * (1 - P.smoothstep(0.0, 0.12, s)))[:, None]


def paint_bud(F):
    a, h = F[:, 3], F[:, 4]
    col = P.mix(C["petal"], C["petalTip"], P.smoothstep(0.35, 1.0, h))
    lobe = np.abs(((a * 3) % 1.0) - 0.5)  # 0 at a petal centre... 0.5 at the seam between petals
    seam = P.smoothstep(0.43, 0.5, lobe) * P.smoothstep(0.3, 0.5, h) * (1 - P.smoothstep(0.85, 0.98, h))
    col = P.mix(col, C["petalSeam"], seam * 0.7)
    d = np.abs(lobe - 0.5) / 0.5  # 0 at a seam (sepal centre) -> 1 at a petal centre
    hc = 0.24 + 0.3 * np.maximum(1 - d, 0) ** 1.6  # pointed sepals between the petals
    calyx = 1 - P.smoothstep(hc - 0.025, hc + 0.025, h)
    return P.mix(col, P.mix(C["calyx"], C["tailTip"], P.smoothstep(0.0, 0.4, h)), calyx)


PAINTERS = {
    "body": paint_body, "eyeL": paint_eye, "eyeR": paint_eye, "leafTop": paint_leaf_top, "leafBot": paint_leaf_bot,
    "foot": paint_foot, "stem": paint_stem, "tail": paint_tail, "bud": paint_bud,
}


def paint_atlas(G) -> np.ndarray:
    uv, feat, part = [], [], []
    for fi, ids in enumerate(G.f):
        tris = [(0, 1, 2)] if len(ids) == 3 else [(0, 1, 2), (0, 2, 3)]
        for tri in tris:
            uv.append([G.fuv[fi][k] for k in tri])
            feat.append([tuple(G.v[ids[k]]) + G.fprm[fi][k] for k in tri])
            part.append(G.fpart[fi])
    size = TEX * SS
    F, pid, cov = P.rasterize(size, np.array(uv), np.array(feat, dtype=np.float32), np.array(part))
    img = np.zeros((size, size, 3), dtype=np.float32)
    for k, name in enumerate(PARTS):
        m = pid == k
        if m.any():
            img[m] = PAINTERS[name](F[m])
    return P.finish(img, cov, SS, passes=12 * SS, fill=C["body"])


# --- Blender objects ---------------------------------------------------------------------------------
def make_material(ctx, rgba):
    img = bpy.data.images.new(ctx.names["texture"], TEX, TEX, alpha=False)
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(rgba.ravel())
    path = f"{ctx.out}/T_{ctx.model}_Albedo.png"
    ctx.M.save_image(img, path)
    img.filepath = path
    img.source = "FILE"
    img.reload()
    ctx.texture_path = path
    mat = bpy.data.materials.new(ctx.names["material"])
    mat.use_nodes = True
    nt = mat.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    tex = nt.nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Linear"
    nt.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    bsdf.inputs["Roughness"].default_value = 0.62
    bsdf.inputs["Metallic"].default_value = 0.0
    return mat


def make_object(ctx, G, mat):
    me = bpy.data.meshes.new(ctx.names["mesh"])
    me.from_pydata([tuple(v) for v in G.v], [], G.f)
    uvl = me.uv_layers.new(name="UVMap")
    for poly in me.polygons:
        for k, li in enumerate(range(poly.loop_start, poly.loop_start + poly.loop_total)):
            uvl.data[li].uv = G.fuv[poly.index][k]
    n_faces = len(me.polygons)
    me.validate(clean_customdata=False)
    assert len(me.polygons) == n_faces, "mesh validation removed faces"
    bm = bmesh.new()
    bm.from_mesh(me)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(me)
    bm.free()
    for poly in me.polygons:
        poly.use_smooth = True
    me.materials.append(mat)
    obj = bpy.data.objects.new(ctx.names["mesh"], me)
    ctx.S.collection(ctx.S.EXPORT).objects.link(obj)
    for b in sorted({b for w in G.w for b in w}):
        obj.vertex_groups.new(name=b)
    for vi, w in enumerate(G.w):
        for b, val in w.items():
            if val > 0:
                obj.vertex_groups[b].add([vi], val, "REPLACE")
    obj["ev_components"] = G.components
    return obj


# --- new clips ---------------------------------------------------------------------------------------
X, Y, Z = (1, 0, 0), (0, 1, 0), (0, 0, 1)
LIFT = {"Leaf_L": (0, -1, 0), "Leaf_R": (0, 1, 0), "Tail_1": X, "Tail_2": X}  # +deg raises the tip
SWEEP_FWD = {"Leaf_L": -1, "Leaf_R": 1}  # yaw sign that swings a leaf tip toward the front


def key_pose(arm, frame, pose):
    """pose: {bone: ([(world_axis, deg), ...], world_loc)}; unlisted bones key at rest."""
    for b in arm.pose.bones:
        rots, loc = pose.get(b.name, ((), (0, 0, 0)))
        rt = arm.data.bones[b.name].matrix_local.to_3x3().transposed()
        q = Quaternion()
        for axis, deg in rots:
            q = Quaternion((rt @ Vector(axis)).normalized(), math.radians(deg)) @ q
        b.rotation_euler = q.to_euler("XYZ")
        b.location = rt @ Vector(loc)
        b.keyframe_insert("rotation_euler", frame=frame, group=b.name)
        b.keyframe_insert("location", frame=frame, group=b.name)


def leaves(lift=0.0, sweep=0.0, twist=0.0):
    return {
        b: ([(LIFT[b], lift), (Z, SWEEP_FWD[b] * sweep), (Y, twist * (1 if b == "Leaf_L" else -1))], (0, 0, 0))
        for b in ("Leaf_L", "Leaf_R")
    }


def pose(body=(0, 0, 0), body_up=0.0, head=(0, 0, 0), sprout=0.0, leaf=(0, 0, 0), tail=(0, 0, 0, 0), feet_up=0.0):
    """Compact pose: body/head = (pitch, roll, yaw) deg; leaf = (lift, sweep, twist); tail = (lift1, lift2, wag1, wag2)."""
    p = {
        "Body": ([(X, body[0]), (Y, body[1]), (Z, body[2])], (0, 0, body_up)),
        "Head": ([(X, head[0]), (Y, head[1]), (Z, head[2])], (0, 0, 0)),
        "Sprout": ([(X, sprout)], (0, 0, 0)),
        "Tail_1": ([(LIFT["Tail_1"], tail[0]), (Z, tail[2])], (0, 0, 0)),
        "Tail_2": ([(LIFT["Tail_2"], tail[1]), (Z, tail[3])], (0, 0, 0)),
        "Foot_L": ((), (0, 0, feet_up)),
        "Foot_R": ((), (0, 0, feet_up)),
    }
    p.update(leaves(*leaf))
    return p


CLIPS = {
    # Hatch reveal (1.6 s): curled up in the shell -> anticipation -> pop open -> curious look -> rest.
    "Hatch": [
        (1, pose(body=(8, 0, 0), body_up=-0.05, head=(9, 0, 0), sprout=12, leaf=(34, 0, 14), tail=(-18, 26, 0, 0))),
        (8, pose(body=(7, 2, 0), body_up=-0.045, head=(9, 3, 0), sprout=11, leaf=(32, 0, 12), tail=(-16, 24, 0, 0))),
        (14, pose(body=(10, -1, 0), body_up=-0.06, head=(11, -2, 0), sprout=14, leaf=(36, 0, 16), tail=(-20, 28, 0, 0))),
        (20, pose(body=(-7, 0, 0), body_up=0.14, head=(-12, 0, 0), sprout=-12, leaf=(-26, 6, -6), tail=(22, -10, 0, 0))),
        (26, pose(body=(-2, 0, 0), body_up=0.03, head=(-5, 7, 0), sprout=7, leaf=(12, -2, 4), tail=(6, 8, 6, 8))),
        (33, pose(body=(0, 0, 0), head=(0, -6, 4), sprout=-3, leaf=(-7, 0, 0), tail=(-4, -4, 12, 16))),
        (41, pose(head=(0, 3, -2), sprout=2, leaf=(3, 0, 0), tail=(0, 0, -8, -10))),
        (49, pose()),
    ],
    # Vine Call ability (0.8 s): gather (leaves up) -> thrust forward at frame 12 ("Cast") -> settle.
    "Ability": [
        (1, pose()),
        (6, pose(body=(-8, 0, 0), body_up=-0.03, head=(-10, 0, 0), sprout=-14, leaf=(30, -4, 0), tail=(24, 20, 0, 0))),
        (12, pose(body=(8, 0, 0), body_up=0.04, head=(6, 0, 0), sprout=16, leaf=(-8, 30, 0), tail=(-14, -20, 0, 0))),
        (16, pose(body=(6, 0, 0), body_up=0.02, head=(4, 0, 0), sprout=9, leaf=(-12, 24, 0), tail=(-6, -8, 0, 0))),
        (21, pose(body=(-2, 0, 0), head=(-2, 0, 0), sprout=-4, leaf=(4, 4, 0), tail=(3, 4, 0, 0))),
        (25, pose()),
    ],
    # Celebrate (0.6 s, CREATURE_ART_GUIDE "Happy"): squash -> joyful hop with a leaf flap -> land -> rest.
    "Celebrate": [
        (1, pose()),
        (4, pose(body=(4, 0, 0), body_up=-0.05, head=(5, 0, 0), leaf=(-8, 0, 0), tail=(-10, 0, 0, 0))),
        (9, pose(body=(-4, 0, 0), body_up=0.26, head=(-9, 0, 0), sprout=-8, leaf=(30, -6, 0), tail=(26, 12, 10, 14), feet_up=0.2)),
        (13, pose(body=(5, 0, 0), body_up=-0.05, head=(6, 0, 0), sprout=8, leaf=(-18, 4, 0), tail=(-12, -8, -6, -8))),
        (16, pose(body=(0, 0, 0), body_up=0.02, head=(0, 5, 0), leaf=(8, 0, 0), tail=(4, 4, 4, 6))),
        (19, pose()),
    ],
}


def extra_clips(arm) -> dict:
    actions = {}
    for clip, keys in CLIPS.items():
        rig.reset_pose(arm)
        act = rig.new_action(arm, f"Sproutling_{clip}")
        for frame, pz in keys:
            key_pose(arm, frame, pz)
        actions[clip] = act
    rig.reset_pose(arm)
    return actions


# --- build -------------------------------------------------------------------------------------------
def build(ctx):
    S = ctx.S
    G = Geo()
    build_body(G)
    surf = BodySurface(G, 0, len(G.f))
    build_eye(G, surf, 1, "eyeL")  # model's left = +X (viewer's right)
    build_eye(G, surf, -1, "eyeR")
    for side in (1, -1):
        build_foot(G, side)
    build_stem(G)
    for side in (1, -1):
        build_leaf(G, side)
    tip, axis = build_tail(G)
    build_bud(G, tip, axis)

    mat = make_material(ctx, paint_atlas(G))
    mesh = make_object(ctx, G, mat)
    arm = rig.build_armature(ctx.names["armature"], BONES, S.collection(S.EXPORT))
    rig.skin(mesh, arm)
    atts = ctx.attachments(parent=arm, bone_for=ATTACH_BONES)
    cosmetic_test(ctx, atts["HeadAttachment"])
    actions = animate(arm)  # published Idle + Walk, unchanged
    actions.update(extra_clips(arm))
    notes = [f"production revision: {len(G.v)} vertices, {G.components} closed parts, atlas {TEX}x{TEX} painted at {SS}x"]
    return {"meshes": [mesh], "armature": arm, "actions": actions, "ref_avatar": 2.6, "follow": [("TEST_Cosmetic", "HeadAttachment")], "notes": notes}
