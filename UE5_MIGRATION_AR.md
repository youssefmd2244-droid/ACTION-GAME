# تحويل ACTION-GAME إلى Unreal Engine 5

## القرار
المحرك المستهدف أصبح Unreal Engine 5. تمت إضافة هيكل مشروع C++ أولي على فرع `unreal-engine-5` مع ملف `ACTION-GAME.uproject` وملفات Target وBuild وConfig.

## ما أُنشئ في هذا الفرع
- ACTION-GAME.uproject
- Source/ActionGame/ActionGame.Build.cs
- Source/ActionGame/ActionGame.h وActionGame.cpp
- Source/ActionGame.Target.cs وActionGameEditor.Target.cs
- Config/DefaultEngine.ini وDefaultGame.ini

## خطة نقل الأنظمة
1. نقل منطق اللعبة من GDScript إلى C++ وBlueprints؛ لا يمكن تحويله آليًا بمجرد تغيير امتداد الملفات.
2. إعادة بناء الشخصيات والتحكم والكاميرا والحركة والقتال في Unreal.
3. نقل المشاهد والخرائط تدريجيًا، وإعادة إعداد الإضاءة والخامات والتصادمات وNavigation.
4. استخدام Blender كمرحلة تجهيز للأصول، ثم استيراد FBX إلى Unreal. يمكن الاحتفاظ بملفات GLB كصيغة تبادل، لكن FBX هو مسار الاستيراد العملي المعتاد.
5. ربط أدوات توليد الأصول الخارجية كخط إنتاج منفصل، لا كاعتماد وقت تشغيل داخل اللعبة.
6. إعداد خرائط صغيرة واختبار البناء والأداء قبل نقل محتوى أكبر.

## الأدوات الخارجية
- TripoSR: https://github.com/VAST-AI-Research/TripoSR
- Stable Fast 3D: https://github.com/Stability-AI/stable-fast-3d
- Meshroom: https://github.com/alicevision/Meshroom
- Shape Studio: https://github.com/senacula/senacula-shapestudio
- Procgen Maps: https://github.com/Beneking102/bene-proggen-maps

## ما لم يتم بعد
هذا الهيكل ليس لعبة مكتملة ولا يعني أن Unreal Editor أو البناء قد تم تشغيلهما. لم تُنقل بعد أنظمة Godot أو المشاهد والأصول الفعلية، ولم يتم اختبار التوافق أو إنتاج ملف تشغيل. يتطلب ذلك فتح المشروع في نسخة Unreal Engine 5 مثبتة على جهاز تطوير، ثم تنفيذ النقل والاختبارات.
