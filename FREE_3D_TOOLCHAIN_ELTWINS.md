# Free 3D Toolchain — Cairo Shadows / ELTWINS

This toolchain is intentionally built around free/open-source tools and GitHub-hosted automation. It does not require a paid cloud GPU service.

## Connected to the automated asset-validation workflow

- **Blender** (GPL): headless import/export, rig and animation inspection, GLB re-export. Runs on a temporary GitHub Actions runner.
- **glTF Transform** (MIT): GLB inspection and glTF 2.0 validation. The workflow runs `gltf-transform validate` and `gltf-transform inspect` after Blender export.
- **Quaternius Universal Animation Library Standard** (CC0): starter rigged character and animation clips. The workflow verifies the source SHA-256 before import.

## Free editors and mesh utilities (reference tools, not yet embedded in CI)

- **Blockbench** — https://github.com/JannisX11/blockbench — GPL-3.0; useful for low-poly props, modular environment pieces and quick model edits. Not a replacement for Blender's full rigging workflow.
- **MeshLab** — https://github.com/cnr-isti-vclab/meshlab — GPL; mesh cleanup, inspection and simplification. Use only on copied assets until visual and animation checks pass.
- **Mesh Editor** — https://github.com/peer2p/mesheditor — Apache-2.0; browser-based mesh editing and GLB/GLTF workflows. Optional manual editor, not a CI dependency.
- **AssetFurnace** — https://github.com/Bingeljell/image-to-3dlab — Apache-2.0 project; local generation pipeline with hardware requirements. Not added to GitHub Actions because the hosted runner has no guaranteed compatible GPU and cloud generation may cost money.

## Safety rules for the game project

1. Work only on `feature/cloud-3d-asset-pipeline`; do not replace the production/default branch or the current APK.
2. Keep imported GLB files as artifacts until the rig, animation names, materials, file size and Godot import are checked.
3. Never replace the current player controller, joystick, camera or combat scripts automatically.
4. Do not run lossy optimization on animation assets before a before/after comparison.
5. Record each asset's source URL and license before shipping it.

## Current limitation

GitHub Actions is temporary headless compute, not a permanent Blender server or interactive desktop. Workflow jobs may remain queued while GitHub allocates a runner. No generated asset is considered integrated into the game until it is imported and tested in Godot.
