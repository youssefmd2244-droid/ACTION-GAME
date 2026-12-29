# حالة مشروع Unreal الفعلي — CAIRO SHADOWS

## ما تمت إضافته
- ملف مشروع Unreal: CAIRO_SHADOWS.uproject.
- Module C++ باسم CairoShadows.
- شخصية لاعب TPS أولية: حركة WASD، قفز، كاميرا كتف Spring Arm وتصادم كاميرا.
- GameMode يحدد شخصية TPS كبطل افتراضي.
- إعدادات Renderer مبدئية لتفعيل مسارات Nanite وVirtual Shadow Maps وLumen في مشروع UE5.
- مجلدات تنظيمية لمحتوى الشخصيات والبيئة والـBlueprints.

## ملاحظات التوافق
- ملف المشروع لا يثبت إصدار Unreal محدد عمدًا.
- ملفات Target تستخدم واجهات Unreal 5.4+؛ يجب مطابقة IncludeOrderVersion وإعدادات البناء مع إصدار المحرك المثبت فعليًا عند أول Compile.
- Enhanced Input plugin مفعّل في ملف المشروع، لكن نموذج الحركة الحالي يستخدم Axis/Action mappings التقليدية لتوفير أساس بسيط قابل للترجمة قبل إنشاء أصول Input Actions.
- لا توجد حتى الآن خرائط UAsset أو نماذج نهائية أو أنيميشن أو نظام قتال/تبديل يوسف وتوجيت.
- لا يمكن تأكيد نجاح Compile أو فتح المحرر من GitHub وحده؛ يلزم تشغيل Unreal Editor/Build Tool في بيئة متوافقة.

## الخطوات التالية
1. فتح CAIRO_SHADOWS.uproject في إصدار UE5 متوافق.
2. توليد ملفات المشروع ثم Compile.
3. إنشاء خريطة اختبار TPS واستيراد GLB الناتج من Blender.
4. تحويل الشخصية المؤقتة إلى Blueprint وتوصيل أصول يوسف وتوجيت.
5. إضافة نظام تبديل الشخصيتين والقتال والأعداء والمهمة الأولى.
