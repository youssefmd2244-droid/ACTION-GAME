# Expanded 3D generation and asset sources

This catalogue separates **free downloadable assets**, **open-source model code/weights**, and **hosted GPU demos**. A free repository does not mean a free GPU runtime. No paid API key is required for the Poly Haven batch workflow.

## 1) Image-to-3D model engines

| Engine | What it adds | Output / quality | License and constraints | Project status |
|---|---|---|---|---|
| [TripoSR](https://github.com/VAST-AI-Research/TripoSR) | Fast single-image reconstruction; useful for quick props and blockout | Mesh; official project exports OBJ and can be converted to GLB | MIT code and weights | Documented; not run in CI |
| [Microsoft TRELLIS.2](https://github.com/microsoft/TRELLIS.2) | High-detail image-to-3D with PBR attributes (base color, roughness, metallic, opacity) | High-fidelity textured assets; 4B model | MIT model/code; some dependencies have separate licenses | Documented; GPU runner required; not run in CI |
| [Tencent Hunyuan3D-2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1) | Separate shape generation and PBR texture stage | Shape GLB and optional textured/PBR output | Tencent Hunyuan 3D 2.1 Community License, NOT MIT. Territory excludes EU, UK and South Korea; >1M MAU threshold requires separate permission; follow distribution notices and AUP | Documented as conditional; not enabled by default |
| [Stable Fast 3D](https://github.com/Stability-AI/stable-fast-3d) | Fast single-image textured reconstruction | Textured GLB with UVs/materials | Stability AI Community License and gated weights; review terms before commercial distribution | Optional research candidate; not enabled |
| [3D Asset Server](https://3d.shep.bot/) | Search API aggregating multiple public 3D libraries | Finds models, PBR materials, HDRIs and packs | Asset-level license varies; verify original source license per item | Discovery source only; not a generator and not yet wired to CI |

## 2) Free asset libraries already used / considered

- [Poly Haven](https://polyhaven.com/) — CC0 models, textures and HDRIs. The workflow uses its public API and needs no private key.
- [ambientCG](https://ambientcg.com/) — CC0 PBR materials, textures and HDRIs; material download integration is a separate next task.
- [Quaternius](https://quaternius.com/) — game-ready stylized packs; review each pack's QAL terms and do not redistribute packs as standalone asset bundles.
- [3D Asset Server](https://3d.shep.bot/) — free discovery/search; each result retains its original license.

## 3) Current automated Poly Haven starter batch

The manual workflow default now requests these six model IDs:

- `ArmChair_01` — vintage upholstered chair
- `BarberShopChair_01` — barber chair
- `Barrel_01` — worn industrial metal drum
- `Barrel_02` — blue plastic industrial drum
- `boombox` — vintage portable radio
- `boulder_01` — detailed natural rock

All six are listed in Poly Haven's public model catalogue. Poly Haven assets are CC0 1.0. Source files and dependencies are downloaded, then Blender attempts GLB conversion and glTF Transform validation.

Run from GitHub Actions → **Free CC0 Asset Import (Poly Haven)** → Run workflow on `feature/cloud-3d-asset-pipeline`. Select 1k for the first test to limit download size. The workflow uploads an artifact; it does not yet copy files into Godot's `res://` tree automatically.

## 4) GPU and reality check

TRELLIS.2 and Hunyuan3D are large GPU inference workloads. Standard GitHub-hosted Ubuntu runners do not provide the dedicated CUDA GPU memory these models expect. Do not attempt to download multi-gigabyte checkpoints on every CI run. Use a dedicated GPU host or a genuinely available hosted inference Space, then submit the resulting GLB to the existing provenance + GLB validation gate.

Hugging Face ZeroGPU is a quota-limited Gradio hosting option, not a permanent general-purpose GPU VM. Availability and daily quota can change; it is not wired as a guaranteed production backend.

## 5) Import gate

Every generated/downloaded asset must:
1. Be GLB 2.0 and pass `tools/asset_pipeline/validate_glb.py`.
2. Include embedded buffers and images (no external runtime dependencies).
3. Have source URL, author/provider, exact license, download date and SHA-256 in a provenance sidecar before entering the game.
4. Be inspected in Godot for scale, pivot, collision, material response and performance.
5. Be optimized (LOD/decimation/texture sizes) before shipping.

**Important:** A structurally valid GLB is not automatically a production-ready game asset. Visual review and an actual Godot import/build test are still required.
