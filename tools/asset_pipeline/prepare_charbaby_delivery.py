#!/usr/bin/env python3
"""Stage a reviewed Charbaby GLB for the existing Godot asset-intake workflow.

This does not run Charbaby or install its GPU/model dependencies. It accepts an
already delivered GLB, validates its GLB 2.0 structure, and creates the
provenance sidecar required by ai-asset-intake.yml.
"""
from __future__ import annotations
import argparse
import importlib.util
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
VALIDATOR = ROOT / "tools" / "asset_pipeline" / "validate_glb.py"

def load_validator():
    spec = importlib.util.spec_from_file_location("validate_glb", VALIDATOR)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Cannot load GLB validator: {VALIDATOR}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]+", "_", value).strip("_") or "charbaby_character"

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--glb", required=True, help="Charbaby delivered GLB file")
    parser.add_argument("--name", required=True, help="Stable character asset name")
    parser.add_argument("--license", required=True, help="Confirmed license for all model/weight dependencies")
    parser.add_argument("--source", default="https://github.com/directed-games/charbaby")
    parser.add_argument("--output", default="assets/incoming/charbaby")
    args = parser.parse_args()

    source = Path(args.glb).expanduser().resolve()
    if not source.is_file() or source.suffix.lower() != ".glb":
        parser.error("--glb must point to an existing .glb file")
    if args.license.strip().lower() in {"unknown", "tbd", "n/a"}:
        parser.error("--license must be reviewed and confirmed; Charbaby code license alone does not clear every model/weight")

    validator = load_validator()
    meshes, materials, size = validator.validate(source)
    name = safe_name(args.name)
    output_root = (ROOT / args.output).resolve()
    output_root.mkdir(parents=True, exist_ok=True)
    destination = output_root / f"{name}.glb"
    if destination.exists():
        raise SystemExit(f"Refusing to overwrite existing asset: {destination}")
    shutil.copy2(source, destination)

    manifest = {
        "provider": "Charbaby",
        "source": args.source,
        "license": args.license.strip(),
        "intended_game_path": f"res://assets/generated/characters/charbaby/{name}.glb",
        "pipeline": "external Charbaby build -> structural GLB validation -> reviewed intake",
        "review_status": "pending_visual_rig_and_android_review",
        "validation": {"glb_version": "2.0", "meshes": meshes, "materials": materials, "bytes": size},
        "notes": "Charbaby code is MIT and its stated base mesh is CC0; verify LICENSES.md and every model/weight/dependency license for this specific output."
    }
    sidecar = destination.with_name(destination.name + ".asset.json")
    sidecar.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"STAGED={destination.relative_to(ROOT)}")
    print(f"MANIFEST={sidecar.relative_to(ROOT)}")
    print("NEXT=push this branch to trigger ai-asset-intake.yml; review rig, animation, materials and Android performance before runtime integration.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
