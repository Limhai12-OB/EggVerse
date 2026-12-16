"""EggVerse asset conventions shared by the CLI, the validators and the Blender scripts.

Pure Python (stdlib only) so CI can import it without Blender. Values are documented in
docs/08-art-production/ASSET_NAMING_CONVENTIONS.md and ASSET_VALIDATION.md.
"""

from __future__ import annotations

import re

SCHEMA_VERSION = 1

# --- Identifiers & names --------------------------------------------------------------------
# Asset ids follow the catalog: CRT-001_S1, EGG-MEADOW, CSM-011, ENV-HATCHERY, DEV-CAL-001.
ASSET_ID_RE = re.compile(r"^(CRT-\d{3}_S[1-3]|EGG-[A-Z]+|CSM-\d{3}|ENV-[A-Z0-9-]+|VFX-[A-Z0-9-]+|DEV-[A-Z]+-\d{3})$")
# Roblox-facing model name (AssetManifest.modelName): PascalCase, no spaces.
MODEL_NAME_RE = re.compile(r"^[A-Z][A-Za-z0-9]*$")
# Bones: PascalCase with optional _L / _R side suffix and optional _<n> chain index.
BONE_NAME_RE = re.compile(r"^[A-Z][A-Za-z0-9]*(_[LR])?(_\d+)?$")
# Animation clip names match AssetManifest.ANIMATION_SLOTS plus proposed additions.
ANIMATION_SLOTS = ("Idle", "Walk", "Ability", "Celebrate", "Hatch", "Sleepy", "Spawn")
# Unified attachment set (D-056) and the live AssetManifest aliases kept during migration.
ATTACHMENTS = ("RootAttachment", "HeadAttachment", "OverheadAttachment", "BackAttachment", "MouthAttachment", "TrailAttachment0", "TrailAttachment1")
ATTACHMENT_ALIASES = {"RootAttachment": "Aura", "OverheadAttachment": "Overhead", "MouthAttachment": "Mouth"}
ROOT_BONE = "Root"


def object_names(model_name: str) -> dict:
    """Names used inside the .blend and the exports for one asset."""
    return {
        "mesh": f"SM_{model_name}",
        "armature": f"RIG_{model_name}",
        "material": f"M_{model_name}",
        "texture": f"T_{model_name}_Albedo",
        "collection": "EXPORT",
    }


def action_name(model_name: str, clip: str) -> str:
    return f"{model_name}_{clip}"


# --- Axes & units ----------------------------------------------------------------------------
# Blender: Z up, model front faces -Y (Blender "Front" view looks along +Y), 1 Blender unit = 1 stud
# (scene unit system None). Roblox: Y up, model front faces -Z (LookVector), RightVector +X.
# A proper rotation (det = +1) mapping Blender model space -> Roblox model space:
#     roblox = (-x_b, z_b, y_b)
# This is the *intended* mapping. What the Studio importer actually does is measured with the
# calibration asset DEV-CAL-001 (ROBLOX_ASSET_IMPORT.md records the verified result).


def blender_to_roblox(v):
    x, y, z = v
    return (-x, z, y)


def roblox_to_blender(v):
    x, y, z = v
    return (-x, z, y)


# --- Budgets (internal EggVerse targets; the Roblox platform limit is separate) ------------
ROBLOX_MAX_TRIANGLES_PER_MESH = 20000  # create.roblox.com/docs/art/modeling/specifications (2026-12-14)
ROBLOX_MAX_TEXTURE = 1024  # max UV texture space for typical assets (texture-specifications)
ROBLOX_MAX_BONE_INFLUENCES = 4
ROBLOX_MATERIALS_PER_MESH = 1

CATEGORY_BUDGETS = {
    # category: (max triangles, max texture px, max material slots, max bones)
    "creature-small": (2000, 512, 1, 20),
    "creature-large": (5000, 1024, 1, 40),
    "egg": (800, 256, 1, 0),
    "cosmetic": (400, 256, 1, 0),
    "tree": (1500, 512, 1, 0),
    "bush": (300, 256, 1, 0),
    "rock": (400, 256, 1, 0),
    "prop": (800, 512, 1, 0),
    "building": (6000, 1024, 1, 0),
    "interactive": (2500, 512, 1, 4),
    "calibration": (3000, 256, 1, 0),
}
CATEGORIES = tuple(CATEGORY_BUDGETS)

PRODUCTION_STATUSES = ("prototype", "review", "approved", "deprecated")
VALIDATION_STATUSES = ("unvalidated", "pass", "warn", "fail")
EXPORT_FORMATS = ("fbx", "glb")
EXPORT_CONTENTS = ("mesh", "rig", "animation")
PIVOTS = ("base-centre", "centre")
COLLISION_MODES = ("none", "box", "hull", "precise")
LICENSE_TYPES = ("original", "cc0", "cc-by", "licensed")

# --- Geometry tolerances ---------------------------------------------------------------------
DUPLICATE_VERTEX_DISTANCE = 1e-5  # studs
DEGENERATE_AREA = 1e-8  # stud^2
PIVOT_TOLERANCE = 0.02  # studs
DIMENSION_TOLERANCE = 0.05  # fraction of target
