---
name: mobile-third-person-controls
description: Design, implement, and validate PUBG-style landscape mobile controls and third-person camera behavior in Godot 4.4.1.
---

# Mobile third-person controls

- Target landscape Android; check project settings and Android export preset.
- Left thumb owns movement joystick; right thumb owns camera drag and action buttons.
- Each touch pointer must have explicit ownership and release/reset behavior.
- Avoid camera input stealing joystick or button touches.
- Keep aim/fire/reload/jump/melee/dodge/pause controls separated and reachable with thumbs.
- Use safe margins and account for notches/system gesture areas.
- Test 16:9, 19.5:9, 20:9, and a small landscape viewport.
- Assert every control rectangle is inside the usable viewport and no actionable controls overlap.
- Verify default joystick mode and D-pad fallback, pause/resume, hero switch, and multitouch.
- Do not treat a headless layout test as a substitute for an Android device playtest.
