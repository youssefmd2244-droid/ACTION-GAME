---
title: ACTION-GAME WAN 2.2 MCP
emoji: 🎬
colorFrom: gray
colorTo: blue
sdk: gradio
sdk_version: 5.49.1
app_file: app.py
pinned: false
---

# ACTION-GAME WAN 2.2 MCP

Private MCP gateway for the upstream WAN 2.2 ZeroGPU Space.

## Required Space secret

Add `HF_TOKEN` under **Settings → Variables and secrets → Secrets**. It must have read access to `zerogpu-aoti/wan2-2-fp8da-aoti-faster`.

Keep this Space private. Do not publish the MCP endpoint publicly because generation can consume GPU quota.

MCP endpoint: `https://<username>-action-game-wan22-mcp.hf.space/gradio_api/mcp/`
