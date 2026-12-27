# AI Art / 3D Asset Intake — CAIRO SHADOWS

This is an isolated intake lane on `feature/cloud-3d-asset-pipeline`. It does not modify `main`, replace player scripts, or automatically copy generated assets into playable scenes.

## What is connected today

- Magnific is available in ChatGPT. A free 1k concept image was requested for the Cairo street art direction. Concept images are references only, not meshes or game-ready textures.
- fal is available as a ChatGPT media tool. Model selection and free-only generation must be checked per task; this does not imply a GitHub Actions connection.
- Blender + glTF Transform run on temporary GitHub Actions CPU runners for inspection/validation. They are not a persistent GPU server.
- The existing `blender-cloud.yml` workflow remains the Blender/Quaternius CC0 validation lane.
- An optional Gemini Interactions API smoke-test workflow exists at `.github/workflows/gemini-connection-check.yml`. It tests text generation with `gemini-helium`; it does not generate or import game assets.

## GPU hosting reality

Hugging Face ZeroGPU offers limited free GPU execution for Gradio Spaces, but its documented compatibility is Gradio-only, not a general ComfyUI server or SSH machine. Free personal accounts can host up to two ZeroGPU Spaces if eligible; the daily GPU quota is limited. Therefore this project does **not** claim ZeroGPU is a drop-in ComfyUI host. Railway/GitHub-hosted runners are not treated as free GPU capacity.

A genuine ComfyUI endpoint requires a compatible hosted GPU runtime and its own secure access token/URL. No endpoint has been connected or smoke-tested yet.

## Bring generated assets into the validation lane

1. Export/download an approved asset from Magnific or fal.
2. Add it under `assets/incoming/` on this experimental branch only.
3. Add a sidecar named exactly like the asset plus `.asset.json`. Example: `hero.glb.asset.json`.
4. Fill this JSON shape and confirm the actual license/terms before shipping:

```json
{
  "provider": "Magnific or fal or other",
  "source": "original creation URL or source identifier",
  "license": "confirmed license / applicable provider terms",
  "intended_game_path": "res://assets/models/hero.glb"
}
```

5. Push the files. `.github/workflows/ai-asset-intake.yml` checks provenance, validates GLB/glTF, attempts a Blender import, and stores reports as a workflow artifact.
6. A human review is still required for visual quality, rig, animation clips, PBR maps, scale, collisions, file size, Godot import and Android performance. Passing CI is not proof of playable integration.

## API secrets

No API key is stored in this repository. The optional Gemini smoke test requires a GitHub Actions repository secret named `GEMINI_API_KEY`; configure it under **Settings → Secrets and variables → Actions**. See `docs/API_SECRETS_SETUP.md`.

The Gemini key is used only for the text-only Interactions API check. It is not used for asset generation, Blender, Poly Haven, or the game's runtime. Never commit keys in source files or workflow YAML.

Potential future secret names such as `MAGNIFIC_API_KEY`, `FAL_KEY`, and a separate `COMFYUI_API_URL` / `COMFYUI_API_TOKEN` must not be created until the matching provider workflow is implemented and tested. Do not create empty or fake secrets.

## Safety / acceptance gates

- Work only on `feature/cloud-3d-asset-pipeline`.
- Do not merge to `main` or replace the current APK automatically.
- Never ship an asset with unknown licensing.
- Keep generated images, GLBs, animations and video as distinct asset types.
- Never treat generated video or a concept image as a controllable 3D character.
