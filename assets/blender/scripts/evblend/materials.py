"""Palette-atlas materials and mesh object creation (runs inside Blender).

One asset = one small albedo atlas (power of two, flat colour cells) + one material shared by the
asset's meshes. Faces are UV-mapped into the centre of their swatch cell, so the texture can be tiny
(128² holds 16 swatches) and still survive Roblox mip-mapping without colour bleeding.
"""

from __future__ import annotations

import json
import math
import os

import bmesh
import bpy
import numpy as np

CELL = 32  # pixels per swatch cell
UV_INSET = 0.3  # fraction of a cell used by a face's UVs (kept away from cell borders)


def load_library(root: str) -> dict:
    with open(os.path.join(root, "assets", "blender", "materials", "library.json"), encoding="utf-8") as fh:
        return json.load(fh)


def hex_to_rgb(hex_str: str) -> tuple:
    h = hex_str.lstrip("#")
    return tuple(int(h[i : i + 2], 16) / 255 for i in (0, 2, 4))


class Atlas:
    def __init__(self, library: dict, swatches: list[str]):
        missing = [s for s in swatches if s not in library["swatches"]]
        if missing:
            raise KeyError(f"unknown swatches (add them to materials/library.json): {', '.join(missing)}")
        self.library = library
        self.swatches = list(swatches)
        grid = 1
        while grid * grid < len(self.swatches):
            grid *= 2
        self.grid = max(grid, 2)
        self.size = self.grid * CELL

    def cell(self, swatch: str) -> tuple[int, int]:
        i = self.swatches.index(swatch)
        return i % self.grid, i // self.grid

    def uv(self, swatch: str, corner: int, corners: int) -> tuple[float, float]:
        cx, cy = self.cell(swatch)
        a = corner / corners * math.tau + math.pi / 4
        r = UV_INSET / 2
        u = (cx + 0.5 + math.cos(a) * r) / self.grid
        v = (cy + 0.5 + math.sin(a) * r) / self.grid
        return u, v

    def pixels(self) -> np.ndarray:
        img = np.ones((self.size, self.size, 4), dtype=np.float32)
        img[..., :3] = 0.5
        for s in self.swatches:
            cx, cy = self.cell(s)
            r, g, b = hex_to_rgb(self.library["swatches"][s]["hex"])
            img[cy * CELL : (cy + 1) * CELL, cx * CELL : (cx + 1) * CELL, :3] = (r, g, b)
        return img

    def family_values(self) -> dict:
        """Average SurfaceAppearance intent across the swatches used (one material per asset)."""
        fams = [self.library["families"][self.library["swatches"][s]["family"]] for s in self.swatches]
        return {
            "roughness": round(sum(f.get("roughness", 0.7) for f in fams) / len(fams), 3),
            "metalness": round(sum(f.get("metalness", 0.0) for f in fams) / len(fams), 3),
        }


def make_material(name: str, image_name: str, atlas: Atlas) -> bpy.types.Material:
    """Principled material with the atlas as base colour (sRGB, closest filtering for previews)."""
    img = bpy.data.images.new(image_name, atlas.size, atlas.size, alpha=False)
    img.colorspace_settings.name = "sRGB"
    img.pixels.foreach_set(atlas.pixels().ravel())
    mat = bpy.data.materials.new(name)
    mat.use_nodes = True
    nodes = mat.node_tree.nodes
    bsdf = nodes.get("Principled BSDF")
    tex = nodes.new("ShaderNodeTexImage")
    tex.image = img
    tex.interpolation = "Closest"
    mat.node_tree.links.new(tex.outputs["Color"], bsdf.inputs["Base Color"])
    vals = atlas.family_values()
    bsdf.inputs["Roughness"].default_value = vals["roughness"]
    bsdf.inputs["Metallic"].default_value = vals["metalness"]
    mat["ev_swatches"] = ",".join(atlas.swatches)
    return mat


def save_image(img: bpy.types.Image, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.filepath_raw = path
    img.file_format = "PNG"
    img.save()


def build_object(builder, atlas: Atlas, material: bpy.types.Material, coll) -> bpy.types.Object:
    """Write a MeshBuilder to a Blender mesh object with UVs, material, smoothing and weights."""
    mesh = bpy.data.meshes.new(builder.name)
    mesh.from_pydata([tuple(v) for v in builder.verts], [], builder.faces)
    mesh.validate(clean_customdata=False)
    bm = bmesh.new()  # make every closed component's normals point outward
    bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.to_mesh(mesh)
    bm.free()
    uv_layer = mesh.uv_layers.new(name="UVMap")
    for poly in mesh.polygons:
        swatch = builder.face_swatch[poly.index]
        n = poly.loop_total
        for k, li in enumerate(range(poly.loop_start, poly.loop_start + n)):
            uv_layer.data[li].uv = atlas.uv(swatch, k, n)
        poly.use_smooth = builder.face_smooth[poly.index]
    mesh.materials.append(material)
    obj = bpy.data.objects.new(builder.name, mesh)
    coll.objects.link(obj)
    bones = sorted({b for w in builder.weights for b in w})
    for b in bones:
        obj.vertex_groups.new(name=b)
    for vi, w in enumerate(builder.weights):
        for b, val in w.items():
            if val > 0:
                obj.vertex_groups[b].add([vi], val, "REPLACE")
    obj["ev_components"] = builder.components
    return obj
