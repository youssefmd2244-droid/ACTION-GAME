# تشغيل أول خريطة ومهمتها — CAIRO SHADOWS

## إنشاء الخريطة
السكريبت `Content/Python/create_cairo_port_blockout.py` ينشئ:
- طريقًا رئيسيًا وأرصفة وكتل مبانٍ جانبية وساحة اشتباك وحواجز.
- PlayerStart وNavMeshBoundsVolume.
- إضاءة أساسية وFog وSky Atmosphere.
- نقطتي Spawn للأعداء ومنطقة استخراج للمهمة إذا تم Compile لفئات C++.

اسم الخريطة:
`/Game/CAIRO/Maps/L_Cairo_Port_Blockout`

## تشغيل السكريبت
1. افتح المشروع على جهاز يستطيع تشغيل Unreal Engine 5؛ محرر Unreal الرسومي لا يعمل من متصفح Android أو GitHub Codespaces العادي.
2. افتح `CAIRO_SHADOWS.uproject` ونفّذ Compile إذا طُلب.
3. تأكد من تفعيل Python Editor Script Plugin وEditor Scripting Utilities ثم أعد تشغيل المحرر.
4. من Tools أو File اختر Execute Python Script وحدد `Content/Python/create_cairo_port_blockout.py`.
5. افتح الخريطة من Content/CAIRO/Maps.

## هدف المهمة
- ابدأ من PlayerStart.
- واجه العدوين في الساحة؛ كل عدو يُحتسب عند موته.
- بعد تحقيق شرط قتل عدوين، ادخل منطقة الاستخراج قرب نهاية الطريق لإكمال المهمة.
- إذا لم تظهر الأعداء أو منطقة الاستخراج، تأكد من Compile لفئات C++ ثم أعد تشغيل السكريبت على خريطة جديدة (السكريبت لا يستبدل خريطة موجودة).

## الفحوصات
- اضغط P لإظهار NavMesh وتأكد من تغطية الطريق والساحة.
- تأكد أن GameMode هو `ACS_GameMode`.
- اختبر Fire وReload وتبديل يوسف/توجيت، وتأكد من حفظ الصحة والذخيرة لكل شخصية.
- شغّل Play In Editor واختبر إنهاء المهمة.

## استيراد نماذج Blender
نزّل Artifact `cairo-shadows-blender-blockouts`:
https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52465717830

لتنفيذ الاستيراد الدفعي، شغّل `Content/Python/import_cairo_blender_assets.py` من Unreal Editor Python Console مع مسار المجلد الذي فككت فيه ملفات GLB كوسيط بعد `--`. سيستوردها إلى `/Game/CAIRO/Imported`. افحص النتائج والخامات والـCollision بعد الاستيراد. النماذج الحالية Blockout وليست Skeletal Mesh أو Rig نهائيًا.

## حدود التحقق
السكريبت والأنظمة موجودة في GitHub، لكن لم يتم تشغيل Unreal Editor أو Compile أو Play In Editor هنا. إضافة السكريبت لا تنشئ UMap حتى يتم تشغيله داخل المحرر وحفظ الخريطة.
