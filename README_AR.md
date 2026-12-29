# CAIRO SHADOWS — Unreal Engine 5 + Blender (Production Track)

**المحرك الأساسي للعبة: Unreal Engine 5.**  
**أداة صناعة الشخصيات والبيئات والأنيميشن: Blender.**

هذا الفرع هو مسار الإنتاج المعتمد للعبة ثلاثية الأبعاد بمنظور الشخص الثالث، مع دعم الكمبيوتر وAndroid. ملفات Godot القديمة محفوظة في المستودع للتوافق والأرشفة، لكنها ليست مسار التشغيل المستهدف لهذه النسخة.

## المشروع
- ملف Unreal: `CAIRO_SHADOWS.uproject`
- كود C++: `Source/CairoShadows/`
- إعدادات المحرك: `Config/`
- سكريبتات إعداد الخريطة والاستيراد: `Content/Python/`
- مسار أصول Blender: `BLENDER_PIPELINE/`
- تقرير التنفيذ: `UNREAL5_MIGRATION/UE5_PRODUCTION_VERTICAL_SLICE_AR.md`

## خط إنتاج الشخصيات
1. تشغيل `BLENDER_PIPELINE/create_hero_duo_rigged.py` عبر Blender.
2. ينتج السكريبت ملفات Blender قابلة للتحرير وFBX ليوسف وتوجيت والأعداء، مع Armature ووزن ربط أولي وحركات Idle / Walk / Run.
3. تنزيل Artifact المسمى `CairoShadows-UE5-Blender-Rigged-Assets` من GitHub Actions.
4. فتح Unreal Editor وتشغيل `Content/Python/import_cairo_hero_fbx.py` مع مسار مجلد FBX.
5. يقوم السكريبت باستيراد Skeletal Mesh والأنيميشن وربطها بالـ C++ class defaults.

> النماذج المولدة هنا شخصيات إجرائية أولية قابلة للتحريك، وليست نسخًا نهائية مطابقة للصور المرجعية أو أصولًا سينمائية عالية التفاصيل. الوصول إلى تطابق يوسف وتوجيت يتطلب صور مرجعية واضحة أمامية وجانبية وخلفية واعتماد التصميم النهائي.

## إعداد الخريطة
1. افتح `CAIRO_SHADOWS.uproject` باستخدام Unreal Engine 5 مع C++ toolchain.
2. بعد اكتمال تجميع C++، شغّل `Content/Python/setup_cairo_mission_map.py` من Unreal Editor Python.
3. ينشئ السكريبت `/Game/Maps/Mission01` ويضيف PlayerStart وإضاءة وNavMeshBoundsVolume.
4. نفّذ Build Paths ثم اضغط P للتحقق من تغطية الـ NavMesh.
5. اضغط Play واختبر حركة اللاعب ومطاردة الأعداء ومنطقة الاستخراج.

## التحكم
- الكمبيوتر: WASD، الماوس، Space، LMB، R، Tab.
- الهاتف: Unreal Virtual Joystick وأزرار FIRE / RELOAD / JUMP / SWITCH.

## التحقق
- GitHub Actions يفحص ملفات المشروع وسكريبتات Python.
- GitHub Actions يشغّل Blender في الوضع headless لتوليد ملفات FBX وBlend.
- هذه الفحوصات لا تُعد بديلًا عن UnrealBuildTool أو Play-in-Editor.
- لم يُعلن عن APK جاهز قبل توفر تجميع Unreal فعلي وإعداد Android SDK/NDK ونجاح اختبار على جهاز.

## المتطلبات
- Unreal Engine 5.x وإصدار مطابق لمكونات المشروع.
- Visual Studio 2022 مع C++ Desktop/Game Development على Windows، أو toolchain مدعوم.
- Blender 3.x أو أحدث.
- Android Studio / SDK / NDK المتوافقة مع إصدار Unreal عند تجهيز APK.

