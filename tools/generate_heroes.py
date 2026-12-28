#!/usr/bin/env python3
"""Generate draft Youssef/Togeet meshes with TripoSR, then rig/export GLB with Blender."""
from __future__ import annotations
import argparse, shutil, subprocess, sys, time
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
TRIPOSR = ROOT / "tools" / "TripoSR"
BLENDER_SCRIPT = ROOT / "tools" / "blender_rig_export.py"
HEROES = {
    "youssef": {"image": ROOT / "assets/references/generation_inputs/youssef.jpg",
                "name": "hero_burgundy", "glb": ROOT / "generated/hero_burgundy.glb"},
    "togeet": {"image": ROOT / "assets/references/generation_inputs/togeet.jpg",
               "name": "hero_masked", "glb": ROOT / "generated/hero_masked.glb"},
}

def generate(hero: dict, blender: str, skip_rig: bool) -> None:
    runner = TRIPOSR / "run.py"
    if not runner.is_file():
        raise SystemExit("TripoSR missing. Clone https://github.com/VAST-AI-Research/TripoSR into tools/TripoSR")
    image = hero["image"]
    if not image.is_file():
        raise SystemExit(f"Missing source photo: {image}")
    output = ROOT / "generated/triposr" / hero["name"]
    output.mkdir(parents=True, exist_ok=True)
    started = time.time()
    subprocess.run([sys.executable, str(runner), str(image), "--output-dir", str(output)],
                   cwd=TRIPOSR, check=True)
    meshes = sorted(output.rglob("*.obj"), key=lambda p: p.stat().st_mtime, reverse=True)
    fresh = [p for p in meshes if p.stat().st_mtime >= started - 2]
    if not fresh:
        raise SystemExit(f"TripoSR produced no OBJ for {hero['name']}")
    obj = fresh[0]
    draft = output / f"{hero['name']}.obj"
    if obj != draft:
        shutil.copy2(obj, draft)
    for sidecar in obj.parent.iterdir():
        if sidecar.is_file() and sidecar != obj and sidecar.suffix.lower() in {".mtl", ".png", ".jpg", ".jpeg"}:
            shutil.copy2(sidecar, output / sidecar.name)
    print(f"[OK] Draft mesh: {draft}")
    if skip_rig:
        return
    if not shutil.which(blender):
        print("[STOP] Blender not found. OBJ draft is ready; install Blender and rerun.")
        return
    hero["glb"].parent.mkdir(parents=True, exist_ok=True)
    subprocess.run([blender, "--background", "--python", str(BLENDER_SCRIPT), "--",
                    "--input", str(draft), "--output", str(hero["glb"]), "--character", hero["name"]],
                   check=True)
    print(f"[OK] Rigged draft GLB: {hero['glb']}")

def main() -> None:
    p = argparse.ArgumentParser(description=__doc__)
    p.add_argument("--hero", choices=["youssef", "togeet", "both"], default="both")
    p.add_argument("--blender", default="blender")
    p.add_argument("--skip-rig", action="store_true")
    args = p.parse_args()
    selected = HEROES if args.hero == "both" else {args.hero: HEROES[args.hero]}
    for name, hero in selected.items():
        print(f"\n=== Generating {name} ===")
        generate(hero, args.blender, args.skip_rig)

if __name__ == "__main__":
    main()
