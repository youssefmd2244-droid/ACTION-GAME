# Cairo Shadows — AI Production Team

## Goal
Use specialized AI agents and open-source tools as parallel contributors while keeping the existing Android game stable.

## Team roles
- Producer/reviewer: decomposes requests, sets file ownership, resolves dependencies and reviews integration.
- Gameplay engineer: player movement, mobile controls, combat, camera, AI enemies and game logic.
- Graphics pipeline: Blender, GLB intake, PBR, environments, lighting and asset optimization.
- Character/animation: image-to-3D, rigging, retargeting, locomotion and cinematic animation.
- QA/performance: regression tests, CI, APK exports, device checks and performance reports.

The role prompts live in `.github/agents/`. The registry is `config/ai_team.json`.

## Candidate external systems

### OpenHands — preferred external coding-agent orchestrator
- Source: https://github.com/OpenHands/OpenHands
- SDK/server: https://github.com/OpenHands/software-agent-sdk
- Can run parallel coding agents, connect GitHub workflows and use remote workspaces.
- Requires a real hosted/self-hosted Agent Server, model credentials and GitHub permissions. The repository alone does not activate an agent runtime.
- Recommended role: software orchestration for code tasks, issue triage, draft PRs and CI failure investigations.

### WASD Engine — game-dev harness evaluation
- Source: https://github.com/WASDEngine/WASD-Engine
- Bundles Godot/Blender game-development tools and agent workflows.
- GPL-3.0-only; desktop app requires Windows or macOS. This is not a headless GitHub integration and cannot be operated from the user's Android-only setup without an external desktop host.
- Evaluate in an isolated clone before considering any adoption.

### Godot automation
- `godot-agent`: https://github.com/aigengame/godot-agent
  - Structured CLI/MCP automation and runtime checks.
  - Current upstream documentation requires Godot 4.6+, while this project is on Godot 4.4.1. Do not install or upgrade the engine just to add it.
- `Funplay MCP for Godot`: https://github.com/FunplayAI/funplay-godot-mcp
  - MIT-licensed editor MCP; upstream states Godot 4.2+. Requires a running editor/agent client, so it is a desktop integration candidate, not an active GitHub runner service.
- `SrDarkoll/godot-mcp`: https://github.com/SrDarkoll/godot-mcp
  - Current verified runtime evidence targets Godot 4.6.3; do not assume compatibility with 4.4.1.

### Reusable agent skills
- https://github.com/setcodes/gamedev-skills
- MIT-licensed skill pack for game design, Godot engineering and Blender game assets. Review and vendor only the specific skill files needed.

## How work moves through the team

1. Producer writes a scoped task with acceptance criteria, target files, dependencies and risk.
2. Independent specialists work on separate branches/worktrees or separate file scopes.
3. Graphics and character assets enter `assets/incoming/` with source and license manifests.
4. QA runs Python syntax checks, asset validation, Godot import/headless tests and Android export where applicable.
5. Producer reviews diffs, test evidence and licensing, then prepares a draft PR or commits to the development branch.
6. Nothing is merged to `main` without explicit owner approval.

## What is active now versus planned

Active in this repository:
- Role definitions under `.github/agents/`.
- Shared agent instructions in `.github/copilot-instructions.md`.
- A machine-readable team registry at `config/ai_team.json`.
- Existing GitHub Actions asset, Godot and Android validation lanes.

Not activated by committing these files:
- OpenHands agent server or cloud workspace.
- WASD Engine desktop application.
- Godot MCP live editor connections.
- External model APIs, GPU inference services or MetaHuman/PoseCap sessions.

Those need an actual remote runtime, credentials, and in some cases Windows/macOS workstation or GPU access. GitHub Actions CPU runners do not become a 3D artist or GPU inference service by installing a Python package.

## Mobile-first constraint
The owner currently works from Android and does not have a local desktop workflow. Prefer GitHub-hosted CI, web interfaces, and remote agent runtimes. Never make a desktop-only setup a prerequisite for the normal project workflow.

## Security and quality
- Never place API keys in repository files or logs.
- Give agent runtimes least-privilege GitHub access.
- Keep all work on `feature/cloud-3d-asset-pipeline` unless explicitly approved.
- Require CI and human review before merging.
- Record model, source, license and checksum for every shipped generated asset.
- Separate headless checks from physical-device and GPU performance claims.
