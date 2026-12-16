"""Asset manifest loading and validation (stdlib only; runs in CI and inside Blender).

A manifest is assets/blender/manifests/<ASSET-ID>.asset.json. Hand-authored fields describe the
asset; the "build" block is written by `evtool.py build` from measured statistics.
Findings are dicts: {"level": "error"|"warning", "code": str, "asset": str, "message": str}.
"""

from __future__ import annotations

import json
import os
import re

from . import conventions as C

MANIFEST_DIR = os.path.join("assets", "blender", "manifests")
MANIFEST_SUFFIX = ".asset.json"
ROBLOX_ASSET_ID_RE = re.compile(r"^\d{5,20}$")
SEMVER_RE = re.compile(r"^\d+\.\d+\.\d+$")


def repo_root(start: str | None = None) -> str:
    """Repository root: $EGGVERSE_ROOT, else the nearest parent containing default.project.json."""
    env = os.environ.get("EGGVERSE_ROOT")
    if env:
        return os.path.abspath(env)
    path = os.path.abspath(start or os.getcwd())
    while True:
        if os.path.exists(os.path.join(path, "default.project.json")) and os.path.isdir(os.path.join(path, "assets")):
            return path
        parent = os.path.dirname(path)
        if parent == path:
            raise FileNotFoundError("EggVerse repository root not found (no default.project.json above the current directory); set EGGVERSE_ROOT")
        path = parent


def finding(level: str, code: str, asset: str, message: str) -> dict:
    return {"level": level, "code": code, "asset": asset, "message": message}


def load_manifests(root: str) -> list[tuple[str, dict]]:
    folder = os.path.join(root, MANIFEST_DIR)
    out = []
    for name in sorted(os.listdir(folder)):
        if name.endswith(MANIFEST_SUFFIX):
            path = os.path.join(folder, name)
            with open(path, encoding="utf-8") as fh:
                out.append((path, json.load(fh)))
    return out


def load_manifest(root: str, asset_id: str) -> dict:
    path = os.path.join(root, MANIFEST_DIR, asset_id + MANIFEST_SUFFIX)
    if not os.path.exists(path):
        raise FileNotFoundError(f"no manifest for {asset_id} at {os.path.relpath(path, root)}")
    with open(path, encoding="utf-8") as fh:
        return json.load(fh)


def save_manifest(root: str, data: dict) -> str:
    path = os.path.join(root, MANIFEST_DIR, data["id"] + MANIFEST_SUFFIX)
    with open(path, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=2, ensure_ascii=False)
        fh.write("\n")
    return path


# --- Schema -----------------------------------------------------------------------------------
REQUIRED = {
    "schemaVersion": int,
    "id": str,
    "displayName": str,
    "modelName": str,
    "category": str,
    "version": str,
    "source": dict,
    "concept": list,
    "exports": list,
    "dimensions": dict,
    "pivot": str,
    "collision": dict,
    "materials": list,
    "textures": list,
    "attachments": list,
    "roblox": dict,
    "status": dict,
    "license": dict,
}


def _type_name(t) -> str:
    return t.__name__


def validate_manifest(data: dict, root: str | None = None, check_files: bool = True) -> list[dict]:
    """Schema + file checks for one manifest. Never raises on bad data; returns findings."""
    aid = data.get("id", "?") if isinstance(data, dict) else "?"
    out: list[dict] = []
    if not isinstance(data, dict):
        return [finding("error", "schema.type", aid, "manifest must be a JSON object")]

    for key, typ in REQUIRED.items():
        if key not in data:
            out.append(finding("error", "schema.missing", aid, f"missing required field '{key}'"))
        elif not isinstance(data[key], typ) or (typ is int and isinstance(data[key], bool)):
            out.append(finding("error", "schema.type", aid, f"'{key}' must be {_type_name(typ)}"))
    if out:
        return out  # structural problems: further checks would only cascade

    if data["schemaVersion"] != C.SCHEMA_VERSION:
        out.append(finding("error", "schema.version", aid, f"schemaVersion {data['schemaVersion']} != {C.SCHEMA_VERSION}"))
    if not C.ASSET_ID_RE.match(data["id"]):
        out.append(finding("error", "id.format", aid, "id must match the catalog pattern (e.g. CRT-001_S1, EGG-MEADOW, DEV-CAL-001)"))
    if not C.MODEL_NAME_RE.match(data["modelName"]):
        out.append(finding("error", "name.model", aid, "modelName must be PascalCase without spaces"))
    if data["category"] not in C.CATEGORIES:
        out.append(finding("error", "schema.category", aid, f"category must be one of {', '.join(C.CATEGORIES)}"))
    if not SEMVER_RE.match(data["version"]):
        out.append(finding("error", "schema.version", aid, "version must be MAJOR.MINOR.PATCH"))
    if data["pivot"] not in C.PIVOTS:
        out.append(finding("error", "schema.pivot", aid, f"pivot must be one of {C.PIVOTS}"))

    # source
    src = data["source"]
    for key in ("blend", "generator"):
        if not isinstance(src.get(key), str):
            out.append(finding("error", "schema.source", aid, f"source.{key} must be a repo-relative path"))

    # dimensions
    dims = data["dimensions"]
    height = dims.get("targetHeightStuds")
    if not isinstance(height, (int, float)) or height <= 0:
        out.append(finding("error", "schema.dimensions", aid, "dimensions.targetHeightStuds must be a positive number"))
    tol = dims.get("tolerance", C.DIMENSION_TOLERANCE)
    if not isinstance(tol, (int, float)) or not 0 < tol < 0.5:
        out.append(finding("error", "schema.dimensions", aid, "dimensions.tolerance must be between 0 and 0.5"))

    # collision
    if data["collision"].get("mode") not in C.COLLISION_MODES:
        out.append(finding("error", "schema.collision", aid, f"collision.mode must be one of {C.COLLISION_MODES}"))

    # exports
    if not data["exports"]:
        out.append(finding("error", "export.none", aid, "at least one export is required"))
    seen_paths = set()
    for i, exp in enumerate(data["exports"]):
        where = f"exports[{i}]"
        if not isinstance(exp, dict):
            out.append(finding("error", "schema.export", aid, f"{where} must be an object"))
            continue
        if exp.get("format") not in C.EXPORT_FORMATS:
            out.append(finding("error", "schema.export", aid, f"{where}.format must be one of {C.EXPORT_FORMATS}"))
        if exp.get("contents") not in C.EXPORT_CONTENTS:
            out.append(finding("error", "schema.export", aid, f"{where}.contents must be one of {C.EXPORT_CONTENTS}"))
        path = exp.get("path")
        if not isinstance(path, str):
            out.append(finding("error", "schema.export", aid, f"{where}.path must be a string"))
        elif path in seen_paths:
            out.append(finding("error", "export.duplicate", aid, f"{where}.path repeats {path}"))
        else:
            seen_paths.add(path)
        if exp.get("contents") == "animation" and exp.get("clip") not in C.ANIMATION_SLOTS:
            out.append(finding("error", "anim.clip", aid, f"{where}.clip must be one of {C.ANIMATION_SLOTS}"))

    # rig & animations
    rig = data.get("rig")
    if rig is not None:
        if not isinstance(rig, dict) or not isinstance(rig.get("bones"), list):
            out.append(finding("error", "schema.rig", aid, "rig must be null or an object with a bones list"))
        else:
            bones = rig["bones"]
            if C.ROOT_BONE not in bones:
                out.append(finding("error", "rig.root", aid, f"rig must contain a '{C.ROOT_BONE}' bone"))
            for b in bones:
                if not isinstance(b, str) or not C.BONE_NAME_RE.match(b):
                    out.append(finding("error", "rig.bone_name", aid, f"bone name '{b}' breaks the naming convention"))
            if len(set(bones)) != len(bones):
                out.append(finding("error", "rig.duplicate", aid, "bone names must be unique"))
    anims = data.get("animations", [])
    if not isinstance(anims, list):
        out.append(finding("error", "schema.animations", aid, "animations must be a list"))
        anims = []
    for a in anims:
        if not isinstance(a, dict) or a.get("clip") not in C.ANIMATION_SLOTS:
            out.append(finding("error", "anim.clip", aid, f"animation clip must be one of {C.ANIMATION_SLOTS}"))
            continue
        if rig is None:
            out.append(finding("error", "anim.no_rig", aid, f"animation {a['clip']} requires a rig"))
        if not isinstance(a.get("frames"), int) or a["frames"] < 2:
            out.append(finding("error", "anim.frames", aid, f"animation {a['clip']} needs frames >= 2"))
        if a.get("fps") not in (24, 30, 60):
            out.append(finding("error", "anim.fps", aid, f"animation {a['clip']} fps must be 24, 30 or 60"))
        if not any(e.get("contents") == "animation" and e.get("clip") == a["clip"] for e in data["exports"] if isinstance(e, dict)):
            out.append(finding("error", "anim.export", aid, f"animation {a['clip']} has no animation export (Roblox imports one track per FBX)"))

    # attachments
    names = set()
    for att in data["attachments"]:
        if not isinstance(att, dict) or att.get("name") not in C.ATTACHMENTS:
            out.append(finding("error", "attach.name", aid, f"attachment names must be one of {C.ATTACHMENTS}"))
            continue
        pos = att.get("position")
        if not (isinstance(pos, list) and len(pos) == 3 and all(isinstance(v, (int, float)) for v in pos)):
            out.append(finding("error", "attach.position", aid, f"{att['name']}.position must be [x, y, z] studs"))
        if att["name"] in names:
            out.append(finding("error", "attach.duplicate", aid, f"attachment {att['name']} repeats"))
        names.add(att["name"])
    if data["category"].startswith("creature"):
        for required in ("RootAttachment", "OverheadAttachment", "MouthAttachment"):
            if required not in names:
                out.append(finding("error", "attach.missing", aid, f"creatures need {required} (AssetManifest Aura/Overhead/Mouth)"))

    # textures
    for t in data["textures"]:
        size = t.get("size") if isinstance(t, dict) else None
        if not (isinstance(size, list) and len(size) == 2 and all(isinstance(v, int) for v in size)):
            out.append(finding("error", "texture.schema", aid, "texture.size must be [width, height]"))
            continue
        w, h = size
        if w > C.ROBLOX_MAX_TEXTURE or h > C.ROBLOX_MAX_TEXTURE:
            out.append(finding("error", "texture.size", aid, f"{t.get('path')} {w}x{h} exceeds {C.ROBLOX_MAX_TEXTURE}"))
        if (w & (w - 1)) or (h & (h - 1)):
            out.append(finding("warning", "texture.pot", aid, f"{t.get('path')} {w}x{h} is not a power of two"))
        budget = C.CATEGORY_BUDGETS.get(data["category"])
        if budget and max(w, h) > budget[1]:
            out.append(finding("error", "texture.budget", aid, f"{t.get('path')} {w}x{h} exceeds the {data['category']} budget {budget[1]}"))
    # A per-asset budget above the category default is an owner decision, never a silent edit (D-069).
    bud = data.get("budget")
    cat_budget = C.CATEGORY_BUDGETS.get(data["category"])
    if bud is not None:
        if not isinstance(bud, dict):
            out.append(finding("error", "budget.schema", aid, "budget must be an object"))
        elif cat_budget and isinstance(bud.get("maxTriangles"), int) and bud["maxTriangles"] > cat_budget[0]:
            if not (bud.get("decision") and bud.get("approvedBy") and bud.get("approvedOn")):
                out.append(finding("error", "budget.exception", aid, f"budget.maxTriangles {bud['maxTriangles']} exceeds the {data['category']} default {cat_budget[0]}: record budget.decision, approvedBy and approvedOn"))
    meshes = data.get("meshes", [])
    if not isinstance(meshes, list) or not meshes or not all(isinstance(m, dict) and isinstance(m.get("name"), str) for m in meshes):
        out.append(finding("error", "schema.meshes", aid, "meshes must list at least one {name, maxTriangles?}"))
    else:
        for m in meshes:
            if not m["name"].startswith("SM_" + data["modelName"]):
                out.append(finding("error", "name.mesh", aid, f"mesh {m['name']} must be named SM_{data['modelName']}[_Part]"))

    # Roblox references: local files vs uploaded ids are distinct; ids are never invented.
    rb = data["roblox"]
    for key in ("modelAssetId",):
        val = rb.get(key)
        if val is not None and (not isinstance(val, str) or not ROBLOX_ASSET_ID_RE.match(val)):
            out.append(finding("error", "roblox.id", aid, f"roblox.{key} must be null or a numeric string"))
    for clip, val in (rb.get("animationAssetIds") or {}).items():
        if not isinstance(val, str) or not ROBLOX_ASSET_ID_RE.match(val):
            out.append(finding("error", "roblox.id", aid, f"roblox.animationAssetIds.{clip} must be a numeric string"))
        declared = {a.get("clip") for a in data.get("animations", []) if isinstance(a, dict)}
        if clip not in declared:
            out.append(finding("error", "roblox.anim_clip", aid, f"roblox.animationAssetIds.{clip} has no matching declared animation clip"))
    for group in ("meshAssetIds", "textureAssetIds"):
        for part, val in (rb.get(group) or {}).items():
            if not isinstance(val, str) or not ROBLOX_ASSET_ID_RE.match(val):
                out.append(finding("error", "roblox.id", aid, f"roblox.{group}.{part} must be a numeric string"))
    has_ids = (
        rb.get("modelAssetId")
        or rb.get("animationAssetIds")
        or rb.get("meshAssetIds")
        or rb.get("textureAssetIds")
    )
    if has_ids and not (rb.get("uploadedBy") and rb.get("uploadedOn")):
        out.append(finding("error", "roblox.provenance", aid, "uploaded asset ids need roblox.uploadedBy and roblox.uploadedOn"))

    # status & license
    st = data["status"]
    if st.get("production") not in C.PRODUCTION_STATUSES:
        out.append(finding("error", "status.production", aid, f"status.production must be one of {C.PRODUCTION_STATUSES}"))
    if st.get("validation") not in C.VALIDATION_STATUSES:
        out.append(finding("error", "status.validation", aid, f"status.validation must be one of {C.VALIDATION_STATUSES}"))
    if st.get("production") == "approved" and not st.get("approvedBy"):
        out.append(finding("error", "status.approval", aid, "approved assets need status.approvedBy (the project owner)"))
    lic = data["license"]
    if lic.get("type") not in C.LICENSE_TYPES:
        out.append(finding("error", "license.type", aid, f"license.type must be one of {C.LICENSE_TYPES}"))
    if lic.get("type") != "original" and not lic.get("thirdParty"):
        out.append(finding("error", "license.thirdParty", aid, "non-original assets must list thirdParty sources"))

    if check_files and root:
        out.extend(check_files_exist(data, root))
    return out


def check_files_exist(data: dict, root: str) -> list[dict]:
    aid = data["id"]
    out = []
    paths = [("source.generator", data["source"]["generator"], "error"), ("source.blend", data["source"]["blend"], "error")]
    paths += [(f"exports.{e.get('format')}", e.get("path"), "error") for e in data["exports"] if isinstance(e, dict)]
    paths += [("textures", t.get("path"), "error") for t in data["textures"] if isinstance(t, dict)]
    paths += [("concept", c, "warning") for c in data["concept"]]
    for label, rel, level in paths:
        if not isinstance(rel, str) or os.path.isabs(rel) or ".." in rel.split("/"):
            out.append(finding("error", "file.path", aid, f"{label} must be a repo-relative path without '..'"))
        elif not os.path.exists(os.path.join(root, rel)):
            out.append(finding(level, "file.missing", aid, f"{label} not found: {rel}"))
    return out


def validate_collection(manifests: list[tuple[str, dict]], root: str | None, check_files: bool = True) -> list[dict]:
    """Per-manifest checks plus cross-asset uniqueness (ids, model names, file names)."""
    out: list[dict] = []
    ids: dict[str, str] = {}
    models: dict[str, str] = {}
    for path, data in manifests:
        out.extend(validate_manifest(data, root, check_files))
        aid = data.get("id") if isinstance(data, dict) else None
        if not isinstance(aid, str):
            continue
        expected = os.path.basename(path)[: -len(MANIFEST_SUFFIX)]
        if expected != aid:
            out.append(finding("error", "id.filename", aid, f"file name {os.path.basename(path)} must be {aid}{MANIFEST_SUFFIX}"))
        if aid in ids:
            out.append(finding("error", "id.duplicate", aid, f"asset id also used by {ids[aid]}"))
        ids[aid] = path
        model = data.get("modelName")
        if isinstance(model, str):
            if model in models:
                out.append(finding("error", "name.duplicate", aid, f"modelName {model} also used by {models[model]}"))
            models[model] = aid
    return out


# --- Measured statistics vs budgets (stats come from the Blender inspector) --------------------
def check_stats(data: dict, stats: dict) -> list[dict]:
    """Compare measured mesh/rig statistics with the manifest and budgets. Pure function."""
    aid = data["id"]
    out = []
    cat = data["category"]
    max_tris, max_tex, max_mats, max_bones = C.CATEGORY_BUDGETS[cat]
    budget = data.get("budget", {})
    max_tris = budget.get("maxTriangles", max_tris)
    tris = stats.get("triangles", 0)
    if tris > C.ROBLOX_MAX_TRIANGLES_PER_MESH:
        out.append(finding("error", "geo.platform_tris", aid, f"{tris} triangles exceed the Roblox limit {C.ROBLOX_MAX_TRIANGLES_PER_MESH}"))
    if tris > max_tris:
        out.append(finding("error", "geo.budget_tris", aid, f"{tris} triangles exceed the {cat} budget {max_tris}"))
    if stats.get("materialSlots", 0) > max_mats:
        out.append(finding("error", "material.slots", aid, f"a mesh has {stats['materialSlots']} material slots (Roblox: one material per mesh)"))
    if stats.get("materialSlotsMin", stats.get("materialSlots", 0)) == 0:
        out.append(finding("error", "material.none", aid, "a mesh has no material"))
    per_mesh = {m["name"]: m for m in stats.get("meshes", [])}
    for m in data.get("meshes", []):
        got = per_mesh.get(m["name"])
        if got is None:
            out.append(finding("error", "mesh.missing", aid, f"mesh {m['name']} not found in the EXPORT collection"))
        elif "maxTriangles" in m and got["triangles"] > m["maxTriangles"]:
            out.append(finding("error", "geo.mesh_tris", aid, f"{m['name']} has {got['triangles']} triangles (max {m['maxTriangles']})"))
    for name in per_mesh:
        if name not in {m["name"] for m in data.get("meshes", [])}:
            out.append(finding("error", "mesh.unexpected", aid, f"mesh {name} is exported but not listed in the manifest"))
    expected = data["dimensions"].get("expectedRobloxSize")
    got_size = stats.get("dimensionsRoblox")
    if expected and got_size and max(abs(a - b) for a, b in zip(expected, got_size)) > 0.01:
        out.append(finding("error", "dim.size", aid, f"Roblox-space size {got_size} != expected {expected}"))
    for key, code, msg in (
        ("looseVertices", "geo.loose_verts", "loose vertices"),
        ("looseEdges", "geo.loose_edges", "loose edges (no face)"),
        ("degenerateFaces", "geo.degenerate", "degenerate (zero-area) faces"),
        ("duplicateVertices", "geo.duplicates", "duplicate vertices"),
        ("nonManifoldEdges", "geo.non_manifold", "non-manifold edges (holes or fins; Roblox wants watertight meshes)"),
        ("ngons", "geo.ngons", "faces with more than 4 sides"),
        ("inconsistentNormals", "geo.normals", "faces with normals pointing into their component"),
    ):
        n = stats.get(key, 0)
        if n:
            out.append(finding("error", code, aid, f"{n} {msg}"))
    expected_parts = data.get("expectedComponents")
    if expected_parts is not None and stats.get("components") != expected_parts:
        out.append(finding("error", "geo.components", aid, f"{stats.get('components')} mesh islands, expected {expected_parts} (unexpected loose geometry)"))
    if not stats.get("hasUV"):
        out.append(finding("error", "uv.missing", aid, "no UV map"))
    elif stats.get("uvOutOfRange", 0):
        out.append(finding("error", "uv.range", aid, f"{stats['uvOutOfRange']} UVs outside 0..1"))
    if stats.get("uvLayers", 1) > 1:
        out.append(finding("error", "uv.layers", aid, "Roblox supports a single UV set"))
    if not stats.get("transformsApplied", False):
        out.append(finding("error", "xform.unapplied", aid, "object transforms are not applied (location/rotation 0, scale 1)"))

    # dimensions and pivot (Blender space; z up, base at z = 0 for base-centre pivots)
    dims = stats.get("dimensions")
    if dims:
        target = data["dimensions"]["targetHeightStuds"]
        tol = data["dimensions"].get("tolerance", C.DIMENSION_TOLERANCE)
        height = dims[2]
        measured = "overall"
        hm = data["dimensions"].get("heightMesh")
        if hm:
            m = next((x for x in stats.get("meshes", []) if x["name"] == hm), None)
            if m is None:
                out.append(finding("error", "dim.height_mesh", aid, f"dimensions.heightMesh {hm} not found"))
            else:
                height = m["boundsMax"][2] - m["boundsMin"][2]
                measured = hm
        if abs(height - target) > target * tol:
            out.append(finding("error", "dim.height", aid, f"{measured} height {height:.3f} studs, target {target} ±{tol * 100:.0f}%"))
        bmin, bmax = stats["boundsMin"], stats["boundsMax"]
        if data["pivot"] == "base-centre":
            if abs(bmin[2]) > C.PIVOT_TOLERANCE:
                out.append(finding("error", "pivot.ground", aid, f"lowest point z = {bmin[2]:.3f}; base-centre pivots sit on z = 0"))
            for axis, label in ((0, "x"), (1, "y")):
                centre = (bmin[axis] + bmax[axis]) / 2
                limit = max(C.PIVOT_TOLERANCE, 0.15 * (bmax[axis] - bmin[axis]))
                if abs(centre) > limit:
                    out.append(finding("warning", "pivot.centre", aid, f"bounds centre {label} = {centre:.3f}; expected near 0"))

    # rig
    rig = data.get("rig")
    if rig:
        bones = stats.get("bones", [])
        missing = [b for b in rig["bones"] if b not in bones]
        extra = [b for b in bones if b not in rig["bones"]]
        if missing:
            out.append(finding("error", "rig.missing_bones", aid, f"bones missing in the armature: {', '.join(missing)}"))
        if extra:
            out.append(finding("warning", "rig.extra_bones", aid, f"bones not listed in the manifest: {', '.join(extra)}"))
        if len(bones) > max_bones:
            out.append(finding("error", "rig.bone_budget", aid, f"{len(bones)} bones (max {max_bones})"))
        if stats.get("maxInfluences", 0) > C.ROBLOX_MAX_BONE_INFLUENCES:
            out.append(finding("error", "rig.influences", aid, f"a vertex has {stats['maxInfluences']} influences (max {C.ROBLOX_MAX_BONE_INFLUENCES})"))
        if stats.get("rootInfluencedVertices", 0):
            out.append(finding("error", "rig.root_influence", aid, f"{stats['rootInfluencedVertices']} vertices weighted to {C.ROOT_BONE} (Roblox: no root influences)"))
        if stats.get("unweightedVertices", 0):
            out.append(finding("error", "rig.unweighted", aid, f"{stats['unweightedVertices']} vertices have no bone weight"))
        if not stats.get("armatureTransformApplied", False):
            out.append(finding("error", "rig.transform", aid, "armature object transform must be identity"))
        actions = stats.get("actions", {})
        for a in data.get("animations", []):
            got = actions.get(a["clip"])
            if got is None:
                out.append(finding("error", "anim.missing", aid, f"action for clip {a['clip']} not found"))
            elif got.get("frames") != a["frames"]:
                out.append(finding("error", "anim.length", aid, f"{a['clip']} has {got.get('frames')} frames, manifest says {a['frames']}"))
            elif a.get("loop") and not got.get("loopsCleanly"):
                out.append(finding("warning", "anim.loop", aid, f"{a['clip']} first and last poses differ"))
    elif stats.get("bones"):
        out.append(finding("error", "rig.unexpected", aid, "armature found but the manifest has no rig"))

    # attachments present in the scene and matching the manifest
    scene_atts = stats.get("attachments", {})
    for att in data["attachments"]:
        pos = scene_atts.get(att["name"])
        if pos is None:
            out.append(finding("error", "attach.scene", aid, f"attachment marker {att['name']} not in the .blend"))
        elif max(abs(p - q) for p, q in zip(pos, att["position"])) > 0.01:
            out.append(finding("error", "attach.mismatch", aid, f"{att['name']} at {pos} in the .blend, {att['position']} in the manifest"))

    for tex in stats.get("textures", []):
        if max(tex["size"]) > max_tex:
            out.append(finding("error", "texture.budget", aid, f"{tex['name']} {tex['size']} exceeds {max_tex}"))
    return out


def summarize(findings: list[dict]) -> dict:
    errors = sum(1 for f in findings if f["level"] == "error")
    warnings = sum(1 for f in findings if f["level"] == "warning")
    return {"errors": errors, "warnings": warnings, "status": "fail" if errors else ("warn" if warnings else "pass")}
