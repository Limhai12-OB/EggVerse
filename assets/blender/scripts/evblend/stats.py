"""Measured statistics of the EXPORT collection (runs inside Blender).

The output feeds evpipe.manifest.check_stats; keys are documented in ASSET_VALIDATION.md.
Geometry is measured on the rest pose (armature modifiers disabled for the count).
"""

from __future__ import annotations

import bmesh
import bpy
from mathutils import Vector
from mathutils.kdtree import KDTree

from . import scene as S

EPS_DUP = 1e-5
EPS_AREA = 1e-8


def _is_identity(obj) -> bool:
    return (
        obj.location.length < 1e-6
        and max(abs(a) for a in obj.rotation_euler) < 1e-6
        and max(abs(s - 1) for s in obj.scale) < 1e-6
        and (obj.parent is None or _is_identity(obj.parent))
    )


def mesh_stats(obj) -> dict:
    me = obj.data
    bm = bmesh.new()
    bm.from_mesh(me)
    bm.verts.ensure_lookup_table()
    tris = sum(len(f.verts) - 2 for f in bm.faces)
    ngons = sum(1 for f in bm.faces if len(f.verts) > 4)
    loose_v = sum(1 for v in bm.verts if not v.link_edges)
    loose_e = sum(1 for e in bm.edges if not e.link_faces)
    non_manifold = sum(1 for e in bm.edges if len(e.link_faces) != 2)
    degenerate = sum(1 for f in bm.faces if f.calc_area() < EPS_AREA)

    kd = KDTree(len(bm.verts))
    for v in bm.verts:
        kd.insert(v.co, v.index)
    kd.balance()
    dup = 0
    for v in bm.verts:
        dup += sum(1 for (_, i, _) in kd.find_range(v.co, EPS_DUP) if i > v.index)

    # Connected components (mesh islands) and their signed volume (outward normals -> positive).
    parent = list(range(len(bm.verts)))

    def find(i):
        while parent[i] != i:
            parent[i] = parent[parent[i]]
            i = parent[i]
        return i

    for e in bm.edges:
        a, b = find(e.verts[0].index), find(e.verts[1].index)
        if a != b:
            parent[a] = b
    volume: dict[int, float] = {}
    for f in bm.faces:
        root = find(f.verts[0].index)
        co = [v.co for v in f.verts]
        for i in range(1, len(co) - 1):
            volume[root] = volume.get(root, 0.0) + co[0].dot(co[i].cross(co[i + 1])) / 6.0
    components = len({find(v.index) for v in bm.verts})
    inverted = sum(1 for vol in volume.values() if vol < 0)

    uv = me.uv_layers.active
    uv_out = 0
    if uv:
        for d in uv.data:
            if not (-1e-6 <= d.uv.x <= 1 + 1e-6 and -1e-6 <= d.uv.y <= 1 + 1e-6):
                uv_out += 1
    bm.free()

    world = [obj.matrix_world @ v.co for v in me.vertices]
    bmin = [min(v[i] for v in world) for i in range(3)]
    bmax = [max(v[i] for v in world) for i in range(3)]

    stats = {
        "name": obj.name,
        "vertices": len(me.vertices),
        "faces": len(me.polygons),
        "triangles": tris,
        "ngons": ngons,
        "looseVertices": loose_v,
        "looseEdges": loose_e,
        "nonManifoldEdges": non_manifold,
        "degenerateFaces": degenerate,
        "duplicateVertices": dup,
        "components": components,
        "inconsistentNormals": inverted,
        "uvLayers": len(me.uv_layers),
        "hasUV": uv is not None,
        "uvOutOfRange": uv_out,
        "materialSlots": len([s for s in obj.material_slots if s.material]),
        "materials": [s.material.name for s in obj.material_slots if s.material],
        "transformsApplied": _is_identity(obj),
        "boundsMin": [round(x, 4) for x in bmin],
        "boundsMax": [round(x, 4) for x in bmax],
    }

    # Skin weights
    arm_mod = next((m for m in obj.modifiers if m.type == "ARMATURE" and m.object), None)
    if arm_mod:
        bone_names = {b.name for b in arm_mod.object.data.bones}
        group_name = {g.index: g.name for g in obj.vertex_groups}
        max_inf = 0
        unweighted = 0
        root_inf = 0
        for v in me.vertices:
            infl = [g for g in v.groups if g.weight > 1e-4 and group_name.get(g.group) in bone_names]
            max_inf = max(max_inf, len(infl))
            if not infl:
                unweighted += 1
            if any(group_name[g.group] == "Root" for g in infl):
                root_inf += 1
        stats.update({"maxInfluences": max_inf, "unweightedVertices": unweighted, "rootInfluencedVertices": root_inf})
    return stats


def texture_stats(objs) -> list:
    seen, out = set(), []
    for obj in objs:
        for slot in obj.material_slots:
            mat = slot.material
            if not mat or not mat.use_nodes:
                continue
            for node in mat.node_tree.nodes:
                if node.type == "TEX_IMAGE" and node.image and node.image.name not in seen:
                    seen.add(node.image.name)
                    out.append({"name": node.image.name, "size": list(node.image.size)})
    return out


def action_stats(arm) -> dict:
    from . import rig

    out = {}
    if arm is None:
        return out
    model_prefix = arm.name.removeprefix("RIG_") + "_"
    for act in bpy.data.actions:
        if not act.name.startswith(model_prefix):
            continue
        clip = act.name[len(model_prefix) :]
        start, end = (int(round(x)) for x in act.frame_range)
        loops = True
        for fc in rig.fcurves(act):
            if abs(fc.evaluate(start) - fc.evaluate(end)) > 1e-4:
                loops = False
        out[clip] = {"action": act.name, "frameStart": start, "frameEnd": end, "frames": end - start + 1, "loopsCleanly": loops, "curves": len(rig.fcurves(act))}
    return out


def collect(from_blender_to_roblox) -> dict:
    """Whole-asset statistics: per-mesh list plus aggregates used by check_stats."""
    meshes = [o for o in S.export_objects(("MESH",))]
    arms = [o for o in S.export_objects(("ARMATURE",))]
    arm = arms[0] if arms else None

    # Measure the rest pose: temporarily disable armature modifiers.
    if arm is not None:
        saved = arm.data.pose_position
        arm.data.pose_position = "REST"
        bpy.context.view_layer.update()
    per_mesh = [mesh_stats(o) for o in meshes]
    atts = {}
    for o in S.collection(S.EXPORT).all_objects:
        if o.type == "EMPTY" and o.get("ev_attachment"):
            p = o.matrix_world.translation
            atts[o.name] = [round(x, 3) + 0.0 for x in from_blender_to_roblox((p.x, p.y, p.z))]
    if arm is not None:
        arm.data.pose_position = saved
        bpy.context.view_layer.update()

    sum_keys = ("vertices", "faces", "triangles", "ngons", "looseVertices", "looseEdges", "nonManifoldEdges", "degenerateFaces", "duplicateVertices", "components", "inconsistentNormals", "uvOutOfRange", "unweightedVertices", "rootInfluencedVertices")
    agg = {k: sum(m.get(k, 0) for m in per_mesh) for k in sum_keys}
    bmin = [min(m["boundsMin"][i] for m in per_mesh) for i in range(3)]
    bmax = [max(m["boundsMax"][i] for m in per_mesh) for i in range(3)]
    agg.update(
        {
            "meshes": per_mesh,
            "materialSlots": max(m["materialSlots"] for m in per_mesh),
            "materialSlotsMin": min(m["materialSlots"] for m in per_mesh),
            "uvLayers": max(m["uvLayers"] for m in per_mesh),
            "hasUV": all(m["hasUV"] for m in per_mesh),
            "transformsApplied": all(m["transformsApplied"] for m in per_mesh),
            "maxInfluences": max((m.get("maxInfluences", 0) for m in per_mesh), default=0),
            "boundsMin": bmin,
            "boundsMax": bmax,
            "dimensions": [round(bmax[i] - bmin[i], 4) for i in range(3)],
            "dimensionsRoblox": [round(abs(x), 4) for x in from_blender_to_roblox([bmax[i] - bmin[i] for i in range(3)])],
            "textures": texture_stats(meshes),
            "bones": [b.name for b in arm.data.bones] if arm else [],
            "armatureTransformApplied": _is_identity(arm) if arm else True,
            "actions": action_stats(arm),
        }
    )
    agg["attachments"] = atts
    return agg


def deformation_check(mesh_obj, arm, action, frames) -> dict:
    """Evaluate the skinned mesh at frames: max displacement from rest, NaN check, ground contact."""
    from . import rig

    rig.assign(arm, action)
    depsgraph = bpy.context.evaluated_depsgraph_get()
    arm.data.pose_position = "REST"
    bpy.context.scene.frame_set(frames[0])
    rest = [v.co.copy() for v in mesh_obj.evaluated_get(depsgraph).data.vertices]
    arm.data.pose_position = "POSE"
    out = []
    for f in frames:
        bpy.context.scene.frame_set(f)
        depsgraph = bpy.context.evaluated_depsgraph_get()
        ev = mesh_obj.evaluated_get(depsgraph)
        me = ev.to_mesh()
        cos = [v.co.copy() for v in me.vertices]
        ev.to_mesh_clear()
        nan = any(c.x != c.x or c.y != c.y or c.z != c.z for c in cos)
        disp = max((a - b).length for a, b in zip(cos, rest))
        out.append({"frame": f, "maxDisplacement": round(disp, 4), "minZ": round(min(c.z for c in cos), 4), "nan": nan})
    return {"action": action.name, "samples": out}


def follow_check(child, target, arm, actions) -> dict:
    """A test prop parented to an attachment must keep its offset while the rig animates."""
    from . import rig

    out = []
    for clip, act in actions.items():
        rig.assign(arm, act)
        start, end = (int(round(x)) for x in act.frame_range)
        for f in (start, (start + end) // 2, end - (end - start) // 4):
            bpy.context.scene.frame_set(f)
            bpy.context.view_layer.update()
            gap = (child.matrix_world.translation - target.matrix_world.translation).length
            out.append({"clip": clip, "frame": f, "offset": round(gap, 4), "targetPos": vec(target.matrix_world.translation)})
    moved = max((a["targetPos"][2] for a in out), default=0) - min((a["targetPos"][2] for a in out), default=0)
    offsets = [a["offset"] for a in out]
    return {"child": child.name, "target": target.name, "samples": out, "offsetDrift": round(max(offsets) - min(offsets), 5) if offsets else None, "targetTravel": round(moved, 4)}


def vec(v) -> list:
    return [round(x, 4) for x in Vector(v)]
