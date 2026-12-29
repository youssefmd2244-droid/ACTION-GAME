# CAIRO SHADOWS — UE5 Production Vertical Slice

## المحرك والنسخة المرجعية
- Unreal Engine 5 هو محرك اللعبة الأساسي في هذا المسار.
- Blender هو خط إنتاج النماذج والخامات والعظام والأنيميشن.
- مشروع UE5: `CAIRO_SHADOWS.uproject`.
- فرع التطوير الحالي: `unreal-engine-5-production`.

## ما تم تنفيذه في الكود
- شارع Cairo greybox بطول يقارب 100 متر، أرصفة، مبانٍ، أعمدة إنارة وغطاء قتالي.
- نظام المهمة الأولى: عدوّان، صحة وذخيرة، صناديق دعم، منطقة استخراج.
- أزرار UMG للمس: إطلاق، تلقيم، قفز، تبديل بطل.
- Unreal Virtual Joysticks وربط محاور الحركة والكاميرا.
- إضافة SkeletalMeshComponent للاعب والأعداء مع حقول أصول قابلة للتعيين.
- اختيار Idle / Walk / Run حسب سرعة الشخصية بعد تعيين ملفات الأنيميشن.
- AIController يستخدم MoveToActor؛ يحتاج NavMesh فعليًا لتوليد مسارات حول العوائق.

## خط إنتاج Blender
الملف `BLENDER_PIPELINE/create_hero_duo_rigged.py` ينشئ نماذج أولية مستقلة ليوسف وتوجيت والأعداء، مع:
- Armature وعظام للجذع والرأس والذراعين والساقين.
- Vertex Groups وArmature Modifier لكل جزء.
- حركات أولية متكررة Idle / Walk / Run.
- تصدير FBX لكل شخصية وملف Blend قابل للتحرير.
- GitHub Actions يشغّل Blender headless ويرفع المخرجات كـ Artifact باسم `CairoShadows-UE5-Blender-Rigged-Assets`.

**حدود فنية:** هذه شخصيات procedural blockout قابلة للتحريك وليست نماذج نهائية عالية التفاصيل أو مطابقة للهوية من الصور. الربط الحالي rigid-per-part skinning، وليس weight painting ناعمًا احترافيًا. الحركات إجرائية أولية وليست Motion Capture.

## استيراد وربط الشخصيات في Unreal
1. افتح Artifact الخاص بـ Blender من صفحة Actions الخاصة بفرع الإنتاج.
2. فك ضغطه، وحدد مجلد `rigged` الذي يحتوي ملفات FBX.
3. افتح المشروع في Unreal Editor بعد تجميع C++.
4. شغّل `Content/Python/import_cairo_hero_fbx.py` مع مسار مجلد FBX.
5. يستورد السكريبت Skeletal Mesh والأنيميشن، ثم يحاول تعيين الأصول إلى CDO لكل من Youssef وTogeet وEnemy.
6. راجع Output Log وContent Browser؛ أسماء AnimSequence تختلف حسب إصدار FBX importer، لذلك قد يلزم تعديل الربط اليدوي إذا لم تتطابق أسماء الأصول.

## إعداد Mission01 وNavMesh
1. افتح Unreal Editor مع PythonScriptPlugin مفعّلًا.
2. شغّل `Content/Python/setup_cairo_mission_map.py`.
3. يحاول السكريبت إنشاء `/Game/Maps/Mission01` وإضافة PlayerStart وإضاءة وNavMeshBoundsVolume.
4. نفّذ Build Paths، واضغط P للتأكد من تغطية الشارع ومناطق الأعداء.
5. اختبر حركة الأعداء حول الغطاء. إعداد RuntimeGeneration Dynamic مضاف لتحديث الملاحة عند وجود هندسة مولّدة وقت التشغيل، لكن يجب التحقق من ذلك داخل إصدار UE5 المستهدف.

## اختبارات تم إجراؤها
- نجح GitHub Actions في التحقق الثابت من ملف المشروع وسكريبتات Python ووجود نقاط تكامل UE5.
- Blender pipeline قيد التشغيل/التحقق عبر GitHub Actions؛ راجع نتيجة آخر run قبل اعتماد ملفات FBX.
- لم يتم حتى الآن إثبات UnrealBuildTool Compile أو فتح Unreal Editor أو Play-in-Editor من بيئة GitHub Actions.
- لم يتم بناء APK أو اختباره على هاتف Android.

## المتبقي قبل إعلان نسخة قابلة للتجربة
- التأكد من نجاح Blender artifact، ثم استيراد الأصول داخل Unreal Editor.
- التحقق من تجميع C++ على جهاز/Runner مثبت عليه Unreal Engine 5.
- التأكد من إعداد خريطة Mission01 وNavMesh داخل Editor.
- اختبار AI والقتال والتبديل واللمس بصريًا.
- إعداد Android SDK/NDK المتوافقة، ثم بناء APK وتثبيته واختباره فعليًا.

لا تعتبر النسخة قابلة للعب أو APK جاهزًا قبل اجتياز هذه الخطوات.
