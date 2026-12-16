"""Blender-side entry point: build one asset into a staging folder.

Invoked by evtool.py (never directly by hand):
    Blender -b --factory-startup --python-exit-code 1 --python evblend/run.py -- \
        --root <repo> --asset <ID> --out <staging dir> [--quick] [--no-render] [--no-reimport]
Writes the .blend, exports, texture, previews and build.json (stats, timings) into --out.
Nothing outside --out is written; evtool.py promotes the files only if validation passes.
"""

from __future__ import annotations

import utils.session
import argparse
import importlib.util
import json
import os
import sys
import traceback


def _args():
    argv = sys.argv[sys.argv.index("--") + 1 :] if "--" in sys.argv else []
    p = argparse.ArgumentParser(prog="evblend/run.py")
    p.add_argument("--root", required=True)
    p.add_argument("--asset", required=True)
    p.add_argument("--out", required=True)
    p.add_argument("--quick", action="store_true")
    p.add_argument("--no-render", action="store_true")
    p.add_argument("--no-reimport", action="store_true")
    return p.parse_args(argv)


class Ctx:
    """What a generator receives: manifest, names, material library and mesh helpers."""

    def __init__(self, root: str, manifest: dict, out: str):
        from evblend import materials as M
        from evblend import scene as S
        from evpipe import conventions as C

        self.root, self.manifest, self.out = root, manifest, out
        self.model = manifest["modelName"]
        self.names = C.object_names(self.model)
        self.library = M.load_library(root)
        self.S, self.M, self.C = S, M, C
        self.texture_path = None

    def material(self, builders):
        """One atlas + material for all of the asset's meshes. Saves the texture into --out."""
        swatches = []
        for b in builders:
            for s in b.swatches():
                if s not in swatches:
                    swatches.append(s)
        atlas = self.M.Atlas(self.library, swatches)
        mat = self.M.make_material(self.names["material"], self.names["texture"], atlas)
        img = mat.node_tree.nodes["Image Texture"].image
        tex = next((t["path"] for t in self.manifest["textures"]), None)
        if not tex:
            img.pack()
        else:
            self.texture_path = os.path.join(self.out, os.path.basename(tex))
            self.M.save_image(img, self.texture_path)
            img.filepath = self.texture_path
            img.source = "FILE"
            img.reload()
        return atlas, mat

    def mesh(self, builder, atlas, mat):
        return self.M.build_object(builder, atlas, mat, self.S.collection(self.S.EXPORT))

    def attachments(self, parent=None, bone_for=None):
        """Create attachment empties from the manifest (Roblox space -> Blender space)."""
        out = {}
        for att in self.manifest["attachments"]:
            loc = self.C.roblox_to_blender(att["position"])
            bone = (bone_for or {}).get(att["name"])
            out[att["name"]] = self.S.add_empty(att["name"], loc, parent=parent, bone=bone)
        return out


def main() -> int:
    a = _args()
    sys.path.insert(0, os.path.join(a.root, "assets", "blender", "scripts"))
    import bpy

    from evblend import export as X
    from evblend import render as R
    from evblend import scene as S
    from evblend import stats as ST
    from evpipe import conventions as C
    from evpipe import manifest as MF

    timer = R.Timer()
    timings = {}
    manifest = MF.load_manifest(a.root, a.asset)
    os.makedirs(a.out, exist_ok=True)
    fps = next((x["fps"] for x in manifest.get("animations", [])), 30)
    S.reset(fps)

    gen_path = os.path.join(a.root, manifest["source"]["generator"])
    spec = importlib.util.spec_from_file_location("ev_generator", gen_path)
    gen = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(gen)
    ctx = Ctx(a.root, manifest, a.out)
    result = gen.build(ctx) or {}
    bpy.context.view_layer.update()
    timings["generateSeconds"] = timer.lap()

    stats = ST.collect(C.blender_to_roblox)
    arm = result.get("armature")
    actions = result.get("actions", {})
    deformation = []
    if arm is not None:
        skinned = next(o for o in result["meshes"] if any(m.type == "ARMATURE" for m in o.modifiers))
        for clip, act in actions.items():
            start, end = (int(round(x)) for x in act.frame_range)
            frames = sorted({start, start + (end - start) // 4, start + (end - start) // 2, start + 3 * (end - start) // 4, end})
            deformation.append(ST.deformation_check(skinned, arm, act, frames))
    follow = [ST.follow_check(bpy.data.objects[c], bpy.data.objects[t], arm, actions) for c, t in result.get("follow", [])] if arm is not None else []
    timings["inspectSeconds"] = timer.lap()

    exports = []
    for exp in manifest["exports"]:
        path = os.path.join(a.out, os.path.basename(exp["path"]))
        if exp["format"] == "fbx":
            info = X.fbx(path, exp["contents"], exp.get("clip"))
        else:
            info = X.glb(path, animations=exp["contents"] != "mesh" and bool(actions))
        info.update({"format": exp["format"], "contents": exp["contents"], "clip": exp.get("clip")})
        exports.append(info)
    if arm is not None:
        from evblend import rig

        rig.reset_pose(arm)
        if "Idle" in actions:
            rig.assign(arm, actions["Idle"])
    timings["exportSeconds"] = timer.lap()

    for img in bpy.data.images:
        if img.source == "FILE" and img.filepath and not img.packed_file:
            img.pack()
    blend_path = os.path.join(a.out, os.path.basename(manifest["source"]["blend"]))
    bpy.context.scene.frame_set(1)
    bpy.ops.wm.save_as_mainfile(filepath=blend_path, compress=True, relative_remap=False)
    timings["saveSeconds"] = timer.lap()

    renders, render_info = [], None
    if not a.no_render:
        render_info = R.setup(quick=a.quick, size=256 if a.quick else 512)
        pdir = os.path.join(a.out, "previews")
        if result.get("ref_avatar"):
            S.add_ref_avatar(5.0, offset_x=result["ref_avatar"])
        S.collection(S.REF).hide_render = True
        renders += R.views(pdir, ctx.model, names=["front", "threeq"] if a.quick else None)
        if not a.quick:
            if result.get("ref_avatar"):
                S.collection(S.REF).hide_render = False
                renders.append(R.scale_view(pdir, ctx.model))
                S.collection(S.REF).hide_render = True
            renders.append(R.turntable(pdir, ctx.model))
            if arm is not None and actions:
                renders.append(R.pose_sheet(pdir, ctx.model, arm, actions))
    timings["renderSeconds"] = timer.lap()

    reimports = []
    if not a.no_reimport:
        for info in exports:
            reimports.append(X.reimport(info["path"]))
    timings["reimportSeconds"] = timer.lap()

    build = {
        "asset": a.asset,
        "blenderVersion": bpy.app.version_string,
        "blenderBuildHash": bpy.app.build_hash.decode() if isinstance(bpy.app.build_hash, bytes) else str(bpy.app.build_hash),
        "pythonVersion": sys.version.split()[0],
        "quick": a.quick,
        "stats": stats,
        "deformation": deformation,
        "attachmentFollow": follow,
        "exports": [{k: (os.path.basename(v) if k == "path" else v) for k, v in e.items()} for e in exports],
        "blend": {"file": os.path.basename(blend_path), "bytes": os.path.getsize(blend_path)},
        "texture": {"file": os.path.basename(ctx.texture_path), "bytes": os.path.getsize(ctx.texture_path)} if ctx.texture_path else None,
        "renders": [os.path.relpath(p, a.out) for p in renders],
        "render": render_info,
        "reimport": reimports,
        "timings": timings,
        "notes": result.get("notes", []),
    }
    with open(os.path.join(a.out, "build.json"), "w", encoding="utf-8") as fh:
        json.dump(build, fh, indent=2)
    print(f"EVBUILD_OK {a.asset}")
    return 0


if __name__ == "__main__":
    try:
        code = main()
    except Exception:  # surface a clear failure and a nonzero exit code to evtool.py
        traceback.print_exc()
        print("EVBUILD_FAILED")
        code = 1
    sys.exit(code)
