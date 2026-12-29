#!/usr/bin/env python3
"""Review-gated WAN MP4 -> Godot Ogg Theora import pipeline."""
from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
APPROVED_DIR = ROOT / "assets/wan22/cinematics/approved"
MANIFEST = ROOT / "assets/wan22/cinematics/approved_manifest.json"
SCENE_ID = re.compile(r"^[a-z0-9][a-z0-9_-]{1,47}$")


def probe(path: Path) -> dict:
    executable = shutil.which("ffprobe")
    if not executable:
        raise RuntimeError("ffprobe is required. Install FFmpeg and ensure ffprobe is on PATH.")
    raw = subprocess.check_output(
        [executable, "-v", "error", "-show_streams", "-show_format", "-of", "json", str(path)],
        text=True,
    )
    data = json.loads(raw)
    video = next((stream for stream in data.get("streams", []) if stream.get("codec_type") == "video"), None)
    if not video:
        raise RuntimeError("Input has no video stream.")
    width, height = int(video.get("width", 0)), int(video.get("height", 0))
    duration = float(data.get("format", {}).get("duration", 0))
    if width < 2 or height < 2 or duration <= 0 or duration > 30:
        raise RuntimeError(f"Unsafe or invalid clip dimensions/duration: {width}x{height}, {duration}s")
    return {"width": width, "height": height, "duration_seconds": round(duration, 3),
            "video_codec": video.get("codec_name"), "fps": video.get("r_frame_rate")}


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, help="WAN MP4 candidate")
    parser.add_argument("--scene-id", help="Stable scene key, e.g. youssef_intro")
    parser.add_argument("--character", choices=["youssef", "togit"], help="Character shown")
    parser.add_argument("--approve", action="store_true", help="Explicitly confirm visual review is complete")
    parser.add_argument("--check-only", action="store_true", help="Validate the approved manifest without converting")
    args = parser.parse_args()

    if args.check_only:
        if not MANIFEST.is_file():
            raise RuntimeError(f"Missing manifest: {MANIFEST}")
        data = json.loads(MANIFEST.read_text(encoding="utf-8"))
        if not isinstance(data, dict) or not isinstance(data.get("scenes", {}), dict):
            raise RuntimeError("Manifest must contain a scenes object.")
        for scene_id, item in data["scenes"].items():
            if not SCENE_ID.fullmatch(scene_id):
                raise RuntimeError(f"Invalid scene id: {scene_id}")
            relative = item.get("file", "")
            if not relative.startswith("res://assets/wan22/cinematics/approved/") or not relative.endswith(".ogv"):
                raise RuntimeError(f"Scene {scene_id} must reference an approved .ogv file.")
            if not (ROOT / relative.removeprefix("res://")).is_file():
                raise RuntimeError(f"Missing approved video for scene {scene_id}: {relative}")
        print(f"Approved cinematic manifest OK ({len(data['scenes'])} scenes).")
        return 0

    if not args.approve:
        raise RuntimeError("Refusing import: visually review the clip, then pass --approve.")
    if not args.input or not args.input.is_file() or not args.scene_id or not args.character:
        raise RuntimeError("--input, --scene-id and --character are required.")
    if not SCENE_ID.fullmatch(args.scene_id):
        raise RuntimeError("scene-id must use lowercase letters, numbers, '_' or '-'.")
    info = probe(args.input)

    APPROVED_DIR.mkdir(parents=True, exist_ok=True)
    output = APPROVED_DIR / f"{args.scene_id}.ogv"
    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        raise RuntimeError("ffmpeg is required. Install FFmpeg and ensure ffmpeg is on PATH.")
    subprocess.run(
        [ffmpeg, "-y", "-i", str(args.input), "-vf",
         "scale='min(1280,iw)':-2:flags=lanczos,fps=30,format=yuv420p",
         "-c:v", "libtheora", "-q:v", "6", "-c:a", "libvorbis", "-q:a", "4",
         "-an", str(output)],
        check=True,
    )

    manifest = json.loads(MANIFEST.read_text(encoding="utf-8")) if MANIFEST.exists() else {"version": 1, "scenes": {}}
    manifest["scenes"][args.scene_id] = {
        "file": f"res://assets/wan22/cinematics/approved/{output.name}",
        "character": args.character,
        "source_file": args.input.name,
        "review_status": "approved",
        "reviewed_at_utc": datetime.now(timezone.utc).isoformat(),
        "source_probe": info,
        "runtime_format": "Ogg Theora",
    }
    MANIFEST.write_text(json.dumps(manifest, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"Imported approved cinematic: {output.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
