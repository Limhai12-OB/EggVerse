"""Build-consistency checks, static file checks and validation reports (stdlib only)."""

from __future__ import annotations

import hashlib
import json
import os
import struct

from . import manifest as MF
from .manifest import finding

MAX_EXPORT_BYTES = 5 * 1024 * 1024
REPORT_DIR = os.path.join("assets", "blender", "reports")


def print_findings(findings: list[dict]) -> None:
    for f in findings:
        tag = "ERROR" if f["level"] == "error" else "warn "
        print(f"  {tag} {f['asset']:12} {f['code']:22} {f['message']}")


def _close(a, b, rel_tol=0.01, abs_tol=0.002) -> bool:
    return all(abs(x - y) <= max(abs_tol, rel_tol * max(abs(x), abs(y))) for x, y in zip(a, b))


def check_build(data: dict, build: dict) -> list[dict]:
    """Checks on a Blender build report: round-trip re-imports, deformation, export sizes."""
    aid = data["id"]
    out = []
    stats = build["stats"]
    dims = stats["dimensions"]
    for r in build.get("reimport", []):
        if "dimensions" not in r:
            out.append(finding("error", "export.reimport", aid, f"{r['file']}: no geometry after re-import"))
            continue
        if not _close(r["dimensions"], dims):
            out.append(finding("error", "export.scale", aid, f"{r['file']}: re-imported size {r['dimensions']} != source {dims} (unit/axis settings)"))
        if r["triangles"] != stats["triangles"]:
            out.append(finding("error", "export.triangles", aid, f"{r['file']}: {r['triangles']} triangles after re-import, source has {stats['triangles']}"))
        if data.get("rig") and r["bones"] < len(data["rig"]["bones"]) - 1:  # FBX may drop an unweighted Root
            out.append(finding("error", "export.bones", aid, f"{r['file']}: {r['bones']} bones after re-import"))
    for exp in build.get("exports", []):
        if exp.get("bytes", 0) > MAX_EXPORT_BYTES:
            out.append(finding("warning", "export.size", aid, f"{exp['path']} is {exp['bytes'] / 1e6:.1f} MB"))
        if exp.get("contents") == "animation":
            r = next((x for x in build.get("reimport", []) if x["file"] == exp["path"]), None)
            if r is not None and not r["actions"]:
                out.append(finding("error", "export.animation", aid, f"{exp['path']}: no animation after re-import"))
    for d in build.get("deformation", []):
        samples = d["samples"]
        if any(s["nan"] for s in samples):
            out.append(finding("error", "anim.nan", aid, f"{d['action']}: NaN vertex positions"))
        if max(s["maxDisplacement"] for s in samples) < 1e-3:
            out.append(finding("error", "anim.static", aid, f"{d['action']}: the skinned mesh does not move"))
        if min(s["minZ"] for s in samples) < -0.05:
            out.append(finding("warning", "anim.ground", aid, f"{d['action']}: mesh dips {min(s['minZ'] for s in samples):.2f} below the ground"))
        if max(s["maxDisplacement"] for s in samples) > 1.5:
            out.append(finding("warning", "anim.extreme", aid, f"{d['action']}: vertices move > 1.5 studs from rest"))
    for fc in build.get("attachmentFollow", []):
        if fc["offsetDrift"] is None or fc["offsetDrift"] > 1e-3:
            out.append(finding("error", "attach.follow", aid, f"{fc['child']} drifts {fc['offsetDrift']} from {fc['target']} during animation"))
        if fc["targetTravel"] < 1e-3:
            out.append(finding("warning", "attach.static", aid, f"{fc['target']} does not move with the rig (is it bone-parented?)"))
    return out


# --- Static checks (no Blender) ---------------------------------------------------------------
def png_size(path: str):
    with open(path, "rb") as fh:
        head = fh.read(24)
    if head[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    return list(struct.unpack(">II", head[16:24]))


def glb_info(path: str) -> dict | None:
    """Header + JSON chunk of a GLB: meshes, POSITION bounds (accessor min/max), skins, animations."""
    with open(path, "rb") as fh:
        head = fh.read(20)
        if len(head) < 20 or head[:4] != b"glTF":
            return None
        version, _length, chunk_len, chunk_type = struct.unpack("<IIII", head[4:20])
        if chunk_type != 0x4E4F534A:
            return None
        doc = json.loads(fh.read(chunk_len))
    mins, maxs, tris = [], [], 0
    for mesh in doc.get("meshes", []):
        for prim in mesh.get("primitives", []):
            acc = doc["accessors"][prim["attributes"]["POSITION"]]
            mins.append(acc["min"])
            maxs.append(acc["max"])
            if "indices" in prim:
                tris += doc["accessors"][prim["indices"]]["count"] // 3
    info = {"version": version, "meshes": len(doc.get("meshes", [])), "skins": len(doc.get("skins", [])), "animations": sorted(a.get("name", "") for a in doc.get("animations", [])), "triangles": tris, "images": len(doc.get("images", []))}
    if mins:
        bmin = [min(m[i] for m in mins) for i in range(3)]
        bmax = [max(m[i] for m in maxs) for i in range(3)]
        info["boundsMin"], info["boundsMax"] = bmin, bmax
        info["dimensions"] = [round(bmax[i] - bmin[i], 4) for i in range(3)]
    return info


def is_binary_fbx(path: str) -> bool:
    with open(path, "rb") as fh:
        return fh.read(18) == b"Kaydara FBX Binary"


def check_recorded(root: str, data: dict) -> list[dict]:
    """Static validation of the last promoted build: report present, hashes, stats, file headers."""
    aid = data.get("id", "?")
    out = []
    path = os.path.join(root, REPORT_DIR, f"{aid}.build.json")
    if not os.path.exists(path):
        return [finding("error", "build.missing", aid, f"no build report ({os.path.relpath(path, root)}); run evtool.py build {aid}")]
    with open(path, encoding="utf-8") as fh:
        build = json.load(fh)
    for rel_path, meta in build.get("files", {}).items():
        p = os.path.join(root, rel_path)
        if not os.path.exists(p):
            out.append(finding("error", "file.missing", aid, f"{rel_path} recorded in the build report is missing"))
            continue
        h = hashlib.sha256()
        with open(p, "rb") as fh:
            h.update(fh.read())
        if h.hexdigest() != meta["sha256"]:
            out.append(finding("error", "file.stale", aid, f"{rel_path} changed since the last build (rebuild with evtool.py build {aid})"))
    try:
        out += MF.check_stats(data, build["stats"])
        out += check_build(data, build)
    except (KeyError, TypeError) as e:
        out.append(finding("error", "build.schema", aid, f"build report is malformed: {e}"))
        return out
    for tex in data.get("textures", []):
        p = os.path.join(root, tex["path"])
        if os.path.exists(p):
            size = png_size(p)
            if size is None:
                out.append(finding("error", "texture.format", aid, f"{tex['path']} is not a PNG"))
            elif size != tex["size"]:
                out.append(finding("error", "texture.size_mismatch", aid, f"{tex['path']} is {size[0]}x{size[1]}, manifest says {tex['size']}"))
    dims_b = build["stats"]["dimensions"]
    for exp in data.get("exports", []):
        p = os.path.join(root, exp["path"])
        if not os.path.exists(p):
            continue
        if exp["format"] == "fbx" and not is_binary_fbx(p):
            out.append(finding("error", "export.format", aid, f"{exp['path']} is not a binary FBX"))
        if exp["format"] == "glb":
            info = glb_info(p)
            if info is None:
                out.append(finding("error", "export.format", aid, f"{exp['path']} is not a GLB 2.0 file"))
                continue
            # glTF is Y-up: (x, y, z)_gltf = (x, z, -y)_blender, so its size is (dx, dz, dy) of Blender.
            expect = [dims_b[0], dims_b[2], dims_b[1]]
            if "dimensions" in info and not _close(info["dimensions"], expect):
                out.append(finding("error", "export.glb_bounds", aid, f"{exp['path']} bounds {info['dimensions']} != expected {expect}"))
            if exp["contents"] != "mesh" and data.get("animations") and len(info["animations"]) < len(data["animations"]):
                out.append(finding("error", "export.glb_anims", aid, f"{exp['path']} has {len(info['animations'])} animations, manifest lists {len(data['animations'])}"))
    if build.get("validation", {}).get("status") != data["status"].get("validation"):
        out.append(finding("warning", "status.sync", aid, "manifest status.validation differs from the build report"))
    return out


def write_reports(root: str, manifests, findings: list[dict]) -> list[str]:
    os.makedirs(os.path.join(root, REPORT_DIR), exist_ok=True)
    assets = []
    for _, data in manifests:
        aid = data.get("id", "?")
        mine = [f for f in findings if f["asset"] == aid]
        s = MF.summarize(mine)
        assets.append({"id": aid, "modelName": data.get("modelName"), "category": data.get("category"), "production": data.get("status", {}).get("production"), **s})
    total = MF.summarize(findings)
    jpath = os.path.join(root, REPORT_DIR, "validation.json")
    with open(jpath, "w", encoding="utf-8") as fh:
        json.dump({"summary": total, "assets": assets, "findings": findings}, fh, indent=2)
        fh.write("\n")
    lines = ["# Asset validation report", "", "Generated by `python3 assets/blender/scripts/evtool.py validate` (see docs/08-art-production/ASSET_VALIDATION.md).", "", f"**Result: {total['status'].upper()}** — {total['errors']} errors, {total['warnings']} warnings.", "", "| Asset | Model | Category | Production | Validation | Errors | Warnings |", "| --- | --- | --- | --- | --- | --- | --- |"]
    for a in assets:
        lines.append(f"| {a['id']} | {a['modelName']} | {a['category']} | {a['production']} | {a['status']} | {a['errors']} | {a['warnings']} |")
    if findings:
        lines += ["", "## Findings", "", "| Level | Asset | Code | Message |", "| --- | --- | --- | --- |"]
        lines += [f"| {f['level']} | {f['asset']} | `{f['code']}` | {f['message']} |" for f in findings]
    mpath = os.path.join(root, REPORT_DIR, "validation.md")
    with open(mpath, "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines) + "\n")
    return [os.path.relpath(jpath, root), os.path.relpath(mpath, root)]
