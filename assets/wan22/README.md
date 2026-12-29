# WAN 2.2 assets for ACTION-GAME

This folder is the hand-off point for assets generated with Comfy Cloud / WAN 2.2. The local WAN 2.2 MCP bridge is documented in `WAN22_MCP_ANDROID_PIPELINE.md` and implemented in `tools/wan22_mcp_server.py`.

## Folder map

- `characters/youssef/reference/`: approved source references for Youssef. Preserve his established face, hair, sunglasses, outfit and silhouette.
- `characters/togit/reference/`: approved source references for Togit. Preserve his established identity and design.
- `characters/youssef/generated/`: generated candidate images, turnarounds and animation outputs for review.
- `characters/togit/generated/`: generated candidate images, turnarounds and animation outputs for review.
- `cinematics/`: approved cinematic clips and storyboard frames.
- `textures/`: approved textures and material maps.
- `animations/`: animation exports and supporting metadata.

## Import rules

1. Keep original references unchanged; never overwrite them with generated outputs.
2. Generate to a temporary/output location first, then manually review identity, anatomy, visual quality, licensing and file size.
3. Only copy approved assets into the relevant `generated`, `cinematics`, `textures` or `animations` folder.
4. Prefer Godot-friendly formats: PNG/WebP for images, glTF/GLB for 3D assets, and suitable video formats only for cinematic playback.
5. Do not commit API keys, OAuth tokens, credentials, or private account data.
6. WAN/Comfy Cloud is an asset-production service, not a runtime dependency of the Godot game. The game must remain playable if Comfy Cloud is offline.

## Current status

The Comfy Cloud MCP endpoint and the local WAN 2.2 MCP bridge are configured in `.codex/config.toml`. The WAN bridge requires the Python dependencies and `HF_TOKEN` in the MCP client's environment. It does not submit GPU jobs until `confirm_gpu_quota=true` is explicitly supplied.
