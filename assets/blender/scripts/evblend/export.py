"""FBX / GLB export with the EggVerse settings, plus a round-trip re-import check (runs in Blender).

FBX settings follow create.roblox.com/docs/art/modeling/export-requirements and docs/art/blender
(read 2026-12-15): Path Mode Copy + Embed Textures, Apply Scalings = FBX Unit Scale, Forward Z,
Up Y, no leaf bones, Bake Animation only for animation exports (one animation per FBX).
Attachment empties are NOT exported: their positions travel in the asset manifest and the runtime
creates Roblox Attachments on Root (ASSET_PIPELINE §8).
"""

from __future__ import annotations

import os

import bpy

from . import rig
from . import scene as S

FBX_SETTINGS = {
    "path_mode": "COPY",
    "embed_textures": True,
    "apply_scale_options": "FBX_SCALE_UNITS",
    "global_scale": 1.0,
    "axis_forward": "Z",
    "axis_up": "Y",
    "add_leaf_bones": False,
    "object_types": {"MESH", "ARMATURE"},
    "mesh_smooth_type": "FACE",
    "use_mesh_modifiers": True,
    "use_armature_deform_only": True,
    "primary_bone_axis": "Y",
    "secondary_bone_axis": "X",
}

GLB_SETTINGS = {
    "export_format": "GLB",
    "export_yup": True,
    "export_apply": False,
    "export_texcoords": True,
    "export_normals": True,
    "export_materials": "EXPORT",
    "export_image_format": "AUTO",
    "export_skins": True,
    "export_def_bones": True,
}


def _select(objs) -> None:
    bpy.ops.object.select_all(action="DESELECT")
    for o in objs:
        o.select_set(True)
    if objs:
        bpy.context.view_layer.objects.active = objs[0]


def fbx(path: str, contents: str, clip: str | None = None) -> dict:
    """contents: mesh (static), rig (skinned mesh + armature, no animation), animation (one clip)."""
    os.makedirs(os.path.dirname(path), exist_ok=True)
    objs = S.export_objects(("MESH", "ARMATURE"))
    arm = next((o for o in objs if o.type == "ARMATURE"), None)
    settings = dict(FBX_SETTINGS)
    if contents == "animation":
        if arm is None or clip is None:
            raise ValueError("animation export needs an armature and a clip")
        action = bpy.data.actions[f"{arm.name.removeprefix('RIG_')}_{clip}"]
        rig.assign(arm, action)
        start, end = (int(round(x)) for x in action.frame_range)
        bpy.context.scene.frame_start, bpy.context.scene.frame_end = start, end
        settings.update({"bake_anim": True, "bake_anim_use_all_actions": False, "bake_anim_use_nla_strips": False, "bake_anim_force_startend_keying": True, "bake_anim_simplify_factor": 0.0})
    else:
        settings["bake_anim"] = False
        if arm is not None:
            rig.reset_pose(arm)
    _select(objs)
    bpy.ops.export_scene.fbx(filepath=path, use_selection=True, **settings)
    return {"path": path, "bytes": os.path.getsize(path)}


def glb(path: str, animations: bool) -> dict:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    objs = S.export_objects(("MESH", "ARMATURE"))
    _select(objs)
    settings = dict(GLB_SETTINGS)
    settings["export_animations"] = animations
    if animations:
        settings["export_animation_mode"] = "ACTIONS"
    bpy.ops.export_scene.gltf(filepath=path, use_selection=True, **settings)
    return {"path": path, "bytes": os.path.getsize(path)}


def reimport(path: str) -> dict:
    """Load an export into an empty scene and measure it (run AFTER the build is saved)."""
    from mathutils import Vector

    bpy.ops.wm.read_factory_settings(use_empty=True)
    if path.endswith(".fbx"):
        bpy.ops.import_scene.fbx(filepath=path)
    else:
        bpy.ops.import_scene.gltf(filepath=path)
    arms = [o for o in bpy.context.scene.objects if o.type == "ARMATURE"]
    # Importer helpers (glTF bone-display icospheres) are custom shapes, not exported geometry.
    shapes = {pb.custom_shape for a in arms for pb in a.pose.bones if pb.custom_shape}
    meshes = [o for o in bpy.context.scene.objects if o.type == "MESH" and o not in shapes]
    for a in arms:
        a.data.pose_position = "REST"
    bpy.context.view_layer.update()
    depsgraph = bpy.context.evaluated_depsgraph_get()
    pts, tris = [], 0
    for o in meshes:
        ev = o.evaluated_get(depsgraph)
        me = ev.to_mesh()
        pts += [ev.matrix_world @ v.co for v in me.vertices]
        tris += sum(len(p.vertices) - 2 for p in me.polygons)
        ev.to_mesh_clear()
    out = {"file": os.path.basename(path), "meshes": len(meshes), "triangles": tris, "bones": sum(len(a.data.bones) for a in arms), "actions": sorted(a.name for a in bpy.data.actions), "images": sorted(i.name for i in bpy.data.images if i.type == "IMAGE")}
    if pts:
        bmin = Vector([min(p[i] for p in pts) for i in range(3)])
        bmax = Vector([max(p[i] for p in pts) for i in range(3)])
        out["boundsMin"] = [round(x, 4) for x in bmin]
        out["boundsMax"] = [round(x, 4) for x in bmax]
        out["dimensions"] = [round(x, 4) for x in (bmax - bmin)]
    return out
