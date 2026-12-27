# AI image and video generation toolchain

This project now has a provider registry at `tools/pipeline/ai_generation_providers.json`.

## What is actually connected in this ChatGPT session

- **Magnific (connected):** the current Free account snapshot reports 20 image generations and 2 video generations per day. The free video route is Grok Imagine 1.5, limited to 5 seconds at 720p. This quota can change; check the live catalog before every job. The integration is available to this chat, not a permanent API credential committed to GitHub.
- **fal.ai (connected):** the current account check lists no free models. Do not submit a paid job unless the exact cost is shown and the user approves it.

## Open-source engines and model repositories

| Component | Role | License / important condition |
|---|---|---|
| [ComfyUI](https://github.com/Comfy-Org/ComfyUI) | Node-based image/video/3D generation engine and API | GPL-3.0 for the engine; every model checkpoint has its own terms. Needs a separate GPU host. |
| [Wan2.2](https://github.com/Wan-Video/Wan2.2) | Text-to-video, image-to-video and animation | Official repository says Apache-2.0 for code and weights. Verify exact checkpoint and dependencies. |
| [LTX-2.5](https://github.com/Lightricks/LTX-2) | Multi-shot video with synchronized audio/video | Model weights use the LTX-2.x Community License; do not assume the code license also covers weights. |
| [Blender](https://www.blender.org/) | Final 3D modeling, retopology, rigging, animation and rendering | GPL software; output assets have their own rights. |
| [Material Maker](https://rodzilla.itch.io/material-maker) | Procedural PBR material authoring | MIT code and CC0 asset license as listed by its project page. |

## Free compute reality

- Hugging Face Spaces' default free CPU hardware does not mean free GPU inference. GPU upgrades are normally billed; limited grants may be available.
- Google Colab offers a free tier, but GPU type, access and runtime are dynamic and not guaranteed.
- GitHub Actions should be used for validation, import tests, packaging and reproducible CPU tasks—not treated as an always-free GPU farm.
- Wan/LTX/ComfyUI model runs need substantial GPU memory, disk and download time. This cannot be run on the Android phone or a standard CPU runner at professional speed.

## Production workflow for ACTION-GAME

1. Use the connected free image quota to produce visual direction: Cairo environment concepts, character turnaround sheets, costume studies, lighting references and key art.
2. Use the free short-video allowance for camera/motion previs, not as a final in-engine cutscene.
3. Convert approved designs into real game assets with Blender: clean topology, UVs, PBR maps, LODs, collision meshes, skeletons and animation clips.
4. Import to Godot and validate scale, materials, animation, draw calls, memory and Android frame time.
5. Record every asset's provider, model, prompt, creation date, license/terms and SHA-256. Reject assets whose rights or provenance are unclear.

AI-generated pictures and clips are references or rendered media, not automatically usable game-ready 3D meshes, rigs or optimized real-time assets. Human review and technical conversion are required.

## Security and cost rules

- No API key, OAuth token or private endpoint URL may be committed to the repository.
- Do not start paid generation without an exact cost estimate and explicit user approval.
- Recheck free quota and model availability at generation time.
- The provider registry records the account snapshot on 2026-12-27; it is not a permanent promise of free service.
