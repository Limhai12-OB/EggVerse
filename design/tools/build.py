"""Build every EggVerse design SVG from the tokens and render PNG previews.

    python3 design/tools/build.py            # SVGs + previews
    python3 design/tools/build.py --no-png   # SVGs only (no Chrome needed)
    python3 design/tools/build.py brand      # only modules whose name contains "brand"

Previews use headless Google Chrome (macOS path below or $CHROME). Output: design/previews/*.png.
"""

from __future__ import annotations

import os
import re
import shutil
import subprocess
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from ev import ROOT  # noqa: E402

MODULES = ["brand", "foundations", "components", "screens", "creatures", "eggs", "environment", "motion", "prototype"]


def chrome() -> str | None:
    candidates = [os.environ.get("CHROME"), "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome", shutil.which("google-chrome"), shutil.which("chromium")]
    return next((c for c in candidates if c and os.path.exists(c)), None)


def render(svg_path: str, png_path: str, browser: str) -> None:
    with open(svg_path, encoding="utf-8") as fh:
        head = fh.read(400)
    m = re.search(r'width="(\d+)" height="(\d+)"', head)
    w, h = (int(m.group(1)), int(m.group(2))) if m else (1600, 1000)
    subprocess.run(
        [browser, "--headless=new", "--disable-gpu", "--allow-file-access-from-files", "--hide-scrollbars",
         "--default-background-color=00000000", f"--window-size={w},{h}", f"--screenshot={png_path}", "file://" + svg_path],
        check=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
    )


def main() -> None:
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    want_png = "--no-png" not in sys.argv
    files: list[str] = []
    for name in MODULES:
        if args and not any(a in name for a in args):
            continue
        module = __import__(name)
        produced = module.build()
        files.extend(produced)
        print(f"{name:12} {len(produced)} file(s)")
    browser = chrome() if want_png else None
    if want_png and browser is None:
        print("Chrome not found: skipped PNG previews (set $CHROME)")
    if browser:
        out_dir = os.path.join(ROOT, "previews")
        os.makedirs(out_dir, exist_ok=True)
        for f in files:
            if not f.endswith(".svg"):
                continue
            rel = os.path.relpath(f, ROOT)
            png = os.path.join(out_dir, rel.replace("/", "__").replace(".svg", ".png"))
            render(f, png, browser)
        print(f"previews     {sum(1 for f in files if f.endswith('.svg'))} PNG(s) in design/previews/")


if __name__ == "__main__":
    main()
