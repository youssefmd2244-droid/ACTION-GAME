# CAIRO SHADOWS — Unreal Engine 5

فرع الترحيل: `unreal5-migration`. ملفات Godot الأصلية محفوظة في `main`.

## الأنظمة الموجودة في المصدر
- Third Person TPS مع حركة وكاميرا كتف.
- يوسف وتوجيت مع حفظ الصحة والذخيرة لكل بطل عند التبديل.
- HealthComponent وWeaponComponent (Line Trace، ضرر، ذخيرة، Reload).
- EnemyCharacter وEnemyAIController (مطاردة ثم هجوم قريب).
- نظام مهمة أولي: اقتل عدوين ثم ادخل منطقة الاستخراج.
- إعدادات أولية لـLumen وNanite وVirtual Shadow Maps.

## أول خريطة
سكريبت إنشاء Blockout موجود في:
`Content/Python/create_cairo_port_blockout.py`

دليل تشغيله وفحص الخريطة:
`UNREAL5_MIGRATION/EDITOR_SETUP_AND_TEST_AR.md`

دليل استيراد أصول Blender:
`UNREAL5_MIGRATION/ASSET_IMPORT_AND_WORLD_AR.md`

Artifact أصول Blender:
https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52465191331

## HUD وأصول البيئة
- HUD ديناميكي مبدئي مكتوب بـUMG/C++ يعرض البطل الحالي والصحة والذخيرة والهدف.
- نظام Pickups للصحة والذخيرة، مع فرصة إسقاط عشوائية بعد موت العدو (45% افتراضيًا).
- مولّد Blender إجرائي لأصول ميناء القاهرة: `Content/Python/blender/create_cairo_port_art_kit.py`، تم تشغيله بنجاح وأنتج BLEND وGLB.\n- سكريبت استيراد دفعي لملفات GLB داخل Unreal Editor: `Content/Python/import_cairo_blender_assets.py`.\n- Niagara مفعّل، والسلاح يدعم خانات اختيارية لمؤثرات الفوهة والاصطدام عند تعيين أنظمة Niagara في المحرر.\n- إعادة ظهور البطل بعد موته مضافة بمهلة 3 ثوانٍ.
- دليل أدوات تحويل الصور إلى 3D ومصادر الأصول المجانية والمؤثرات: `UNREAL5_MIGRATION/FREE_3D_ASSETS_AND_VFX_PIPELINE_AR.md`.

## الحالة بوضوح
السكريبت لم يُشغّل داخل Unreal Editor، ولم يتم Compile أو Play In Editor. بالتالي لا يوجد UMap مؤكد أو نسخة قابلة للعب بعد. Codespaces لا يشغّل Unreal Editor الرسومي ولا يوفر GPU مضمونًا. يلزم محرر Unreal على جهاز متوافق لتأكيد البناء والاستيراد والاختبار.
