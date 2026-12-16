"""CRT-001_S1 Sproutling — Prompt 07.1 concept exploration (approval gate; NOT production geometry).

Builds three design concepts, imports the current prototype export for comparison, and renders
consistent studio previews plus a contact sheet:

    blender -b --factory-startup --python assets/blender/scripts/concepts/sproutling_concepts.py -- \
        <repo_root> [--quick] [--save-blend]

Outputs (assets/blender/previews/CRT-001_S1/concepts/):
    concept_<A|B|C>_<front|threeq|side|rear>.png, prototype_<view>.png, concept_stats.json,
    Sproutling_concepts_sheet.png  (rows: front, three-quarter, side, rear, small-size read, palette)

Rendering: Cycles (GPU when available), Standard view transform, one studio light rig, a shadow
catcher ground and a flat #E9E4D8 background composited with numpy, so every model is lit and
framed identically. Conventions (D-064): Z up, model faces -Y, model's left = +X, feet on z = 0,
≈ 2.4 studs to the tallest tip. Concepts use subdivision surfaces for shape exploration; the
triangle counts reported are of the evaluated concept meshes, not a production budget claim.
All geometry is generated here (original work; no third-party models or textures).
"""

from __future__ import annotations

import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Euler, Matrix, Vector

ARGS = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
ROOT = os.path.abspath(ARGS[0]) if ARGS else os.getcwd()
QUICK = "--quick" in ARGS
OUT = os.path.join(ROOT, "assets/blender/previews/CRT-001_S1/concepts")
PROTOTYPE_GLB = os.path.join(ROOT, "assets/blender/exports/CRT-001_S1/prototype/Sproutling.glb")  # revision 0.1.0
CELL = 480 if QUICK else 720
SAMPLES = 24 if QUICK else 96
BG = "#E9E4D8"
INK_TEXT = "#2A3830"


# --- colour + material helpers ------------------------------------------------------------------
def srgb(hex_str: str):
    h = hex_str.lstrip("#")
    return [int(h[i : i + 2], 16) / 255 for i in (0, 2, 4)]


def lin(hex_str: str) -> tuple:
    out = [c / 12.92 if c <= 0.04045 else ((c + 0.055) / 1.055) ** 2.4 for c in srgb(hex_str)]
    return (*out, 1.0)


_MATS: dict = {}


def mat_flat(name, hex_str, rough=0.55, coat=0.0):
    key = (name, hex_str, rough, coat)
    if key not in _MATS:
        m = bpy.data.materials.new(name)
        m.use_nodes = True
        p = m.node_tree.nodes["Principled BSDF"]
        p.inputs["Base Color"].default_value = lin(hex_str)
        p.inputs["Roughness"].default_value = rough
        if coat:
            p.inputs["Coat Weight"].default_value = coat
            p.inputs["Coat Roughness"].default_value = 0.05
        _MATS[key] = m
    return _MATS[key]


def mat_emit(hex_str):
    """Unlit colour (exact sRGB under the Standard view transform): swatches, labels, eye glints."""
    key = ("emit", hex_str)
    if key not in _MATS:
        m = bpy.data.materials.new("M_Emit_" + hex_str)
        m.use_nodes = True
        nt = m.node_tree
        nt.nodes.remove(nt.nodes["Principled BSDF"])
        e = nt.nodes.new("ShaderNodeEmission")
        e.inputs["Color"].default_value = lin(hex_str)
        e.inputs["Strength"].default_value = 1.0
        nt.links.new(e.outputs[0], nt.nodes["Material Output"].inputs["Surface"])
        _MATS[key] = m
    return _MATS[key]


def mat_skin(name, base, top, belly, mark, blush, z0, z1):
    """Body: vertical base→top gradient (object Z) + colour-attribute masks 'Mask'
    (R = belly, G = marking, B = blush). Matte with a soft sheen."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    p.inputs["Roughness"].default_value = 0.58
    p.inputs["Sheen Weight"].default_value = 0.2
    p.inputs["Subsurface Weight"].default_value = 0.08
    p.inputs["Subsurface Radius"].default_value = (0.3, 0.5, 0.2)
    p.inputs["Subsurface Scale"].default_value = 0.05
    tc = nt.nodes.new("ShaderNodeTexCoord")
    sep = nt.nodes.new("ShaderNodeSeparateXYZ")
    nt.links.new(tc.outputs["Object"], sep.inputs[0])
    mr = nt.nodes.new("ShaderNodeMapRange")
    mr.inputs["From Min"].default_value = z0
    mr.inputs["From Max"].default_value = z1
    nt.links.new(sep.outputs["Z"], mr.inputs["Value"])
    ramp = nt.nodes.new("ShaderNodeValToRGB")
    ramp.color_ramp.elements[0].color = lin(base)
    ramp.color_ramp.elements[1].color = lin(top)
    nt.links.new(mr.outputs["Result"], ramp.inputs["Fac"])
    attr = nt.nodes.new("ShaderNodeVertexColor")
    attr.layer_name = "Mask"
    sepc = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(attr.outputs["Color"], sepc.inputs["Color"])
    col = ramp.outputs["Color"]
    for channel, hex_str in (("Green", mark), ("Red", belly), ("Blue", blush)):
        mix = nt.nodes.new("ShaderNodeMix")
        mix.data_type = "RGBA"
        nt.links.new(sepc.outputs[channel], mix.inputs["Factor"])
        nt.links.new(col, mix.inputs["A"])
        mix.inputs["B"].default_value = lin(hex_str)
        col = mix.outputs["Result"]
    nt.links.new(col, p.inputs["Base Color"])
    return m


def mat_leaf(name, base, tip, vein, rough=0.45):
    """Leaf / petal: base→tip gradient along the blade (attribute 'Leaf' R) + midrib/veins (G)."""
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    p = nt.nodes["Principled BSDF"]
    p.inputs["Roughness"].default_value = rough
    p.inputs["Sheen Weight"].default_value = 0.15
    attr = nt.nodes.new("ShaderNodeVertexColor")
    attr.layer_name = "Leaf"
    sepc = nt.nodes.new("ShaderNodeSeparateColor")
    nt.links.new(attr.outputs["Color"], sepc.inputs["Color"])
    g = nt.nodes.new("ShaderNodeMix")
    g.data_type = "RGBA"
    nt.links.new(sepc.outputs["Red"], g.inputs["Factor"])
    g.inputs["A"].default_value = lin(base)
    g.inputs["B"].default_value = lin(tip)
    v = nt.nodes.new("ShaderNodeMix")
    v.data_type = "RGBA"
    nt.links.new(sepc.outputs["Green"], v.inputs["Factor"])
    nt.links.new(g.outputs["Result"], v.inputs["A"])
    v.inputs["B"].default_value = lin(vein)
    nt.links.new(v.outputs["Result"], p.inputs["Base Color"])
    return m


# --- geometry helpers ---------------------------------------------------------------------------
def smoothstep(e0, e1, x):
    t = min(max((x - e0) / (e1 - e0), 0.0), 1.0)
    return t * t * (3 - 2 * t)


def new_obj(name, verts, faces, parent, material, smooth=True, subdiv=1):
    me = bpy.data.meshes.new(name)
    me.from_pydata([tuple(v) for v in verts], [], faces)
    me.validate()
    me.update()
    obj = bpy.data.objects.new(name, me)
    bpy.context.scene.collection.objects.link(obj)
    obj.parent = parent
    if material:
        me.materials.append(material)
    if smooth:
        for poly in me.polygons:
            poly.use_smooth = True
    if subdiv:
        mod = obj.modifiers.new("Subdivision", "SUBSURF")
        mod.levels = mod.render_levels = subdiv
    return obj


def uv_sphere(seg=32, rings=20):
    verts, faces = [Vector((0, 0, -1))], []
    for r in range(1, rings):
        phi = math.pi * r / rings
        for s in range(seg):
            th = 2 * math.pi * s / seg
            verts.append(Vector((math.sin(phi) * math.cos(th), math.sin(phi) * math.sin(th), -math.cos(phi))))
    verts.append(Vector((0, 0, 1)))
    top = len(verts) - 1
    for s in range(seg):
        faces.append((0, 1 + (s + 1) % seg, 1 + s))
    for r in range(rings - 2):
        a, b = 1 + r * seg, 1 + (r + 1) * seg
        for s in range(seg):
            n = (s + 1) % seg
            faces.append((a + s, a + n, b + n, b + s))
    last = 1 + (rings - 2) * seg
    for s in range(seg):
        faces.append((last + s, last + (s + 1) % seg, top))
    return verts, faces


class Surface:
    """Places features on a deformed body: ray-casts the evaluated body mesh."""

    def __init__(self, obj, centre):
        self.obj = obj
        self.c = Vector(centre)

    def hit(self, direction, inset=0.0):
        dg = bpy.context.evaluated_depsgraph_get()
        ev = self.obj.evaluated_get(dg)
        d = Vector(direction).normalized()
        origin = self.c + d * 5
        ok, loc, nrm, _ = ev.ray_cast(origin, -d)
        assert ok, f"ray missed body for {tuple(direction)}"
        return loc - nrm * inset, nrm


def blob(name, parent, centre, radii, material, deform=None, seg=32, rings=20, subdiv=1):
    verts, faces = uv_sphere(seg, rings)
    out = []
    for v in verts:
        p = deform(Vector(v)) if deform else Vector(v)
        out.append(Vector((p.x * radii[0] + centre[0], p.y * radii[1] + centre[1], p.z * radii[2] + centre[2])))
    return new_obj(name, out, faces, parent, material, subdiv=subdiv), verts


def oriented_blob(name, parent, pos, normal, radii, material, roll=0.0, seg=18, rings=12, subdiv=1):
    """Ellipsoid whose thin local Y axis points along `normal` (a feature sitting on a surface)."""
    verts, faces = uv_sphere(seg, rings)
    rot = Vector(normal).to_track_quat("-Y", "Z").to_matrix() @ Matrix.Rotation(roll, 3, "Y")
    out = [pos + rot @ Vector((v.x * radii[0], v.y * radii[1], v.z * radii[2])) for v in verts]
    return new_obj(name, out, faces, parent, material, subdiv=subdiv)


def tube(name, parent, points, radii, material, sides=12, subdiv=1):
    pts = [Vector(p) for p in points]
    verts, faces, rings = [], [], []
    prev = None
    for i, p in enumerate(pts):
        t = (pts[min(i + 1, len(pts) - 1)] - pts[max(i - 1, 0)]).normalized()
        if prev is None:
            ref = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
            n = t.cross(ref).normalized()
        else:
            n = (prev - t * prev.dot(t)).normalized()
        prev = n
        bn = t.cross(n)
        ring = []
        for s in range(sides):
            a = 2 * math.pi * s / sides
            ring.append(len(verts))
            verts.append(p + (n * math.cos(a) + bn * math.sin(a)) * radii[i])
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for s in range(sides):
            n2 = (s + 1) % sides
            faces.append((a[s], a[n2], b[n2], b[s]))
    ends = (
        (rings[0], pts[0] - (pts[1] - pts[0]).normalized() * radii[0] * 0.6, True),
        (rings[-1], pts[-1] + (pts[-1] - pts[-2]).normalized() * radii[-1] * 0.6, False),
    )
    for ring, tip, first in ends:
        c = len(verts)
        verts.append(tip)
        for s in range(sides):
            n2 = (s + 1) % sides
            faces.append((ring[n2], ring[s], c) if first else (ring[s], ring[n2], c))
    return new_obj(name, verts, faces, parent, material, subdiv=subdiv)


def leaf(name, parent, length, width, material, matrix, cup=0.25, curl=0.15, nu=16, nv=8, thick=0.03, tip_pow=0.9, veins=True):
    """Blade along +X from the origin, face normal +Z (cupped toward +Z), solidified + subdivided.
    Colour attribute 'Leaf': R = position along the blade (0 base → 1 tip), G = midrib / veins."""
    verts, faces, data = [], [], []
    for i in range(nu + 1):
        u = i / nu
        half = width / 2 * (math.sin(math.pi * min(u, 0.999) ** 0.8) ** tip_pow) * (1 - 0.2 * u) + 0.012 * (1 - u)
        for j in range(nv + 1):
            v = -1 + 2 * j / nv
            z = cup * half * v * v + curl * length * u * u - 0.012 * (1 - abs(v))
            verts.append(Vector((u * length, v * half, z)))
            vein = 0.0
            if veins:
                vein = max(1 - abs(v) / 0.12, 0.0) * 0.85
                for k in (0.3, 0.55, 0.78):
                    d = abs(u - (k + 0.22 * abs(v))) / 0.03
                    if 0.12 < abs(v) < 0.8:
                        vein = max(vein, max(1 - d, 0) * 0.5)
            data.append((u, vein))
    for i in range(nu):
        for j in range(nv):
            a = i * (nv + 1) + j
            faces.append((a, a + nv + 1, a + nv + 2, a + 1))
    obj = new_obj(name, [matrix @ v for v in verts], faces, parent, material, subdiv=0)
    attr = obj.data.color_attributes.new("Leaf", "FLOAT_COLOR", "POINT")
    for k, (u, vein) in enumerate(data):
        attr.data[k].color = (u, vein, 0.0, 1.0)
    sol = obj.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = thick
    sol.offset = 0
    sub = obj.modifiers.new("Subdivision", "SUBSURF")
    sub.levels = sub.render_levels = 1
    return obj


def trs(loc=(0, 0, 0), rot=(0, 0, 0), scale=(1, 1, 1)):
    r = Euler(tuple(math.radians(a) for a in rot), "XYZ").to_matrix().to_4x4()
    return Matrix.Translation(loc) @ r @ Matrix.Diagonal((*scale, 1))


def empty(name):
    e = bpy.data.objects.new(name, None)
    bpy.context.scene.collection.objects.link(e)
    return e


def masks(obj, unit, belly=None, mark=None, blush=None):
    attr = obj.data.color_attributes.new("Mask", "FLOAT_COLOR", "POINT")
    for i, u in enumerate(unit):
        attr.data[i].color = (belly(u) if belly else 0, mark(u) if mark else 0, blush(u) if blush else 0, 1)


def ellipse(u, cx, cz, rx, rz, front=True, soft=0.16):
    if (front and u.y > -0.1) or (not front and u.y < 0.1):
        return 0.0
    d = math.sqrt(((u.x - cx) / rx) ** 2 + ((u.z - cz) / rz) ** 2)
    return 1 - smoothstep(1 - soft, 1 + soft * 0.3, d)


def leaf_spot(u, cx, cz, angle, rx, rz):
    if u.y < 0.15:
        return 0.0
    ca, sa = math.cos(angle), math.sin(angle)
    x, z = u.x - cx, u.z - cz
    xr, zr = x * ca + z * sa, -x * sa + z * ca
    t = zr / rz
    if abs(t) >= 1:
        return 0.0
    w = rx * (1 - t * t) ** 0.8
    return 1 - smoothstep(0.55, 1.0, abs(xr) / max(w, 1e-4))


def face(prefix, parent, surf, eye_dir, eye_size, ink, iris, mouth_dir, mouth_w, mouth_h, mouth_shape, eye_roll=0.0):
    """Large glossy eyes (ink + lower iris glow + two controlled highlights) and a tube smile."""
    for side in (1, -1):
        d = Vector((side * eye_dir[0], eye_dir[1], eye_dir[2]))
        p, n = surf.hit(d, inset=eye_size[1] * 0.35)
        roll = side * eye_roll
        oriented_blob(f"{prefix}_Eye_{side}", parent, p, n, eye_size, mat_flat("M_EyeInk", ink, rough=0.12, coat=1.0), roll=roll)
        up = Vector((0, 0, 1))
        right = n.cross(up).normalized()
        low = p + n * eye_size[1] * 0.62 - up * eye_size[2] * 0.42
        oriented_blob(f"{prefix}_Iris_{side}", parent, low, n, (eye_size[0] * 0.6, 0.012, eye_size[2] * 0.32), mat_flat("M_Iris" + iris, iris, rough=0.2))
        g1 = p + n * eye_size[1] * 0.98 + up * eye_size[2] * 0.36 - right * side * eye_size[0] * 0.28
        oriented_blob(f"{prefix}_Glint_{side}", parent, g1, n, (eye_size[0] * 0.3, 0.01, eye_size[0] * 0.33), mat_emit("#FFFFFF"), seg=12, rings=8)
        g2 = p + n * eye_size[1] * 0.9 - up * eye_size[2] * 0.12 + right * side * eye_size[0] * 0.34
        oriented_blob(f"{prefix}_Glint2_{side}", parent, g2, n, (eye_size[0] * 0.13, 0.01, eye_size[0] * 0.13), mat_emit("#FFFFFF"), seg=10, rings=6)
    pts = []
    n_pts = 16
    base = Vector(mouth_dir).normalized()
    for i in range(n_pts + 1):
        t = -1 + 2 * i / n_pts
        if mouth_shape == "w":
            dz = -mouth_h * (1 - abs(abs(t) * 2 - 1) ** 1.3)
        else:
            dz = -mouth_h * (1 - t * t)
        p, _ = surf.hit(base + Vector((t * mouth_w, 0, dz)), inset=0.006)
        pts.append(p)
    radii = [0.016 * (0.55 + 0.45 * math.sin(math.pi * i / n_pts)) for i in range(n_pts + 1)]
    tube(prefix + "_Mouth", parent, pts, radii, mat_flat("M_MouthInk", ink, rough=0.4), sides=8)


# --- concept A: "Sunny Bean" — the approved 2D sheet, refined for 3D -----------------------------
def concept_a():
    root = empty("CONCEPT_A")
    pal = {
        "base": "#8CC663", "body": "#A8D879", "top": "#BCE38F", "belly": "#EEF6DA", "leaf": "#438B59",
        "leafTip": "#62B05C", "vein": "#CDEBAE", "feet": "#5DAA4F", "ink": "#293D35", "blush": "#F3A69E",
    }
    c, r = Vector((0, 0, 0.76)), (0.84, 0.74, 0.74)

    def deform(p):
        if p.z < -0.62:  # gentle seat: rounded, not a jelly mould
            p.z = -0.62 + (p.z + 0.62) * 0.55
        p.x *= 1 + 0.07 * (-p.z)
        p.y *= 1 + 0.05 * (-p.z)
        p.y -= 0.05 * max(p.z, 0) ** 2  # crown leans forward slightly (curious)
        return p

    body, unit = blob("A_Body", root, c, r, mat_skin("M_A_Skin", pal["base"], pal["top"], pal["belly"], pal["leaf"], pal["blush"], 0.15, 1.45), deform, seg=64, rings=44)
    masks(
        body,
        unit,
        belly=lambda u: ellipse(u, 0, -0.36, 0.5, 0.42),
        mark=lambda u: max(leaf_spot(u, -0.32, 0.42, 0.55, 0.16, 0.3), leaf_spot(u, 0.32, 0.42, -0.55, 0.16, 0.3), leaf_spot(u, 0, 0.08, 0, 0.14, 0.28)) * 0.45,
        blush=lambda u: max(ellipse(u, 0.56, 0.04, 0.15, 0.09, soft=0.5), ellipse(u, -0.56, 0.04, 0.15, 0.09, soft=0.5)) * 0.8,
    )
    bpy.context.view_layer.update()
    surf = Surface(body, c + Vector((0, 0, 0.05)))
    face("A", root, surf, (0.36, -1, 0.26), (0.135, 0.075, 0.17), pal["ink"], "#4D7A60", (0, -1, -0.02), 0.11, 0.075, "w")
    feet = mat_flat("M_A_Feet", pal["feet"])
    for side in (1, -1):
        blob(f"A_Foot_{side}", root, (side * 0.38, -0.3, 0.12), (0.22, 0.28, 0.13), feet, seg=24, rings=14)
    top = c.z + r[2] * 0.99
    stem = mat_flat("M_A_Stem", "#4E9A55", rough=0.5)
    tube("A_Stem", root, [(0, 0.01, top - 0.08), (0, 0.0, top + 0.16), (0, -0.03, top + 0.34)], [0.065, 0.055, 0.045], stem)
    lm = mat_leaf("M_A_Leaf", pal["leaf"], pal["leafTip"], pal["vein"])
    for side in (1, -1):
        m = trs((side * 0.02, -0.03, top + 0.32), (0, -34, 0 if side > 0 else 180)) @ trs(rot=(0, 0, 10 * side))
        leaf(f"A_Leaf_{side}", root, 0.74, 0.4, lm, m, cup=0.32, curl=0.14)
    pts = []
    for i in range(24):
        t = i / 23
        a = t * 1.8 * math.pi
        rad = 0.21 * (1 - 0.55 * t)
        pts.append((0.0, 0.66 + 0.2 * t + rad * math.sin(a) * 0.6, 0.4 + 0.22 * t + rad * (1 - math.cos(a))))
    tube("A_Tail", root, pts, [0.06 * (1 - 0.6 * i / 23) for i in range(24)], stem)
    leaf("A_TailLeaf", root, 0.24, 0.15, lm, trs(pts[-1], (0, -70, 90)), cup=0.3, curl=0.1, nu=10, nv=6)
    return root, pal


# --- concept B: "Bloom Bud" — tulip-bud crown on a pear body; gentle, dreamy, magical --------------
def concept_b():
    root = empty("CONCEPT_B")
    pal = {
        "base": "#86C873", "body": "#9FD98A", "top": "#B8E8A2", "belly": "#F2F8E4", "leaf": "#3E8A5A",
        "leafTip": "#6DBA66", "vein": "#D6EFC0", "feet": "#5BA65A", "ink": "#2B3A35", "blush": "#F4A9A0",
        "accent": "#F29A86", "accentTip": "#FFD3B8",
    }
    c, r = Vector((0, 0, 0.8)), (0.74, 0.68, 0.82)

    def deform(p):
        if p.z < -0.62:
            p.z = -0.62 + (p.z + 0.62) * 0.55
        k = 1 - 0.22 * max(p.z, 0) ** 1.4  # pear: narrower crown, round seat
        p.x *= k * (1 + 0.06 * max(-p.z, 0))
        p.y *= k
        return p

    body, unit = blob("B_Body", root, c, r, mat_skin("M_B_Skin", pal["base"], pal["top"], pal["belly"], pal["leaf"], pal["blush"], 0.15, 1.6), deform, seg=64, rings=44)
    masks(
        body,
        unit,
        belly=lambda u: ellipse(u, 0, -0.42, 0.46, 0.4),
        blush=lambda u: max(ellipse(u, 0.47, -0.06, 0.14, 0.09, soft=0.5), ellipse(u, -0.47, -0.06, 0.14, 0.09, soft=0.5)) * 0.85,
    )
    bpy.context.view_layer.update()
    surf = Surface(body, c)
    face("B", root, surf, (0.3, -1, 0.14), (0.12, 0.07, 0.18), pal["ink"], "#5D7EA0", (0, -1, -0.14), 0.06, 0.04, "u", eye_roll=0.1)
    feet = mat_flat("M_B_Feet", pal["feet"])
    for side in (1, -1):
        blob(f"B_Foot_{side}", root, (side * 0.31, -0.27, 0.11), (0.19, 0.25, 0.12), feet, seg=24, rings=14)
    lm = mat_leaf("M_B_Leaf", pal["leaf"], pal["leafTip"], pal["vein"])
    pm = mat_leaf("M_B_Petal", pal["accent"], pal["accentTip"], "#FFE6D6", rough=0.4)
    top = c.z + r[2] * 0.97
    stem = mat_flat("M_B_Stem", "#4E9A55", rough=0.5)
    tube("B_Stem", root, [(0, 0, top - 0.06), (0, 0, top + 0.14), (0, 0, top + 0.3)], [0.06, 0.05, 0.05], stem)
    # collar: two broad leaves under the bud, opening sideways
    for side in (1, -1):
        m = trs((side * 0.02, 0, top + 0.2), (0, -22, 0 if side > 0 else 180))
        leaf(f"B_Collar_{side}", root, 0.5, 0.34, lm, m, cup=0.5, curl=0.2)
    # closed tulip bud: a pointed core hugged by three overlapping petals (accent colour)
    core_m = mat_flat("M_B_Core", pal["accentTip"], rough=0.4)
    petal_m = mat_flat("M_B_Petal", pal["accent"], rough=0.38)
    taper = lambda p: Vector((p.x * (1 - 0.55 * max(p.z, 0) ** 1.5), p.y * (1 - 0.55 * max(p.z, 0) ** 1.5), p.z + 0.18 * max(p.z, 0) ** 2))
    blob("B_BudCore", root, (0, 0, top + 0.46), (0.12, 0.12, 0.2), core_m, taper, seg=24, rings=16)
    for i in range(3):
        a = math.radians(i * 120 + 90)
        d = Vector((math.cos(a), math.sin(a), 0))
        pos = Vector((0, 0, top + 0.43)) + d * 0.075
        n = (d + Vector((0, 0, -0.15))).normalized()
        oriented_blob(f"B_Petal_{i}", root, pos, -n, (0.115, 0.035, 0.2), petal_m, seg=20, rings=14)
    # ear-leaves rooted in the head, drooping outward (shy)
    for side in (1, -1):
        p, n = surf.hit((side, -0.15, 0.45), inset=0.04)
        m = Matrix.Translation(p) @ trs(rot=(0, 0, 0 if side > 0 else 180)) @ trs(rot=(30, 22, -8))
        leaf(f"B_Ear_{side}", root, 0.48, 0.26, lm, m, cup=0.35, curl=-0.08)
    # leaf-skirt tail: three small leaves fanning behind the seat
    for i, a in enumerate((-32, 0, 32)):
        p, _ = surf.hit((math.sin(math.radians(a)), 1, -0.55), inset=0.05)
        m = Matrix.Translation(p) @ trs(rot=(0, 0, 90 + a)) @ trs(rot=(0, -18, 0))
        leaf(f"B_Skirt_{i}", root, 0.36, 0.2, lm, m, cup=0.3, curl=0.18)
    return root, pal


# --- concept C: "Eggshell Sprout" — just hatched, still wearing its Meadow Egg shell; playful -----
def concept_c():
    root = empty("CONCEPT_C")
    pal = {
        "base": "#78B85A", "body": "#8FCB6B", "top": "#A6DA80", "belly": "#F4F1D9", "leaf": "#3F8C4E",
        "leafTip": "#7CC65F", "vein": "#D3EDB4", "feet": "#5E9E4A", "ink": "#2A3830", "blush": "#F0A48E",
        "accent": "#FFF1D6", "band": "#5DBB4F", "freckle": "#F6D55C",
    }
    c, r = Vector((0, 0, 0.74)), (0.78, 0.72, 0.72)

    def deform(p):
        if p.z < -0.62:
            p.z = -0.62 + (p.z + 0.62) * 0.55
        return p

    body, unit = blob("C_Body", root, c, r, mat_skin("M_C_Skin", pal["base"], pal["top"], pal["belly"], pal["freckle"], pal["blush"], 0.15, 1.35), deform, seg=64, rings=44)

    def freckles(u):
        val = 0.0
        for sx in (1, -1):
            for dx, dz in ((0.52, 0.02), (0.6, -0.07), (0.49, -0.11)):
                val = max(val, ellipse(u, sx * dx, dz, 0.04, 0.04, soft=0.4))
        return val

    masks(body, unit, belly=lambda u: ellipse(u, 0, -0.34, 0.5, 0.44), blush=lambda u: max(ellipse(u, 0.58, -0.02, 0.14, 0.09, soft=0.5), ellipse(u, -0.58, -0.02, 0.14, 0.09, soft=0.5)) * 0.75)
    bpy.context.view_layer.update()
    surf = Surface(body, c)
    face("C", root, surf, (0.4, -1, 0.16), (0.15, 0.08, 0.16), pal["ink"], "#7A6440", (0, -1, -0.1), 0.13, 0.085, "u")
    fr = mat_flat("M_C_Freckle", pal["freckle"], rough=0.5)
    for sx in (1, -1):
        for k, (dx, dz) in enumerate(((0.62, 0.02), (0.7, -0.06), (0.58, -0.1))):
            p, n = surf.hit((sx * dx, -1, dz), inset=0.006)
            oriented_blob(f"C_Freckle_{sx}_{k}", root, p, n, (0.022, 0.006, 0.022), fr, seg=10, rings=6)
    feet = mat_flat("M_C_Feet", pal["feet"])
    for side in (1, -1):
        blob(f"C_Foot_{side}", root, (side * 0.37, -0.22, 0.1), (0.21, 0.23, 0.11), feet, seg=20, rings=12)
        for t, dx in enumerate((-0.1, 0.0, 0.1)):
            blob(f"C_Toe_{side}_{t}", root, (side * 0.37 + dx, -0.4 - (0.04 if t == 1 else 0), 0.08), (0.085, 0.11, 0.08), feet, seg=14, rings=9)
    # eggshell cap: the top of the Meadow Egg it hatched from (cream + green zigzag band, D-051
    # brand story), a jagged crack rim, worn slightly askew; the sprout pushes through the top
    seg, rings = 48, 22
    verts, faces, band = [], [], []
    for i in range(rings + 1):
        f = i / rings
        phi = (math.pi / 2) * 0.86 * f
        for s in range(seg):
            th = 2 * math.pi * s / seg
            jag = ((0.2 if s % 2 == 0 else -0.02) * (0.75 + 0.25 * math.sin(s * 1.3))) * (1 - f) ** 6
            verts.append(Vector((math.cos(phi) * math.cos(th), math.cos(phi) * math.sin(th), math.sin(phi) + jag)))
            zig = 0.33 + 0.06 * (1 - abs(((s / seg * 16) % 2) - 1) * 2)
            band.append(1 - smoothstep(0.035, 0.06, abs(f - zig)))
    for i in range(rings):
        for s in range(seg):
            a, b = i * seg + s, i * seg + (s + 1) % seg
            faces.append((a, b, b + seg, a + seg))
    tilt = Matrix.Rotation(math.radians(-13), 4, "Y") @ Matrix.Rotation(math.radians(5), 4, "X")
    sv = [Matrix.Translation((0.04, 0.03, 1.0)) @ tilt @ Vector((v.x * 0.7, v.y * 0.66, v.z * 0.56)) for v in verts]
    shell_m = mat_skin("M_C_Shell", "#F6E8CC", "#FFF1D6", "#5DBB4F", "#E8B994", "#E8B994", 1.0, 1.6)
    shell = new_obj("C_Shell", sv, faces, root, shell_m, subdiv=0)
    attr = shell.data.color_attributes.new("Mask", "FLOAT_COLOR", "POINT")
    for k, bv in enumerate(band):
        attr.data[k].color = (bv, 0, 0, 1)
    sol = shell.modifiers.new("Solidify", "SOLIDIFY")
    sol.thickness = 0.045
    sub = shell.modifiers.new("Subdivision", "SUBSURF")
    sub.levels = sub.render_levels = 1
    stem = mat_flat("M_C_Stem", "#4C9450", rough=0.5)
    tube("C_Stem", root, [(0.0, 0.02, 1.34), (0.0, 0.0, 1.62), (0.0, -0.06, 1.9)], [0.06, 0.052, 0.044], stem)
    lm = mat_leaf("M_C_Leaf", pal["leaf"], pal["leafTip"], pal["vein"])
    leaf("C_Leaf_Big", root, 0.86, 0.46, lm, trs((0.0, -0.06, 1.88), (0, -28, -100)) @ trs(rot=(18, 0, 0)), cup=0.3, curl=-0.2)
    leaf("C_Leaf_Small", root, 0.4, 0.22, lm, trs((0.0, -0.04, 1.84), (0, -52, 60)), cup=0.3, curl=0.15)
    root_m = mat_flat("M_C_Root", "#7FB35E", rough=0.6)
    for i, a in enumerate((-0.4, 0.4)):
        pts = []
        for k in range(14):
            t = k / 13
            ang = t * 1.4 * math.pi
            pts.append((math.sin(a) * (0.6 + 0.2 * t), 0.62 + 0.18 * t + 0.1 * math.sin(ang), 0.22 + 0.14 * (1 - math.cos(ang)) * (1 - 0.3 * t)))
        tube(f"C_Root_{i}", root, pts, [0.04 * (1 - 0.7 * k / 13) for k in range(14)], root_m, sides=8)
    return root, pal


# --- prototype -----------------------------------------------------------------------------------
def prototype():
    root = empty("PROTOTYPE")
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=PROTOTYPE_GLB)
    for o in set(bpy.data.objects) - before:
        if o.parent is None:
            o.parent = root
        if o.animation_data:
            o.animation_data_clear()
    for o in root.children_recursive:
        if o.type == "ARMATURE":
            o.data.pose_position = "REST"
    for o in list(bpy.data.objects):  # the glTF importer adds a bone-display icosphere: not model geometry
        if o.type == "MESH" and o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    pal = {"body": "#A8D879", "belly": "#E9F6D6", "leaf": "#438B59", "feet": "#5DAA4F", "ink": "#293D35"}
    return root, pal


# --- scene, lighting, rendering ------------------------------------------------------------------
def setup_scene():
    sc = bpy.context.scene
    sc.render.engine = "CYCLES"
    try:
        prefs = bpy.context.preferences.addons["cycles"].preferences
        prefs.compute_device_type = "METAL"
        prefs.get_devices()
        for dev in prefs.devices:
            dev.use = True
        sc.cycles.device = "GPU"
    except Exception as exc:  # CPU fallback keeps the script portable
        print("GPU unavailable:", exc)
    sc.cycles.samples = SAMPLES
    sc.cycles.use_denoising = True
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"
    sc.render.image_settings.color_mode = "RGBA"
    sc.view_settings.view_transform = "Standard"
    sc.view_settings.look = "None"
    world = bpy.data.worlds.new("EV_Studio")
    world.use_nodes = True
    bg = world.node_tree.nodes["Background"]
    bg.inputs["Color"].default_value = (0.82, 0.8, 0.76, 1)
    bg.inputs["Strength"].default_value = 0.42
    sc.world = world
    for name, loc, energy, size in (
        ("Key", (-3.2, -4.2, 5.2), 420, 3.5),
        ("Fill", (4.6, -3.2, 2.2), 140, 5.0),
        ("Rim", (1.8, 4.8, 4.2), 320, 3.0),
    ):
        ld = bpy.data.lights.new(name, "AREA")
        ld.energy = energy
        ld.size = size
        lo = bpy.data.objects.new("L_" + name, ld)
        lo.location = loc
        lo.rotation_euler = (Vector((0, 0, 1.0)) - Vector(loc)).to_track_quat("-Z", "Y").to_euler()
        sc.collection.objects.link(lo)
    bpy.ops.mesh.primitive_plane_add(size=200, location=(0, 0, 0))
    g = bpy.context.active_object
    g.name = "Ground"
    g.is_shadow_catcher = True
    cam = bpy.data.objects.new("Cam", bpy.data.cameras.new("Cam"))
    cam.data.type = "ORTHO"
    sc.collection.objects.link(cam)
    sc.camera = cam
    return cam


VIEWS = {
    "front": Vector((0, -1, 0.12)),
    "threeq": Vector((-0.72, -0.72, 0.36)),
    "side": Vector((-1, 0, 0.1)),
    "rear": Vector((0.25, 1, 0.22)),
}


def world_bounds(roots):
    dg = bpy.context.evaluated_depsgraph_get()
    pts = []
    for root in roots:
        for o in root.children_recursive:
            if o.type == "MESH" and not o.hide_render:
                ev = o.evaluated_get(dg)
                pts += [ev.matrix_world @ Vector(cn) for cn in ev.bound_box]
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    return lo, hi


def aim(cam, d, lo, hi, aspect=1.0, margin=1.16, scale=None):
    centre = (lo + hi) / 2
    d = d.normalized()
    cam.location = centre + d * 30
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y").to_euler()
    right = -d.cross(Vector((0, 0, 1))).normalized()
    up = right.cross(-d).normalized()
    corners = [Vector((x, y, z)) for x in (lo.x, hi.x) for y in (lo.y, hi.y) for z in (lo.z, hi.z)]
    w = max(abs((p - centre).dot(right)) for p in corners) * 2
    h = max(abs((p - centre).dot(up)) for p in corners) * 2
    cam.data.ortho_scale = scale or max(w, h * aspect) * margin
    cam.data.clip_end = 100


def render(path, w, h):
    sc = bpy.context.scene
    sc.render.resolution_x, sc.render.resolution_y = w, h
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)


def show_only(roots, visible):
    for root in roots:
        hidden = root not in visible
        for o in [root, *root.children_recursive]:
            o.hide_render = hidden or o.type == "ARMATURE"


def vert_bounds(root):
    dg = bpy.context.evaluated_depsgraph_get()
    pts = []
    for o in root.children_recursive:
        if o.type == "MESH" and not o.hide_render:
            ev = o.evaluated_get(dg)
            me = ev.to_mesh()
            pts += [ev.matrix_world @ v.co for v in me.vertices]
            ev.to_mesh_clear()
    lo = Vector([min(p[i] for p in pts) for i in range(3)])
    hi = Vector([max(p[i] for p in pts) for i in range(3)])
    return lo, hi


def tri_count(root):
    dg = bpy.context.evaluated_depsgraph_get()
    n = 0
    for o in root.children_recursive:
        if o.type == "MESH" and not o.hide_render:
            ev = o.evaluated_get(dg)
            me = ev.to_mesh()
            me.calc_loop_triangles()
            n += len(me.loop_triangles)
            ev.to_mesh_clear()
    return n


def text_obj(body, size, color=INK_TEXT, bold=True):
    cu = bpy.data.curves.new("T", "FONT")
    cu.body = body
    cu.size = size
    cu.align_x = "CENTER"
    cu.align_y = "CENTER"
    if bold:
        cu.offset = 0.012 * size / 0.3  # thicker strokes read better at sheet scale
    ob = bpy.data.objects.new("Label", cu)
    ob.data.materials.append(mat_emit(color))
    bpy.context.scene.collection.objects.link(ob)
    return ob


def flat_camera(cam, width):
    cam.location = (0, -10, 0)
    cam.rotation_euler = (math.radians(90), 0, 0)
    cam.data.ortho_scale = width


def load_rgba(path):
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    a = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    bpy.data.images.remove(img)
    return a  # bottom-up rows, sRGB-encoded values, straight alpha


BG_PX = np.array(srgb(BG), dtype=np.float32)


def over_bg(a):
    rgb = a[..., :3] * a[..., 3:4] + BG_PX * (1 - a[..., 3:4])
    return np.concatenate([rgb, np.ones_like(a[..., :1])], axis=-1)


def save_rgb(path, a):
    h, w, _ = a.shape
    img = bpy.data.images.new("out", w, h, alpha=False)
    img.pixels[:] = a.ravel()
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def finalize(path):
    """Composite a transparent render (with shadow-catcher alpha) onto the flat background."""
    save_rgb(path, over_bg(load_rgba(path)))


def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.endswith(".png") or f.endswith(".json"):
            os.remove(os.path.join(OUT, f))
    for o in list(bpy.data.objects):
        bpy.data.objects.remove(o)
    cam = setup_scene()
    concepts = {"P": prototype(), "A": concept_a(), "B": concept_b(), "C": concept_c()}
    roots = [v[0] for v in concepts.values()]
    names = {"P": "prototype", "A": "concept_A", "B": "concept_B", "C": "concept_C"}
    stats = {}
    # one shared ortho scale so the sheet compares sizes honestly
    show_only(roots, roots)
    sizes = []
    for key, (root, _) in concepts.items():
        show_only(roots, [root])
        lo, hi = world_bounds([root])
        sizes.append(max(hi.z, hi.x - lo.x, hi.y - lo.y))
    shared = max(sizes) * 1.3
    for key, (root, pal) in concepts.items():
        show_only(roots, [root])
        lo, hi = vert_bounds(root)
        stats[key] = {
            "triangles_evaluated": tri_count(root),
            "height_studs": round(hi.z - min(lo.z, 0), 3),
            "width_studs": round(hi.x - lo.x, 3),
            "depth_studs": round(hi.y - lo.y, 3),
            "palette": pal,
        }
        for view, d in VIEWS.items():
            aim(cam, d, Vector((lo.x, lo.y, 0)), hi, scale=shared)
            path = os.path.join(OUT, f"{names[key]}_{view}.png")
            render(path, CELL, CELL)
            finalize(path)
        # small-size read: the three-quarter view at 64 px (≈ a follower ~30 studs away on a phone)
        aim(cam, VIEWS["threeq"], Vector((lo.x, lo.y, 0)), hi, margin=1.05)
        path = os.path.join(OUT, f"_tiny_{key}.png")
        render(path, 64, 64)
        finalize(path)
    show_only(roots, [])
    bpy.data.objects["Ground"].hide_render = True
    labels = {"P": "Current prototype", "A": "A · Sunny Bean", "B": "B · Bloom Bud", "C": "C · Eggshell Sprout"}
    for key, text in labels.items():
        t = text_obj(text, 0.36)
        t.rotation_euler = (math.radians(90), 0, 0)
        flat_camera(cam, 4.0)
        path = os.path.join(OUT, f"_label_{key}.png")
        render(path, CELL, CELL // 7)
        finalize(path)
        bpy.data.objects.remove(t)
    row_names = ["front", "three-quarter", "side", "rear", "64 px read", "palette"]
    for i, text in enumerate(row_names):
        t = text_obj(text, 0.3)
        t.rotation_euler = (math.radians(90), 0, math.radians(0))
        flat_camera(cam, 2.2)
        path = os.path.join(OUT, f"_row_{i}.png")
        render(path, CELL // 3, CELL // 7)
        finalize(path)
        bpy.data.objects.remove(t)
    for key, (root, pal) in concepts.items():
        keys = [k for k in ("body", "belly", "leaf", "feet", "ink", "blush", "accent", "band") if k in pal]
        made = []
        n = len(keys)
        step = 3.6 / max(n, 5)
        for i, k in enumerate(keys):
            x = (i - (n - 1) / 2) * step
            bpy.ops.mesh.primitive_plane_add(size=step * 0.86, location=(x, 0, 0.16), rotation=(math.radians(90), 0, 0))
            p = bpy.context.active_object
            p.data.materials.append(mat_emit(pal[k]))
            made.append(p)
            for line, (txt, zz) in enumerate(((k, -0.3), (pal[k].upper(), -0.44))):
                t = text_obj(txt, 0.11, bold=line == 0)
                t.rotation_euler = (math.radians(90), 0, 0)
                t.location = (x, 0, zz)
                made.append(t)
        flat_camera(cam, 4.0)
        cam.location = (0, -10, -0.02)
        path = os.path.join(OUT, f"_palette_{key}.png")
        render(path, CELL, CELL // 4)
        finalize(path)
        for o in made:
            bpy.data.objects.remove(o)
    order = ["P", "A", "B", "C"]
    label_w = CELL // 3

    def row(cells, idx):
        h = cells[0].shape[0]
        lab = load_rgba(os.path.join(OUT, f"_row_{idx}.png")) if idx is not None else None
        pad = np.tile(np.array([*BG_PX, 1], dtype=np.float32), (h, label_w, 1))
        if lab is not None:
            y0 = (h - lab.shape[0]) // 2
            pad[y0 : y0 + lab.shape[0]] = lab
        return np.concatenate([pad, *cells], axis=1)

    rows = [row([load_rgba(os.path.join(OUT, f"_label_{k}.png")) for k in order], None)]
    for i, view in enumerate(("front", "threeq", "side", "rear")):
        rows.append(row([load_rgba(os.path.join(OUT, f"{names[k]}_{view}.png")) for k in order], i))
    cells = []
    for k in order:
        tiny = load_rgba(os.path.join(OUT, f"_tiny_{k}.png"))
        cell = np.tile(np.array([*BG_PX, 1], dtype=np.float32), (230, CELL, 1))
        up = np.repeat(np.repeat(tiny, 3, axis=0), 3, axis=1)
        y0 = (230 - up.shape[0]) // 2
        x0 = (CELL - (up.shape[1] + 94)) // 2
        cell[y0 : y0 + up.shape[0], x0 : x0 + up.shape[1]] = up
        cell[y0 : y0 + 64, x0 + up.shape[1] + 30 : x0 + up.shape[1] + 94] = tiny
        cells.append(cell)
    rows.append(row(cells, 4))
    rows.append(row([load_rgba(os.path.join(OUT, f"_palette_{k}.png")) for k in order], 5))
    sheet = np.concatenate(list(reversed(rows)), axis=0)
    save_rgb(os.path.join(OUT, "Sproutling_concepts_sheet.png"), sheet)
    for f in os.listdir(OUT):
        if f.startswith("_"):
            os.remove(os.path.join(OUT, f))
    with open(os.path.join(OUT, "concept_stats.json"), "w") as fh:
        json.dump({names[k]: v for k, v in stats.items()}, fh, indent=2)
    print("CONCEPT_STATS", json.dumps({k: {"tris": v["triangles_evaluated"], "h": v["height_studs"]} for k, v in stats.items()}))
    if "--save-blend" in ARGS:
        bpy.data.objects["Ground"].hide_render = False
        show_only(roots, roots)
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(ROOT, "assets/blender/source/CRT-001_S1_concepts.blend"))


if __name__ == "__main__":  # importable by the production review script
    main()
