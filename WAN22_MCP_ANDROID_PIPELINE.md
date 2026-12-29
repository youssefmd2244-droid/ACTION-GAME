# ACTION-GAME — WAN 2.2 MCP bridge

This is a **local MCP content-production bridge** for the Godot game. It connects an MCP client to the hosted Hugging Face WAN 2.2 image-to-video Space.

## MCP tools

- `wan22_list_characters`: lists the approved Youssef and Togit reference images.
- `wan22_generate_cinematic`: generates one short video from the selected hero reference, then saves an MP4 and JSON provenance record under `assets/wan22/cinematics/generated/`.
- `wan22_recent_outputs`: lists generated clips and their review status.

The generator requires explicit `confirm_gpu_quota=true`. It only allows 2.0, 2.5 or 3.0 second clips to limit shared ZeroGPU usage. It never overwrites original reference images.

## Install

From the repository root:

```bash
python -m venv .venv
# Windows:
.venv\\Scripts\\activate
# macOS / Linux:
source .venv/bin/activate
python -m pip install -r tools/requirements-wan22-mcp.txt
```

Set a Hugging Face token in the environment. A read token is required by Hugging Face Spaces; do not paste it into source files or commit it.

```bash
# macOS / Linux
export HF_TOKEN="hf_..."
# PowerShell
$env:HF_TOKEN="hf_..."
```

## MCP client configuration

The project adds a local server entry to `.codex/config.toml`. Start the MCP-capable client from the repository root after installing dependencies and setting `HF_TOKEN`. The server uses stdio; it is not a public network service and does not expose your token.

## Important game architecture

- WAN 2.2 runs **outside the Android game** as an asset-generation service. Never make live gameplay depend on an internet connection, an MCP client, or a GPU queue.
- Review each MP4 for hero identity, anatomy, temporal consistency, visual artifacts, rights and file size.
- The game runtime should consume only approved, optimized assets. A generated MP4 is not a rigged 3D character, a playable animation, or a game level.
- The current Godot project uses the Compatibility renderer for broad Android support. High-quality cinematic visuals must be balanced against actual device GPU, RAM and thermal limits.
