# حالة مشروع Unreal الفعلي — CAIRO SHADOWS

## ما تمت إضافته إلى المستودع
- ملف مشروع Unreal: `CAIRO_SHADOWS.uproject`.
- Module C++ باسم `CairoShadows` وملفات Game/Editor Targets.
- شخصية TPS أساسية: حركة WASD، قفز، كاميرا كتف Spring Arm، وتتبع دوران الكاميرا وتصادمها.
- شخصيتان منفصلتان في الكود: `ACS_YoussefCharacter` و`ACS_TogeetCharacter`.
- PlayerController يبدّل بين يوسف وتوجيت بزر Tab أو زر Gamepad مخصص.
- GameMode يبدأ بيوسف ويستخدم Controller الخاص بالتبديل.
- إعدادات Renderer مبدئية لمسارات Nanite وLumen وVirtual Shadow Maps.
- `.gitignore` لملفات Unreal وBlender المؤقتة.
- مجلد Content موثق لتنظيم الأصول عند استيرادها.

## خط إنتاج Blender — تم اختباره على GitHub Actions
- Workflow: `.github/workflows/blender-assets.yml`.
- آخر تشغيل ناجح: [Run #2](https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52462470367).
- كل خطوات تثبيت Blender وتوليد شارع القاهرة ونموذج يوسف وتوجيت ورفع Artifact انتهت بنجاح.
- Artifact: `cairo-shadows-blender-blockouts`، يحتوي ملفات `.blend` و`.glb`، ومتاح حتى 12 يناير 2027.
- يمكن تنزيله من صفحة Run #2 في قسم Artifacts.

## بيئة التطوير من المتصفح
- Codespaces config: `.devcontainer/devcontainer.json`.
- Colab notebook: `BLENDER_PIPELINE/CAIRO_SHADOWS_Blender_Pipeline.ipynb`.
- هذه الإعدادات لا تثبت Unreal Editor داخل Codespaces ولا توفر GPU مضمونًا لتشغيله.

## إضافات المرحلة التالية
- مكون صحة قابل لإعادة الاستخدام مع حدث تغيّر الصحة والموت.
- مكون سلاح أولي: إطلاق Line Trace من منظور اللاعب، ضرر، مخزن 30 طلقة واحتياطي 120، وإعادة تعبئة.
- ربط Fire بزر الفأرة الأيسر/زناد Gamepad وReload بزر R/زر Gamepad.
- عدو C++ بمكوّن صحة وAI Controller يلاحق اللاعب عبر MoveToActor؛ يحتاج NavMesh داخل الخريطة.
- وثيقة استيراد أصول Blender وتخطيط عالم القاهرة، وقائمة تحقق لأول خريطة قابلة للاختبار.

## ما لم يكتمل بعد
- لم يتم Compile لمشروع Unreal ولم يتم فتحه في Unreal Editor؛ GitHub Actions الحالي يشغّل Blender فقط.
- فئات يوسف وتوجيت الحالية منفصلة برمجيًا لكنهما لا تزالان تستخدمان نفس جسم اللاعب المؤقت؛ يلزم استيراد الأصول وربط Mesh/Skeleton/Animations.
- تبديل البطل ينشئ الشخصية الأخرى في نفس المكان، لكنه لا يحفظ حتى الآن الصحة/الذخيرة/الأنيميشن المستقل لكل بطل.
- لا توجد حتى الآن خريطة UMap/UAsset فعلية أو مهمة مكتملة داخل Unreal؛ الموجود حاليًا أنظمة C++ أولية ودليل إعداد الخريطة.
- إعدادات Lumen/Nanite مبدئية، ويجب مراجعتها بحسب إصدار UE5 والجهاز المستهدف.

## الخطوات التالية
1. تنزيل Artifact واستيراد GLB في Unreal Editor.
2. إنشاء Meshes وMaterials وBlueprints وربط يوسف وتوجيت.
3. إنشاء خريطة UMap فعلية وإضافة PlayerStart وNavMesh وأماكن الأعداء.
4. إضافة أنيميشن السلاح والارتداد وواجهة الصحة والذخيرة وسلوك العدو القتالي.
5. فتح المشروع في إصدار Unreal متوافق وإجراء Compile وPlay-in-Editor واختبار فعلي قبل وصفه بأنه قابل للعب.
