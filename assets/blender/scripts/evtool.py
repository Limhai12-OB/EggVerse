#!/usr/bin/env python3
"""EggVerse Blender asset pipeline CLI (docs/08-art-production/BLENDER_AGENT_WORKFLOW.md).

Run from anywhere inside the repository (system Python 3.9+, stdlib only):
    python3 assets/blender/scripts/evtool.py doctor            # find + probe Blender
    python3 assets/blender/scripts/evtool.py list              # manifests and status
    python3 assets/blender/scripts/evtool.py build EGG-MEADOW  # generate -> validate -> promote
    python3 assets/blender/scripts/evtool.py build --all [--quick] [--no-render]
    python3 assets/blender/scripts/evtool.py validate [--static]
    python3 assets/blender/scripts/evtool.py clean             # remove staging + caches
    python3 assets/blender/scripts/evtool.py rebuild           # clean, build --all, validate
    python3 assets/blender/scripts/evtool.py test              # pipeline unit tests
Blender is found via $BLENDER_BIN, then PATH, then standard install locations.

Exit codes: 0 ok · 1 validation failed · 2 environment/usage error · 3 refused (approved asset)
            · 4 Blender build failed.
"""

from __future__ import annotations

import argparse
import datetime as dt
import glob
import hashlib
import json
import os
import platform
import shutil
import subprocess
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)

from evpipe import conventions as C  # noqa: E402
from evpipe import manifest as MF  # noqa: E402
from evpipe import report as RP  # noqa: E402

EXIT_OK, EXIT_INVALID, EXIT_ENV, EXIT_REFUSED, EXIT_BUILD = 0, 1, 2, 3, 4
MIN_BLENDER = (4, 2)
BLENDER_TIMEOUT = int(os.environ.get("EV_BLENDER_TIMEOUT", "900"))


class PipelineError(Exception):
    def __init__(self, code: int, message: str):
        super().__init__(message)
        self.code = code


# --- Paths -----------------------------------------------------------------------------------
def paths(root: str) -> dict:
    base = os.path.join(root, "assets", "blender")
    return {k: os.path.join(base, k) for k in ("manifests", "source", "exports", "textures", "previews", "reports", "scripts", "materials")} | {
        "base": base,
        "staging": os.path.join(base, ".staging"),
    }


def rel(root: str, p: str) -> str:
    return os.path.relpath(p, root).replace(os.sep, "/")


def sha256(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 16), b""):
            h.update(chunk)
    return h.hexdigest()


# --- Blender discovery -----------------------------------------------------------------------
def candidates() -> list[tuple[str, str]]:
    out = []
    env = os.environ.get("BLENDER_BIN")
    if env:
        out.append(("BLENDER_BIN", env))
    which = shutil.which("blender") or shutil.which("Blender")
    if which:
        out.append(("PATH", which))
    system = platform.system()
    if system == "Darwin":
        try:
            found = subprocess.run(["mdfind", "kMDItemCFBundleIdentifier == 'org.blenderfoundation.blender'"], capture_output=True, text=True, timeout=10).stdout.split("\n")
            out += [("Spotlight", os.path.join(app, "Contents", "MacOS", "Blender")) for app in found if app.endswith(".app")]
        except (OSError, subprocess.SubprocessError):
            pass
        for app in ("/Applications/Blender.app", os.path.expanduser("~/Applications/Blender.app")):
            out.append(("standard location", os.path.join(app, "Contents", "MacOS", "Blender")))
    elif system == "Windows":
        out += [("standard location", p) for p in sorted(glob.glob(r"C:\Program Files\Blender Foundation\Blender*\blender.exe"), reverse=True)]
    else:
        out += [("standard location", p) for p in ("/usr/bin/blender", "/snap/bin/blender", os.path.expanduser("~/blender/blender"))]
    return out


def find_blender() -> tuple[str, str]:
    tried = []
    for source, path in candidates():
        tried.append(f"{source}: {path}")
        if os.path.isfile(path) and os.access(path, os.X_OK):
            return path, source
    raise PipelineError(
        EXIT_ENV,
        "Blender not found. Install Blender 4.2+ (blender.org, free) or set BLENDER_BIN to the executable.\nTried:\n  " + "\n  ".join(tried or ["(no candidates)"]),
    )


def run_blender(blender: str, args: list[str], log_path: str | None = None, timeout: int = BLENDER_TIMEOUT) -> subprocess.CompletedProcess:
    cmd = [blender, "-b", "--factory-startup", "--python-exit-code", "1", *args]
    env = dict(os.environ, PYTHONDONTWRITEBYTECODE="1")
    try:
        proc = subprocess.run(cmd, capture_output=True, text=True, timeout=timeout, env=env)
    except subprocess.TimeoutExpired as e:
        raise PipelineError(EXIT_BUILD, f"Blender timed out after {timeout}s (raise EV_BLENDER_TIMEOUT if the machine is slow)") from e
    if log_path:
        os.makedirs(os.path.dirname(log_path), exist_ok=True)
        with open(log_path, "w", encoding="utf-8") as fh:
            fh.write(proc.stdout)
            fh.write("\n--- stderr ---\n")
            fh.write(proc.stderr)
    return proc


PROBE = r"""
import bpy, sys, platform, json
info = {
  "version": bpy.app.version_string, "versionTuple": list(bpy.app.version),
  "buildHash": bpy.app.build_hash.decode() if isinstance(bpy.app.build_hash, bytes) else str(bpy.app.build_hash),
  "buildPlatform": bpy.app.build_platform.decode() if isinstance(bpy.app.build_platform, bytes) else str(bpy.app.build_platform),
  "python": sys.version.split()[0], "pythonExecutable": sys.executable, "machine": platform.machine(),
  "renderEngines": [e.identifier for e in bpy.types.RenderSettings.bl_rna.properties["engine"].enum_items],
  "exporters": {"fbx": hasattr(bpy.ops.export_scene, "fbx"), "gltf": hasattr(bpy.ops.export_scene, "gltf")},
  "importers": {"fbx": hasattr(bpy.ops.import_scene, "fbx"), "gltf": hasattr(bpy.ops.import_scene, "gltf")},
}
try:
  import numpy; info["numpy"] = numpy.__version__
except Exception as e:
  info["numpy"] = None
try:
  import gpu; info["gpuBackend"] = gpu.platform.backend_type_get(); info["gpuRenderer"] = gpu.platform.renderer_get()
except Exception as e:
  info["gpuBackend"] = "unavailable in background mode: " + type(e).__name__
print("EVPROBE " + json.dumps(info))
"""


def probe(blender: str) -> dict:
    t = time.perf_counter()
    proc = run_blender(blender, ["--python-expr", PROBE], timeout=120)
    line = next((x for x in proc.stdout.splitlines() if x.startswith("EVPROBE ")), None)
    if proc.returncode != 0 or line is None:
        raise PipelineError(EXIT_ENV, f"Blender at {blender} did not run the probe (exit {proc.returncode}).\n{proc.stderr[-2000:]}")
    info = json.loads(line[len("EVPROBE ") :])
    info["launchSeconds"] = round(time.perf_counter() - t, 2)
    return info


# --- Commands --------------------------------------------------------------------------------
def cmd_doctor(root: str, args) -> int:
    blender, source = find_blender()
    info = probe(blender)
    ok = tuple(info["versionTuple"][:2]) >= MIN_BLENDER and info["exporters"]["fbx"] and info["exporters"]["gltf"]
    host = {"os": f"{platform.system()} {platform.release()}", "machine": platform.machine(), "hostPython": platform.python_version()}
    if platform.system() == "Darwin":
        try:
            host["macOS"] = subprocess.run(["sw_vers", "-productVersion"], capture_output=True, text=True).stdout.strip()
            host["cpu"] = subprocess.run(["sysctl", "-n", "machdep.cpu.brand_string"], capture_output=True, text=True).stdout.strip()
            host["memoryGB"] = round(int(subprocess.run(["sysctl", "-n", "hw.memsize"], capture_output=True, text=True).stdout.strip()) / 2**30, 1)
        except (OSError, ValueError):
            pass
    try:
        arch = subprocess.run(["file", "-b", blender], capture_output=True, text=True).stdout.strip()
    except OSError:
        arch = "unknown"
    report = {"blender": blender, "foundVia": source, "executableArchitecture": arch, **info, "host": host, "ok": ok, "checkedAt": dt.datetime.now().isoformat(timespec="seconds")}
    out = os.path.join(paths(root)["reports"], "environment.local.json")
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, "w", encoding="utf-8") as fh:
        json.dump(report, fh, indent=2)
    for k in ("blender", "foundVia", "executableArchitecture", "version", "buildHash", "python", "machine", "numpy", "renderEngines", "exporters", "importers", "gpuBackend", "launchSeconds"):
        print(f"{k:24} {report.get(k)}")
    for k, v in host.items():
        print(f"{'host.' + k:24} {v}")
    print(f"\nreport: {rel(root, out)} (local, git-ignored)")
    if not ok:
        print(f"FAIL: need Blender >= {MIN_BLENDER[0]}.{MIN_BLENDER[1]} with FBX and glTF exporters")
        return EXIT_ENV
    print("OK")
    return EXIT_OK


def cmd_list(root: str, args) -> int:
    for path, data in MF.load_manifests(root):
        st = data.get("status", {})
        print(f"{data.get('id', '?'):14} {data.get('modelName', '?'):16} {data.get('category', '?'):16} v{data.get('version', '?'):8} {st.get('production', '?'):10} {st.get('validation', '?')}")
    return EXIT_OK


def _selected(root: str, ids: list[str], all_: bool) -> list[str]:
    known = [d["id"] for _, d in MF.load_manifests(root)]
    if all_:
        return known
    if not ids:
        raise PipelineError(EXIT_ENV, "name at least one asset id or pass --all")
    unknown = [i for i in ids if i not in known]
    if unknown:
        raise PipelineError(EXIT_ENV, f"unknown asset id(s): {', '.join(unknown)} (known: {', '.join(known)})")
    return ids


def build_one(root: str, blender: str, asset_id: str, args) -> tuple[int, list[dict]]:
    P = paths(root)
    data = MF.load_manifest(root, asset_id)
    pre = MF.validate_manifest(data, root, check_files=False)
    if any(f["level"] == "error" for f in pre):
        RP.print_findings(pre)
        return EXIT_INVALID, pre
    if data["status"]["production"] == "approved" and not args.allow_approved:
        raise PipelineError(EXIT_REFUSED, f"{asset_id} is approved; rebuilding would overwrite approved files. Re-run with --allow-approved after owner sign-off.")

    stamp = dt.datetime.now().strftime("%Y%m%d-%H%M%S")
    stage = os.path.join(P["staging"], f"{asset_id}-{stamp}")
    os.makedirs(stage, exist_ok=True)
    t0 = time.perf_counter()
    runner = os.path.join(P["scripts"], "evblend", "run.py")
    extra = (["--quick"] if args.quick else []) + (["--no-render"] if args.no_render else [])
    print(f"[{asset_id}] building in {rel(root, stage)} …", flush=True)
    proc = run_blender(blender, ["--python", runner, "--", "--root", root, "--asset", asset_id, "--out", stage, *extra], log_path=os.path.join(stage, "blender.log"))
    wall = round(time.perf_counter() - t0, 2)
    if proc.returncode != 0 or "EVBUILD_OK" not in proc.stdout:
        tail = "\n".join((proc.stdout + "\n" + proc.stderr).strip().splitlines()[-25:])
        print(tail)
        raise PipelineError(EXIT_BUILD, f"[{asset_id}] Blender build failed (exit {proc.returncode}); nothing was promoted. Log: {rel(root, os.path.join(stage, 'blender.log'))}")

    with open(os.path.join(stage, "build.json"), encoding="utf-8") as fh:
        build = json.load(fh)
    build["timings"]["wallSeconds"] = wall
    findings = MF.validate_manifest(data, root, check_files=False) + MF.check_stats(data, build["stats"]) + RP.check_build(data, build)
    summary = MF.summarize(findings)
    RP.print_findings(findings)
    if summary["errors"]:
        print(f"[{asset_id}] FAILED validation ({summary['errors']} errors); staging kept at {rel(root, stage)}; approved/previous files untouched.")
        return EXIT_INVALID, findings
    if args.dry_run:
        print(f"[{asset_id}] dry run: validation passed; nothing promoted (staging {rel(root, stage)})")
        return EXIT_OK, findings

    promote(root, data, stage, build, summary)
    if not args.keep_staging:
        shutil.rmtree(stage, ignore_errors=True)
    print(f"[{asset_id}] OK in {wall}s — {build['stats']['triangles']} tris, status {summary['status']}")
    return EXIT_OK, findings


def promote(root: str, data: dict, stage: str, build: dict, summary: dict) -> None:
    """Move staged outputs to their tracked locations and record hashes in the build report."""
    P = paths(root)
    moves = [(os.path.basename(data["source"]["blend"]), data["source"]["blend"])]
    moves += [(os.path.basename(e["path"]), e["path"]) for e in data["exports"]]
    moves += [(os.path.basename(t["path"]), t["path"]) for t in data["textures"]]
    for name, dest_rel in moves:
        src = os.path.join(stage, name)
        dest = os.path.join(root, dest_rel)
        os.makedirs(os.path.dirname(dest), exist_ok=True)
        shutil.copy2(src, dest)
    prev_dir = os.path.join(P["previews"], data["id"])
    staged_prev = os.path.join(stage, "previews")
    if os.path.isdir(staged_prev):
        # Replace only the build's own top-level previews; sub-folders (concepts/, prototype/,
        # production review renders) are owned by other scripts and must survive a rebuild.
        os.makedirs(prev_dir, exist_ok=True)
        for old in glob.glob(os.path.join(prev_dir, "*.png")):
            os.remove(old)
        for name in os.listdir(staged_prev):
            shutil.copy2(os.path.join(staged_prev, name), os.path.join(prev_dir, name))
    files = {}
    for _, dest_rel in moves:
        p = os.path.join(root, dest_rel)
        files[dest_rel] = {"sha256": sha256(p), "bytes": os.path.getsize(p)}
    if os.path.isdir(prev_dir):
        for p in sorted(glob.glob(os.path.join(prev_dir, "*.png"))):
            files[rel(root, p)] = {"sha256": sha256(p), "bytes": os.path.getsize(p)}
    build["files"] = files
    build["validation"] = summary
    build["builtAt"] = dt.datetime.now().isoformat(timespec="seconds")
    with open(os.path.join(P["reports"], f"{data['id']}.build.json"), "w", encoding="utf-8") as fh:
        json.dump(build, fh, indent=2)
        fh.write("\n")
    st = build["stats"]
    data["geometry"] = {
        "triangles": st["triangles"],
        "vertices": st["vertices"],
        "meshes": {m["name"]: m["triangles"] for m in st["meshes"]},
        "dimensionsRoblox": st["dimensionsRoblox"],
        "bones": len(st["bones"]),
        "actions": sorted(st["actions"]),
        "buildReport": rel(root, os.path.join(P["reports"], f"{data['id']}.build.json")),
    }
    data["status"]["validation"] = summary["status"]
    MF.save_manifest(root, data)


def cmd_build(root: str, args) -> int:
    ids = _selected(root, args.ids, args.all)
    blender, _ = find_blender()
    worst = EXIT_OK
    for asset_id in ids:  # sequential by default (16 GB laptops; Blender is memory-hungry)
        code, _ = build_one(root, blender, asset_id, args)
        worst = max(worst, code)
    return worst


def cmd_validate(root: str, args) -> int:
    manifests = MF.load_manifests(root)
    findings = MF.validate_collection(manifests, root, check_files=True)
    for path, data in manifests:
        findings += RP.check_recorded(root, data)
    report = RP.write_reports(root, manifests, findings)
    RP.print_findings(findings)
    s = MF.summarize(findings)
    print(f"\n{len(manifests)} assets · {s['errors']} errors · {s['warnings']} warnings · reports: {', '.join(report)}")
    return EXIT_INVALID if s["errors"] else EXIT_OK


def cmd_clean(root: str, args) -> int:
    P = paths(root)
    removed = []
    if os.path.isdir(P["staging"]):
        shutil.rmtree(P["staging"])
        removed.append(rel(root, P["staging"]))
    for cache in glob.glob(os.path.join(P["base"], "**", "__pycache__"), recursive=True):
        shutil.rmtree(cache)
        removed.append(rel(root, cache))
    for junk in glob.glob(os.path.join(P["base"], "**", "*.blend1"), recursive=True):
        os.remove(junk)
        removed.append(rel(root, junk))
    print("removed: " + (", ".join(removed) if removed else "nothing"))
    return EXIT_OK


def cmd_rebuild(root: str, args) -> int:
    cmd_clean(root, args)
    args.all, args.ids = True, []
    code = cmd_build(root, args)
    return max(code, cmd_validate(root, args))


def cmd_test(root: str, args) -> int:
    import unittest

    suite = unittest.defaultTestLoader.discover(os.path.join(paths(root)["base"], "tests"), top_level_dir=os.path.join(paths(root)["base"], "tests"))
    result = unittest.TextTestRunner(verbosity=1).run(suite)
    return EXIT_OK if result.wasSuccessful() else EXIT_INVALID


def main(argv=None) -> int:
    p = argparse.ArgumentParser(prog="evtool", description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = p.add_subparsers(dest="cmd", required=True)
    sub.add_parser("doctor", help="find Blender and probe its version, Python, exporters")
    sub.add_parser("list", help="list asset manifests")
    for name in ("build", "render"):
        b = sub.add_parser(name, help="generate, export, render, validate and promote" if name == "build" else "same as build (renders are part of every build)")
        b.add_argument("ids", nargs="*")
        b.add_argument("--all", action="store_true")
        b.add_argument("--quick", action="store_true", help="cheap previews (Workbench, 256 px, 2 views)")
        b.add_argument("--no-render", action="store_true")
        b.add_argument("--dry-run", action="store_true", help="build + validate in staging, promote nothing")
        b.add_argument("--keep-staging", action="store_true")
        b.add_argument("--allow-approved", action="store_true", help="permit overwriting an approved asset")
    sub.add_parser("validate", help="validate manifests, files, recorded stats and hashes (no Blender needed)").add_argument("--static", action="store_true", help="accepted for clarity; validate never launches Blender")
    sub.add_parser("clean", help="remove staging folders and caches (never tracked outputs)")
    r = sub.add_parser("rebuild", help="clean, build --all, validate")
    for flag in ("--quick", "--no-render", "--dry-run", "--keep-staging", "--allow-approved"):
        r.add_argument(flag, action="store_true")
    sub.add_parser("test", help="run the pipeline unit tests")
    args = p.parse_args(argv)
    try:
        root = MF.repo_root()
        handler = {"doctor": cmd_doctor, "list": cmd_list, "build": cmd_build, "render": cmd_build, "validate": cmd_validate, "clean": cmd_clean, "rebuild": cmd_rebuild, "test": cmd_test}[args.cmd]
        return handler(root, args)
    except PipelineError as e:
        print(f"error: {e}", file=sys.stderr)
        return e.code
    except FileNotFoundError as e:
        print(f"error: {e}", file=sys.stderr)
        return EXIT_ENV


if __name__ == "__main__":
    sys.exit(main())
