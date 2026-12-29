# CAIRO SHADOWS — تكامل أدوات البيئة ومواد PBR

هذا التكامل مخصص لبناء **البيئة فقط**: مبانٍ، شوارع، أرصفة، تضاريس، خامات، ومجسمات ديكور عامة. لا يشمل إنشاء أو استيراد أسلحة أو ملحقاتها.

## الأدوات المضافة

| الأداة | الدور | الترخيص / التوافق المهم |
|---|---|---|
| Seele Scatter Regions | توزيع Static Meshes في Unreal Editor بوصفات وSeed | MIT لمصدر GitHub؛ UE 5.8 على Windows/Win64 في v0.1.2، وUE 5.5 يحتاج إصدار v0.1.0 المطابق؛ Beta ولا يعمل وقت اللعب |
| ModKit | 38 Mesh للمباني والديكور: جدران، أسقف، أعمدة، براميل، صناديق وركام | CC0 1.0؛ ملفات FBX وGLB وBLEND |
| Open Painter | طبقات PBR وأقنعة وBake وتصدير خامات Unreal | GPL-3.0-or-later؛ Blender 5.2+؛ الميزات الأساسية تعمل دون خدمة سحابية |
| DiffusedTexture | توليد خامات AI متوافقة مع شكل المجسم وإسقاطها على UV | GPL-3.0-or-later؛ Blender 4.2+؛ GPU موصى به، SDXL يحتاج VRAM كبيرة |
| COLMAP | إعادة بناء مبانٍ ومواقع من صور متعددة | BSD 3-Clause للمشروع؛ تراخيص الاعتماديات منفصلة |
| TripoSR / Shape Studio / Meshroom | صور إلى مجسمات أو Photogrammetry | راجع متطلبات كل نموذج/اعتمادية |
| Procgen Maps / Mat-Baker | توليد تخطيط المدينة وخبز الخامات | GPL؛ احتفظ بأدوات المصدر منفصلة |

## تثبيت مصادر الأدوات

من جذر المشروع:
```bash
python tools/install_asset_tools.py --list
python tools/install_asset_tools.py
```
يتم استنساخ المصدر إلى `ExternalTools/` فقط. لا يتم تشغيل أي كود خارجي، ولا تثبيت Python packages، ولا تنزيل أوزان AI تلقائيًا. راجع كل مستودع قبل تثبيت إضافته أو تشغيله.

## خط إنتاج البيئة

1. **التقاط الموقع:** صور متعددة متداخلة للمبنى أو الشارع نفسه → COLMAP أو Meshroom → سحابة نقاط/مجسم أولي.
2. **توليد أصول منفردة:** صورة مرجعية واحدة → TripoSR أو Shape Studio؛ لا تعتمد على الناتج دون تنظيف هندسي.
3. **تنظيم المدينة:** Procgen Maps لتخطيط Blockout الشوارع والكتل العمرانية.
4. **مكتبة القطع:** ModKit كقطع معيارية قابلة لإعادة الاستخدام؛ الوحدات مبنية على شبكة 4m (400 Unreal units)، والجدران ارتفاعها 3m (300 uu). استورد FBX مع Import Normals، Generate Lightmap UVs وAuto Collision حسب الحاجة.
5. **تنظيف Blender:** تطبيق transforms، ضبط scale، normals، UV، تقليل polygons، فصل المواد، تسمية SM_، ثم تصدير FBX/GLB.
6. **الخامات:** Open Painter لإنشاء طبقات Base Color / Roughness / Metallic / Normal وBake خرائط AO/Curvature؛ DiffusedTexture لخامات AI على GPU محلي. لا تخلط خرائط AI مع بيانات مرجعية غير مرخصة.
7. **Unreal:** استيراد Static Meshes، إعداد Materials وCollision وLODs/Nanite بعد فحص الحجم، ثم وضعها في Content/Environment.
8. **التوزيع:** Seele Scatter Regions ينشئ Village/Farm/Cemetery regions عبر Recipes باستخدام Static Meshes الخاصة بالمشروع. يمكن تكييف الوصفات للكتل العمرانية والديكور. التوليد في المحرر فقط، ثم حفظ المستوى.
9. **المراجعة:** فحص المقياس، normals، UV seams، texel density، collisions، draw calls، ولقطة داخل Unreal قبل اعتماد الأصل.

## تثبيت Seele حسب إصدار Unreal

- UE 5.8: استخدم v0.1.2 package المطابق أو المصدر الحالي.
- UE 5.5: استخدم v0.1.0 package المطابق؛ لا تنسخ حزمة 5.8 إلى 5.5.
- يتطلب Windows/Win64 ومشروع C++.
- المولد Editor-only؛ لا يوفر runtime procedural generation في الإصدار المذكور.
- المستودع لا يحتوي على أصول العرض الإنتاجية؛ استخدم Meshes المشروع وModKit.

## حدود الأجهزة والتراخيص

- COLMAP/Meshroom: إعادة البناء تحتاج صورًا واضحة ومتداخلة؛ تسريع CUDA/HIP يعتمد على نسخة البناء والجهاز.
- DiffusedTexture: يحتاج تنزيل PyTorch/Diffusers ونماذج Stable Diffusion/ControlNet؛ مساحة النماذج عدة GB، وSDXL يستهلك VRAM كبيرة. لا يتم تنزيلها من CI.
- Open Painter: Blender 5.2 أو أحدث؛ النواة الأساسية مجانية، لكن المساعد السحابي ومكتبات الاشتراك ليست جزءًا من الخطة المجانية.
- GPL (Open Painter, DiffusedTexture, Procgen Maps, Mat-Baker): احتفظ بها أدوات إنتاج منفصلة ولا تدمج شيفرتها داخل اللعبة دون مراجعة الالتزامات القانونية.
- ModKit CC0: يحتفظ بملف الترخيص في نسخة المصدر.
- COLMAP BSD: راجع تراخيص third-party dependencies عند توزيع نسخة مبنية.
- لا تُضمّن ملفات أوزان أو بيانات ضخمة في Git؛ استخدم تخزينًا محليًا/خارجيًا مع سجل نسخ وترخيص.

## ما تم وما لم يتم

هذا المستودع يضيف كتالوجًا ومثبتًا آمنًا ودليل دمج وخط عمل. استنساخ المصدر لا يعني أن الإضافات ثبتت أو اشتغلت. لا يمكن إنشاء Recipes أو اختبار استيراد Unreal فعليًا دون تشغيل Unreal Editor على Windows. لا تدّعِ اكتمال البيئة أو جودة العرض قبل اختبار المشهد بصريًا.
