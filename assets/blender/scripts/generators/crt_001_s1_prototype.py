"""CRT-001_S1 revision 0.1.0 — simplified Sproutling PROTOTYPE (archived; superseded by crt_001_s1.py).

Kept so the live prototype mesh (rbxassetid://118817883840081) stays reproducible; its files are in
exports/CRT-001_S1/prototype/. Not referenced by the manifest.

Purpose: prove the creature path end to end — one skinned mesh with one atlas material, a minimal
11-bone rig (RIGGING_ANIMATION_GUIDE.md), two in-place looping clips (Idle, Walk), D-056 attachment
markers (with the live Aura/Overhead/Mouth positions) and a cosmetic-follow test on HeadAttachment.
Blender space: Z up, front = -Y, model's right = -X. Height 2.4 studs (leaf tips), feet on z = 0.
Palette: body #A8D879, belly #E9F6D6, leaf #438B59 / #6FD35A, feet #5DAA4F, eyes #293D35.
"""

from mathutils import Vector

from evblend import geo, rig
from generators.sproutling_rig import ATTACH_BONES, BONES, animate, cosmetic_test

def body_head(p: Vector) -> dict:
    s = rig.smoothstep_weight(p.z, 0.75, 1.15)
    return {"Body": 1 - s, "Head": s} if 0 < s < 1 else ({"Head": 1.0} if s >= 1 else {"Body": 1.0})


def tail(p: Vector) -> dict:
    s = rig.smoothstep_weight(p.z, 0.5, 0.72)
    return {"Tail_1": 1 - s, "Tail_2": s} if 0 < s < 1 else ({"Tail_2": 1.0} if s >= 1 else {"Tail_1": 1.0})


def build_mesh(b: geo.MeshBuilder) -> None:
    # Bean body: lathe ellipsoid, slightly wider at the bottom.
    verts, faces = geo.ellipsoid(0.66, 0.58, 0.78, segments=14, rings=9)
    for v in verts:
        v.x *= 1 + 0.08 * (-v.z / 0.78)
        v.y *= 1 + 0.08 * (-v.z / 0.78)
    b.add((verts, faces), "skin.sproutBody", geo.trs((0, 0, 0.9)), weights=body_head)
    # Belly patch (front = -Y)
    b.add(geo.ellipsoid(0.4, 0.12, 0.42, segments=10, rings=6), "skin.sproutBelly", geo.trs((0, -0.5, 0.66)), weights=body_head)
    # Eyes + highlights + blush (head)
    for side in (-1, 1):
        b.add(geo.ellipsoid(0.1, 0.06, 0.14, segments=8, rings=5), "detail.eye", geo.trs((side * 0.22, -0.54, 1.16)), weights="Head")
        b.add(geo.ellipsoid(0.035, 0.02, 0.035, segments=6, rings=3), "detail.highlight", geo.trs((side * 0.22 + 0.03, -0.6, 1.22)), weights="Head")
        b.add(geo.ellipsoid(0.09, 0.03, 0.055, segments=6, rings=3), "detail.blush", geo.trs((side * 0.4, -0.46, 1.0)), weights="Head")
    # Feet
    for side, bone in ((1, "Foot_L"), (-1, "Foot_R")):
        b.add(geo.ellipsoid(0.2, 0.26, 0.11, segments=8, rings=4), "skin.sproutFeet", geo.trs((side * 0.33, -0.12, 0.11)), weights=bone)
    # Sprout: stem + two leaves
    stem = [Vector((0, 0, 1.58)), Vector((0, 0.01, 1.76)), Vector((0, 0.02, 1.94))]
    b.add(geo.tube(stem, [0.06, 0.055, 0.045], sides=6), "foliage.stem", weights="Sprout")
    for side, bone in ((1, "Leaf_L"), (-1, "Leaf_R")):
        shape = geo.leaf(0.62, 0.3, 0.06, curl=0.16, segments=8, rings=4)
        rot_z = 0 if side == 1 else 180
        b.add(shape, "foliage.leafDark" if side == 1 else "foliage.leaf", geo.trs((side * 0.03, 0.02, 1.9), rotation=(0, -38, rot_z)), weights=bone)
    # Tendril tail curling up behind (+Y)
    pts = [Vector(p) for p in ((0, 0.5, 0.42), (0, 0.72, 0.42), (0, 0.88, 0.52), (0, 0.92, 0.68), (0, 0.86, 0.82), (0, 0.76, 0.86))]
    b.add(geo.tube(pts, [0.08, 0.07, 0.06, 0.05, 0.04, 0.035], sides=6), "skin.sproutFeet", weights=tail)


def build(ctx):
    S = ctx.S
    b = geo.MeshBuilder(ctx.names["mesh"])
    build_mesh(b)
    atlas, mat = ctx.material([b])
    mesh = ctx.mesh(b, atlas, mat)
    arm = rig.build_armature(ctx.names["armature"], BONES, S.collection(S.EXPORT))
    rig.skin(mesh, arm)
    atts = ctx.attachments(parent=arm, bone_for=ATTACH_BONES)
    cosmetic_test(ctx, atts["HeadAttachment"])
    actions = animate(arm)
    return {"meshes": [mesh], "armature": arm, "actions": actions, "ref_avatar": 2.6, "follow": [("TEST_Cosmetic", "HeadAttachment")]}
