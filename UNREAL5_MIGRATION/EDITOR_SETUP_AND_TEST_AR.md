# تشغيل أول خريطة داخل Unreal Editor — CAIRO SHADOWS

## ما أُضيف
السكريبت `Content/Python/create_cairo_port_blockout.py` ينشئ خريطة جديدة باسم:
`/Game/CAIRO/Maps/L_Cairo_Port_Blockout`

ويضيف طريقًا رئيسيًا وأرصفة وكتل مبانٍ جانبية وساحة اشتباك وحواجز تغطية وPlayerStart وNavMeshBoundsVolume وإضاءة وFog وSky Atmosphere. كما يحاول وضع نقطتي Spawn للأعداء إذا كانت فئة C++ قد تم Compile وأصبحت متاحة للمحرر.

هذه خريطة Blockout هندسية مؤقتة وليست تصميم القاهرة النهائي أو أصولًا واقعية مكتملة.

## المتطلبات والخطوات
1. افتح المشروع على جهاز يستطيع تشغيل إصدار Unreal Engine 5 متوافقًا. محرر Unreal الرسومي لا يعمل من متصفح Android أو GitHub Codespaces العادي.
2. افتح `CAIRO_SHADOWS.uproject` وانتظر تحميل المشروع.
3. نفّذ Compile من بيئة Unreal متوافقة إذا طلب المحرر إعادة بناء C++.
4. تأكد من تفعيل Python Editor Script Plugin وEditor Scripting Utilities ثم أعد تشغيل المحرر.
5. من Tools أو File اختر Execute Python Script وحدد `Content/Python/create_cairo_port_blockout.py`.
6. افتح الخريطة من Content/CAIRO/Maps.

## فحوصات بعد الإنشاء
- اضغط P لإظهار تغطية NavMesh. إذا لم تظهر، تأكد من إعدادات Navigation System ومن أن NavMeshBoundsVolume يغطي الأرضية.
- تأكد أن GameMode هو `ACS_GameMode` وأن PlayerStart صالح.
- تحقق أن الأعداء ظهروا وأن AIController يتحرك ويهاجم عند الاقتراب.
- اختبر إطلاق النار وإعادة التعبئة وتبديل يوسف/توجيت، وتأكد أن الصحة والذخيرة ترجعان لكل بطل عند العودة إليه.
- احفظ الخريطة ثم شغّل Play In Editor.

## استيراد نماذج Blender
نزّل Artifact `cairo-shadows-blender-blockouts` من:
https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52462470367

أنشئ مجلدات `Content/CAIRO/Environment` و`Content/CAIRO/Characters`، واستورد GLB عبر مستورد glTF المتاح في نسخة المحرك أو حوّله إلى FBX عبر Blender عند عدم توفر المستورد. تحقق من المقياس والمحاور والخامات. النماذج الحالية Blockout وليست Skeletal Mesh جاهزة؛ لا تربطها باعتبارها Rig نهائيًا.

## حدود صريحة
إضافة السكريبت إلى GitHub لا تنشئ UMap من تلقاء نفسها. ملف الخريطة لا يتولد إلا بعد تشغيل السكريبت داخل Unreal Editor وحفظه بنجاح. لم يتم هنا تشغيل Unreal Editor أو Compile أو Play In Editor، لذلك لم يتم تأكيد هذه الاختبارات بعد.
