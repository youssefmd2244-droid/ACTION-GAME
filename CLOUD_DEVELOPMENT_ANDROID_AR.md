# ELTWINS cloud development from Android

This repository can be opened in GitHub Codespaces from an Android browser. Codespaces is a cloud Linux development container; it is not a permanently running game server and its free quota is limited.

## Start
1. Open https://github.com/youssefmd2244-droid/ACTION-GAME
2. Select the `feature/free-cloud-dev-environment` branch (or this PR's branch).
3. Select **Code → Codespaces → Create codespace on feature/free-cloud-dev-environment**.
4. Open the integrated terminal and wait for `.devcontainer/bootstrap.sh` to finish.
5. Run `blender --version`, `python --version`, `node --version`, and `git status` to verify the base tools.

## Important limits
- This container installs Blender and general Python/Node/Git tooling. It does not claim to have started or connected any MCP server.
- Godot 4.4.1 must be installed separately after verifying the matching Linux headless/editor binary for the project. Do not substitute Godot 3 or an unverified engine version.
- MCP servers (Godot, Blender, filesystem, Git) are separate processes. They require an MCP-capable client configuration and must be tested with a real initialize/tools-list handshake. Merely installing a package or exposing a port does not establish an MCP connection.
- A browser-based Codespace is not automatically connected to this ChatGPT conversation. Do not paste access tokens, passwords, signing keys, or private credentials into chat.
- Codespaces free personal-account quota is limited and may stop when idle. Check GitHub billing/usage before choosing a machine or leaving it running.

## Android workflow
Use Chrome in desktop-site mode if the Codespaces editor layout is cramped. Keep the codespace on the smallest machine that can handle the task. Blender GUI and real-time 3D preview may be impractical in a phone browser; use Blender headless for batch asset processing when possible.
