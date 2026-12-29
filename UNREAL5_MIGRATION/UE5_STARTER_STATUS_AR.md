# حالة مشروع Unreal الفعلي — CAIRO SHADOWS

## ما تمت إضافته إلى المستودع
- ملف مشروع Unreal: `CAIRO_SHADOWS.uproject`، ووحدة C++ وملفات Targets.
- TPS أساسي مع حركة وقفز وكاميرا كتف، وشخصيتين برمجيتين يوسف وتوجيت وتبديل بينهما.
- إعدادات أولية لـNanite وLumen وVirtual Shadow Maps.
- HealthComponent للصحة والضرر والموت.
- WeaponComponent لإطلاق Line Trace من منظور اللاعب، مع ضرر ومخزن 30 طلقة واحتياطي 120 وإعادة تعبئة.
- ربط Fire بزر الفأرة الأيسر/زناد Gamepad وReload بزر R/زر Gamepad.
- EnemyCharacter بمكوّن صحة وEnemyAIController يلاحق اللاعب عبر MoveToActor؛ يحتاج NavMesh.
- دليل استيراد الأصول وتخطيط عالم القاهرة، وقائمة تحقق لأول خريطة.

## خط إنتاج Blender — تم اختباره على GitHub Actions
- Workflow: `.github/workflows/blender-assets.yml`.
- [آخر تشغيل ناجح](https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52462470367).
- Artifact: `cairo-shadows-blender-blockouts`، ويضم blockout شارع القاهرة ويوسف وتوجيت بصيغ BLEND وGLB. هذه أصول أولية وليست شخصيات نهائية أو Rig.

## ما لم يكتمل بعد
- لم يتم Compile لمشروع Unreal ولم يتم فتحه في Unreal Editor.
- لم يتم استيراد GLB فعليًا، أو إنشاء Skeletal Mesh/Animation Blueprint للشخصيات.
- لم يتم إنشاء ملف خريطة UMap؛ الموجود دليل إعداد وقائمة تحقق فقط.
- لا توجد واجهة HUD أو أنيميشن إطلاق/إعادة تعبئة أو سلوك قتالي متكامل للأعداء.
- تبديل البطل لا يحفظ الصحة والذخيرة المستقلتين لكل شخصية.
- إعدادات Lumen/Nanite مبدئية ويجب مراجعتها داخل إصدار UE5 الفعلي.

## الخطوات المتبقية
1. تنزيل Artifact واستيراد GLB داخل Unreal Editor.
2. إنشاء Materials وربط أصول يوسف وتوجيت وRig/Animations.
3. إنشاء خريطة `L_Cairo_Port_Blockout` مع PlayerStart وCollision وNavMesh.
4. وضع الأعداء واختبار القتال وإضافة HUD والأنيميشن.
5. Compile ثم Play-in-Editor واختبار البناء المستهدف قبل وصفه بأنه قابل للعب.
