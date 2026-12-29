# مساحة ترحيل CAIRO SHADOWS إلى Unreal Engine 5

هذه مساحة الترحيل فقط. ملفات Godot الأصلية محفوظة في `main` ولا يتم حذفها أو استبدالها.

## الحالة
- الفرع: `unreal5-migration`.
- منظور اللعب: Third Person TPS.
- الأبطال: يوسف وتوجيت.
- الهدف: أعلى جودة بصرية ممكنة؛ لا توجد تنازلات جودة تلقائية.
- Codespaces لتحرير المصدر، وGitHub Actions/Colab لتشغيل Blender. هذه الأدوات لا تشغّل Unreal Editor.

## ما تمت إضافته
- مشروع Unreal C++ أولي وحركة TPS وتبديل يوسف/توجيت.
- HealthComponent وWeaponComponent (Line Trace/ضرر/ذخيرة/Reload).
- Fire/Reload على لوحة المفاتيح وGamepad.
- EnemyCharacter وEnemyAIController لملاحقة اللاعب عبر NavMesh.
- خط Blender سبق أن أنتج Artifact باسم `cairo-shadows-blender-blockouts`:
  https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52462470367
- دليل استيراد الأصول وتخطيط العالم: `ASSET_IMPORT_AND_WORLD_AR.md`.
- قائمة تحقق الخريطة: `PLAYABLE_MAP_CHECKLIST_AR.md`.

## ما يحتاج Unreal Editor
- استيراد GLB وإنشاء Materials وربط Skeletal Mesh/Rig/Animations.
- إنشاء خريطة UMap فعلية مع PlayerStart وCollision وNavMesh.
- إعداد HUD والأنيميشن، ثم Compile وPlay-in-Editor.
- لم يتم حتى الآن فتح Unreal Editor أو Compile أو اختبار اللعب؛ لا تعتبر النسخة قابلة للعب قبل هذه الاختبارات.
