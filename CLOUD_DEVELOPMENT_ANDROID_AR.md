# ELTWINS cloud development from Android

Open this repository in GitHub Codespaces from Chrome on Android (desktop-site mode helps). Create the Codespace from branch `feature/complete-cloud-mcp-bootstrap`.

## Automated setup

The devcontainer post-create script installs:
- Blender from the Ubuntu package repository.
- Godot **4.4.1** Linux binary in `~/.local/bin/godot`.
- Godot MCP via the VS Code MCP definition and `npx @coding-solo/godot-mcp`.
- Blender MCP server **v0.5.0** in the isolated `.venv-blender-mcp` environment.

The VS Code MCP client reads `.vscode/mcp.json`. Open the MCP panel and start/enable both servers; installation alone is not a connection. The Godot MCP package requires Node.js 18+ and an installed Godot executable.

## Blender safety

Blender MCP runs headless with a restrictive policy:
- arbitrary Python execution is disabled;
- network access is disabled;
- file output is limited to this workspace;
- only scene/project inspection, save, still render and glTF export are enabled initially.

Expand `.devcontainer/blender-mcp-policy.json` only after reviewing the exact commands required. The upstream project warns that Python execution runs with the Blender process user's permissions; do not enable it for untrusted prompts.

## Verify

Run in the Codespace terminal:

```bash
godot --version
blender --version
.venv-blender-mcp/bin/blender-mcp-server --help
godot --headless --path . --editor --quit
```

Then open the VS Code MCP panel and verify that both servers start and expose tools. A successful package installation is not proof of a successful MCP handshake.

## Important boundaries

- This does not create a Codespace on your behalf or connect the cloud MCP processes to this ChatGPT conversation.
- TripoSR image-to-3D inference still needs the two original reference images and suitable compute. The current pipeline produces static reconstruction meshes, not production-rigged animated humans.
- Android device testing, APK installation and visual QA still require a device-side action.
- Check your Codespaces quota and billing before starting a machine.
