"""Private Hugging Face Space exposing WAN 2.2 as remote MCP tools.

Keep this Space private: the MCP endpoint uses the caller's Hugging Face token.
The Space runtime also needs HF_TOKEN with read access to the upstream WAN Space.
"""
from __future__ import annotations

import json
import os
import tempfile
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

import gradio as gr
from gradio_client import Client, handle_file

WAN_SPACE = "zerogpu-aoti/wan2-2-fp8da-aoti-faster"
RAW_ROOT = (
    "https://raw.githubusercontent.com/youssefmd2244-droid/"
    "ACTION-GAME/feature/wan22-comfy-cloud-mcp/assets/wan22/characters"
)
CHARACTERS = {
    "youssef": {
        "reference": f"{RAW_ROOT}/youssef/reference/youssef.jpg",
        "default_prompt": (
            "A young Egyptian man walks confidently through a cinematic Cairo street "
            "at night, takes three natural steps, briefly turns his head toward the "
            "camera, then continues walking. Preserve the exact face, hairstyle, "
            "glasses, clothing, body proportions and identity from the reference image. "
            "Natural human motion, stable identity, realistic cinematic action-film camera."
        ),
    },
    "togit": {
        "reference": f"{RAW_ROOT}/togit/reference/togeet.jpg",
        "default_prompt": (
            "A masked character wearing the exact white crocheted balaclava walks "
            "naturally through a cinematic Cairo alley and looks toward the camera. "
            "Preserve the exact mask, clothing, colors, proportions and identity from "
            "the reference image. Natural motion, stable identity, cinematic camera."
        ),
    },
}
NEGATIVE_PROMPT = (
    "different person, changed face, changed mask, changed glasses, changed clothes, "
    "changed body proportions, extra fingers, deformed hands, duplicate person, text, "
    "watermark, flicker, morphing, low quality, cartoon, plastic skin"
)


def wan22_list_characters() -> list[dict[str, str]]:
    """List approved character keys and their fixed reference image URLs."""
    return [
        {"character": key, "reference": item["reference"]}
        for key, item in CHARACTERS.items()
    ]


def _find_video_file(value: Any) -> Path | None:
    if isinstance(value, str):
        candidate = Path(value)
        return candidate if candidate.is_file() else None
    if isinstance(value, dict):
        for key in ("path", "video", "name", "value"):
            if key in value:
                found = _find_video_file(value[key])
                if found:
                    return found
    if isinstance(value, (list, tuple)):
        for item in value:
            found = _find_video_file(item)
            if found:
                return found
    return None


def wan22_generate_cinematic(
    character: str,
    prompt: str = "",
    duration_seconds: float = 2.0,
    seed: float = 42,
    confirm_gpu_quota: bool = False,
) -> tuple[str | None, dict[str, Any]]:
    """Generate one short image-to-video clip with WAN 2.2.

    Args:
        character: Choose 'youssef' or 'togit'.
        prompt: Optional motion and camera direction; blank uses the safe default.
        duration_seconds: Choose 2.0, 2.5, or 3.0 seconds.
        seed: Non-negative integer used for repeatable comparisons.
        confirm_gpu_quota: Must be true before a ZeroGPU job is submitted.
    Returns:
        The generated MP4 file and a JSON provenance record.
    """
    if not confirm_gpu_quota:
        return None, {
            "status": "confirmation_required",
            "message": "No GPU job submitted. Set confirm_gpu_quota=true to use Hugging Face GPU quota.",
        }
    if character not in CHARACTERS:
        raise gr.Error("character must be 'youssef' or 'togit'.")
    if duration_seconds not in (2.0, 2.5, 3.0):
        raise gr.Error("duration_seconds must be 2.0, 2.5, or 3.0.")
    if int(seed) != seed or seed < 0:
        raise gr.Error("seed must be a non-negative integer.")
    seed = int(seed)

    token = os.environ.get("HF_TOKEN", "").strip()
    if not token:
        raise gr.Error("The Space owner must add HF_TOKEN in Space Settings > Variables and secrets.")

    character_data = CHARACTERS[character]
    final_prompt = prompt.strip() or character_data["default_prompt"]
    client = Client(WAN_SPACE, token=token, verbose=False)
    job = client.submit(
        handle_file(character_data["reference"]),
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
    result = job.result()
    video_path = _find_video_file(result)
    if video_path is None:
        raise gr.Error(f"WAN 2.2 returned no local video file. Result: {result!r}")

    output_dir = Path(tempfile.gettempdir()) / "action_game_wan22"
    output_dir.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    destination = output_dir / f"{character}_{stamp}_seed{seed}.mp4"
    destination.write_bytes(video_path.read_bytes())

    metadata = {
        "status": "completed",
        "provider": "Hugging Face ZeroGPU",
        "space": WAN_SPACE,
        "model_family": "WAN 2.2",
        "character": character,
        "reference_image": character_data["reference"],
        "prompt": final_prompt,
        "negative_prompt": NEGATIVE_PROMPT,
        "duration_seconds": float(duration_seconds),
        "steps": 6,
        "seed": seed,
        "generated_at_utc": datetime.now(timezone.utc).isoformat(),
        "review_status": "unreviewed",
        "video_file": destination.name,
        "next_step": "Review identity, anatomy, temporal stability and artifacts before importing into Godot.",
    }
    return str(destination), metadata


with gr.Blocks(title="ACTION-GAME | WAN 2.2 MCP") as demo:
    gr.Markdown(
        "# ACTION-GAME — WAN 2.2 Cinematic Studio\n"
        "Private MCP tools for short, pre-generated cinematic assets. "
        "The game itself never depends on this service at runtime."
    )
    with gr.Tab("Generate"):
        character = gr.Dropdown(
            choices=list(CHARACTERS.keys()), value="youssef", label="Character"
        )
        prompt = gr.Textbox(label="Motion prompt (optional)", lines=4)
        duration = gr.Dropdown(
            choices=[2.0, 2.5, 3.0], value=2.0, label="Duration (seconds)"
        )
        seed = gr.Number(value=42, precision=0, label="Seed")
        confirm = gr.Checkbox(
            value=False, label="I confirm this job may consume my Hugging Face GPU quota"
        )
        generate = gr.Button("Generate with WAN 2.2", variant="primary")
        video = gr.Video(label="Generated MP4")
        metadata = gr.JSON(label="Generation metadata")
        generate.click(
            wan22_generate_cinematic,
            inputs=[character, prompt, duration, seed, confirm],
            outputs=[video, metadata],
            api_name="wan22_generate_cinematic",
        )
    with gr.Tab("Characters"):
        character_list = gr.JSON(label="Available identity references")
        refresh = gr.Button("List characters")
        refresh.click(
            wan22_list_characters,
            inputs=[],
            outputs=character_list,
            api_name="wan22_list_characters",
        )

if __name__ == "__main__":
    demo.launch(server_name="0.0.0.0", server_port=7860, mcp_server=True)
