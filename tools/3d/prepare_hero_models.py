#!/usr/bin/env python3
"""Generate textured GLB hero meshes from the two separately supplied reference images."""
from __future__ import annotations
import argparse
import subprocess
import sys
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUTPUT_ROOT = ROOT / "assets" / "characters" / "generated"
HEROES = ("youssef", "togeet")

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("youssef_image", type=Path, help="Separate full-body Youssef reference image")
    parser.add_argument("togeet_image", type=Path, help="Separate full-body Togeet reference image")
    parser.add_argument("--triposr-dir", type=Path, default=ROOT / ".tools" / "TripoSR", help="Path to official TripoSR checkout")
    parser.add_argument("--device", default="cuda:0", help="cuda:0 or cpu")
    parser.add_argument("--texture-resolution", type=int, default=1024)
    parser.add_argument("--mc-resolution", type=int, default=256)
    args = parser.parse_args()

    run_py = args.triposr_dir / "run.py"
    if not run_py.is_file():
        parser.error(f"TripoSR not found at {run_py}. Follow tools/3d/README.md first.")

    for hero, image_arg in zip(HEROES, (args.youssef_image, args.togeet_image)):
        reference = image_arg.expanduser().resolve()
        if not reference.is_file():
            parser.error(f"{hero} reference image not found: {reference}")
        out_dir = OUTPUT_ROOT / hero
        out_dir.mkdir(parents=True, exist_ok=True)
        source_path = out_dir / "source.png"
        with Image.open(reference) as source:
            source.convert("RGB").save(source_path)
        command = [
            sys.executable, str(run_py), str(source_path),
            "--output-dir", str(out_dir / "triposr-output"),
            "--device", args.device,
            "--mc-resolution", str(args.mc_resolution),
            "--model-save-format", "glb",
            "--bake-texture",
            "--texture-resolution", str(args.texture_resolution),
        ]
        print(f"Generating {hero} from {source_path}", flush=True)
        subprocess.run(command, check=True)
        generated = out_dir / "triposr-output" / "0" / "mesh.glb"
        if not generated.is_file():
            raise FileNotFoundError(f"TripoSR completed without expected GLB: {generated}")
        final_path = out_dir / f"{hero}.glb"
        generated.replace(final_path)
        print(f"Created {final_path}", flush=True)

    print("Both GLBs generated. Inspect in Godot/Blender, then rig and optimize before gameplay integration.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
