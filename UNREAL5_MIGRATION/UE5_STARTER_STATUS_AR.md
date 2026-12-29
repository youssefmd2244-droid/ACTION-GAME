# حالة مشروع Unreal الفعلية — CAIRO SHADOWS

## ما تمت إضافته إلى المستودع
- مشروع Unreal C++ أولي وTPS مع حركة وقفز وكاميرا كتف.
- يوسف وتوجيت كشخصيتين برمجيتين مع تبديل بينهما وحفظ صحة وذخيرة مستقلة لكل بطل.
- HealthComponent للصحة والضرر والموت.
- WeaponComponent لإطلاق Line Trace من منظور اللاعب، ضرر، مخزن 30 واحتياطي 120 وإعادة تعبئة.
- HUD برمجي مبدئي بـUMG يعرض صحة البطل والذخيرة والهدف الحالي.
- Pickups للصحة والذخيرة، مع فرصة إسقاط 45% من الأعداء بعد موتهم.
- Fire/Reload مربوطان بمدخلات لوحة المفاتيح وGamepad.
- EnemyCharacter مع صحة، وEnemyAIController يطارد اللاعب ويهاجمه عند الاقتراب.
- هدف مهمة أولي: قتل عدوين، ثم دخول منطقة الاستخراج لإكمال المهمة.
- سكريبت Unreal Editor Python لإنشاء خريطة Blockout وإضافة الأعداء ومنطقة الاستخراج: `Content/Python/create_cairo_port_blockout.py`.
- دليل تشغيل المحرر وفحوصات الخريطة: `UNREAL5_MIGRATION/EDITOR_SETUP_AND_TEST_AR.md`.

## خط Blender
[تشغيل GitHub Actions الناجح](https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52465191331) أنتج Artifact باسم `cairo-shadows-blender-blockouts` يحتوي شارع القاهرة ويوسف وتوجيت ومجموعة ميناء القاهرة بصيغ BLEND وGLB. هذه أصول Blockout أولية وليست نماذج بشرية نهائية أو Rig.

## ما يحتاج تشغيل Unreal Editor
1. Compile للمشروع في إصدار Unreal متوافق.
2. تشغيل سكريبت Python لإنشاء `L_Cairo_Port_Blockout` وحفظ UMap.
3. فحص NavMesh وPlayerStart وظهور الأعداء ومنطقة الاستخراج.
4. تشغيل `Content/Python/import_cairo_blender_assets.py` من Unreal Editor Python Console مع مسار المجلد الذي يحتوي GLB، ثم مراجعة المجسمات والخامات يدويًا.
5. اختبار المهمة: اقتل العدوين ثم ادخل منطقة الاستخراج؛ واختبر Fire/Reload وتبديل البطل وحفظ حالته.

## ما لم يتم التحقق منه
- لم يتم تشغيل Unreal Editor أو Compile لهذا المشروع في بيئة العمل الحالية.
- سكريبت إنشاء الخريطة موجود في المستودع لكنه لم يُشغّل؛ لذلك لا يوجد ادعاء بوجود ملف UMap محفوظ حتى الآن.
- ملفات GLB تم توليدها ورفعها كـArtifact، لكنها لم تُستورد بعد داخل Unreal. شخصيات يوسف وتوجيت لا تزال تحتاج Skeletal Mesh وRig وAnimation Blueprint حقيقية.
- لا توجد رسوم إطلاق/ارتداد أو أنيميشن نهائي أو مهمة مصقولة؛ الـHUD الحالي نسخة أولية برمجية تحتاج اختبارًا بصريًا وتحسينًا.
- إعدادات Lumen/Nanite مبدئية ويجب فحصها داخل المحرك وعلى الجهاز المستهدف.

## ملاحظة المنصة
GitHub وCodespaces وColab تساعد في إدارة المصدر وتشغيل Blender، لكنها لا تستبدل Unreal Editor الرسومي. لا يمكن تأكيد نسخة قابلة للعب من دون Compile واختبار داخل المحرك.
