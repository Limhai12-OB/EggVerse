"""CRT-001_S1 — simplified Sproutling prototype (CREATURE_ART_GUIDE.md; NOT final art).

Purpose: prove the creature path end to end — one skinned mesh with one atlas material, a minimal
11-bone rig (RIGGING_ANIMATION_GUIDE.md), two in-place looping clips (Idle, Walk), D-056 attachment
markers (with the live Aura/Overhead/Mouth positions) and a cosmetic-follow test on HeadAttachment.
Blender space: Z up, front = -Y, model's right = -X. Height 2.4 studs (leaf tips), feet on z = 0.
Palette: body #A8D879, belly #E9F6D6, leaf #438B59 / #6FD35A, feet #5DAA4F, eyes #293D35.
"""

from mathutils import Vector

from evblend import geo, rig

BONES = [
    # name, head, tail, parent   (Blender space; model's left = +X)
    ("Root", (0, 0, 0), (0, 0, 0.3), None),
    ("Body", (0, 0, 0.35), (0, 0, 0.95), "Root"),
    ("Head", (0, 0, 0.95), (0, 0, 1.6), "Body"),
    ("Sprout", (0, 0, 1.6), (0, 0, 1.92), "Head"),
    ("Leaf_L", (0.03, 0, 1.92), (0.4, 0, 2.2), "Sprout"),
    ("Leaf_R", (-0.03, 0, 1.92), (-0.4, 0, 2.2), "Sprout"),
    ("Tail_1", (0, 0.5, 0.42), (0, 0.85, 0.5), "Body"),
    ("Tail_2", (0, 0.85, 0.5), (0, 0.86, 0.86), "Tail_1"),
    ("Foot_L", (0.33, 0.0, 0.3), (0.33, -0.2, 0.05), "Root"),
    ("Foot_R", (-0.33, 0.0, 0.3), (-0.33, -0.2, 0.05), "Root"),
]
# Which bone carries each attachment marker (so it follows the animation).
ATTACH_BONES = {"HeadAttachment": "Head", "OverheadAttachment": "Head", "MouthAttachment": "Head", "BackAttachment": "Body", "RootAttachment": "Body", "TrailAttachment0": "Body", "TrailAttachment1": "Body"}


FOOT_SIGN = -1  # measured: +X rotation sinks the toe below z = 0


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


def animate(arm) -> dict:
    actions = {}
    # Idle: 2 s breathing loop (frames 1..61 at 30 fps; frame 61 == frame 1).
    act = rig.new_action(arm, "Sproutling_Idle")
    for f, k in ((1, 0), (16, 1), (31, 0), (46, -1), (61, 0)):
        rig.key(arm, "Body", f, loc=(0, 0.035 * (1 if k == 1 else 0), 0))
        rig.key(arm, "Head", f, rot_deg=(3 * k, 0, 2 * k))
        rig.key(arm, "Sprout", f, rot_deg=(0, 0, 0), loc=(0, 0, 0))
        rig.key(arm, "Leaf_L", f, rot_deg=(0, 8 * k, 0))
        rig.key(arm, "Leaf_R", f, rot_deg=(0, -8 * k, 0))
        rig.key(arm, "Tail_1", f, rot_deg=(0, 0, 10 * k))
        rig.key(arm, "Tail_2", f, rot_deg=(0, 0, 14 * k))
        rig.key(arm, "Foot_L", f)  # every clip keys every animated bone: no pose leaks between clips
        rig.key(arm, "Foot_R", f)
    actions["Idle"] = act
    # Walk: in-place hop cycle (frames 1..31; root motion comes from gameplay, never the clip).
    rig.reset_pose(arm)
    act = rig.new_action(arm, "Sproutling_Walk")
    for f, phase in ((1, 0), (8, 1), (16, 2), (23, 3), (31, 0)):
        up = 0.12 if phase in (1, 3) else 0.0
        step = (1, 0, -1, 0)[phase]
        rig.key(arm, "Body", f, rot_deg=(0, 0, 4 * step), loc=(0, up, 0))
        rig.key(arm, "Head", f, rot_deg=(-4 if up else 2, 0, -3 * step))
        rig.key(arm, "Sprout", f, rot_deg=(8 if up else -6, 0, 0))
        rig.key(arm, "Leaf_L", f, rot_deg=(0, 12 if up else -6, 0))
        rig.key(arm, "Leaf_R", f, rot_deg=(0, -12 if up else 6, 0))
        rig.key(arm, "Foot_L", f, rot_deg=(FOOT_SIGN * 20 * max(step, 0), 0, 0))  # lift one foot, never sink
        rig.key(arm, "Foot_R", f, rot_deg=(FOOT_SIGN * 20 * max(-step, 0), 0, 0))
        rig.key(arm, "Tail_1", f, rot_deg=(0, 0, 14 * step))
        rig.key(arm, "Tail_2", f, rot_deg=(0, 0, 18 * step))
    actions["Walk"] = act
    rig.reset_pose(arm)
    return actions


def cosmetic_test(ctx, head_attachment):
    """TEST_Cosmetic: a small flower clip on HeadAttachment (TEST collection; never exported)."""
    import bpy

    b = geo.MeshBuilder("TEST_Cosmetic")
    for i in range(5):
        b.add(geo.ellipsoid(0.09, 0.05, 0.03, segments=6, rings=3), "magic.gold", geo.trs((0, 0, 0), rotation=(0, 0, i * 72)) @ geo.trs((0.1, 0, 0)))
    b.add(geo.ellipsoid(0.06, 0.06, 0.04, segments=6, rings=3), "detail.blush")
    atlas = ctx.M.Atlas(ctx.library, b.swatches())
    mat = ctx.M.make_material("M_TEST_Cosmetic", "T_TEST_Cosmetic", atlas)
    mat.node_tree.nodes["Image Texture"].image.pack()
    obj = ctx.M.build_object(b, atlas, mat, ctx.S.collection(ctx.S.TEST))
    obj.parent = head_attachment
    obj.location = (0.18, 0, 0.02)  # slightly to the model's left of the head top
    bpy.context.view_layer.update()
    return obj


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
