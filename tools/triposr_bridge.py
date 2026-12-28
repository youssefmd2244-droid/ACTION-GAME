#!/usr/bin/env python3
"""Run TripoSR for a single isolated character reference and collect its OBJ output.

This creates a draft mesh only. It does not produce a clean humanoid rig or a
production-ready GLB; finish the mesh and skin it in Blender before gameplay use.
"""
from __future__ import annotations

import argparse
import shutil
import subprocess
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TRIPOSR = ROOT / "tools" / "TripoSR"


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("image", type=Path, help="One isolated character photo")
    parser.add_argument("--name", default="hero_burgundy", help="Output asset name")
    parser.add_argument("--out", type=Path, default=ROOT / "generated")
    args = parser.parse_args()

    runner = TRIPOSR / "run.py"
    if not runner.is_file():
        parser.error("TripoSR is not installed. See tools/README_TRIPOSR.md.")
    source = args.image if args.image.is_absolute() else ROOT / args.image
    if not source.is_file():
        parser.error(f"Image not found: {source}")

    output_dir = args.out if args.out.is_absolute() else ROOT / args.out
    output_dir.mkdir(parents=True, exist_ok=True)
    started = time.time()
    subprocess.run(
        [sys.executable, str(runner), str(source.resolve()),
         "--output-dir", str(output_dir.resolve())],
        cwd=TRIPOSR,
        check=True,
    )

    meshes = sorted(output_dir.rglob("*.obj"),
                    key=lambda item: item.stat().st_mtime, reverse=True)
    fresh = [mesh for mesh in meshes if mesh.stat().st_mtime >= started - 2]
    if not fresh:
        raise SystemExit("TripoSR finished but no new OBJ was found.")

    destination = output_dir / args.name
    destination.mkdir(parents=True, exist_ok=True)
    mesh = fresh[0]
    shutil.copy2(mesh, destination / f"{args.name}.obj")
    for companion in mesh.parent.iterdir():
        if companion.is_file() and companion != mesh:
            shutil.copy2(companion, destination / companion.name)

    print(f"Draft OBJ: {destination / (args.name + '.obj')}")
    print("Next: clean and rig in Blender, export GLB, then save it as:")
    print("  generated/hero_burgundy.glb  (Youssef)")
    print("  generated/hero_masked.glb    (Togeet)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
