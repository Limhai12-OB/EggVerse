"""Unit tests for the EggVerse asset pipeline (stdlib only; no Blender needed).

Run: python3 assets/blender/scripts/evtool.py test   (or python3 -m unittest discover -s assets/blender/tests)
"""

from __future__ import annotations

import copy
import json
import os
import shutil
import sys
import tempfile
import unittest

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, "..", "..", ".."))
sys.path.insert(0, os.path.join(ROOT, "assets", "blender", "scripts"))

import evtool  # noqa: E402
from evpipe import conventions as C  # noqa: E402
from evpipe import manifest as MF  # noqa: E402
from evpipe import report as RP  # noqa: E402


def codes(findings, level=None):
    return {f["code"] for f in findings if level is None or f["level"] == level}


def load(asset_id):
    return MF.load_manifest(ROOT, asset_id)


class ConventionTests(unittest.TestCase):
    def test_axis_mapping_round_trips(self):
        for v in [(1, 2, 3), (-0.5, 0, 4), (0, -1, 0)]:
            self.assertEqual(C.roblox_to_blender(C.blender_to_roblox(v)), tuple(v))

    def test_axis_mapping_is_a_rotation_not_a_mirror(self):
        cols = [C.blender_to_roblox(e) for e in ((1, 0, 0), (0, 1, 0), (0, 0, 1))]
        (a, b, c), (d, e, f), (g, h, i) = cols  # columns of the matrix
        det = a * (e * i - f * h) - d * (b * i - c * h) + g * (b * f - c * e)
        self.assertEqual(det, 1)

    def test_front_up_right(self):
        self.assertEqual(C.blender_to_roblox((0, -1, 0)), (0, 0, -1))  # Blender front -Y -> Roblox LookVector -Z
        self.assertEqual(C.blender_to_roblox((0, 0, 1)), (0, 1, 0))  # up
        self.assertEqual(C.blender_to_roblox((-1, 0, 0)), (1, 0, 0))  # model's right -> RightVector +X

    def test_budgets_respect_platform_limits(self):
        for cat, (tris, tex, mats, _bones) in C.CATEGORY_BUDGETS.items():
            self.assertLessEqual(tris, C.ROBLOX_MAX_TRIANGLES_PER_MESH, cat)
            self.assertLessEqual(tex, C.ROBLOX_MAX_TEXTURE, cat)
            self.assertEqual(mats, 1, cat)

    def test_names(self):
        self.assertTrue(C.BONE_NAME_RE.match("Leaf_L"))
        self.assertTrue(C.BONE_NAME_RE.match("Tail_2"))
        self.assertFalse(C.BONE_NAME_RE.match("leaf.L"))
        self.assertFalse(C.ASSET_ID_RE.match("CRT-1"))
        self.assertTrue(C.ASSET_ID_RE.match("CRT-001_S1"))


class ManifestTests(unittest.TestCase):
    def test_repository_manifests_are_valid(self):
        manifests = MF.load_manifests(ROOT)
        self.assertGreaterEqual(len(manifests), 3)
        findings = MF.validate_collection(manifests, ROOT, check_files=True)
        self.assertEqual([f for f in findings if f["level"] == "error"], [])

    def test_missing_field(self):
        m = load("EGG-MEADOW")
        del m["license"]
        self.assertIn("schema.missing", codes(MF.validate_manifest(m)))

    def test_bad_id_and_model_name(self):
        m = load("EGG-MEADOW")
        m["id"], m["modelName"] = "egg meadow", "meadow egg"
        self.assertTrue({"id.format", "name.model"} <= codes(MF.validate_manifest(m)))

    def test_roblox_ids_are_never_invented(self):
        m = load("EGG-MEADOW")
        m["roblox"].update({"meshAssetIds": {}, "textureAssetIds": {}, "uploadedBy": None, "uploadedOn": None})
        m["roblox"]["modelAssetId"] = "rbxassetid://TODO"
        self.assertIn("roblox.id", codes(MF.validate_manifest(m)))
        m["roblox"]["modelAssetId"] = "1234567890"
        self.assertIn("roblox.provenance", codes(MF.validate_manifest(m)))  # needs uploadedBy / uploadedOn
        m["roblox"].update({"uploadedBy": "owner", "uploadedOn": "2026-12-15"})
        self.assertNotIn("roblox.provenance", codes(MF.validate_manifest(m)))

    def test_animation_ids_must_match_declared_clips(self):
        m = load("CRT-001_S1")
        self.assertNotIn("roblox.anim_clip", codes(MF.validate_manifest(m)))
        m["roblox"]["animationAssetIds"]["Dance"] = "123"
        self.assertIn("roblox.anim_clip", codes(MF.validate_manifest(m)))

    def test_importer_mesh_and_texture_ids(self):
        m = load("EGG-MEADOW")
        m["roblox"].update({"textureAssetIds": {}, "uploadedBy": None, "uploadedOn": None})
        m["roblox"]["meshAssetIds"] = {"SM_MeadowEgg_Shell": "rbxassetid://1"}
        self.assertIn("roblox.id", codes(MF.validate_manifest(m)))
        m["roblox"]["meshAssetIds"] = {"SM_MeadowEgg_Shell": "1234567890"}
        self.assertIn("roblox.provenance", codes(MF.validate_manifest(m)))
        for aid in ("DEV-CAL-001", "EGG-MEADOW", "CRT-001_S1"):  # recorded from owner imports (06.1/06.2)
            self.assertFalse({"roblox.id", "roblox.provenance"} & codes(MF.validate_manifest(load(aid))), aid)

    def test_budget_exception_needs_owner_decision(self):
        m = load("CRT-001_S1")
        self.assertNotIn("budget.exception", codes(MF.validate_manifest(m)))  # D-069 Sproutling exception, recorded
        m["budget"] = {"maxTriangles": 4000}
        self.assertIn("budget.exception", codes(MF.validate_manifest(m)))
        e = load("EGG-MEADOW")
        e["budget"] = {"maxTriangles": 600}  # tighter than the default needs no decision
        self.assertNotIn("budget.exception", codes(MF.validate_manifest(e)))

    def test_approval_needs_owner(self):
        m = load("EGG-MEADOW")
        m["status"]["production"] = "approved"
        self.assertIn("status.approval", codes(MF.validate_manifest(m)))

    def test_texture_limits(self):
        m = load("EGG-MEADOW")
        m["textures"][0]["size"] = [2048, 2048]
        self.assertTrue({"texture.size", "texture.budget"} <= codes(MF.validate_manifest(m)))
        m["textures"][0]["size"] = [200, 256]
        self.assertIn("texture.pot", codes(MF.validate_manifest(m), "warning"))

    def test_animation_rules(self):
        m = load("CRT-001_S1")
        m["exports"] = [e for e in m["exports"] if e.get("clip") != "Walk"]
        self.assertIn("anim.export", codes(MF.validate_manifest(m)))  # one animation per FBX
        e = load("EGG-MEADOW")
        e["animations"] = [{"clip": "Idle", "frames": 10, "fps": 30}]
        self.assertIn("anim.no_rig", codes(MF.validate_manifest(e)))

    def test_creature_attachments(self):
        m = load("CRT-001_S1")
        m["attachments"] = [a for a in m["attachments"] if a["name"] != "MouthAttachment"]
        self.assertIn("attach.missing", codes(MF.validate_manifest(m)))
        m["attachments"].append(dict(m["attachments"][0]))
        self.assertIn("attach.duplicate", codes(MF.validate_manifest(m)))

    def test_bone_names(self):
        m = load("CRT-001_S1")
        m["rig"]["bones"] = ["Body", "leaf.L"]
        self.assertTrue({"rig.root", "rig.bone_name"} <= codes(MF.validate_manifest(m)))

    def test_collection_uniqueness(self):
        a = load("EGG-MEADOW")
        b = copy.deepcopy(a)
        findings = MF.validate_collection([("x/EGG-MEADOW.asset.json", a), ("x/OTHER.asset.json", b)], None, check_files=False)
        self.assertTrue({"id.duplicate", "name.duplicate", "id.filename"} <= codes(findings))

    def test_paths_must_be_repo_relative(self):
        m = load("EGG-MEADOW")
        m["exports"][0]["path"] = "/tmp/x.fbx"
        self.assertIn("file.path", codes(MF.check_files_exist(m, ROOT)))


def recorded_stats(asset_id):
    with open(os.path.join(ROOT, "assets", "blender", "reports", f"{asset_id}.build.json"), encoding="utf-8") as fh:
        return json.load(fh)


class StatsTests(unittest.TestCase):
    def test_recorded_builds_pass(self):
        for aid in ("DEV-CAL-001", "EGG-MEADOW", "CRT-001_S1"):
            build = recorded_stats(aid)
            findings = MF.check_stats(load(aid), build["stats"]) + RP.check_build(load(aid), build)
            self.assertEqual([f for f in findings if f["level"] == "error"], [], aid)

    def test_geometry_errors(self):
        m = load("EGG-MEADOW")
        s = copy.deepcopy(recorded_stats("EGG-MEADOW")["stats"])
        s.update({"triangles": 25000, "ngons": 2, "nonManifoldEdges": 4, "duplicateVertices": 1, "inconsistentNormals": 1, "uvLayers": 2, "transformsApplied": False})
        s["meshes"][0]["triangles"] = 900
        got = codes(MF.check_stats(m, s))
        self.assertTrue({"geo.platform_tris", "geo.budget_tris", "geo.ngons", "geo.non_manifold", "geo.duplicates", "geo.normals", "uv.layers", "xform.unapplied", "geo.mesh_tris"} <= got, got)

    def test_dimensions_and_pivot(self):
        m = load("DEV-CAL-001")
        s = copy.deepcopy(recorded_stats("DEV-CAL-001")["stats"])
        s["boundsMin"][2], s["dimensions"][2], s["dimensionsRoblox"] = 0.5, 3.5, [4.0, 3.5, 2.0]
        got = codes(MF.check_stats(m, s))
        self.assertTrue({"dim.height", "pivot.ground", "dim.size"} <= got, got)

    def test_rig_errors(self):
        m = load("CRT-001_S1")
        s = copy.deepcopy(recorded_stats("CRT-001_S1")["stats"])
        s.update({"maxInfluences": 5, "rootInfluencedVertices": 3, "unweightedVertices": 2, "armatureTransformApplied": False})
        s["bones"] = [b for b in s["bones"] if b != "Tail_2"]
        s["actions"]["Walk"]["frames"] = 12
        got = codes(MF.check_stats(m, s))
        self.assertTrue({"rig.influences", "rig.root_influence", "rig.unweighted", "rig.transform", "rig.missing_bones", "anim.length"} <= got, got)

    def test_attachment_mismatch(self):
        m = load("CRT-001_S1")
        s = copy.deepcopy(recorded_stats("CRT-001_S1")["stats"])
        s["attachments"]["HeadAttachment"] = [0, 9, 0]
        del s["attachments"]["BackAttachment"]
        self.assertTrue({"attach.mismatch", "attach.scene"} <= codes(MF.check_stats(m, s)))

    def test_build_round_trip_errors(self):
        m = load("CRT-001_S1")
        b = copy.deepcopy(recorded_stats("CRT-001_S1"))
        b["reimport"][0]["dimensions"] = [131.8, 157.8, 229.6]  # FBX unit-scale mistake (x100)
        b["deformation"][0]["samples"][0]["nan"] = True
        b["attachmentFollow"][0]["offsetDrift"] = 0.3
        self.assertTrue({"export.scale", "anim.nan", "attach.follow"} <= codes(RP.check_build(m, b)))


class FileTests(unittest.TestCase):
    def test_exports_and_textures_are_real_files(self):
        for aid in ("DEV-CAL-001", "EGG-MEADOW", "CRT-001_S1"):
            m = load(aid)
            for e in m["exports"]:
                p = os.path.join(ROOT, e["path"])
                if e["format"] == "fbx":
                    self.assertTrue(RP.is_binary_fbx(p), p)
                else:
                    info = RP.glb_info(p)
                    self.assertIsNotNone(info, p)
                    self.assertEqual(info["version"], 2)
            for t in m["textures"]:
                self.assertEqual(RP.png_size(os.path.join(ROOT, t["path"])), t["size"])

    def test_glb_contents(self):
        cal = RP.glb_info(os.path.join(ROOT, "assets/blender/exports/DEV-CAL-001/EVCalibration.glb"))
        self.assertEqual(cal["dimensions"], [4.0, 3.0, 2.0])  # glTF: X 4, Y(up) 3, Z 2 — 1 stud = 1 glTF unit
        spr = RP.glb_info(os.path.join(ROOT, "assets/blender/exports/CRT-001_S1/Sproutling.glb"))
        self.assertEqual(spr["skins"], 1)
        self.assertEqual(spr["animations"], ["Sproutling_Ability", "Sproutling_Celebrate", "Sproutling_Hatch", "Sproutling_Idle", "Sproutling_Walk"])

    def test_published_animation_sources_unchanged(self):
        """The owner-uploaded Idle/Walk .rbxm sources must never drift (their ids are live in the game)."""
        import hashlib

        up = load("CRT-001_S1")["roblox"]["animationUpload"]
        for clip, rel in up["sources"].items():
            with open(os.path.join(ROOT, rel), "rb") as fh:
                self.assertEqual(hashlib.sha256(fh.read()).hexdigest(), up["sha256"][clip], clip)

    def test_prototype_revision_is_archived(self):
        live = load("CRT-001_S1")["roblox"]["liveRevision"]
        for name in ("Sproutling.fbx", "Sproutling.glb", "Sproutling_Idle.fbx", "Sproutling_Walk.fbx"):
            self.assertTrue(os.path.isfile(os.path.join(ROOT, live["files"], name)), name)

    def test_stale_export_is_detected(self):
        tmp = tempfile.mkdtemp()
        try:
            for sub in ("manifests", "reports", "exports/EGG-MEADOW", "source", "textures", "scripts/generators", "previews"):
                os.makedirs(os.path.join(tmp, "assets", "blender", sub), exist_ok=True)
            m = load("EGG-MEADOW")
            build = recorded_stats("EGG-MEADOW")
            for rel_path in list(build["files"]) + [m["source"]["generator"]]:
                os.makedirs(os.path.dirname(os.path.join(tmp, rel_path)), exist_ok=True)
                shutil.copy2(os.path.join(ROOT, rel_path), os.path.join(tmp, rel_path))
            shutil.copy2(os.path.join(ROOT, "assets/blender/reports/EGG-MEADOW.build.json"), os.path.join(tmp, "assets/blender/reports/EGG-MEADOW.build.json"))
            self.assertNotIn("file.stale", codes(RP.check_recorded(tmp, m)))
            with open(os.path.join(tmp, m["exports"][1]["path"]), "ab") as fh:
                fh.write(b"tampered")
            self.assertIn("file.stale", codes(RP.check_recorded(tmp, m)))
        finally:
            shutil.rmtree(tmp)


class CliTests(unittest.TestCase):
    def test_missing_blender_is_an_environment_error(self):
        saved = evtool.candidates
        evtool.candidates = lambda: [("BLENDER_BIN", "/nonexistent/blender")]
        try:
            with self.assertRaises(evtool.PipelineError) as ctx:
                evtool.find_blender()
            self.assertEqual(ctx.exception.code, evtool.EXIT_ENV)
            self.assertIn("BLENDER_BIN", str(ctx.exception))
        finally:
            evtool.candidates = saved

    def test_approved_assets_are_protected(self):
        tmp = tempfile.mkdtemp()
        try:
            os.makedirs(os.path.join(tmp, "assets", "blender", "manifests"))
            m = load("EGG-MEADOW")
            m["status"].update({"production": "approved", "approvedBy": "owner"})
            MF.save_manifest(tmp, m)

            class Args:
                allow_approved = False
                quick = no_render = dry_run = keep_staging = False

            with self.assertRaises(evtool.PipelineError) as ctx:
                evtool.build_one(tmp, "/nonexistent/blender", "EGG-MEADOW", Args())  # refused before Blender runs
            self.assertEqual(ctx.exception.code, evtool.EXIT_REFUSED)
        finally:
            shutil.rmtree(tmp)

    def test_unknown_asset_id(self):
        with self.assertRaises(evtool.PipelineError) as ctx:
            evtool._selected(ROOT, ["CRT-999_S1"], False)
        self.assertEqual(ctx.exception.code, evtool.EXIT_ENV)


if __name__ == "__main__":
    unittest.main()
