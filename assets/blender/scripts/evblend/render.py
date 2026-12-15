"""Preview renders: orthographic views, turntable and pose sheets (runs inside Blender).

Each view is rendered once with a transparent background; the neutral-background version and the
contact sheets are composited with numpy (no extra renders). "quick" mode uses Workbench at a small
size for cheap iteration on an M4 / 16 GB laptop; the default uses EEVEE at 16 samples.
"""

from __future__ import annotations

import math
import os
import time

import bpy
import numpy as np
from mathutils import Vector

from . import scene as S

NEUTRAL_BG = (0.914, 0.894, 0.847)  # #E9E4D8 (sRGB) — cream-neutral, matches design/ previews
VIEWS = {
    # name: (direction from target to camera in Blender space, up hint)
    "front": (Vector((0, -1, 0)), "Z"),
    "right": (Vector((-1, 0, 0)), "Z"),  # the model's right side (Roblox +X)
    "rear": (Vector((0, 1, 0)), "Z"),
    "threeq": (Vector((-0.62, -0.78, 0.42)), "Z"),
    "top": (Vector((0, 0, 1)), "Y"),
}


def _engine(quick: bool) -> str:
    items = {e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items}
    if quick and "BLENDER_WORKBENCH" in items:
        return "BLENDER_WORKBENCH"
    for name in ("BLENDER_EEVEE", "BLENDER_EEVEE_NEXT", "BLENDER_WORKBENCH"):
        if name in items:
            return name
    return next(iter(items))


def setup(quick: bool = False, size: int = 512) -> dict:
    scene = bpy.context.scene
    engine = _engine(quick)
    scene.render.engine = engine
    scene.render.resolution_x = scene.render.resolution_y = size
    scene.render.resolution_percentage = 100
    scene.render.film_transparent = True
    scene.render.image_settings.file_format = "PNG"
    scene.render.image_settings.color_mode = "RGBA"
    scene.view_settings.view_transform = "Standard"
    scene.view_settings.look = "None"
    if engine.startswith("BLENDER_EEVEE"):
        scene.eevee.taa_render_samples = 8 if quick else 16
    if engine == "BLENDER_WORKBENCH":
        shading = scene.display.shading
        shading.light = "STUDIO"
        shading.color_type = "TEXTURE"
    world = bpy.data.worlds.new("EV_World")
    world.use_nodes = True
    bg = world.node_tree.nodes.get("Background")
    if bg:
        bg.inputs["Color"].default_value = (0.8, 0.8, 0.82, 1)
        bg.inputs["Strength"].default_value = 0.9
    scene.world = world
    for name, energy, rot in (("Key", 3.2, (50, 0, -35)), ("Fill", 1.2, (65, 0, 140)), ("Rim", 1.6, (-60, 0, 10))):
        light = bpy.data.lights.new(name, "SUN")
        light.energy = energy
        obj = bpy.data.objects.new("PV_" + name, light)
        obj.rotation_euler = tuple(math.radians(a) for a in rot)
        S.link(obj, S.PREVIEW)
    cam_data = bpy.data.cameras.new("PV_Camera")
    cam_data.type = "ORTHO"
    cam = bpy.data.objects.new("PV_Camera", cam_data)
    S.link(cam, S.PREVIEW)
    scene.camera = cam
    return {"engine": engine, "size": size, "samples": scene.eevee.taa_render_samples if engine.startswith("BLENDER_EEVEE") else None}


def _bounds(include_ref: bool):
    objs = [o for o in S.export_objects(("MESH",))]
    if include_ref:
        objs += [o for o in S.collection(S.REF).all_objects if o.type == "MESH"]
    depsgraph = bpy.context.evaluated_depsgraph_get()
    pts = []
    for o in objs:
        ev = o.evaluated_get(depsgraph)
        pts += [ev.matrix_world @ Vector(c) for c in ev.bound_box]
    bmin = Vector([min(p[i] for p in pts) for i in range(3)])
    bmax = Vector([max(p[i] for p in pts) for i in range(3)])
    return bmin, bmax


def _aim(cam, direction: Vector, up: str, bmin: Vector, bmax: Vector, margin: float = 1.25):
    centre = (bmin + bmax) / 2
    radius = (bmax - bmin).length / 2
    d = direction.normalized()
    cam.location = centre + d * (radius * 4 + 2)
    up_vec = Vector((0, 0, 1)) if up == "Z" else Vector((0, 1, 0))
    cam.rotation_euler = (-d).to_track_quat("-Z", "Y" if up == "Z" else "Y").to_euler()
    if up == "Y":  # top view: front (-Y) at the bottom of the image
        cam.rotation_euler = (0, 0, 0)
    # Fit the orthographic frame to the projected bounds.
    right = d.cross(up_vec).normalized() if up == "Z" else Vector((1, 0, 0))
    upv = right.cross(d).normalized() if up == "Z" else Vector((0, 1, 0))
    corners = [Vector((x, y, z)) for x in (bmin.x, bmax.x) for y in (bmin.y, bmax.y) for z in (bmin.z, bmax.z)]
    w = max(abs((c - centre).dot(right)) for c in corners) * 2
    h = max(abs((c - centre).dot(upv)) for c in corners) * 2
    cam.data.ortho_scale = max(w, h) * margin
    cam.data.clip_start = 0.01
    cam.data.clip_end = radius * 10 + 10


def _render_to(path: str) -> None:
    bpy.context.scene.render.filepath = path
    bpy.ops.render.render(write_still=True)


def _load(path: str) -> np.ndarray:
    img = bpy.data.images.load(path, check_existing=False)
    w, h = img.size
    arr = np.empty(w * h * 4, dtype=np.float32)
    img.pixels.foreach_get(arr)
    bpy.data.images.remove(img)
    return arr.reshape(h, w, 4)


def _save(arr: np.ndarray, path: str) -> None:
    h, w, _ = arr.shape
    img = bpy.data.images.new(os.path.basename(path), w, h, alpha=True)
    img.pixels.foreach_set(np.ascontiguousarray(arr, dtype=np.float32).ravel())
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()
    bpy.data.images.remove(img)


def _over(arr: np.ndarray, bg=NEUTRAL_BG) -> np.ndarray:
    out = arr.copy()
    a = arr[..., 3:4]
    out[..., :3] = arr[..., :3] * a + np.array(bg, dtype=np.float32) * (1 - a)
    out[..., 3] = 1
    return out


def _sheet(tiles: list, cols: int) -> np.ndarray:
    h, w, _ = tiles[0].shape
    rows = math.ceil(len(tiles) / cols)
    sheet = np.ones((rows * h, cols * w, 4), dtype=np.float32)
    sheet[..., :3] = NEUTRAL_BG
    for i, t in enumerate(tiles):
        r, c = divmod(i, cols)
        y = (rows - 1 - r) * h  # numpy rows start at the image bottom in Blender
        sheet[y : y + h, c * w : (c + 1) * w] = t
    return sheet


def views(out_dir: str, model: str, names=None, include_ref: bool = False) -> list:
    """Render the standard views; returns written files. Also writes <model>_sheet.png (neutral)."""
    os.makedirs(out_dir, exist_ok=True)
    cam = bpy.context.scene.camera
    bmin, bmax = _bounds(include_ref)
    written, tiles = [], []
    for name in names or list(VIEWS):
        direction, up = VIEWS[name]
        _aim(cam, direction, up, bmin, bmax)
        path = os.path.join(out_dir, f"{model}_{name}.png")
        _render_to(path)
        tiles.append(_over(_load(path)))
        written.append(path)
    sheet = os.path.join(out_dir, f"{model}_sheet.png")
    _save(_sheet(tiles, len(tiles)), sheet)
    written.append(sheet)
    return written


def scale_view(out_dir: str, model: str) -> str:
    """Front view including REF_Avatar (5 studs) for scale review."""
    cam = bpy.context.scene.camera
    bmin, bmax = _bounds(True)
    _aim(cam, Vector((-0.25, -1, 0.12)), "Z", bmin, bmax, margin=1.15)
    path = os.path.join(out_dir, f"{model}_scale.png")
    _render_to(path)
    _save(_over(_load(path)), path)
    return path


def turntable(out_dir: str, model: str, frames: int = 8, size: int = 256) -> str:
    scene = bpy.context.scene
    keep = scene.render.resolution_x
    scene.render.resolution_x = scene.render.resolution_y = size
    cam = scene.camera
    bmin, bmax = _bounds(False)
    tiles = []
    tmp = os.path.join(out_dir, "_turntable_tmp.png")
    for i in range(frames):
        a = i / frames * math.tau
        d = Vector((-math.sin(a), -math.cos(a), 0.35))
        _aim(cam, d, "Z", bmin, bmax, margin=1.3)
        _render_to(tmp)
        tiles.append(_over(_load(tmp)))
    os.remove(tmp)
    path = os.path.join(out_dir, f"{model}_turntable.png")
    _save(_sheet(tiles, 4), path)
    scene.render.resolution_x = scene.render.resolution_y = keep
    return path


def pose_sheet(out_dir: str, model: str, arm, actions: dict, samples: int = 4, size: int = 256) -> str:
    """Rows = actions, columns = evenly spaced frames, three-quarter view (deformation review)."""
    from . import rig

    scene = bpy.context.scene
    keep = scene.render.resolution_x
    scene.render.resolution_x = scene.render.resolution_y = size
    cam = scene.camera
    tiles = []
    tmp = os.path.join(out_dir, "_pose_tmp.png")
    bmin, bmax = _bounds(False)
    bmin = bmin - Vector((0.4, 0.4, 0.0))
    bmax = bmax + Vector((0.4, 0.4, 0.5))
    for clip, act in actions.items():
        rig.assign(arm, act)
        start, end = (int(round(x)) for x in act.frame_range)
        for k in range(samples):
            scene.frame_set(start + round(k * (end - start) / samples))
            _aim(cam, Vector((-0.62, -0.78, 0.3)), "Z", bmin, bmax, margin=1.1)
            _render_to(tmp)
            tiles.append(_over(_load(tmp)))
    os.remove(tmp)
    path = os.path.join(out_dir, f"{model}_poses.png")
    _save(_sheet(tiles, samples), path)
    scene.render.resolution_x = scene.render.resolution_y = keep
    return path


class Timer:
    def __init__(self):
        self.t = time.perf_counter()

    def lap(self) -> float:
        now = time.perf_counter()
        dt, self.t = now - self.t, now
        return round(dt, 3)
