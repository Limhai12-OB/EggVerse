"""CRT-001_S1 production review renders (Prompt 07.1 final visual review gate).

Loads the promoted production .blend (built by `evtool.py build CRT-001_S1`) and renders the review
set with the same studio rig as the concept exploration, so the comparisons are like for like:

    blender -b --factory-startup --python assets/blender/scripts/previews/sproutling_review.py -- \
        <repo_root> [--quick] [--only NAME[,NAME]]

Outputs (assets/blender/previews/CRT-001_S1/production/):
    Sproutling_front|side|rear.png, Sproutling_threeq_hero.png  beauty renders (Cycles)
    Sproutling_wireframe.png      triangle wireframe over clay, four views
    Sproutling_rig.png            10 bones + attachment points inside the translucent mesh
    Sproutling_atlas.png          the 512² albedo atlas | the atlas with the UV layout drawn on it
    Sproutling_vs_prototype.png   revision 0.1.0 prototype vs production, same scale and light
    Sproutling_vs_concept.png     approved concept A vs production, same scale and light
    Sproutling_gameplay_scale.png 5-stud avatar block, Meadow Egg, prototype, production at follower
                                  scale (x1.35, FollowerController) + 64 px portrait read
    Sproutling_anim_<Clip>.png    animation contact sheets (Idle, Walk, Hatch, Ability, Celebrate)
    review_stats.json             measured triangles, texture, materials, bones, clip frames
"""

from __future__ import annotations

import importlib.util
import json
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Matrix, Vector

ARGS = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
ROOT = os.path.abspath(ARGS[0]) if ARGS else os.getcwd()
QUICK = "--quick" in ARGS
ONLY = set(ARGS[ARGS.index("--only") + 1].split(",")) if "--only" in ARGS else None
OUT = os.path.join(ROOT, "assets/blender/previews/CRT-001_S1/production")
BLEND = os.path.join(ROOT, "assets/blender/source/CRT-001_S1.blend")
PROTO_GLB = os.path.join(ROOT, "assets/blender/exports/CRT-001_S1/prototype/Sproutling.glb")
EGG_GLB = os.path.join(ROOT, "assets/blender/exports/EGG-MEADOW/MeadowEgg.glb")
FOLLOWER_SCALE = 1.35  # src/client/Controllers/FollowerController.luau

# The concept script holds the shared studio rig and concept A; import it as a module.
_spec = importlib.util.spec_from_file_location("ev_concepts", os.path.join(ROOT, "assets/blender/scripts/concepts/sproutling_concepts.py"))
K = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(K)
K.SAMPLES = 24 if QUICK else 128
CELL = 480 if QUICK else 900


def want(name):
    return ONLY is None or name in ONLY


def p(name):
    return os.path.join(OUT, name)


def roots_of(objs):
    root = bpy.data.objects.new("ROOT", None)
    bpy.context.scene.collection.objects.link(root)
    for o in objs:
        if o.parent is None:
            o.parent = root
    return root


def load_production():
    bpy.ops.wm.open_mainfile(filepath=BLEND)
    for name in ("REF", "PREVIEW", "TEST"):
        coll = bpy.data.collections.get(name)
        if coll:
            for o in list(coll.objects):
                bpy.data.objects.remove(o)
    mesh = bpy.data.objects["SM_Sproutling"]
    arm = bpy.data.objects["RIG_Sproutling"]
    for o in list(bpy.data.objects):
        if o.type == "EMPTY":
            o.hide_render = True
    arm.data.pose_position = "POSE"
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
    return mesh, arm


def import_glb(path, name):
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=path)
    new = [o for o in bpy.data.objects if o not in before]
    for o in list(new):
        if o.type == "MESH" and o.name.startswith("Icosphere"):
            new.remove(o)
            bpy.data.objects.remove(o)
    for o in new:
        if o.type == "ARMATURE":
            o.data.pose_position = "REST"
            o.hide_render = True
    root = roots_of(new)
    root.name = name
    return root


def render_view(path, roots, visible, view, scale, size, lo=None, hi=None):
    K.show_only(roots, visible)
    if lo is None:
        lo, hi = K.world_bounds(visible)
    K.aim(bpy.context.scene.camera, K.VIEWS[view] if isinstance(view, str) else view, lo, hi, scale=scale)
    K.render(path, size, size)
    K.finalize(path)


def label_strip(text, width, height=90, size=0.32):
    """Render a text label to an RGBA strip (flat camera on the text object)."""
    cam = bpy.context.scene.camera
    saved = (cam.location.copy(), cam.rotation_euler.copy(), cam.data.ortho_scale)
    hidden = {o: o.hide_render for o in bpy.data.objects}
    for o in bpy.data.objects:
        o.hide_render = True
    t = K.text_obj(text, size)
    t.location = (0, 0, 0)
    t.rotation_euler = (math.radians(90), 0, 0)
    bpy.context.view_layer.update()
    # 100 px per unit (a 0.3 text size is ~30 px tall), widened when the text would not fit
    K.flat_camera(cam, max(width / 100, t.dimensions.x * 1.06, t.dimensions.y * 1.3 * width / height))
    path = p("_label.png")
    K.render(path, width, height)
    img = K.over_bg(K.load_rgba(path))
    os.remove(path)
    bpy.data.objects.remove(t)
    for o, h in hidden.items():
        if o.name in bpy.data.objects:
            o.hide_render = h
    cam.location, cam.rotation_euler, cam.data.ortho_scale = saved
    return img


def bg_tile(h, w):
    return np.tile(np.array([*K.BG_PX, 1], dtype=np.float32), (h, w, 1))


def stack_rows(rows):
    """rows: list (top->bottom) of lists of RGBA tiles with equal heights per row."""
    width = max(sum(t.shape[1] for t in r) for r in rows)
    out = []
    for r in rows:
        line = np.concatenate(r, axis=1)
        if line.shape[1] < width:
            line = np.concatenate([line, bg_tile(line.shape[0], width - line.shape[1])], axis=1)
        out.append(line)
    return np.concatenate(list(reversed(out)), axis=0)  # images are bottom-up


def load(path):
    return K.load_rgba(path)


# --- materials for technical views -----------------------------------------------------------------
def clay_wire_material():
    m = bpy.data.materials.new("M_ClayWire")
    m.use_nodes = True
    nt = m.node_tree
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.78, 0.8, 0.76, 1)
    bsdf.inputs["Roughness"].default_value = 0.7
    wire = nt.nodes.new("ShaderNodeWireframe")
    wire.use_pixel_size = True
    wire.inputs["Size"].default_value = 1.1 if QUICK else 1.6
    mix = nt.nodes.new("ShaderNodeMix")
    mix.data_type = "RGBA"
    mix.inputs["A"].default_value = (0.8, 0.82, 0.78, 1)
    mix.inputs["B"].default_value = (0.08, 0.2, 0.14, 1)
    nt.links.new(wire.outputs["Fac"], mix.inputs["Factor"])
    nt.links.new(mix.outputs["Result"], bsdf.inputs["Base Color"])
    return m


def ghost_material():
    m = bpy.data.materials.new("M_Ghost")
    m.use_nodes = True
    nt = m.node_tree
    out = nt.nodes["Material Output"]
    bsdf = nt.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.66, 0.85, 0.5, 1)
    tr = nt.nodes.new("ShaderNodeBsdfTransparent")
    mix = nt.nodes.new("ShaderNodeMixShader")
    mix.inputs["Fac"].default_value = 0.3
    nt.links.new(tr.outputs[0], mix.inputs[1])
    nt.links.new(bsdf.outputs[0], mix.inputs[2])
    nt.links.new(mix.outputs[0], out.inputs["Surface"])
    return m


def emit(hex_str):
    return K.mat_emit(hex_str)


def bone_geometry(arm, root):
    """Octahedral bone shapes + joint spheres (emissive) and attachment markers."""
    objs = []
    for b in arm.data.bones:
        head, tail = Vector(b.head_local), Vector(b.tail_local)
        d = tail - head
        L = d.length
        bpy.ops.mesh.primitive_cone_add(vertices=4, radius1=0.055, radius2=0.0, depth=L * 0.85, location=(0, 0, 0))
        cone = bpy.context.active_object
        cone.matrix_world = Matrix.Translation(head + d * 0.575) @ d.to_track_quat("Z", "Y").to_matrix().to_4x4()
        cone.data.materials.append(emit("#E8743B" if b.name != "Root" else "#7A6A5A"))
        bpy.ops.mesh.primitive_uv_sphere_add(segments=12, ring_count=8, radius=0.045, location=head)
        j = bpy.context.active_object
        j.data.materials.append(emit("#FFFFFF"))
        objs += [cone, j]
    for o in bpy.data.objects:
        if o.type == "EMPTY" and o.get("ev_attachment"):
            bpy.ops.mesh.primitive_cube_add(size=0.07, location=o.matrix_world.translation)
            c = bpy.context.active_object
            c.data.materials.append(emit("#3B7BE8"))
            objs.append(c)
    for o in objs:
        o.parent = root
    return objs


# --- UV layout overlay -----------------------------------------------------------------------------
def atlas_sheet(mesh):
    img = bpy.data.images["T_Sproutling_Albedo"]
    w, h = img.size
    tex = np.array(img.pixels[:], dtype=np.float32).reshape(h, w, 4)
    S = 2
    big = np.repeat(np.repeat(tex, S, axis=0), S, axis=1)
    wire = big.copy()
    uv = mesh.data.uv_layers.active.data
    ink = np.array([0.1, 0.16, 0.13, 1], dtype=np.float32)
    for poly in mesh.data.polygons:
        loops = list(range(poly.loop_start, poly.loop_start + poly.loop_total))
        for a, b in zip(loops, loops[1:] + loops[:1]):
            ua, ub = uv[a].uv, uv[b].uv
            n = int(max(abs(ua.x - ub.x), abs(ua.y - ub.y)) * w * S) + 2
            xs = np.clip((np.linspace(ua.x, ub.x, n) * w * S).astype(int), 0, w * S - 1)
            ys = np.clip((np.linspace(ua.y, ub.y, n) * h * S).astype(int), 0, h * S - 1)
            wire[ys, xs] = wire[ys, xs] * 0.35 + ink * 0.65
    gap = bg_tile(h * S, 40)
    return np.concatenate([big, gap, wire], axis=1)


def anim_sheet(arm, mesh, clip, roots, root, scale, lo, hi, frames_n):
    act = bpy.data.actions[f"Sproutling_{clip}"]
    from evblend import rig as RIG

    RIG.assign(arm, act)
    start, end = (int(round(x)) for x in act.frame_range)
    frames = sorted({round(start + (end - start) * k / (frames_n - 1)) for k in range(frames_n)})
    tiles = []
    size = 300 if QUICK else 420
    for f in frames:
        bpy.context.scene.frame_set(f)
        path = p(f"_anim_{f}.png")
        render_view(path, roots, [root], "threeq", scale, size, lo, hi)
        tile = load(path)
        os.remove(path)
        tiles.append(tile)
    bpy.context.scene.frame_set(1)
    arm.animation_data.action = None
    for pb in arm.pose.bones:
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
    seconds = (end - start) / 30
    head = label_strip(f"{clip}  ·  {end - start + 1} frames @ 30 fps ({seconds:.2f} s)  ·  frames {', '.join(map(str, frames))}", size * len(tiles), 70, 0.26)
    return stack_rows([[head], tiles])


def main():
    os.makedirs(OUT, exist_ok=True)
    for f in os.listdir(OUT):
        if f.startswith("_"):
            os.remove(p(f))
    mesh, arm = load_production()
    sys.path.insert(0, os.path.join(ROOT, "assets/blender/scripts"))
    prod = roots_of([mesh, arm])
    prod.name = "PRODUCTION"
    cam = K.setup_scene()
    sc = bpy.context.scene
    sc.frame_set(1)
    stats = {
        "triangles": sum(len(pl.vertices) - 2 for pl in mesh.data.polygons),
        "vertices": len(mesh.data.vertices),
        "materials": len([s for s in mesh.material_slots if s.material]),
        "texture": list(bpy.data.images["T_Sproutling_Albedo"].size),
        "bones": len(arm.data.bones),
        "clips": {a.name.removeprefix("Sproutling_"): int(round(a.frame_range[1] - a.frame_range[0] + 1)) for a in bpy.data.actions if a.name.startswith("Sproutling_")},
    }
    lo, hi = K.vert_bounds(prod)
    stats["heightStuds"] = round(hi.z - lo.z, 3)
    pad = Vector((0.15, 0.15, 0.05))
    lo_p, hi_p = lo - pad, hi + pad
    scale = max(hi.x - lo.x, hi.y - lo.y, hi.z - lo.z) * 1.22
    roots = [prod]

    # beauty
    if want("beauty"):
        for view in ("front", "side", "rear"):
            render_view(p(f"Sproutling_{view}.png"), roots, [prod], view, scale, CELL, lo_p, hi_p)
        render_view(p("Sproutling_threeq_hero.png"), roots, [prod], "threeq", scale * 0.92, 1200 if not QUICK else 600, lo_p, hi_p)

    # wireframe
    if want("wire"):
        saved = mesh.data.materials[0]
        mesh.data.materials[0] = clay_wire_material()
        tiles = []
        for view in ("front", "threeq", "side", "rear"):
            path = p(f"_w_{view}.png")
            render_view(path, roots, [prod], view, scale, 600 if not QUICK else 360, lo_p, hi_p)
            tiles.append(load(path))
            os.remove(path)
        mesh.data.materials[0] = saved
        head = label_strip(f"SM_Sproutling · {stats['triangles']} triangles · {stats['vertices']} vertices · 10 closed parts · 1 material", sum(t.shape[1] for t in tiles), 80, 0.28)
        K.save_rgb(p("Sproutling_wireframe.png"), stack_rows([[head], tiles]))

    # rig
    if want("rig"):
        saved = mesh.data.materials[0]
        mesh.data.materials[0] = ghost_material()
        bones = bone_geometry(arm, prod)
        tiles = []
        for view in ("front", "side", "threeq"):
            path = p(f"_r_{view}.png")
            render_view(path, roots, [prod], view, scale, 600 if not QUICK else 360, lo_p, hi_p)
            tiles.append(load(path))
            os.remove(path)
        for o in bones:
            bpy.data.objects.remove(o)
        mesh.data.materials[0] = saved
        names = " · ".join(b.name for b in arm.data.bones)
        head = label_strip(f"RIG_Sproutling (unchanged): {names}   |   orange = bones, blue = attachments", sum(t.shape[1] for t in tiles), 80, 0.24)
        K.save_rgb(p("Sproutling_rig.png"), stack_rows([[head], tiles]))

    # atlas
    if want("atlas"):
        sheet = atlas_sheet(mesh)
        head = label_strip("T_Sproutling_Albedo · 512 × 512 · one material   |   UV layout", sheet.shape[1], 70, 0.26)
        K.save_rgb(p("Sproutling_atlas.png"), stack_rows([[head], [sheet]]))

    # comparisons need the prototype / concept / egg in the same scene
    if want("compare") or want("scale"):
        proto = import_glb(PROTO_GLB, "PROTOTYPE")
        roots.append(proto)
    if want("compare"):
        concept, _pal = K.concept_a()
        roots.append(concept)
        size = 600 if not QUICK else 360
        for name, other, label in (("Sproutling_vs_prototype.png", proto, "Revision 0.1.0 prototype (live today)"), ("Sproutling_vs_concept.png", concept, "Approved concept A · Sunny Bean")):
            K.show_only(roots, [other, prod])  # vert_bounds ignores hidden objects
            olo, ohi = K.vert_bounds(other)
            both_lo = Vector([min(a, b) for a, b in zip(olo, lo)]) - pad
            both_hi = Vector([max(a, b) for a, b in zip(ohi, hi)]) + pad
            sc_ = max(both_hi.x - both_lo.x, both_hi.y - both_lo.y, both_hi.z - both_lo.z) * 1.12
            rows = []
            for obj, text in ((other, label), (prod, "Production revision 0.2.0")):
                tiles = []
                for view in ("front", "threeq", "side", "rear"):
                    path = p(f"_c_{view}.png")
                    render_view(path, roots, [obj], view, sc_, size, both_lo, both_hi)
                    tiles.append(load(path))
                    os.remove(path)
                rows += [[label_strip(text, size * 4, 70, 0.3)], tiles]
            K.save_rgb(p(name), stack_rows(rows))

    if want("scale"):
        egg = import_glb(EGG_GLB, "EGG")
        # a simple 5-stud blocky reference figure (Roblox avatars are ~5 studs tall)
        figure = bpy.data.objects.new("AVATAR", None)
        sc.collection.objects.link(figure)
        grey = K.mat_flat("M_AvatarGrey", "#A7AFB8", rough=0.7)
        for nm, loc, size_ in (("Legs", (0, 0, 1.0), (2.0, 1.0, 2.0)), ("Torso", (0, 0, 3.0), (2.0, 1.0, 2.0)), ("Head", (0, 0, 4.5), (1.2, 1.2, 1.0))):
            bpy.ops.mesh.primitive_cube_add(size=1, location=loc)
            c = bpy.context.active_object
            c.scale = size_
            c.data.materials.append(grey)
            c.parent = figure
        figure.location = (-3.2, 0, 0)
        egg.location = (-1.1, 0.2, 0)
        proto.location = (0.9, 0.2, 0)
        prod.location = (3.4, 0, 0)
        prod.scale = (FOLLOWER_SCALE,) * 3
        bpy.context.view_layer.update()
        roots_all = roots + [egg, figure]
        vis = [figure, egg, proto, prod]
        K.show_only(roots_all, vis)
        lo_s, hi_s = K.world_bounds(vis)
        K.aim(cam, Vector((-0.25, -1, 0.32)), lo_s, hi_s, aspect=1.6 / 1.0, margin=1.1)
        w_, h_ = (1600, 1000) if not QUICK else (800, 500)
        K.render(p("_scale.png"), w_, h_)
        K.finalize(p("_scale.png"))
        wide = load(p("_scale.png"))
        os.remove(p("_scale.png"))
        # 64 px inventory-portrait read of the production model alone
        prod.location = (0, 0, 0)
        prod.scale = (1, 1, 1)
        bpy.context.view_layer.update()
        render_view(p("_tiny.png"), roots_all, [prod], "threeq", scale * 0.9, 64, lo_p, hi_p)
        tiny = load(p("_tiny.png"))
        os.remove(p("_tiny.png"))
        up = np.repeat(np.repeat(tiny, 4, axis=0), 4, axis=1)
        cell = bg_tile(wide.shape[0], 420)
        y0 = (wide.shape[0] - 256) // 2
        cell[y0 : y0 + 256, 40 : 296] = up
        cell[y0 + 96 : y0 + 160, 330:394] = tiny
        head = label_strip(f"5-stud avatar block · Meadow Egg · prototype (x1) · production at follower scale x{FOLLOWER_SCALE}   |   64 px portrait (x4, true size)", wide.shape[1] + 420, 80, 0.26)
        K.save_rgb(p("Sproutling_gameplay_scale.png"), stack_rows([[head], [wide, cell]]))
        figure.hide_render = True

    if want("anim"):
        K.show_only(roots, [prod])
        prod.location = (0, 0, 0)
        prod.scale = (1, 1, 1)
        alo, ahi = lo_p - Vector((0.2, 0.2, 0)), hi_p + Vector((0.2, 0.2, 0.45))
        ascale = max(ahi.x - alo.x, ahi.y - alo.y, ahi.z - alo.z) * 1.1
        for clip, n in (("Idle", 5), ("Walk", 5), ("Hatch", 8), ("Ability", 7), ("Celebrate", 6)):
            K.save_rgb(p(f"Sproutling_anim_{clip}.png"), anim_sheet(arm, mesh, clip, roots, prod, ascale, alo, ahi, n))

    with open(p("review_stats.json"), "w") as fh:
        json.dump(stats, fh, indent=2)
    print("REVIEW_STATS", json.dumps(stats))


main()
