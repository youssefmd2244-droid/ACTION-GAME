# Gemini vision briefs for Cairo Shadows heroes

This optional stage uses the Gemini API key already provisioned by your environment to turn each isolated reference photo into a conservative, structured art brief. It helps the modeling stage preserve identity and clearly labels details that cannot be seen.

## Configure
Set these environment variables locally or as protected CI secrets (do not commit them):

```bash
export GEMINI_API_KEY="..."
# Optional; defaults to gemini-3.8-flash. Set a model enabled for your API project.
export GEMINI_MODEL="gemini-3.8-flash"
```

## Inputs
- `assets/references/generation_inputs/youssef.jpg`
- `assets/references/generation_inputs/togeet.jpg`

Each file should contain one clearly visible character. Use a separate photo per hero; do not upload a multi-person collage as one character. Keep private reference photos out of a public repository unless you have permission to publish them.

## Run

```bash
python tools/gemini_character_briefs.py --hero both
```

Optional one-character run:

```bash
python tools/gemini_character_briefs.py --hero youssef
python tools/gemini_character_briefs.py --hero togeet
```

Outputs are written to `generated/reference_briefs/youssef.json` and `generated/reference_briefs/togeet.json`.

## What this does — and does not do
- Uses Gemini vision to describe visible face/mask, hair/headwear, clothing, colors, proportions, accessories, and uncertainty.
- Produces structured JSON for a 3D artist or downstream generation workflow.
- Does **not** generate a mesh, textures, a skeleton, animation, or a GLB.
- Does **not** upload the photos to GitHub; images are sent to Google's Gemini API for analysis. Review Google's applicable data and retention terms before sending private images.
- The subsequent TripoSR/Blender workflow remains separate: see [README_TRIPOSR.md](README_TRIPOSR.md). A single-image mesh is only a draft and needs cleanup, proper skinning, animation review, and Godot/Android testing.

The API key is read only from `GEMINI_API_KEY` and sent in the HTTPS API header. Never print it, add it to command-line arguments, or commit it.
