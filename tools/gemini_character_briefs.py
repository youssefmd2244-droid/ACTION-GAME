#!/usr/bin/env python3
"""Analyze Youssef/Togeet reference photos with Gemini and save production briefs.

This is a vision/briefing stage only. It does not claim to create a 3D mesh.
Keep GEMINI_API_KEY in the environment; never commit credentials.
"""
from __future__ import annotations

import argparse
import base64
import json
import mimetypes
import os
import sys
import urllib.error
import urllib.request
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
DEFAULT_MODEL = os.environ.get("GEMINI_MODEL", "gemini-3.8-flash")
API_ROOT = "https://generativelanguage.googleapis.com/v1beta/models"

IDENTITIES = {
    "youssef": (
        "Youssef is the unmasked hero. Existing project reference notes describe "
        "black curly hair, visible facial features, a burgundy suit, white shirt, "
        "striped tie and dark glasses. Treat the supplied photo as authoritative; "
        "do not invent or overwrite details that are not visible."
    ),
    "togeet": (
        "Togeet is the masked hero. Existing project reference notes describe a "
        "light knitted face covering with eye opening, practical black clothing, "
        "gloves, restrained red accents and metal chains. Treat the supplied photo "
        "as authoritative; do not invent or overwrite details that are not visible."
    ),
}

SCHEMA = {
    "type": "OBJECT",
    "properties": {
        "character_id": {"type": "STRING"},
        "visible_identity": {"type": "ARRAY", "items": {"type": "STRING"}},
        "face_or_mask": {"type": "ARRAY", "items": {"type": "STRING"}},
        "hair_or_headwear": {"type": "ARRAY", "items": {"type": "STRING"}},
        "clothing_layers": {"type": "ARRAY", "items": {"type": "STRING"}},
        "materials_and_colors": {"type": "ARRAY", "items": {"type": "STRING"}},
        "body_proportions": {"type": "ARRAY", "items": {"type": "STRING"}},
        "distinctive_accessories": {"type": "ARRAY", "items": {"type": "STRING"}},
        "uncertain_or_hidden_details": {"type": "ARRAY", "items": {"type": "STRING"}},
        "modeling_notes": {"type": "ARRAY", "items": {"type": "STRING"}},
        "mobile_optimization_notes": {"type": "ARRAY", "items": {"type": "STRING"}},
    },
    "required": [
        "character_id", "visible_identity", "face_or_mask", "hair_or_headwear",
        "clothing_layers", "materials_and_colors", "body_proportions",
        "distinctive_accessories", "uncertain_or_hidden_details",
        "modeling_notes", "mobile_optimization_notes",
    ],
}

def analyze(character: str, image_path: Path, model: str) -> dict:
    if not image_path.is_file():
        raise FileNotFoundError(f"Reference image not found: {image_path}")
    mime = mimetypes.guess_type(image_path.name)[0] or "image/jpeg"
    encoded = base64.b64encode(image_path.read_bytes()).decode("ascii")
    prompt = f"""
You are the character-asset documentation artist for the Cairo Shadows game.
Analyze the attached real reference photo for {character.title()}.
Project identity notes (secondary to the actual pixels): {IDENTITIES[character]}

Return a precise, conservative visual specification for a 3D artist.
Only report features supported by the visible image. Do not guess the back,
hidden anatomy, exact age, ethnicity, or unseen clothing. Mark occluded/unknown
details explicitly under uncertain_or_hidden_details. Preserve facial identity,
silhouette, hairstyle/head covering, garment cut, seams, accessories and colors.
Separate observed facts from modeling suggestions. Avoid changing the person's
appearance or beautifying/stylizing them. The result is an asset brief, not a mesh.
"""
    body = {
        "contents": [{
            "role": "user",
            "parts": [
                {"text": prompt},
                {"inline_data": {"mime_type": mime, "data": encoded}},
            ],
        }],
        "generationConfig": {
            "temperature": 0.1,
            "maxOutputTokens": 1800,
            "responseMimeType": "application/json",
            "responseSchema": SCHEMA,
        },
    }
    url = f"{API_ROOT}/{model}:generateContent"
    request = urllib.request.Request(
        url,
        data=json.dumps(body).encode("utf-8"),
        headers={"Content-Type": "application/json", "x-goog-api-key": os.environ["GEMINI_API_KEY"]},
        method="POST",
    )
    try:
        with urllib.request.urlopen(request, timeout=90) as response:
            payload = json.loads(response.read().decode("utf-8"))
    except urllib.error.HTTPError as exc:
        detail = exc.read().decode("utf-8", errors="replace")[:1500]
        raise RuntimeError(f"Gemini API HTTP {exc.code}: {detail}") from exc
    parts = payload.get("candidates", [{}])[0].get("content", {}).get("parts", [])
    text = "".join(part.get("text", "") for part in parts)
    if not text.strip():
        raise RuntimeError("Gemini returned no text; check model access and safety feedback.")
    return json.loads(text)

def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--hero", choices=["youssef", "togeet", "both"], default="both")
    parser.add_argument("--youssef-image", type=Path,
                        default=ROOT / "assets/references/generation_inputs/youssef.jpg")
    parser.add_argument("--togeet-image", type=Path,
                        default=ROOT / "assets/references/generation_inputs/togeet.jpg")
    parser.add_argument("--model", default=DEFAULT_MODEL)
    parser.add_argument("--out", type=Path, default=ROOT / "generated/reference_briefs")
    args = parser.parse_args()

    if not os.environ.get("GEMINI_API_KEY"):
        parser.error("Set GEMINI_API_KEY in your shell/CI secret store; never put it in source.")
    selected = ["youssef", "togeet"] if args.hero == "both" else [args.hero]
    args.out.mkdir(parents=True, exist_ok=True)
    for hero in selected:
        photo = args.youssef_image if hero == "youssef" else args.togeet_image
        brief = analyze(hero, photo, args.model)
        target = args.out / f"{hero}.json"
        target.write_text(json.dumps(brief, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"[OK] {target.relative_to(ROOT) if target.is_relative_to(ROOT) else target}")
    return 0

if __name__ == "__main__":
    raise SystemExit(main())
