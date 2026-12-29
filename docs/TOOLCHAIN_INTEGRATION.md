# External toolchain integration status

Cairo Shadows keeps Unreal Engine 5 as its authoritative runtime and Android packaging target.

| Tool | Intended role | Integration status |
|---|---|---|
| Awaken | Optional browser-based inspection of exported character assets | Automated ZIP hand-off is provided by `.github/workflows/awaken-preview-assets.yml`. This is not a conversion of the UE5 game. |
| ue4-docker | Reproducible Unreal build-container tooling | Reference only. It still needs a properly installed/licensed Unreal Engine source/build environment and a capable host. It is not a free hosted Unreal runner. |
| Dev Stream Labs | External hosted build farm and AI build-log analysis | Not connected. Requires the repository owner to review and authorize the service's GitHub app/OAuth access and confirm pricing/terms. |
| vbgnt / GANDER | Separate AI game-development platform; Professional mode advertises cloud Unreal workstations | Not connected. Unreal Professional availability/pricing and project import/export terms must be confirmed by the account owner first. GANDER itself is a separate engine, not an Unreal plugin. |

## Awaken asset hand-off

After the `Free UE5 Cloud Preflight` workflow succeeds on `main`, the
`Awaken Preview Asset Pack` workflow downloads the generated FBX/3D exports,
packages them with a manifest, and publishes the artifact:

`CairoShadows-Awaken-Preview-Assets`

The ZIP can be imported into Awaken for optional visual inspection. The Awaken
import is deliberately not part of the Unreal Android build and cannot replace
UE5 gameplay, character classes, maps, or APK packaging.

## What is still required for a real UE5 APK

The existing UE5 Android workflow requires a runner with Unreal Engine 5 and
the Android SDK/NDK/JDK configured. The free preflight runner only validates
source and generates assets; it does not compile Unreal or package an APK.

No external paid service is enabled by these files. No credentials, API keys,
or billing details belong in the repository.
