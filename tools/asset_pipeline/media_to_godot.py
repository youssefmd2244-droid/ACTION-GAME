#!/usr/bin/env python3
"""Turn still images and videos into Godot-ready 2D/3D sprite assets.

Requires Pillow and ffmpeg. This is a deterministic, free CPU pipeline:
- still image -> optimized PNG + Sprite3D scene (camera-facing card)
- video -> sampled frames + atlas PNG + SpriteFrames/AnimatedSprite3D scene
It does not claim to reconstruct a true 3D mesh from a single image.
"""
from __future__ import annotations
import argparse
import json
import math
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

from PIL import Image

IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".bmp"}
VIDEO_EXTS = {".mp4", ".mov", ".mkv", ".webm", ".avi"}

def safe_name(value: str) -> str:
    return re.sub(r"[^A-Za-z0-9_-]+", "_", value).strip("_") or "media_asset"

def run(cmd: list[str]) -> None:
    subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)

def godot_scene_for_image(stem: str, png_name: str, resource_dir: str) -> str:
    tex_path = f"{resource_dir}/{png_name}"
    return f'''[gd_scene load_steps=2 format=3]

[ext_resource type="Texture2D" path="{tex_path}" id="1_texture"]

[node name="{stem}" type="Sprite3D"]
texture = ExtResource("1_texture")
billboard = 1
pixel_size = 0.01
'''
def convert_image(src: Path, out_root: Path, max_size: int, godot_root: str) -> dict:
    stem = safe_name(src.stem)
    dest = out_root / stem
    dest.mkdir(parents=True, exist_ok=True)
    with Image.open(src) as im:
        im = im.convert("RGBA")
        im.thumbnail((max_size, max_size), Image.Resampling.LANCZOS)
        png = dest / f"{stem}.png"
        im.save(png, "PNG", optimize=True)
        width, height = im.size
    (dest / f"{stem}.tscn").write_text(
        godot_scene_for_image(stem, png.name, f"{godot_root}/{stem}"), encoding="utf-8"
    )
    info = {"source": str(src), "kind": "image_billboard", "width": width, "height": height,
            "scene": f"{stem}/{stem}.tscn", "texture": f"{stem}/{png.name}",
            "note": "2.5D camera-facing Sprite3D card; not a reconstructed mesh."}
    (dest / "asset.json").write_text(json.dumps(info, indent=2), encoding="utf-8")
    return info

def convert_video(src: Path, out_root: Path, fps: float, max_width: int,
                  columns: int, godot_root: str) -> dict:
    stem = safe_name(src.stem)
    dest = out_root / stem
    dest.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix="godot_video_frames_") as tmp:
        pattern = str(Path(tmp) / "frame_%05d.png")
        vf = f"fps={fps},scale='min({max_width},iw)':-2:flags=lanczos"
        run(["ffmpeg", "-hide_banner", "-loglevel", "error", "-i", str(src),
             "-vf", vf, "-frames:v", "180", pattern])
        frames = sorted(Path(tmp).glob("frame_*.png"))
        if not frames:
            raise RuntimeError(f"No frames extracted from {src}")
        images = [Image.open(p).convert("RGBA") for p in frames]
        cell_w = max(im.width for im in images)
        cell_h = max(im.height for im in images)
        rows = math.ceil(len(images) / columns)
        atlas = Image.new("RGBA", (columns * cell_w, rows * cell_h), (0, 0, 0, 0))
        for i, im in enumerate(images):
            x, y = (i % columns) * cell_w, (i // columns) * cell_h
            atlas.alpha_composite(im, (x, y))
            im.close()
    atlas_name = f"{stem}_atlas.png"
    atlas.save(dest / atlas_name, "PNG", optimize=True)
    tex_path = f"{godot_root}/{stem}/{atlas_name}"
    lines = ['[gd_scene load_steps=' + str(len(frames) + 3) + ' format=3]', '',
             f'[ext_resource type="Texture2D" path="{tex_path}" id="1_atlas"]', '']
    frame_refs = []
    for i in range(len(frames)):
        sid = f"AtlasTexture_{i}"
        x, y = (i % columns) * cell_w, (i // columns) * cell_h
        lines += [f'[sub_resource type="AtlasTexture" id="{sid}"]',
                  'atlas = ExtResource("1_atlas")',
                  f'region = Rect2({x}, {y}, {cell_w}, {cell_h})', '']
        frame_refs.append(f'SubResource("{sid}")')
    lines += ['[sub_resource type="SpriteFrames" id="SpriteFrames_video"]',
              'animations = [{',
              '"frames": [' + ', '.join(frame_refs) + '],',
              '"loop": true,',
              '"name": &"default",',
              f'"speed": {fps}',
              '}]', '',
              f'[node name="{stem}" type="AnimatedSprite3D"]',
              'sprite_frames = SubResource("SpriteFrames_video")',
              'billboard = 1',
              'pixel_size = 0.01', '']
    (dest / f"{stem}.tscn").write_text("\n".join(lines), encoding="utf-8")
    info = {"source": str(src), "kind": "video_animated_billboard", "frames": len(frames),
            "fps": fps, "frame_size": [cell_w, cell_h], "atlas_columns": columns,
            "atlas_rows": rows, "scene": f"{stem}/{stem}.tscn",
            "texture": f"{stem}/{atlas_name}",
            "note": "AnimatedSprite3D billboard made from sampled video frames; not skeletal motion capture."}
    (dest / "asset.json").write_text(json.dumps(info, indent=2), encoding="utf-8")
    return info

def main() -> int:
    p = argparse.ArgumentParser()
    p.add_argument("--input", required=True)
    p.add_argument("--output", required=True)
    p.add_argument("--godot-root", default="res://assets/generated")
    p.add_argument("--fps", type=float, default=10.0)
    p.add_argument("--max-width", type=int, default=512)
    p.add_argument("--max-image-size", type=int, default=2048)
    p.add_argument("--columns", type=int, default=10)
    args = p.parse_args()
    source = Path(args.input)
    out = Path(args.output)
    out.mkdir(parents=True, exist_ok=True)
    if shutil.which("ffmpeg") is None:
        raise SystemExit("ffmpeg is required for video conversion")
    results = []
    for path in sorted(x for x in source.rglob("*") if x.is_file()):
        if path.suffix.lower() in IMAGE_EXTS:
            results.append(convert_image(path, out, args.max_image_size, args.godot_root))
        elif path.suffix.lower() in VIDEO_EXTS:
            results.append(convert_video(path, out, args.fps, args.max_width,
                                         args.columns, args.godot_root))
    (out / "import_manifest.json").write_text(json.dumps(results, indent=2), encoding="utf-8")
    print(f"Converted {len(results)} media file(s)")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
