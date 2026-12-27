# CAIRO SHADOWS — Game Design & Production Plan
Version: 1.1
Engine: Godot 4
Target order: Android prototype first, PC build later
Genre: Third-person cinematic action
Visual direction: grounded Cairo-inspired urban thriller; rainy night, wet asphalt, restrained neon, dramatic practical lighting.

## Product vision
Build a story-driven third-person action game set in a fictionalized Cairo. Prioritize responsive controls, readable combat, stable frame rate, and a strong atmosphere over map size or expensive visual effects.

## World plan
The long-term target map is approximately 1.5 km x 1.5 km, built as connected streaming or gated zones. This is a target, not part of the current prototype.
1. Downtown: older facades, narrow streets, shop fronts, signage, dense alleys, pursuit routes.
2. Industrial district: warehouses, loading yards, service roads, hard shadows, stealth and combat encounters.
3. Modern district: towers, villas, guarded compounds, wider roads, story missions.

## Player vehicles / equipment
This is an action game, not a racing game. Vehicles are a later optional feature and are not in the first playable milestone. Initial combat loadout:
- Sidearm: starter weapon, accurate at short/medium range.
- Assault rifle: sustained medium-range combat.
- Shotgun: close-range high impact.
- Precision rifle: long-range encounters.
Only the prototype sidearm mechanic is planned for the first playable milestone; the remaining weapons are future work.

## Camera
- Third-person follow camera as the default.
- Aim zoom / tighter shoulder framing as a later combat improvement.
- Controlled camera shake on impacts and shots, with accessibility settings.
- Bullet Time as a limited, readable combat ability.

## First 60 seconds (vertical-slice target)
0–10s: establish rainy Cairo street atmosphere and mission title.
10–20s: player gains control; show movement and camera hints.
20–35s: first enemy encounter, teach aiming and firing.
35–45s: introduce Bullet Time in a safe, short encounter.
45–60s: mission objective appears and points toward the next street.
These are design targets; no cinematic sequence is claimed to exist yet.

## Production milestones
M0 — Stable foundation: project opens, player movement, camera, collision, touch controls, HUD.
M1 — Combat slice: sidearm, hit feedback, enemy health/state, reload/ammo, basic enemy response.
M2 — Cairo blockout: one polished street block with modular buildings, alley, lighting and navigation.
M3 — Mission slice: objective flow, checkpoint, intro/outro sequence and first 60-second onboarding.
M4 — District expansion: industrial and modern zones, optimization and streaming.
M5 — PC preparation: keyboard/mouse, controller support, graphics settings, export testing and store-readiness checklist.

## Five hardest problems and mitigation
1. Mobile performance: use the Compatibility renderer, small active combat spaces, simple collision, baked/static lighting where possible, scalable shadows and profiling on the actual phone.
2. Third-person movement/camera: separate camera pivot, clamp pitch, smooth follow, prevent camera clipping, and test touch sensitivity on device.
3. Combat feel: consistent raycast origin, clear hit confirmation, ammo/reload loop, recoil and audio/visual feedback.
4. Enemy behavior: begin with a small finite-state machine (idle, alert, chase, attack, defeated); avoid expensive pathfinding until needed.
5. Art direction without external assets: create code-built blockout geometry and procedural materials first; replace placeholders with authored models and animations later. Code-only geometry is a prototype strategy, not a substitute for final character art.

## Current prototype scope (honest status)
The current repository contains a greybox 3D scene, capsule placeholders, raycast shooting with enemy health, simple enemy pursuit/attack, reload/ammo reserve, player health, a basic Bullet Time toggle, a collidable Cairo street blockout, and an early HUD. It is not yet an open world, does not contain final character models, animation, audio, vehicle driving, full enemy AI, or a finished mobile control scheme.

## Definition of done for M0
- Project imports in the targeted Godot 4 version without parse errors.
- Player can move with keyboard and on-screen controls.
- Camera can rotate with mouse or touch.
- Player remains grounded and collides with the floor.
- Fire and Bullet Time buttons work.
- HUD updates ammo and remaining target count.
- Tested on the user's Android device before claiming device compatibility.


## Progress update — 27 December 2026
- M0: basic foundation is implemented in code; Godot 4.4.1 headless import and main-scene smoke test passed in GitHub Actions on the latest street-collision code commit.
- M1: first combat loop implemented (enemy health, simple pursuit, close-range damage, player health, reload, reserve ammo and hit feedback).
- M2: first street blockout started (buildings placed along both sides of the road, collision boxes and centre-line markings). This is still placeholder geometry, not final Cairo art.
- Remaining validation: latest commit CI run, real Android touch/camera test, weapon feel, reload feedback, enemy navigation around obstacles and performance profiling.


## التوسعة الإنتاجية الجديدة
المواصفات التفصيلية للقائمة الرئيسية، شعار ELTWINS، مستويات الصعوبة الأربعة، القتال بالأسلحة والأيدي والأرجل، المشاهد السينمائية، الإعدادات، والحفظ والاستكمال موجودة في GAME_DESIGN_ELTWINS_BLUEPRINT.md.
هذه مواصفات وخطة تنفيذ؛ لا تُعتبر الأنظمة مكتملة قبل إضافتها واختبارها داخل Godot.


## نظام الملابس والشخصيات حسب الدور
تفاصيل خزانة الملابس، الأطقم المختلفة ليوسف وتوجيت مع تثبيت هويتهما البصرية، وملابس المدنيين والحراس والخصوم والعمال والزعماء، والحفظ المستقل لكل طقم موجودة في `CHARACTER_WARDROBE_SYSTEM_AR.md`. هذه مواصفات إنتاج وليست ادعاءً بأن النماذج والملابس النهائية أُنشئت أو اختُبرت بالفعل.


## عالم القصة والحملة والشخصيات
التفاصيل الكاملة للقاهرة الخيالية، المناطق الثلاث، يوسف وتوجيت، الحلفاء، فصائل الأشرار، الزعماء، الحركات النهائية السينمائية، الحوارات، وخطة المهمات الثماني موجودة في `STORY_WORLD_CAMPAIGN_BIBLE_AR.md`. الوثيقة مواصفات إنتاج أصلية؛ يجب تحويلها إلى مشاهد وأنظمة Godot واختبارها قبل اعتبارها محتوى قابلًا للعب.


## تحديث نطاق الأبطال — 27 ديسمبر 2026
تم تثبيت نطاق الشخصيات القابلة للعب على بطلين فقط: يوسف وتوجيت. أضيف نموذج مؤقت ثانٍ لتوجيت، وزر تبديل على الشاشة ومفتاح Q، وانتقال الكاميرا إلى الشخصية النشطة، وسطر حوار لاسلكي لتوجيت في المهمة الأولى. راجع `HERO_DUO_AR.md` للتفاصيل.
الحالة: التبديل البرمجي الأولي موجود في المستودع، لكنه لم يُختبر بعد داخل Godot أو على هاتف فعلي. المجسمات ما زالت أشكالًا مؤقتة وليست النماذج النهائية، كما أن القدرات الخاصة والملابس المستقلة لم تُنفذ بعد.
