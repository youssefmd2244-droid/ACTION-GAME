#!/usr/bin/env python3
"""Stage reviewed Unreal/MetaHuman/PoseCap/Blender GLB exports for game intake.

This bridge does not install or run those external applications. Convert/export
the approved asset to a self-contained glTF 2.0 GLB first, then stage it here.
"""
from __future__ import annotations
import argparse
import hashlib
import importlib.util
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
VALIDATOR = ROOT / "tools" / "asset_pipeline" / "validate_glb.py"
ALLOWED_TOOLS = {"unreal_engine", "metahuman", "posecap", "blender", "charbaby", "houdini", "meshroom", "unirig"}

def load_validator():
    spec = importlib.util.spec_from_file_location("validate_glb", VALIDATOR)
    if spec is None or spec.loader is None:
        raise RuntimeError(f"Cannot load GLB validator: {VALIDATOR}")
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    return module

def safe_name(value: str) -> str:
    cleaned = re.sub(r"[^A-Za-z0-9_-]+", "_", value).strip("_")
    if not cleaned:
        raise ValueError("asset name must contain letters or numbers")
    return cleaned

def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--glb", required=True, help="Reviewed, self-contained GLB 2.0 export")
    parser.add_argument("--name", required=True, help="Stable asset name")
    parser.add_argument("--tool", required=True, choices=sorted(ALLOWED_TOOLS))
    parser.add_argument("--license", required=True, help="Confirmed license for the exact asset and all included dependencies")
    parser.add_argument("--source", required=True, help="Source project, capture, or asset URL/name")
    parser.add_argument("--output", default="assets/incoming/cinematic")
    args = parser.parse_args()

    source = Path(args.glb).expanduser().resolve()
    if not source.is_file() or source.suffix.lower() != ".glb":
        parser.error("--glb must point to an existing .glb file")
    if len(args.license.strip()) < 8 or args.license.strip().lower() in {"unknown", "tbd", "n/a", "not sure"}:
        parser.error("--license must identify the reviewed license; unknown licensing is not accepted")
    if not args.source.strip():
        parser.error("--source cannot be empty")

    meshes, materials, size = load_validator().validate(source)
    name = safe_name(args.name)
    output_root = (ROOT / args.output).resolve()
    try:
        output_root.relative_to((ROOT / "assets" / "incoming").resolve())
    except ValueError:
        parser.error("--output must remain inside assets/incoming")
    output_root.mkdir(parents=True, exist_ok=True)
    destination = output_root / f"{name}.glb"
    if destination.exists():
        raise SystemExit(f"Refusing to overwrite existing asset: {destination}")
    shutil.copy2(source, destination)
    digest = hashlib.sha256(destination.read_bytes()).hexdigest()
    manifest = {
        "provider": args.tool,
        "provider_tool": args.tool,
        "source": args.source.strip(),
        "license": args.license.strip(),
        "sha256": digest,
        "format": "glTF 2.0 GLB",
        "intended_game_path": f"res://assets/generated/cinematic/{name}.glb",
        "review_status": "pending_visual_rig_animation_and_android_review",
        "validation": {"meshes": meshes, "materials": materials, "bytes": size},
        "pipeline": "external authoring/capture -> Blender cleanup/export -> GLB validation -> incoming review",
        "notes": "Incoming assets are not automatically enabled in gameplay scenes. Verify source, model, texture, font and dependency licenses separately."
    }
    sidecar = destination.with_name(destination.name + ".asset.json")
    sidecar.write_text(json.dumps(manifest, indent=2) + "\n", encoding="utf-8")
    print(f"STAGED={destination.relative_to(ROOT)}")
    print(f"MANIFEST={sidecar.relative_to(ROOT)}")
    print("NEXT=push the development branch to run AI Asset Intake and Validation; promote only after visual, rig, animation, Godot and Android review.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
