# Six-phase production pipeline (isolated branch)

This plan is implemented as six validation gates. It does not change `main.tscn`, `project.godot`, or the production branch. All experiments stay in this branch until explicitly approved.

## Phase 1 — Project integrity and baseline
- Confirm required Godot project and vertical-slice files exist.
- Parse all pipeline JSON manifests.
- Keep the production main scene untouched.
- Record the tested commit in GitHub Actions.

**Gate:** repository structure and manifests pass validation.

## Phase 2 — Asset sourcing, provenance and licensing
- Use only assets whose individual license is recorded and compatible with the project.
- Preferred discovery sources: [Poly Haven](https://polyhaven.com/license) (CC0 assets) and [ambientCG](https://ambientcg.com/license) (CC0 assets).
- Record the exact asset page, author/source, license, attribution text, local path, and SHA-256 for every imported file.
- Do not download arbitrary archive URLs or treat a tool's open-source license as the license for its assets.
- No third-party art is bundled yet; the manifest starts empty until each asset is reviewed.

**Gate:** every imported asset has provenance, a recognized license, and a matching checksum.

## Phase 3 — Environment, materials and lighting
- Keep the Cairo rainy-night vertical slice isolated.
- Replace procedural placeholder surfaces incrementally with reviewed PBR textures and meshes.
- Keep texture dimensions, material count, draw calls and shadow cost within mobile budgets.
- Compare a low-cost mobile preset with a higher-quality preview preset.

**Gate:** scene imports and renders without missing resources; visual review remains a human sign-off.

## Phase 4 — Character, controls and animation
- Preserve the current placeholder character as a test fixture.
- Add rigged characters only with a verified skeleton, animation clips, and redistribution rights.
- Validate locomotion, collision, camera follow, and touch controls on a real Android device before production promotion.
- A cinematic video is not a playable character asset.

**Gate:** input, collision and animation are checked in-engine; Android device testing is still required.

## Phase 5 — Cinematics, VFX and sound
- Keep rendered cinematics separate from real-time gameplay assets.
- Use Blender/FFmpeg and other open tools only where their runtime and asset licenses are suitable.
- Validate shot duration, output dimensions, audio sync, file size and playback compatibility.
- Review VFX readability and frame-time cost in the game engine.

**Gate:** a reproducible preview is produced and reviewed; no claim of AAA quality is implied by a successful build.

## Phase 6 — Integration, performance and release readiness
- Run headless Godot import and scene startup checks.
- Package test reports and logs as CI artifacts.
- Profile on the actual target Android hardware; desktop CI is not a substitute.
- Promote only after all six gates pass and the user explicitly approves integration.

**Gate:** CI passes, licenses are complete, and Android performance is manually verified.

## Honest capability boundary
GitHub-hosted CI can validate files and run small headless checks. It is not a free unlimited GPU renderer, Blender workstation, or Android device lab. This pipeline automates repeatable checks and keeps expensive/manual reviews visible rather than pretending they happened.
