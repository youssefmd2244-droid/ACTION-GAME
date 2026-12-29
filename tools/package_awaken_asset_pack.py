#!/usr/bin/env python3
"""Package generated Cairo Shadows FBX characters for optional Awaken preview import.

This is an asset hand-off only. It does not convert the Unreal project, gameplay,
Blueprints, C++ classes, or Android build into an Awaken project.
"""
from __future__ import annotations

import argparse
import json
from pathlib import Path
from zipfile import ZIP_DEFLATED, ZipFile

SUPPORTED = {".fbx", ".glb", ".gltf", ".obj"}


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--input", required=True, type=Path)
    parser.add_argument("--output", required=True, type=Path)
    args = parser.parse_args()

    source = args.input.resolve()
    output = args.output.resolve()
    if not source.is_dir():
        raise SystemExit(f"Input asset directory does not exist: {source}")

    assets = sorted(
        p for p in source.rglob("*")
        if p.is_file() and p.suffix.lower() in SUPPORTED
    )
    if not assets:
        raise SystemExit(f"No supported 3D assets found under: {source}")

    manifest = {
        "project": "Cairo Shadows",
        "purpose": "Optional Awaken browser preview asset pack",
        "asset_count": len(assets),
        "assets": [p.name for p in assets],
        "limitations": [
            "This pack contains exported 3D assets only.",
            "It is not a converted Unreal project or a replacement game runtime.",
            "Unreal gameplay code, Blueprints, maps, and Android packaging are not included.",
            "Check imported skeletons and animation clips in Awaken before relying on them."
        ],
    }
    readme = (
        "# Cairo Shadows — Awaken Preview Assets\n\n"
        "This archive contains generated character model exports for optional "
        "inspection in the Awaken browser editor. Import this ZIP as an asset "
        "archive or import the FBX files individually.\n\n"
        "**Important:** this is not the playable Unreal game. It does not contain "
        "the UE5 C++ gameplay, Blueprints, saved UE maps, or Android APK. "
        "Unreal remains the authoritative game engine. Verify rigging and "
        "animation after import; do not assume complete feature parity.\n"
    )

    output.parent.mkdir(parents=True, exist_ok=True)
    with ZipFile(output, "w", compression=ZIP_DEFLATED) as archive:
        for asset in assets:
            archive.write(asset, arcname=f"Assets/{asset.name}")
        archive.writestr("README-AWAKEN.md", readme)
        archive.writestr(
            "manifest.json",
            json.dumps(manifest, indent=2, ensure_ascii=False) + "\n",
        )

    print(f"Created {output} with {len(assets)} 3D asset(s)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
