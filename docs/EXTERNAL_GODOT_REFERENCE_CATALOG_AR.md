# كتالوج مشاريع ومراجع Godot الخارجية — ACTION-GAME

هذا الملف يسجل مشاريع مفتوحة المصدر تمت مراجعة تعليماتها وملفات الترخيص. هي مراجع هندسية وفنية، وليست إضافات مرتبطة تلقائيًا باللعبة. لا ننسخ أي أصل إلى اللعبة قبل التحقق من الترخيص والحجم والتوافق والأداء.

## 1. Volcano Rally — AIUNIQreate
- الرابط: https://github.com/aiuniqreate/volcano-rally
- الترخيص: MIT للكود والنماذج التي أنشأها صاحب المشروع؛ أصول Poly Haven المذكورة CC0 وليست ضمن المستودع.
- ما تعلمناه: photogrammetry، high-poly، ridged noise، HDRI، shadow maps، edge wear، volumetric smoke، skid marks، instanced particles، motion blur/color grade.
- التطبيق: التكييف المكتوب في `assets/references/upstream/volcano-rally/`، ونظام آثار انزلاق اللاعب الحالي. لم ننسخ مشهد Three.js الثقيل أو GLB المركبات إلى لعبتنا.

## 2. OpenCity — webgl-games
- الرابط: https://github.com/webgl-games/opencity
- المحرك: Godot 4.7.
- الترخيص: كود MIT؛ Quaternius mannequin CC0، وتفاصيل الأصول في CREDITS.md.
- ما يفيد: قيادة المركبات، دخول/خروج السيارة، شاحنة ومروحية، حركة مرور ومشاة، مدينة إجرائية، كاميرا متابعة، واختبارات تشغيل آلية تحقن مدخلات اللاعب بدل تغيير الفيزياء مباشرة.
- قرار الدمج: مرجع ممتاز لتوسعة المركبات/المرور لاحقًا، لكن لا ننقل نظام القيادة كاملًا الآن لأنه سيغيّر حلقة اللعب الحالية. نعيد استخدام الأنماط المعمارية فقط عندما تتطلب المهمة مركبة فعلية.

## 3. Landscape Demo — OverfortGames
- الرابط: https://github.com/OverfortGames/LandscapeDemo
- الترخيص: CC0 1.0 حسب README، مع ذكر Terrain3D كمكوّن منفصل.
- ما يفيد: Terrain3D، تشكيل تضاريس، سحب حجمية مبنية على 3D noise، وماء shader.
- التطبيق: نستخدمه كمرجع لتطوير الصحراء والوديان والواحات. أي استخدام فعلي لـ Terrain3D يتطلب تثبيت نسخة الإضافة ومراجعة ترخيصها وتوافقها مع Godot المستخدم.

## 4. Godot 4 Overgrown Subway Demo — mikatomik
- الرابط: https://github.com/mikatomik/Godot-4-Overgrown-Subway-Demo
- ما يفيد: LightMapGI، ReflectionProbe، SSAO/SSIL/Glow، Decal، AudioStreamPlayer3D، وتوزيع بيئة داخلية.
- تحذير ترخيص: بعض Ivy assets مرخصة CC-BY-NC 4.0 (غير تجاري)، لذلك لا ننقل هذه الأصول إلى لعبة قد تُباع أو تُحقق دخلًا. نقتبس فقط التقنيات أو نستبدلها بأصول MIT/CC0 متوافقة.

## 5. Abandoned Spaceship Demo — Perfoon
- الرابط: https://github.com/perfoon/Abandoned-Spaceship-Godot-Demo
- ما يفيد: baked lightmaps، trim-sheet materials، vertex-color terrain blending، volumetric fog، SSAO/SSIL وReflectionProbe.
- تحذير: الأصول المشار إليها في مشروع Subway تتضمن محتوى غير تجاري؛ يجب مراجعة كل ملف على حدة قبل إعادة الاستخدام.

## ملاحظات توافق Godot
- Godot volumetric fog يعمل على Forward+ فقط؛ لا يعمل على Forward Mobile أو Compatibility. لذلك لا نفرضه على نسخة Android.
- MultiMesh مناسب للأجسام المتكررة، وLOD/visibility ranges لتقليل تفاصيل الأجسام البعيدة.
- نفضّل baked lighting للعناصر الثابتة على الأجهزة الضعيفة، مع ظلال ديناميكية محدودة للشخصيات.
- Decals على Mobile لها حدود مقارنة بـ Forward+؛ استخدمنا ground traces خفيفة بحد أقصى للعدد كحل قابل للتوافق بدل الاعتماد على decal كثيف.
- أي نظام جديد يجب أن يمر باختبار Godot headless وAndroid export، ثم قياس FPS على جهاز فعلي قبل رفع الإعداد الافتراضي.

## النطاق الفني العام
هذه التقنيات موجهة إلى جميع عناصر اللعبة: يوسف وتوجيت، الأعداء والزعماء، الأسلحة، المركبات، العمارة، الأرض، الصخور، النباتات، الأثاث، الزجاج، القطع القابلة للكسر، والمؤثرات. لا يجوز أن تغيّر تقنيات الخامات أو التوليد ملامح الأبطال أو نسبهم أو هويتهم المرجعية.
