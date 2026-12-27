#!/usr/bin/env python3
"""Non-destructive static gates for the isolated Godot vertical slice."""
from __future__ import annotations

import hashlib
import json
import re
import sys
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parents[2]
REQUIRED = (
    "project.godot",
    "main.tscn",
    "scenes/visual_vertical_slice.tscn",
    "scenes/visual_vertical_slice.gd",
    "docs/SIX_PHASE_PRODUCTION_PLAN.md",
    "tools/pipeline/tool_registry.json",
    "tools/pipeline/asset_manifest.json",
)
ACCEPTED = {"CC0-1.0", "CC-BY-4.0", "CC-BY-3.0"}


def fail(message: str) -> None:
    print(f"ERROR: {message}", file=sys.stderr)
    raise SystemExit(1)


def load_json(relative: str) -> dict:
    path = ROOT / relative
    try:
        data = json.loads(path.read_text(encoding="utf-8"))
    except (OSError, json.JSONDecodeError) as exc:
        fail(f"{relative}: {exc}")
    if not isinstance(data, dict):
        fail(f"{relative}: root must be a JSON object")
    print(f"PASS JSON: {relative}")
    return data


def validate_assets(manifest: dict) -> None:
    if manifest.get("schema_version") != 1:
        fail("asset manifest schema_version must be 1")
    assets = manifest.get("assets")
    if not isinstance(assets, list):
        fail("asset manifest assets must be a list")
    seen = set()
    for index, asset in enumerate(assets):
        if not isinstance(asset, dict):
            fail(f"assets[{index}] must be an object")
        required = ("id", "source_url", "license", "local_path", "sha256")
        missing = [key for key in required if not asset.get(key)]
        if missing:
            fail(f"assets[{index}] missing: {', '.join(missing)}")
        if asset["license"] not in ACCEPTED:
            fail(f"assets[{index}] license is not approved: {asset['license']}")
        parsed = urlparse(asset["source_url"])
        if parsed.scheme != "https" or not parsed.netloc:
            fail(f"assets[{index}] source_url must be HTTPS")
        if asset["id"] in seen:
            fail(f"duplicate asset id: {asset['id']}")
        seen.add(asset["id"])
        if not re.fullmatch(r"[0-9a-f]{64}", asset["sha256"]):
            fail(f"assets[{index}] sha256 must be 64 lowercase hex characters")
        local = (ROOT / asset["local_path"]).resolve()
        if ROOT.resolve() not in local.parents:
            fail(f"assets[{index}] local_path escapes repository")
        if not local.is_file():
            fail(f"assets[{index}] file missing: {asset['local_path']}")
        digest = hashlib.sha256(local.read_bytes()).hexdigest()
        if digest != asset["sha256"]:
            fail(f"assets[{index}] checksum mismatch: {asset['local_path']}")
    print(f"PASS asset provenance: {len(assets)} reviewed asset(s)")


def main() -> None:
    for relative in REQUIRED:
        if not (ROOT / relative).is_file():
            fail(f"required file missing: {relative}")
        print(f"PASS file: {relative}")

    registry = load_json("tools/pipeline/tool_registry.json")
    if not isinstance(registry.get("tools"), list) or not registry["tools"]:
        fail("tool registry must contain a non-empty tools list")

    manifest = load_json("tools/pipeline/asset_manifest.json")
    validate_assets(manifest)

    project = (ROOT / "project.godot").read_text(encoding="utf-8")
    if 'run/main_scene="res://main.tscn"' not in project:
        fail("production main scene setting changed unexpectedly")

    scene = (ROOT / "scenes/visual_vertical_slice.gd").read_text(encoding="utf-8")
    for token in ("func _build_environment", "func _build_ground_and_road",
                  "func _build_city_block", "func _build_player",
                  "func _physics_process", "move_and_slide"):
        if token not in scene:
            fail(f"vertical slice missing expected feature: {token}")
    print("PASS isolated scene structure and production entry point")
    print("SIX_PHASE_STATIC_GATES_PASS")


if __name__ == "__main__":
    main()
