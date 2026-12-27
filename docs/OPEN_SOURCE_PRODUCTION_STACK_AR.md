# خطة منظومة الإنتاج المفتوحة للعبة Cairo Shadows

هذه الخطة تختار الأدوات بحسب محرك المشروع الفعلي (Godot 4.4.1) واستهداف Android، ولا تثبّت كل إضافة عشوائيًا. أي إضافة لا تدخل اللعبة إلا بعد اختبار التوافق، الأداء، الترخيص، وعدم تكرار نظام موجود.

## القرار المعماري

- محرك اللعبة: Godot 4.4.1، GDScript، GLB/glTF 2.0.
- خط النمذجة: Blender في GitHub Actions، مع استيراد GLB إلى Godot.
- أولوية التشغيل: Android أولًا؛ Compatibility renderer حاليًا. لا نفترض أن إضافة GDExtension تعمل على Android لمجرد أنها تعمل على Linux.
- لا نستبدل نظام اللاعب/اللمس/القتال الحالي بإطار تحكم آخر. الإضافات الجديدة تُوصل عبر واجهات صغيرة ومعزولة.
- لا نضيف إضافات غير مستخدمة أو مستودعات ضخمة إلى APK. أدوات البناء تبقى في CI، ومكونات التشغيل فقط تدخل الحزمة.

## سجل الأدوات وحالة الدمج

| المجال | الأداة / المصدر | الترخيص / الملاحظة | القرار الحالي |
|---|---|---|---|
| نماذج وHDRI | Poly Haven | CC0 | مستخدم بالفعل عبر workflow؛ ستضاف الأصول على دفعات بعد فحص GLB |
| خامات PBR | ambientCG | CC0 1.0 | أولوية الدمج التالية: BaseColor/Normal/Roughness/AO مع ضغط مناسب للموبايل |
| شخصيات وحزم ألعاب | Quaternius | راجع ترخيص كل حزمة QAL/CC0 قبل التوزيع | مصدر للشخصيات والبيئات؛ يلزم اختبار Skeleton والـclips قبل الاستبدال |
| مؤثرات وصوت وواجهات | Kenney | الأصول الشائعة CC0؛ تحقق من صفحة الحزمة | مصدر آمن للـprototype والـUI/SFX بعد تسجيل provenance |
| نماذج من صورة إلى 3D | TripoSR | MIT للمشروع والأوزان وفق المستودع | أداة إنتاج خارج وقت التشغيل؛ تتطلب GPU ومرحلة تنظيف Blender |
| توليد PBR عالي الجودة | Microsoft TRELLIS.2 | MIT للكود/النموذج مع مراجعة تراخيص الاعتماديات | مرشح GPU اختياري؛ لا يعمل على runner العادي بلا GPU |
| AI للأعداء | LimboAI | MIT؛ إضافة C++/GDExtension | تجربة معزولة لاحقًا على Godot 4.4.1 وAndroid export؛ لا نستبدل AI الحالي قبل قياسه |
| سلوك الأعداء | Beehave | MIT بحسب المستودع | بديل لـLimboAI وليس معه؛ لا نثبت الاثنين معًا |
| كاميرا سينمائية | Phantom Camera | MIT | مرشح لسينمائيات المشاهد فقط؛ لا يركب على كاميرا اللعب الحالية قبل إثبات عدم تعارض اللمس |
| تضاريس واسعة | Terrain3D | MIT، C++ GDExtension، Godot 4.4+ | مؤجل: خريطة القاهرة الحالية شارع حضري وليست عالمًا مفتوحًا؛ اختبر Android binaries أولًا |
| فيزياء | Godot Jolt | MIT، GDExtension | مؤجل: لا نغيّر backend الفيزياء أثناء إصلاح التحكم؛ يلزم اختبار تصادمات اللاعب والأعداء وAndroid |
| انتشار نباتات/عناصر | ProtonScatter | MIT | منخفض الأولوية للبيئة الحضرية؛ يستخدم فقط عند بناء حدائق/أطراف المدينة |
| حوار قصصي | Dialogue Manager | MIT، لكن الإصدارات الحالية قد تستهدف Godot أحدث من 4.4.1 | لا نضيفه الآن؛ نظام الحوار المحلي موجود. لا نرقّي Godot لمجرد إضافة addon |
| اختبارات | Godot headless + اختبارات المشروع | — | إلزامي لكل PR وتغيير في الأصول |

## مراحل الدمج الفعلية

### المرحلة A — أصول واقعية للمشهد الحالي
1. تنزيل خامات ambientCG CC0 المناسبة للأسفلت والخرسانة والجص والمعدن.
2. إنشاء ملفات Material/Texture في Godot مع خرائط PBR المتاحة.
3. تقليل الصور إلى 1K أو 2K للموبايل، ضغط ASTC/ETC2، وتجنب تحميل خرائط 4K غير الضرورية.
4. وضع نماذج Poly Haven في نقاط اختبار محددة بالمشهد، مع Collision مبسط وقياس draw calls والذاكرة.
5. الاحتفاظ بالمجسمات الإجرائية كبديل آمن حتى نجاح الاستيراد والاختبار.

### المرحلة B — الشخصيات والتحريك
1. جلب حزمة شخصية مرخصة، وتسجيل المصدر والترخيص وSHA-256.
2. فحص Skeleton، أسماء العظام، skin weights، وعدد المواد.
3. اختبار Idle/Walk/Run/Jump/Hit/Attack/Dodge/Death وretarget داخل Blender/Godot.
4. لا نستبدل شخصيات Youssef/Togeet قبل اختبار الحركة داخل المشهد وعدم حدوث foot sliding أو كسر للـhitboxes.

### المرحلة C — قتال وذكاء اصطناعي
1. بناء تجربة فرعية لـLimboAI على عدو واحد: patrol → detect → pursue → flank/attack → recover.
2. مقارنة السلوك مع AI الحالي في smoke tests.
3. قياس CPU والذاكرة على Android؛ إذا فشل GDExtension أو زاد الحمل، نحتفظ بـGDScript الحالي.
4. إضافة أنظمة cover/stealth/finishers كطبقات فوق state machine، لا كأنظمة متضاربة.

### المرحلة D — الكاميرا والمؤثرات والصوت
1. تقييم Phantom Camera للمشاهد السينمائية والانتقالات فقط.
2. إبقاء كاميرا اللعب الحالية مسؤولة عن right-side touch وADS حتى اجتياز اختبار multitouch.
3. إضافة VFX وSFX مرخصة (muzzle flash, impact, footsteps, ambience) مع أحجام ونسخ mobile.
4. دمج الصوت عبر AudioBus groups منفصلة (SFX, UI, Music, Voice) والتحكم في مستوياتها.

### المرحلة E — خريطة أكبر
1. استخدام Terrain3D فقط إذا تحولت اللعبة إلى مناطق خارجية كبيرة؛ للمناطق الداخلية/الشوارع نفضل modular meshes وGridMap.
2. اختبار Jolt في فرع منفصل فقط عند ظهور احتياج فيزيائي حقيقي.
3. إضافة scatter للأشجار/القمامة/الأثاث عند الحاجة، مع MultiMesh وLOD.

## بوابة قبول أي مكتبة أو أصل

- إصدار Godot مدعوم ومحدد، لا نعتمد على كلمة "Godot 4" وحدها.
- ترخيص الكود والأوزان والأصول والاعتماديات واضح كل على حدة.
- لا توجد مفاتيح API أو خدمات مدفوعة مطلوبة دون موافقة.
- Android export ينجح على ABI المستهدف؛ GDExtension له ملفات Android الصحيحة.
- لا توجد أخطاء في import أو runtime أو تحذيرات جديدة غير مفسرة.
- قياس FPS/CPU/RAM وحجم APK قبل وبعد الدمج.
- اختبارات الحركة واللمس والقتال والحفظ لا تتراجع.
- تسجيل المصدر، الإصدار/commit، الترخيص، تاريخ التنزيل، SHA-256، والتعديلات في manifest.

## روابط رسمية للبدء

- Godot Asset Library: https://godotengine.org/asset-library/
- Godot Asset Store: https://store.godotengine.org/
- Poly Haven: https://polyhaven.com/
- ambientCG: https://ambientcg.com/
- Quaternius: https://quaternius.com/
- Kenney: https://kenney.nl/assets
- TripoSR: https://github.com/VAST-AI-Research/TripoSR
- TRELLIS.2: https://github.com/microsoft/TRELLIS.2
- LimboAI: https://github.com/limbonaut/limboai
- Beehave: https://github.com/bitbrain/beehave
- Phantom Camera: https://github.com/ramokz/phantom-camera
- Terrain3D: https://github.com/TokisanGames/Terrain3D
- Godot Jolt: https://github.com/godot-jolt/godot-jolt
- ProtonScatter: https://github.com/HungryProton/ProtonScatter

## ما لا تعنيه هذه الخطة

وجود رابط أو سجل مكتبة لا يعني أن الإضافة نُزلت أو دُمجت أو أن اللعبة تستخدمها. الحالات أعلاه تميز بوضوح بين مستخدم، مرشح، ومؤجل. لا ندّعي تحسنًا بصريًا أو أداءً قبل رؤية الأصول داخل المشهد ونجاح اختبار Android فعلي.
