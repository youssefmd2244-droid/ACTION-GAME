# Cairo Shadows free-first toolchain and Unity prototype

## Engine decision

Unreal Engine 5 remains the authoritative Cairo Shadows project and the intended final runtime. A separate **UnityPrototype** folder is now included so a small gameplay slice can be tested independently in Unity. It is not a conversion of the UE5 C++ project, and it does not share compiled gameplay code or assets automatically.

## Tools shown in the reel

| Tool | Project role | Free route / limitation |
|---|---|---|
| Codex | Optional coding assistant | Not a runtime dependency; use repository PRs and CI for core development. |
| Claude Code | Optional coding assistant | Not a free-plan requirement; never required by the build. |
| ElevenLabs | Optional hosted voices/audio | Limited free tier; check commercial-use rights. Piper is a local open-source TTS alternative; each voice has its own license. |
| Unity | Separate prototype engine | Unity Personal is subject to eligibility. A small source-only mobile prototype is included under `UnityPrototype`; no Unity Editor build or APK is claimed. |
| Higgsfield | Optional hosted image/video generation | Free access is limited and may be watermarked. ComfyUI + Wan 2.2 is a local open-source alternative when suitable GPU hardware is available. |
| Meshy AI | Optional hosted image/text-to-3D | Free tier is quota/attribution-limited. Local alternatives include TripoSR and Stable Fast 3D, subject to compute and model-license checks. |
| Blender | Main 3D authoring/export tool | Free/open-source and already used by the repository's asset pipeline. |

## Additional alternatives

- **Image to 3D:** TripoSR and Stable Fast 3D are optional local workflows. They require a suitable Python/PyTorch setup and GPU resources; model weights and dependency licenses must be reviewed.
- **Video concepts:** ComfyUI with Wan 2.2 is optional local video generation, not a runtime renderer.
- **Voice:** Piper is an optional local TTS engine. The engine license and each voice model license must be checked independently.
- **Asset interchange:** Blender FBX export is the shared practical handoff into Unreal or Unity. Re-import and verify rig, scale, materials, and animation in each engine.

## Unity prototype

Open the `UnityPrototype` folder using a compatible Unity Editor. The included editor bootstrap menu creates a small blockout scene with a third-person capsule player, camera follow, basic movement, touch controls, simple city blocks, and target dummies. This is a gameplay test scaffold, not the finished Cairo city or the final Youssef/Togeet character art.

After opening the project:
1. Run **Cairo Shadows > Create Prototype Scene** from the Unity Editor menu.
2. Open `Assets/Scenes/CairoPrototype.unity`.
3. Press Play to test keyboard/mouse controls in the Editor; on a touchscreen build, the prototype provides on-screen movement/aim/fire controls.
4. Android packaging must be performed from Unity Editor after Android Build Support is installed and configured.

## Validation

Run:

```bash
python tools/validate_creative_tools.py
python -m unittest discover -s tests -v
```

The GitHub preflight validates the tool registry and checks the Unity prototype source files exist. It does not install Unity, activate a Unity license, run Unity Editor, or package an Android APK.

## Official project links

- [Blender](https://www.blender.org/)
- [Meshy](https://www.meshy.ai/pricing)
- [Stable Fast 3D](https://github.com/Stability-AI/stable-fast-3d)
- [TripoSR](https://github.com/VAST-AI-Research/TripoSR)
- [ComfyUI Wan 2.2 examples](https://github.com/comfyanonymous/ComfyUI_examples/tree/master/wan22)
- [Higgsfield](https://higgsfield.ai/pricing)
- [ElevenLabs](https://elevenlabs.io/pricing)
- [Piper](https://github.com/OHF-Voice/piper1-gpl)
- [Unity Personal](https://unity.com/products/unity-personal)
