"""Procedural low-poly geometry for EggVerse assets (runs inside Blender).

Shapes are emitted as closed (watertight) vertex/face lists into a MeshBuilder, tagged with a palette
swatch and optional bone weights, then written to ONE Blender mesh with one material and one UV map
(Roblox: one material and one UV set per mesh). Units are studs; Blender axes (Z up, front = -Y).
"""

from __future__ import annotations

import math

from mathutils import Matrix, Vector

TAU = math.tau


# --- Primitive generators: return (verts, faces) in local space --------------------------------
def lathe(profile, segments: int):
    """Revolve a profile [(radius, z), ...] around Z. Endpoints with radius 0 become single pole
    vertices, so the result is closed when both ends are poles. Faces wind outward."""
    verts, faces, rings = [], [], []
    for r, z in profile:
        if r <= 1e-9:
            rings.append([len(verts)])
            verts.append(Vector((0.0, 0.0, z)))
        else:
            ring = []
            for s in range(segments):
                a = s / segments * TAU
                ring.append(len(verts))
                verts.append(Vector((math.cos(a) * r, math.sin(a) * r, z)))
            rings.append(ring)
    for lower, upper in zip(rings, rings[1:]):
        if len(lower) == 1 and len(upper) == 1:
            continue
        if len(lower) == 1:  # bottom pole fan
            for s in range(segments):
                faces.append((lower[0], upper[(s + 1) % segments], upper[s]))
        elif len(upper) == 1:  # top pole fan
            for s in range(segments):
                faces.append((lower[s], lower[(s + 1) % segments], upper[0]))
        else:
            for s in range(segments):
                n = (s + 1) % segments
                faces.append((lower[s], lower[n], upper[n], upper[s]))
    return verts, faces


def ellipsoid(rx: float, ry: float, rz: float, segments: int = 12, rings: int = 7):
    profile = [(math.sin(i / rings * math.pi), -math.cos(i / rings * math.pi)) for i in range(rings + 1)]
    profile[0] = (0.0, -1.0)
    profile[-1] = (0.0, 1.0)
    verts, faces = lathe(profile, segments)
    for v in verts:
        v.x *= rx
        v.y *= ry
        v.z *= rz
    return verts, faces


def box(sx: float, sy: float, sz: float):
    hx, hy, hz = sx / 2, sy / 2, sz / 2
    verts = [Vector((x, y, z)) for z in (-hz, hz) for y in (-hy, hy) for x in (-hx, hx)]
    faces = [(0, 2, 3, 1), (4, 5, 7, 6), (0, 1, 5, 4), (2, 6, 7, 3), (0, 4, 6, 2), (1, 3, 7, 5)]
    return verts, faces


def cylinder(radius: float, height: float, segments: int = 10):
    """Closed cylinder from z = 0 to z = height (cap centres are poles)."""
    return lathe([(0, 0), (radius, 0), (radius, height), (0, height)], segments)


def cone(radius: float, height: float, segments: int = 10):
    return lathe([(0, 0), (radius, 0), (0, height)], segments)


def tube(points, radii, sides: int = 6):
    """Closed tube along a polyline (Vectors), radius per point, capped with pole vertices."""
    verts, faces, rings = [], [], []
    n = len(points)
    prev_normal = None
    for i, p in enumerate(points):
        tangent = (points[min(i + 1, n - 1)] - points[max(i - 1, 0)]).normalized()
        if prev_normal is None:
            ref = Vector((0, 0, 1)) if abs(tangent.z) < 0.9 else Vector((1, 0, 0))
            normal = tangent.cross(ref).normalized()
        else:  # parallel transport keeps the tube from twisting
            normal = (prev_normal - tangent * prev_normal.dot(tangent)).normalized()
        prev_normal = normal
        binormal = tangent.cross(normal)
        ring = []
        for s in range(sides):
            a = s / sides * TAU
            ring.append(len(verts))
            verts.append(p + (normal * math.cos(a) + binormal * math.sin(a)) * radii[i])
        rings.append(ring)
    for a, b in zip(rings, rings[1:]):
        for s in range(sides):
            t = (s + 1) % sides
            faces.append((a[s], a[t], b[t], b[s]))
    start = len(verts)
    verts.append(points[0] - (points[1] - points[0]).normalized() * radii[0] * 0.5)
    end = len(verts)
    verts.append(points[-1] + (points[-1] - points[-2]).normalized() * radii[-1] * 0.5)
    for s in range(sides):
        t = (s + 1) % sides
        faces.append((rings[0][t], rings[0][s], start))
        faces.append((rings[-1][s], rings[-1][t], end))
    return verts, faces


def leaf(length: float, width: float, thickness: float, curl: float = 0.15, segments: int = 8, rings: int = 5):
    """Leaf blade along +X from the origin: a flattened, slightly cupped ellipsoid."""
    verts, faces = ellipsoid(length / 2, width / 2, thickness / 2, segments, rings)
    # Shift so the blade starts at the origin, taper both ends, then cup and curl it upward.
    out = []
    for v in verts:
        p = Vector((v.x + length / 2, v.y, v.z))
        t = p.x / length
        p.z += curl * length * (t * t) + 0.08 * width * (abs(p.y) / (width / 2)) ** 2
        p.y *= 0.35 + 0.65 * math.sin(math.pi * min(max(t, 0.0), 1.0)) ** 0.6
        out.append(p)
    return out, faces


# --- Builder ----------------------------------------------------------------------------------
class MeshBuilder:
    """Accumulates closed components; each face carries a swatch, each vertex optional weights."""

    def __init__(self, name: str):
        self.name = name
        self.verts: list[Vector] = []
        self.faces: list[tuple] = []
        self.face_swatch: list[str] = []
        self.face_smooth: list[bool] = []
        self.weights: list[dict] = []  # per vertex {bone: weight}
        self.components = 0

    def add(self, shape, swatch: str, matrix: Matrix | None = None, smooth: bool = True, weights=None):
        """Add one closed component. weights: None, a bone name, or f(world_vertex) -> {bone: w}."""
        verts, faces = shape
        m = matrix or Matrix.Identity(4)
        base = len(self.verts)
        for v in verts:
            w = m @ v
            self.verts.append(w)
            if weights is None:
                self.weights.append({})
            elif isinstance(weights, str):
                self.weights.append({weights: 1.0})
            else:
                self.weights.append(weights(w))
        flip = m.to_3x3().determinant() < 0
        for f in faces:
            idx = tuple(base + i for i in f)
            self.faces.append(tuple(reversed(idx)) if flip else idx)
            self.face_swatch.append(swatch)
            self.face_smooth.append(smooth)
        self.components += 1
        return self

    def swatches(self) -> list[str]:
        seen = []
        for s in self.face_swatch:
            if s not in seen:
                seen.append(s)
        return seen


def trs(location=(0, 0, 0), rotation=(0, 0, 0), scale=(1, 1, 1)) -> Matrix:
    """Location, XYZ Euler rotation in degrees, scale -> matrix."""
    from mathutils import Euler

    rot = Euler(tuple(math.radians(a) for a in rotation), "XYZ").to_matrix().to_4x4()
    sc = Matrix.Diagonal((*scale, 1.0))
    return Matrix.Translation(location) @ rot @ sc
