# مساحة ترحيل CAIRO SHADOWS إلى Unreal Engine 5

هذه المساحة مخصصة لخطة النقل إلى Unreal Engine 5 فقط. ملفات Godot الأصلية في جذر المستودع محفوظة ولا يتم حذفها أو استبدالها.

## الحالة الحالية
- المشروع الأصلي: Godot 4.
- الفرع: unreal5-migration.
- اتجاه الكاميرا المعتمد: Third Person Over-the-Shoulder (TPS).
- الشخصيتان القابلتان للعب: يوسف وتوجيت.
- المنصة المستهدفة أولًا: Android.
- بيئة المستخدم: Android browser فقط، دون PC، والميزانية صفر.

## الأدوات الموصولة بمسار المشروع
- **GitHub**: المصدر الرئيسي للملفات والتاريخ؛ كل إعدادات هذا المسار موجودة في هذا الفرع.
- **GitHub Codespaces**: مساحة تحرير سحابية لملفات C++ والإعدادات. افتح المستودع من زر Code ثم Codespaces. ملف الإعداد موجود في `.devcontainer/devcontainer.json`. Codespaces لا يحتوي Unreal Editor ولا GPU مضمونًا.
- **GitHub Actions**: يبني نماذج Blender الأولية تلقائيًا عند تعديل ملفات `BLENDER_PIPELINE/` أو يدويًا من تبويب Actions. الناتج يحفظ كـ Artifact باسم `cairo-shadows-blender-blockouts` لمدة 14 يومًا.
- **Google Colab**: دفتر جاهز لتشغيل نفس سكريبتات Blender من المتصفح وتنزيل ملفات `.blend` و`.glb`: `BLENDER_PIPELINE/CAIRO_SHADOWS_Blender_Pipeline.ipynb`. افتحه في Colab عبر File > Upload notebook أو من GitHub بعد فتحه في Colab.

## تشغيل Blender تلقائيًا عبر GitHub
1. افتح تبويب Actions في المستودع.
2. اختر **CAIRO SHADOWS - Blender Asset Pipeline**.
3. اضغط **Run workflow** على فرع `unreal5-migration`.
4. بعد انتهاء التشغيل، افتح المهمة ثم نزّل Artifact باسم `cairo-shadows-blender-blockouts`.
5. يحتوي على مشهد شارع القاهرة ومشهد يوسف وتوجيت بصيغتي `.blend` و`.glb`.

يمكن أيضًا تشغيل البناء تلقائيًا عند دفع تعديل إلى ملفات `BLENDER_PIPELINE/`.

## حدود مهمة
- هذه الأدوات تربط تحرير المصدر وتشغيل Blender headless وإنتاج ملفات أصول أولية؛ لا تشغّل Unreal Editor الرسومي ولا تثبت أن مشروع UE5 كامل أو قابل للبناء.
- GitHub Actions وColab موارد مؤقتة ولها حدود استخدام؛ توفر GPU في Colab غير مضمون، ولا يحتاج هذا الـblockout إلى GPU.
- النماذج الحالية blockout هندسي مؤقت وليست نماذج بشرية نهائية أو Rig/Animation.
- لا يتم دمج هذا الفرع في `main` ولا استبدال مشروع Godot.
- ملفات UAsset والخرائط النهائية يجب إنشاؤها/استيرادها داخل Unreal Editor.

## أنظمة اللعب المضافة في الفرع
- HealthComponent للصحة والضرر والموت.
- WeaponComponent لإطلاق Raycast/Line Trace والذخيرة وإعادة التعبئة.
- Fire/Reload مربوطان بمدخلات لوحة المفاتيح وGamepad.
- EnemyCharacter وEnemyAIController لملاحقة اللاعب، ويحتاجان NavMesh في الخريطة.
- دليل استيراد أصول Blender وتخطيط أول خريطة: `UNREAL5_MIGRATION/ASSET_IMPORT_AND_WORLD_AR.md`.
- قائمة تحقق الخريطة: `UNREAL5_MIGRATION/PLAYABLE_MAP_CHECKLIST_AR.md`.

## ما زال مطلوبًا داخل Unreal Editor
- استيراد ملفات GLB فعليًا وإنشاء Materials وSkeletal Mesh/Animation Blueprint للشخصيات عند توفر Rig مناسب.
- إنشاء ملف خريطة UMap؛ دليل العالم وقائمة التحقق لا ينشئان الخريطة تلقائيًا.
- Compile واختبار Play-in-Editor وضبط NavMesh وواجهات HUD.

## ترتيب التطوير
1. تجهيز أصول Blender أولية قابلة للتنزيل.
2. بناء مشروع Unreal ومكونات TPS في C++/Blueprints.
3. استيراد GLB/FBX داخل Unreal Editor وإنشاء المواد والخرائط.
4. اختبار المحرر والبناء على بيئة Unreal متوافقة قبل إعلان أي نسخة قابلة للعب.
