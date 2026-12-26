# CAIRO SHADOWS — ELTWINS Production Blueprint
Version: 1.2 | Date: 27 December 2026 | Godot 4 | Android first, PC later

> This is the production specification. Planned features below are not claimed to exist in the current prototype.

## Vision and identity
- Game: CAIRO SHADOWS; Studio splash: ELTWINS.
- Third-person cinematic action in a fictionalized modern Cairo.
- Original characters, choreography, story, music and visual identity. John Wick, Max Payne, Sifu, The Punisher and Deadpool are broad creative references, not material to copy.

## First boot and menus
1. ELTWINS studio logo/sound sting; skippable after first viewing.
2. CAIRO SHADOWS title reveal.
3. Main menu: Continue, New Game, Load Game, Chapters (when unlocked), Settings, Credits, Exit.
4. New Game opens difficulty selection then a short cinematic intro and interactive tutorial.
5. Pause menu: Resume, Save Game, Restart Checkpoint, Settings, Main Menu.
6. Mission summary: performance, optional objectives, rewards and next mission.

## Four difficulty tiers
| Internal ID | Arabic display name | Intended experience |
|---|---|---|
| story | مبتدئ — قصة | Lower incoming damage, more resources, optional aim assist, generous dodge windows, frequent checkpoints |
| normal | متوسط — متوازن | Intended baseline, balanced resources and enemy pressure |
| hard | قوي — محترف | Higher damage and enemy pressure, fewer resources, tighter dodge timing |
| extreme | شديد القوة — أسطوري | Very high risk, limited resources, coordinated aggressive enemies, fewer checkpoints |

Difficulty changes tunable parameters: incoming damage, enemy health, aim accuracy, reaction time, encounter density, ammo/healing drops, dodge/parry windows and checkpoint frequency. Do not scale only enemy health. Show selected tier in New Game and Settings.

## Combat design
### Weapons
Initial planned arsenal: pistol, assault rifle, shotgun and precision rifle. Each has its own fire mode, recoil, range, reload duration, ammo UI, sound, hit response and animation set. Add weapon switching and contextual aim framing.
### Unarmed combat
Fast strike, heavy strike, kick, block, dodge, parry/counter, guard break and optional contextual finisher. Use distinct animation states and clear hit windows; avoid button-mash-only combat.
### Combat flow
Blend shooting and hand-to-hand based on range. Allow deliberate transitions, limited animation cancels, readable enemy telegraphs and recovery windows. Bullet Time consumes a resource meter and briefly slows the combat world, with accessibility toggles for camera shake/flash.
### Enemy AI
States: patrol/guard, alert, approach, attack, reposition/cover, stagger, defeated. Later archetypes coordinate, flank or use cover. First playable slice uses a small, reliable state machine.

## Cinematics and story
Short authored sequences: chapter opening, key reveal, area transition, boss entrance and mission ending. Use camera rails/markers, dialogue/subtitles, animation and sound. Every cinematic should be skippable and optionally replayable from Chapters.

## Save and resume
- Autosave at checkpoints, mission completion, major story beats, newly unlocked equipment and safe transitions.
- Manual save from pause menu/settings at safe states; disable during cinematics or unstable combat transitions.
- Multiple save slots. Each slot shows chapter, mission, checkpoint and last-saved timestamp.
- Save schema: version, chapter/mission/checkpoint IDs, player transform, health/ammo, unlocked weapons/upgrades, completed objectives, collectibles, difficulty, locale.
- Store runtime save data under Godot user://, never in the repository. Keep settings in a separate persistent file so New Game does not reset preferences.
- Write to a temporary file, validate, then replace the previous save; keep a backup and validate schema on load.
- Resume restores the last stable checkpoint, not an arbitrary transient combat state.

## Settings
- Audio: master, music, SFX, dialogue, UI volume, mute/test.
- Controls: camera sensitivity, invert axes, touch layout/size/opacity, vibration, controller mapping.
- Graphics: low/medium/high presets, resolution scale, shadows/effects, frame cap and power-saving mode.
- Gameplay: language, subtitles/size, aim assist, camera shake, tutorial hints, difficulty.

## Godot architecture
- GameManager: scene flow and campaign state.
- SaveManager: versioned save slots, autosave/manual save, backup.
- SettingsManager: persistent preferences.
- DifficultyManager: tunable difficulty profiles.
- CombatController / WeaponManager: combat state and weapons.
- CinematicDirector: skippable/replayable sequences.
- MainMenu / PauseMenu / Settings UI: separate scenes.
Use signals for UI-to-game communication and keep data resources separate from scene presentation.

## Production order
A. Studio splash, title screen, main menu, new/load/continue, difficulty selection.
B. Save slots, autosave/manual save, resume verification after app close/relaunch, persistent settings.
C. Combat vertical slice: pistol + fast/heavy strike + kick + block/dodge + target lock/aim.
D. Expand to four weapons, parry/counter, finishers, Bullet Time balance, enemy archetypes and first boss.
E. Cinematic intro, story beats, dialogue/subtitles and mission ending.
F. Android performance/touch validation, then PC keyboard/mouse/controller and graphics settings.

## Current status — implementation update
Implemented in the current prototype code:
- ELTWINS / CAIRO SHADOWS front-end panel with New Game, Continue, Load Save, difficulty selector, Settings entry and Quit.
- Four selectable difficulty tiers. Current gameplay effect: incoming enemy melee damage is scaled across Story / Normal / Hard / Extreme.
- A first save/resume slot under Godot user://save_slot_1.json, storing player position, health, magazine/reserve ammo, difficulty, locale and dialogue index. The save is written through a temporary file before replacement.
- Pause menu with Resume, Save Game, Settings and Main Menu.
- Initial melee hit and heavy melee hit mapped to F/G, plus a short dodge mapped to Space. These are prototype raycast interactions, not final animation-driven combat.
- Basic master/music/SFX sliders are present in a settings overlay, but persistent settings and separate audio bus routing still need completion.

Still not implemented / not production-ready:
- Cinematic studio logo animation, game title sequence and authored cutscenes.
- Full weapon roster, weapon switching, reload animations, combos, parry/counter, finishers and animation-driven hand-to-hand combat.
- Multiple independent save slots, robust backup recovery, checkpoint graph and exact mission-state restoration.
- Persistent audio settings on restart, functional individual music/SFX buses, touch-layout settings and graphics presets.
- Final UI art, localization of all new menu text, Android touch QA, PC controller QA and full playtesting.

The latest code changes have been committed to GitHub. They must pass the next Godot headless CI run and then be tested in an actual Android build before being described as verified gameplay.

## First complete vertical slice acceptance test
1. Launch app and see ELTWINS then CAIRO SHADOWS.
2. Select New Game and a difficulty tier.
3. Enter a short mission and use firearm plus melee moves.
4. Trigger an autosave checkpoint and create a manual save.
5. Close and relaunch the app.
6. Continue/load and return to the same mission checkpoint with correct inventory and difficulty.
7. Change audio/control settings, restart app and verify settings persist.
## نظام البطلين — يوسف وتوجيت
التصميم التفصيلي للاختيار بين يوسف أو توجيت أو بدء نمط الثنائي مع التبديل أثناء اللعب محفوظ في `CHARACTER_SYSTEM_YOUSSEF_TOGET.md`. يشمل حالات Solo/Duo، تبديل الشخصية، رفيق AI، حفظ حالة البطلين، مراجع الأزياء، ومتطلبات النماذج والأنيميشن ثلاثية الأبعاد.

**الحالة:** مواصفات وتصميم معتمدان مبدئيًا؛ لم تُدمج نماذج 3D نهائية أو أنيميشن إنتاجية أو ميزة تبديل مكتملة بعد. الصور المرفوعة والمفهوم السينمائي مراجع فنية وليست أصولًا قابلة للتحريك مباشرة.
