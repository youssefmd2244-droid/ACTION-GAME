# دمج المراجع الخارجية لتطوير الجرافيك في CAIRO SHADOWS

تاريخ المراجعة: 28 ديسمبر 2026

هذا المستند يسجل مراجعة المصادر العامة التالية، ويحوّل تقنياتها المناسبة إلى خطة Godot 4، ولا يعني نسخ مشاريع Three.js كاملة أو استبدال هوية اللعبة.

## 1) Neon Bike Ride
المصدر: https://github.com/aiuniqreate/neon-bike-ride
الملفات التي تمت مراجعتها: README.md, PROMPT.txt, source/city.js, source/blender/bike.py, source/blender/car.py, THIRD-PARTY.txt.

تقنيات قابلة للنقل:
- PBR: خرائط albedo/normal/roughness للأسفلت والخرسانة والمعدن والجلد والمطاط.
- emissive maps للواجهات واللافتات مع glow محدود.
- wet asphalt: خفض roughness محلياً في مناطق البلل، مع ripple normals وإظهار الانعكاسات فقط على البرك.
- fog وACES/filmic grading، مع الحفاظ على قابلية إيقاف التأثيرات على الأجهزة الأضعف.
- نمذجة المركبات كأجزاء منفصلة قابلة للخامات والصيانة، لا كمجسم صندوقي واحد.

ما لن ننقله حرفياً:
- Three.js Reflector / planar reflections عالية الدقة؛ لا نضيف انعكاساً مكلفاً في مسار Android الافتراضي.
- لا نضيف bike.glb أو car.glb تلقائياً إلى المشروع؛ نحتاج مراجعة الأصول والحجم والـ import والملاءمة البصرية أولاً.

## 2) Snow Rally
المصدر: https://github.com/aiuniqreate/snow-rally
الملفات التي تمت مراجعتها: README.md, skills/make-3d-snow-world/SKILL.md, skills/make-3d-snow-world/references/ten-words.md, example/index.html, THIRD-PARTY.txt.

تقنيات قابلة للنقل:
- procedural terrain باستخدام fractal/simplex noise مع مسارات واضحة وتدرج ارتفاع.
- hard-surface modeling: ألواح منفصلة، حواف bevel، عجلات ومكونات ميكانيكية.
- MultiMesh/instancing للتفاصيل المتكررة.
- contact shadows وآثار أرضية مؤقتة مرتبطة بمكان العجلات أو الأقدام.
- particles ذات سرعة وجاذبية وعمر محدد، مع تقليل العدد حسب مستوى الجودة.
- فصل الجسم البطل عن ضبابية الحركة والتأثيرات اللاحقة.

تطبيقها على اللعبة:
- ننقل مبادئ التضاريس والآثار والجزيئات إلى صخور ورمال الصحراء، ولا نغيّر القاهرة إلى عالم ثلجي.
- لا ندّعي وجود نظام تعليق لمركبة قابلة للقيادة قبل بناء مركبة gameplay واختبار فيزياء العجلات.

## 3) One Cat, Ten Styles
المصدر: https://github.com/aiuniqreate/one-cat-ten-styles
الملفات التي تمت مراجعتها: README.md, index.html, LICENSE.

تقنيات قابلة للنقل:
- shader واحد مع معاملات style قابلة للتبديل بدلاً من إنشاء عشرة أصول منفصلة.
- quantization/pixelation، posterization، hatch/edge shading، watercolor grain، neon rim، وbrush-like color breakup كأنماط اختيارية للصور والبطاقات.
- يبقى النمط الافتراضي للعبة واقعياً؛ أنماط العرض لا تُطبّق على وجوه يوسف وتوجيت أو مجسماتهما المرجعية.

## التراخيص والأصول
- المستودعات الثلاثة تعلن MIT؛ يجب الاحتفاظ بإشعار الترخيص عند إعادة استخدام الكود أو النماذج المشمولة.
- Neon Bike Ride يذكر خامات Poly Haven المحددة بترخيص CC0، بينما بقية الأصول الخارجية لها شروطها الخاصة.
- Snow Rally يذكر أصول Poly Haven CC0 وmeshoptimizer MIT؛ يجب الاحتفاظ بإشعارات الطرف الثالث.
- One Cat Ten Styles لا يعتمد على صور أو نماذج خارجية بحسب README، ويعلن MIT للكود.
- لا يتم نسخ شعار AIUNIQreate أو اسمه التجاري إلى اللعبة.
- لا يتم تنزيل أو تضمين أصول GLB/صور كبيرة إلا بعد فحص الحجم، المصدر، الترخيص، الاستيراد، الأداء، وملاءمة الهوية.

## بوابة الجودة
كل تقنية جديدة يجب أن:
1. تعمل في Godot 4 مع renderer Compatibility المستخدم حالياً.
2. تكون قابلة للإيقاف أو خفض الدقة/العدد على Android.
3. لا تغيّر تصميم يوسف وتوجيت أو حركة اللعب أو الكاميرا.
4. تحصل على اختبار smoke أو test مستقل.
5. لا توصف بأنها تحسّن الأداء قبل القياس على نفس الهاتف والمشهد والإعدادات.
