# Free-first creative toolchain for Cairo Shadows

Unreal Engine 5 remains the only game runtime and Android packaging target. The tools in this guide are grouped by what they can contribute; they are not all engines or runtime plugins.

## Tools in the supplied reel

| Shown tool | Decision for this project | Free-first route |
|---|---|---|
| Codex | Optional coding assistant; not a game dependency | Use the connected repository workflow and existing CI checks. Codex is available with plan-specific usage limits; Codex Cloud is not included with Free/Go. |
| Claude Code | Optional, but not free on the Claude Free plan | Do not make it a dependency. Use repository PRs, Python validation, Blender scripts, and CI. |
| ElevenLabs | Optional voice/sound generation; the current free tier is limited | Piper is a local open-source TTS engine. Check the license of each downloaded voice separately and verify Arabic voice quality before use. ElevenLabs free-tier commercial-use rights must be checked before shipping audio. |
| Unity | Free Personal tier exists subject to eligibility, but it is another engine | Do not add it to Cairo Shadows. Keep Unreal Engine 5 as the single runtime to avoid duplicate maps, scripts, assets, and Android pipelines. |
| Higgsfield | Optional hosted generator; free access has no monthly credit allowance and may watermark output | Use local ComfyUI + Wan 2.2 for optional concept/trailer footage when suitable GPU hardware is available. This footage is not the in-game renderer. |
| Meshy AI | Has a limited free tier with monthly credits and attribution requirements | Keep it optional. Use Blender plus optional local TripoSR or Stable Fast 3D for image-to-3D experiments. |
| Blender | Free and open source; already integrated in the project's asset pipeline | Keep as the primary modeling, rigging, animation, and export tool. |

## Free-first tools added to the project registry

The machine-readable registry is `config/creative_tools.json`. It records purpose, status, cost class, URL, and license/usage caveats. Run:

```bash
python tools/validate_creative_tools.py
python -m unittest discover -s tests -v
```

The UE5 source/asset preflight now runs the registry validator as part of its normal test suite.

## Important practical limits

- A free/open-source license does not mean zero compute cost. Stable Fast 3D, TripoSR, and Wan 2.2 need a suitable local Python/GPU environment; they are documented as optional and are not run on the free GitHub preflight runner.
- Meshy and ElevenLabs free tiers have quotas and specific output-license terms. Do not commit API keys or automatically spend credits.
- Piper's engine is GPL-3.0-or-later, but voice-model licensing is separate for every voice. Review each voice model card before redistribution.
- Unity is not combined with Unreal. It is an alternative engine, not a plugin.
- Codex/Claude Code are developer assistants, not runtime dependencies.
- The Blender pipeline currently generates the project's FBX/Blend character assets. External AI generation tools are optional sources of new assets, not a replacement for rig validation, animation checks, collision setup, Unreal import, or gameplay testing.

## Official references

- [Blender](https://www.blender.org/about/)
- [Meshy plans and free-tier limits](https://www.meshy.ai/pricing)
- [Stable Fast 3D source](https://github.com/Stability-AI/stable-fast-3d)
- [TripoSR source and license](https://github.com/VAST-AI-Research/TripoSR)
- [ComfyUI Wan 2.2 workflows](https://github.com/comfyanonymous/ComfyUI_examples/tree/master/wan22)
- [Higgsfield free-plan limits](https://higgsfield.ai/creator-hub/help-center/plans/what-does-the-free-plan-include)
- [ElevenLabs plans](https://elevenlabs.io/pricing)
- [Piper voice licensing](https://github.com/OHF-Voice/piper1-gpl/blob/main/docs/LICENSING.md)
- [Codex availability](https://help.openai.com/en/articles/11369540-using-codex-with-your-chatgpt-plan)
- [Claude plans](https://claude.com/pricing)
- [Unity Personal eligibility](https://unity.com/products/unity-personal)
