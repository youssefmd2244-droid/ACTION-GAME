# Free Asset & AI Generation Services — CAIRO SHADOWS

All new integrations in this document are experimental and isolated to `feature/cloud-3d-asset-pipeline`. They do not modify `main` or replace game scenes automatically.

## Free sources that can be used now

### 1. Poly Haven — CC0 3D models, PBR textures and HDRIs
- Website: https://polyhaven.com
- Public API: https://api.polyhaven.com
- No API key and no paid tier for the public API.
- Assets are CC0. If the game uses the live API, show a clear "Powered by Poly Haven" credit somewhere in the product.
- A unique User-Agent is sent by the downloader.
- Automated GitHub workflow: `.github/workflows/polyhaven-free-assets.yml`
- The workflow downloads Blender source files plus dependencies, verifies MD5 hashes, exports GLB with Blender and validates GLB using glTF Transform.
- Results are uploaded as a GitHub Actions artifact. It does not commit downloaded binaries or import them into game scenes.

### 2. ambientCG — PBR materials, HDRIs and models
- Website: https://ambientcg.com
- CC0 1.0; suitable for commercial games without attribution.
- Best use: concrete, plaster, asphalt, brick, metal, wood, dirt and surface variation.
- Integration status: catalog/source approved; automated downloader not yet wired into CI.

### 3. Quaternius — game-ready models and animation packs
- Website: https://quaternius.com
- Free for personal, educational and commercial projects under Quaternius Asset License (QAL); do not redistribute the raw asset packs as a standalone asset library.
- Best use: modular props, vehicles, characters and animation starter packs.
- Integration status: existing repository workflow already validates selected Quaternius CC0 packs; check each pack's own license before shipping because not every pack should be assumed to use the same license.

### 4. TripoSR — open-source image-to-3D
- Code/model license: MIT according to the official repository.
- Repository: https://github.com/VAST-AI-Research/TripoSR
- Converts one reference image into a 3D object; supports texture baking.
- Requires a suitable GPU for practical inference (the README notes about 6GB VRAM for a single image). It can also run on CPU much more slowly.
- It is a model we can host ourselves, not a free always-on API. A public Hugging Face Gradio ZeroGPU Space can be tested, but quota and availability are limited.

### 5. Hugging Face ZeroGPU — limited free hosted inference
- Docs: https://huggingface.co/docs/hub/en/spaces-zerogpu
- Free personal accounts in good standing may host up to two ZeroGPU Spaces; free quota is currently 5 GPU minutes per day.
- ZeroGPU is Gradio-only. It is not a general-purpose ComfyUI server or persistent GPU machine.
- Status: candidate host only; no Space or endpoint is connected until deployed and smoke-tested.

## Workflow usage
1. Open GitHub Actions → "Free CC0 Asset Import (Poly Haven)".
2. Run workflow on `feature/cloud-3d-asset-pipeline`.
3. Enter Poly Haven model IDs, e.g. `Barrel_02,ArmChair_01`, and choose 1k/2k/4k.
4. Download the resulting artifact from the run.
5. Review scale, geometry, UVs, PBR maps, polycount, collisions, license and Godot import before manual integration.

## Boundaries
- GitHub-hosted runners are CPU runners, not free GPU machines.
- A generated image is not a 3D mesh; a generated mesh is not automatically a rigged character.
- No automatic commit to `main`, no automatic scene replacement, and no automatic paid API usage.
- Each third-party model or asset must retain its exact source and license metadata.
- Do not treat the entire game as production-ready merely because asset intake CI passes.
