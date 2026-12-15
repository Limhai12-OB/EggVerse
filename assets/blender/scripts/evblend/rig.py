"""Minimal armature + action helpers (RIGGING_ANIMATION_GUIDE.md; runs inside Blender).

Conventions: armature object RIG_<Model> at the origin with identity transform; bone "Root" at the
origin carries no skin weights; rest pose = modelled pose; in-place animation (no root motion);
rotation/translation keys only (no bone scale keys: Roblox bone animation is CFrame-only).
"""

from __future__ import annotations

import math

import bpy
from mathutils import Euler, Vector


def build_armature(name: str, bones, coll) -> bpy.types.Object:
    """bones: [(name, head, tail, parent_name_or_None)] in Blender model space."""
    arm = bpy.data.armatures.new(name)
    obj = bpy.data.objects.new(name, arm)
    coll.objects.link(obj)
    bpy.context.view_layer.objects.active = obj
    bpy.ops.object.mode_set(mode="EDIT")
    for bname, head, tail, parent in bones:
        eb = arm.edit_bones.new(bname)
        eb.head = Vector(head)
        eb.tail = Vector(tail)
        eb.roll = 0.0
        if parent:
            eb.parent = arm.edit_bones[parent]
            eb.use_connect = False
    bpy.ops.object.mode_set(mode="OBJECT")
    for pb in obj.pose.bones:
        pb.rotation_mode = "XYZ"
    arm.display_type = "STICK"
    return obj


def skin(mesh_obj, arm_obj) -> None:
    mesh_obj.parent = arm_obj
    mod = mesh_obj.modifiers.new("Armature", "ARMATURE")
    mod.object = arm_obj


def new_action(arm_obj, action_name: str) -> bpy.types.Action:
    if arm_obj.animation_data is None:
        arm_obj.animation_data_create()
    act = bpy.data.actions.new(action_name)
    act.use_fake_user = True
    arm_obj.animation_data.action = act
    return act


def key(arm_obj, bone: str, frame: int, rot_deg=(0, 0, 0), loc=(0, 0, 0)) -> None:
    pb = arm_obj.pose.bones[bone]
    pb.rotation_euler = Euler(tuple(math.radians(a) for a in rot_deg), "XYZ")
    pb.location = Vector(loc)
    pb.keyframe_insert("rotation_euler", frame=frame, group=bone)
    pb.keyframe_insert("location", frame=frame, group=bone)


def reset_pose(arm_obj) -> None:
    for pb in arm_obj.pose.bones:
        pb.rotation_euler = (0, 0, 0)
        pb.location = (0, 0, 0)
        pb.scale = (1, 1, 1)


def assign(arm_obj, action: bpy.types.Action) -> None:
    """Make `action` the active action, picking its slot (Blender 4.4+ slotted actions)."""
    ad = arm_obj.animation_data or arm_obj.animation_data_create()
    ad.action = action
    if hasattr(ad, "action_slot") and ad.action_slot is None and len(getattr(action, "slots", [])) > 0:
        ad.action_slot = action.slots[0]


def fcurves(action):
    """All F-curves of an action (legacy flat list or slotted layered channelbags)."""
    if hasattr(action, "layers") and len(action.layers) > 0:
        out = []
        for layer in action.layers:
            for strip in layer.strips:
                for bag in getattr(strip, "channelbags", []):
                    out.extend(bag.fcurves)
        return out
    return list(getattr(action, "fcurves", []))


def smoothstep_weight(z: float, z0: float, z1: float) -> float:
    t = min(max((z - z0) / (z1 - z0), 0.0), 1.0)
    return t * t * (3 - 2 * t)
