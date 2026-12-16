"""Sproutling (CRT-001_S1) skeleton and the two PUBLISHED clips, shared by every revision.

The bone layout and the Idle/Walk keys below are what the owner-uploaded animations were built from
(Idle rbxassetid://140125951536232, Walk rbxassetid://96425174223682; Prompt 06.2). Any revision that
imports this module rebuilds byte-identical Idle/Walk KeyframeSequences, so the published clips stay
valid. Changing a bone or a key here invalidates the published animations: owner approval first.
Blender space: Z up, front = -Y, model's left = +X.
"""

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
