---
name: bloodshot
description: Use the pinned Bloodshot film studio for code-authored cinematics, procedural 3D shots, motion graphics, simulation, rendering and QA.
---

# Bloodshot for Cairo Shadows

Use the pinned upstream skill and references in `vendor/bloodshot/skills/bloodshot/` as the authoritative API documentation. The source is pinned to `fdb63f553a41497c4aac94d79197ad6786ad1d55`.

## Project role

- Create pre-rendered cinematic sequences, teasers, title cards, camera shots, VFX studies and motion graphics.
- Prototype static 3D props and export static GLB instances for the existing reviewed asset-intake pipeline.
- Keep all gameplay, combat, player control, enemy AI and real-time interactions in Godot 4.4.1.
- Never describe Bloodshot as the game's runtime engine or as a replacement for Godot.

## Before using it

1. Read `vendor/bloodshot/docs/setup.md` and check the host requirements.
2. Linux x86_64 is the current practical headless build target; the upstream Linux toolchain has specific CPU, Vulkan, FFmpeg 8+, wgpu-native and graphics/font dependencies. Windows support is experimental.
3. Run setup and the upstream `copper_relay` verification before authoring project shots.
4. Keep project-authored `.blood` files under `cinematics/bloodshot/`, not inside the submodule. Copy or stage them into the upstream example layout only in a disposable working checkout.
5. Verify shots, inspect stills, render a short range, run upstream QA, then render the approved sequence.

## Asset handoff limits

- The documented `--export-glb` path exports static instances. Do not assume skinned character rigs or animation clips survive this handoff.
- A rendered MP4 is a cinematic deliverable, not an interactive 3D scene. Before shipping it on Android, test codec support, resolution, memory, frame pacing, audio sync and file size.
- Static GLBs must include source/license provenance and pass the existing GLB, Blender and Godot validation gates.
- Never automatically promote generated outputs into gameplay scenes or overwrite existing character rigs.

## Required reporting

State the exact Bloodshot commit, command, host platform, verification result, render output and remaining limitations. Do not claim Bloodshot has been built or run unless a real execution result proves it.
