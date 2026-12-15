"""Scene initialisation and naming for EggVerse Blender builds (runs inside Blender)."""

from __future__ import annotations

import bpy

EXPORT = "EXPORT"  # everything exported to Roblox
REF = "REF"  # scale references (REF_Avatar), never exported
PREVIEW = "PREVIEW"  # cameras / lights for previews, never exported
TEST = "TEST"  # rendered test props (e.g. a cosmetic on an attachment), never exported


def reset(fps: int = 30) -> bpy.types.Scene:
    """Empty scene, 1 Blender unit = 1 stud (unit system None), degrees, fixed fps."""
    bpy.ops.wm.read_factory_settings(use_empty=True)
    scene = bpy.context.scene
    scene.unit_settings.system = "NONE"
    scene.unit_settings.scale_length = 1.0
    scene.unit_settings.system_rotation = "DEGREES"
    scene.render.fps = fps
    scene.render.fps_base = 1.0
    scene.frame_start = 1
    scene.frame_end = 1
    for name in (EXPORT, REF, PREVIEW, TEST):
        coll = bpy.data.collections.new(name)
        scene.collection.children.link(coll)
    return scene


def collection(name: str) -> bpy.types.Collection:
    return bpy.data.collections[name]


def link(obj: bpy.types.Object, coll_name: str = EXPORT) -> bpy.types.Object:
    collection(coll_name).objects.link(obj)
    return obj


def export_objects(types=("MESH", "ARMATURE")) -> list:
    return [o for o in collection(EXPORT).all_objects if o.type in types]


def add_empty(name: str, location, parent=None, bone: str | None = None, size: float = 0.15, coll: str = EXPORT):
    """Attachment marker. Location is in Blender model space (world, identity parent transforms)."""
    empty = bpy.data.objects.new(name, None)
    empty.empty_display_type = "PLAIN_AXES"
    empty.empty_display_size = size
    link(empty, coll)
    if parent is not None:
        empty.parent = parent
        if bone:
            empty.parent_type = "BONE"
            empty.parent_bone = bone
            # Bone parenting is relative to the bone tail; keep the world location requested.
            bpy.context.view_layer.update()
            empty.matrix_world.translation = location
        else:
            empty.location = location
    else:
        empty.location = location
    empty["ev_attachment"] = True
    return empty


def add_ref_avatar(height: float = 5.0, offset_x: float = 3.0):
    """REF_Avatar: a 5-stud capsule-ish block for scale comparison (REF collection, not exported)."""
    import bmesh

    mesh = bpy.data.meshes.new("REF_Avatar")
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    bmesh.ops.scale(bm, vec=(2.0, 1.0, height), verts=bm.verts)
    bmesh.ops.translate(bm, vec=(0, 0, height / 2), verts=bm.verts)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new("REF_Avatar", mesh)
    obj.location.x = offset_x
    mat = bpy.data.materials.new("REF_Grey")
    mat.diffuse_color = (0.55, 0.58, 0.62, 1.0)
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes.get("Principled BSDF")
    if bsdf:
        bsdf.inputs["Base Color"].default_value = (0.55, 0.58, 0.62, 1.0)
    mesh.materials.append(mat)
    link(obj, REF)
    return obj
