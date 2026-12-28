#!/usr/bin/env python3
"""Run TripoSR on an image and copy the generated mesh into the Godot project."""
from pathlib import Path
import argparse, shutil, subprocess, sys, time
ROOT = Path(__file__).resolve().parents[1]
def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('image', type=Path)
    ap.add_argument('--out', type=Path, default=ROOT/'generated')
    args = ap.parse_args()
    repo = ROOT/'tools'/'TripoSR'
    runner = repo/'run.py'
    if not runner.exists():
        sys.exit('TripoSR not installed. Follow tools/README_TRIPOSR.md first.')
    if not args.image.exists(): sys.exit(f'Image not found: {args.image}')
    stamp = time.time()
    subprocess.run([sys.executable, str(runner), str(args.image.resolve()), '--output-dir', str(args.out.resolve())], cwd=repo, check=True)
    objs = sorted(args.out.rglob('*.obj'), key=lambda p:p.stat().st_mtime, reverse=True)
    if not objs or objs[0].stat().st_mtime < stamp:
        sys.exit('TripoSR finished but no new OBJ was found. Check its output log.')
    print(f'Mesh ready for Godot import: {objs[0]}')
if __name__ == '__main__': main()
