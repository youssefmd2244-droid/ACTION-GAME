#!/usr/bin/env python3
"""Generate separate textured 3D meshes for Youssef and Togeet from the supplied reference image.

Requires the official TripoSR checkout and its Python dependencies. The source image is
not modified. Generated GLBs are written inside the Godot project for automatic import.
"""
from __future__ import annotations
import argparse
import subprocess
import sys
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
OUTPUT_ROOT = ROOT / "assets" / "characters" / "generated"
# Bounding boxes for the first full-body Youssef and first full-body masked Togeet
# in the 1536x1024 reference image supplied in the project discussion.
REFERENCE_SIZE = (1536, 1024)
CROPS = {
    "youssef": (28, 12, 355, 1010),
    "togeet": (930, 35, 1295, 1010),
}

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("reference", type=Path, help="Path to the supplied combined character reference image")
    parser.add_argument("--triposr-dir", type=Path, default=ROOT / ".tools" / "TripoSR", help="Path to official TripoSR checkout")
    parser.add_argument("--device", default="cuda:0", help="cuda:0 or cpu")
    parser.add_argument("--texture-resolution", type=int, default=1024)
    parser.add_argument("--mc-resolution", type=int, default=256)
    args = parser.parse_args()

    run_py = args.triposr_dir / "run.py"
    if not run_py.is_file():
        parser.error(f"TripoSR not found at {run_py}. Follow tools/3d/README.md first.")
    reference = args.reference.expanduser().resolve()
    if not reference.is_file():
        parser.error(f"Reference image not found: {reference}")

    with Image.open(reference) as source:
        if source.size != REFERENCE_SIZE:
            parser.error(f"Expected the supplied 1536x1024 reference image, got {source.size}. Update CROPS for a different image.")
        source = source.convert("RGB")
        for name, bounds in CROPS.items():
            out_dir = OUTPUT_ROOT / name
            out_dir.mkdir(parents=True, exist_ok=True)
            crop_path = out_dir / "source.png"
            source.crop(bounds).save(crop_path)
            command = [
                sys.executable, str(run_py), str(crop_path),
                "--output-dir", str(out_dir / "triposr-output"),
                "--device", args.device,
                "--mc-resolution", str(args.mc_resolution),
                "--model-save-format", "glb",
                "--bake-texture",
                "--texture-resolution", str(args.texture_resolution),
            ]
            print("Running:", " ".join(map(str, command)), flush=True)
            subprocess.run(command, check=True)
            generated = out_dir / "triposr-output" / "0" / "mesh.glb"
            if not generated.is_file():
                raise FileNotFoundError(f"TripoSR completed without expected GLB: {generated}")
            final_path = out_dir / f"{name}.glb"
            generated.replace(final_path)
            print(f"Created {final_path}", flush=True)
    print("Import the two GLB files into Godot; then create/retarget humanoid skeletons and gameplay animations.")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
