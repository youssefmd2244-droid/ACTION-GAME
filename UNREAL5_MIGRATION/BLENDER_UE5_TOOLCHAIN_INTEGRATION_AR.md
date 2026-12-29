# CAIRO SHADOWS — Blender / Unreal asset toolchain integration

## What is wired into this repository

The asset-tool manifest now includes two additional upstream projects:

- **EpicGames/BlenderTools** (MIT): official Blender-to-Unreal helpers, including Send to Unreal.
- **gofQ/b2ue** (GPL-3.0): experimental Blender asset preparation pipeline.

The existing environment-art tools in `tools/ASSET_TOOLS_MANIFEST.json` remain separate checkouts under `ExternalTools/`. Their upstream source is not copied into the game module, and their code is not executed automatically.

## Automated path

The public Ubuntu preflight workflow now:

1. Installs the system Blender package and Python prerequisites.
2. Clones the selected Epic BlenderTools and b2ue source repositories into `ExternalTools/`.
3. Audits that the expected source repositories and key entry points exist.
4. Generates the project's existing Youssef, Togeet and Enemy rigged FBX/Blend assets.
5. Verifies the generated exports and uploads them as a GitHub Actions artifact.

This is a source-and-asset pipeline check, **not** an Unreal Engine compile, Unreal Editor session, PIE test, or Android APK build.

## Installing the Blender add-on locally

1. Clone or download `ExternalTools/epic-blender-tools`.
2. Follow the upstream Send to Unreal installation guide for the exact installed Blender version:
   https://epicgames.github.io/BlenderTools/send2ue/
3. Enable the add-on in Blender Preferences.
4. Configure the Unreal project path and export settings in the add-on.
5. Keep the project's existing FBX scripts as a deterministic fallback.

Do not copy the whole upstream repository into `Content/` or package Blender add-ons into the Android runtime.

## b2ue

b2ue is included as an optional source checkout only. Review its GPL-3.0 license, dependencies and supported Blender version before running its installer or scripts. It is not made a mandatory build dependency and does not replace the project's known-good rigged FBX generator.

## Compatibility and licensing gates

- Third-party tools have independent licenses and dependency requirements. The manifest records those constraints.
- Stable Fast 3D model weights remain gated and are not downloaded.
- GASPALS is not bundled: its GitHub repository does not declare a license, and importing a large sample project wholesale would risk replacing project settings and character systems. Re-evaluate only after obtaining a clear license and checking the exact UE version.
- Any tool that requires a newer Blender/UE version or GPU-only dependencies must stay optional until tested on the project's actual build machine.

## Verification commands

```bash
python tools/install_asset_tools.py --list
python tools/install_asset_tools.py --tool epic-blender-tools --tool b2ue
python tools/audit_external_asset_tools.py
python tools/validate_project.py
```

A successful audit proves only that source checkouts and expected files exist. Final integration still requires opening Blender, exporting/importing a test asset in the target UE5 version, compiling the game module, and running a PIE/mobile test on a machine with Unreal Engine installed.
