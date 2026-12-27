#!/usr/bin/env python3
"""Require provenance sidecars for incoming binary game assets."""
import json
from pathlib import Path
import sys

root = Path("assets/incoming")
if not root.exists():
    print("assets/incoming does not exist yet; no assets to validate.")
    raise SystemExit(0)

assets = sorted(p for p in root.rglob("*") if p.is_file() and p.suffix.lower() in {".glb", ".gltf", ".fbx", ".blend", ".png", ".jpg", ".jpeg", ".webp", ".tif", ".tiff"})
errors = []
for asset in assets:
    if asset.name.endswith(".asset.json"):
        continue
    sidecar = asset.with_name(asset.name + ".asset.json")
    if not sidecar.is_file():
        errors.append(f"{asset}: missing {sidecar.name}")
        continue
    try:
        data = json.loads(sidecar.read_text(encoding="utf-8"))
    except Exception as exc:
        errors.append(f"{sidecar}: invalid JSON ({exc})")
        continue
    for key in ("provider", "source", "license", "intended_game_path"):
        if not isinstance(data.get(key), str) or not data[key].strip():
            errors.append(f"{sidecar}: required non-empty field '{key}'")
    if data.get("license", "").strip().lower() in {"unknown", "tbd", "n/a"}:
        errors.append(f"{sidecar}: license must be confirmed before shipping")

if errors:
    print("\n".join(errors), file=sys.stderr)
    raise SystemExit(1)
print(f"Provenance check passed for {len(assets)} incoming asset(s).")
