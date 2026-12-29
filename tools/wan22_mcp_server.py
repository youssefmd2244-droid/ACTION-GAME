#!/usr/bin/env python3
"""Local MCP bridge from ACTION-GAME to the hosted WAN 2.2 Gradio Space.

The game itself never calls this server. It is an offline content-production tool:
MCP client -> this bridge -> Hugging Face WAN 2.2 -> reviewed MP4 in the repo.
"""
from __future__ import annotations

import json
import logging
import os
import time
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

from gradio_client import Client, handle_file
from mcp.server.fastmcp import FastMCP

ROOT = Path(__file__).resolve().parents[1]
OUTPUT_DIR = ROOT / "assets" / "wan22" / "cinematics" / "generated"
CHARACTERS = {
    "youssef": {
        "reference": ROOT / "assets/wan22/characters/youssef/reference/youssef.jpg",
        "default_prompt": (
            "A young man walks confidently through a cinematic Cairo street at night, "
            "turns naturally toward the camera, then continues walking. Preserve the exact "
            "face, hairstyle, glasses, clothing, body proportions and identity from the "
            "reference image. Realistic movement, stable identity, grounded action-film camera."
        ),
    },
    "togit": {
        "reference": ROOT / "assets/wan22/characters/togit/reference/togeet.jpg",
        "default_prompt": (
            "A masked character wearing the exact white crocheted balaclava moves naturally "
            "through a cinematic Cairo alley and looks toward the camera. Preserve the exact "
            "mask, clothing, colors, proportions and identity from the reference image. "
            "Realistic movement, stable identity, cinematic action-film camera."
        ),
    },
}
NEGATIVE_PROMPT = (
    "different person, changed face, changed mask, changed glasses, changed clothes, "
    "changed body proportions, extra fingers, deformed hands, duplicate person, "
    "text, watermark, flicker, morphing, low quality, cartoon, plastic skin"
)

logging.basicConfig(level=logging.INFO)
log = logging.getLogger("action-game-wan22")
mcp = FastMCP("ACTION-GAME WAN 2.2")


def _find_local_file(value: Any) -> Path | None:
    """Find a local file path in the Gradio result structure."""
    if isinstance(value, str):
        candidate = Path(value)
        return candidate if candidate.is_file() else None
    if isinstance(value, dict):
        for key in ("path", "video", "name", "value"):
            if key in value:
                found = _find_local_file(value[key])
                if found:
                    return found
    if isinstance(value, (list, tuple)):
        for item in value:
            found = _find_local_file(item)
            if found:
                return found
    return None


@mcp.tool()
def wan22_list_characters() -> list[dict[str, str]]:
    """List the approved hero reference images available to WAN 2.2."""
    result = []
    for name, data in CHARACTERS.items():
        ref = data["reference"]
        result.append({
            "character": name,
            "reference": str(ref.relative_to(ROOT)),
            "available": str(ref.is_file()).lower(),
        })
    return result


@mcp.tool()
def wan22_generate_cinematic(
    character: str,
    prompt: str = "",
    duration_seconds: float = 2.0,
    seed: int = 42,
    confirm_gpu_quota: bool = False,
) -> dict[str, Any]:
    """Generate one short image-to-video cinematic using WAN 2.2.

    Args:
        character: Approved hero key: 'youssef' or 'togit'.
        prompt: Motion and camera description. Leave blank for the hero default.
        duration_seconds: Must be 2.0, 2.5, or 3.0 seconds to limit shared GPU use.
        seed: Fixed integer seed for reproducible comparisons.
        confirm_gpu_quota: Must be true to submit a job; WAN 2.2 uses Hugging Face GPU quota.
    """
    if not confirm_gpu_quota:
        return {
            "status": "confirmation_required",
            "message": "No GPU job was submitted. Set confirm_gpu_quota=true to spend Hugging Face GPU quota.",
        }
    if character not in CHARACTERS:
        raise ValueError("character must be 'youssef' or 'togit'")
    if duration_seconds not in (2.0, 2.5, 3.0):
        raise ValueError("duration_seconds must be 2.0, 2.5, or 3.0")
    if not isinstance(seed, int) or seed < 0:
        raise ValueError("seed must be a non-negative integer")

    token = os.environ.get("HF_TOKEN", "").strip()
    if not token:
        raise RuntimeError("HF_TOKEN is missing. Set it in the MCP server environment; never commit it.")
    reference = CHARACTERS[character]["reference"]
    if not reference.is_file():
        raise FileNotFoundError(f"Approved reference image not found: {reference}")

    final_prompt = prompt.strip() or CHARACTERS[character]["default_prompt"]
    log.info("Connecting to WAN 2.2 ZeroGPU Space for %s", character)
    client = Client(
        "zerogpu-aoti/wan2-2-fp8da-aoti-faster",
        token=token,
        verbose=False,
    )
    job = client.submit(
        handle_file(str(reference)),
        final_prompt,
        6,
        NEGATIVE_PROMPT,
        float(duration_seconds),
        1,
        1,
        seed,
        False,
        api_name="/generate_video",
    )

    while not job.done():
        log.info("WAN 2.2 job status: %s", job.status())
        time.sleep(3)

    result = job.result()
    source = _find_local_file(result)
    if source is None:
        raise RuntimeError(f"WAN 2.2 returned no local video file. Raw result: {result!r}")

    OUTPUT_DIR.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    stem = f"{character}_{stamp}_seed{seed}"
    video_path = OUTPUT_DIR / f"{stem}.mp4"
    metadata_path = OUTPUT_DIR / f"{stem}.json"
    video_path.write_bytes(source.read_bytes())

    metadata = {
        "provider": "Hugging Face ZeroGPU",
        "space": "zerogpu-aoti/wan2-2-fp8da-aoti-faster",
        "model_family": "WAN 2.2",
        "character": character,
        "reference_image": str(reference.relative_to(ROOT)),
        "prompt": final_prompt,
        "negative_prompt": NEGATIVE_PROMPT,
        "duration_seconds": float(duration_seconds),
        "steps": 6,
        "seed": seed,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "review_status": "unreviewed",
        "video_file": str(video_path.relative_to(ROOT)),
    }
    metadata_path.write_text(json.dumps(metadata, ensure_ascii=False, indent=2), encoding="utf-8")
    return {
        "status": "completed",
        "video": str(video_path.relative_to(ROOT)),
        "metadata": str(metadata_path.relative_to(ROOT)),
        "review_status": "unreviewed",
        "message": "Generation finished. Review identity, motion, artifacts and licensing before using this clip in the game.",
    }


@mcp.tool()
def wan22_recent_outputs(limit: int = 10) -> list[dict[str, Any]]:
    """List recent WAN 2.2 cinematic outputs and their review status."""
    if limit < 1 or limit > 50:
        raise ValueError("limit must be between 1 and 50")
    if not OUTPUT_DIR.exists():
        return []
    results = []
    for meta_file in sorted(OUTPUT_DIR.glob("*.json"), key=lambda p: p.stat().st_mtime, reverse=True)[:limit]:
        try:
            results.append(json.loads(meta_file.read_text(encoding="utf-8")))
        except (OSError, json.JSONDecodeError):
            continue
    return results


if __name__ == "__main__":
    mcp.run(transport="stdio")
