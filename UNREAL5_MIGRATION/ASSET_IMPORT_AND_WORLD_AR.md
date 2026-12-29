# استيراد الأصول وتجهيز عالم القاهرة — CAIRO SHADOWS

## أصول Blender الموجودة
آخر تشغيل ناجح لخط Blender أنتج Artifact باسم `cairo-shadows-blender-blockouts`:
https://github.com/youssefmd2244-droid/ACTION-GAME/actions/runs/52462470367

المحتوى المعلن في سجل التشغيل: blockout شارع القاهرة وblockout يوسف وتوجيت بصيغتي BLEND وGLB. هذه أصول هندسية مؤقتة وليست شخصيات بشرية نهائية أو Rig.

## خطوات الاستيراد داخل Unreal Editor
1. نزّل الـArtifact من صفحة Actions ثم فك الضغط محليًا.
2. أنشئ مجلدات `Content/CAIRO/Environment`, `Content/CAIRO/Characters`, `Content/CAIRO/Materials`.
3. استورد GLB من Content Browser مع تفعيل Import Materials عند توفرها. استورد ملفات الشخصيات كـStatic Mesh مؤقتًا؛ لا تفترض وجود Skeleton.
4. افتح كل Mesh وتحقق من المقياس والاتجاه والمحاور والخامات قبل وضعه في الخريطة.
5. أنشئ Materials منفصلة للأسفلت والخرسانة والواجهات والزجاج والمعدن، ثم اربطها بالخامات المستوردة. لا تُسطّح كل الشارع في خامة واحدة.
6. للواقعية السينمائية استخدم Lumen وVirtual Shadow Maps وSky Atmosphere وVolumetric Clouds وExponential Height Fog، مع إضاءة شوارع عملية وDecals للأتربة والتشققات. حافظ على تفاصيل الخامات عالية الدقة.
7. استخدم Nanite للمجسمات الثابتة المناسبة فقط، وليس للعظام/الشخصيات المتحركة.

## تخطيط أول خريطة قابلة للاختبار
- خريطة: `L_Cairo_Port_Blockout`.
- مسار اللعب: نقطة بداية يوسف ← شارع رئيسي ← ساحة اشتباك ← بوابة/مخرج المهمة.
- أضف PlayerStart، أرضية Collision واضحة، حواجز وغطاء، نقاط Spawn للأعداء، NavMeshBoundsVolume يغطي مسار العدو، وDirectionalLight/SkyLight.
- ضع ACS_EnemyCharacter في الساحة واربط AI Controller Class بـACS_EnemyAIController.
- عيّن GameMode من World Settings إلى ACS_GameMode.
- اربط Skeletal Mesh وAnimation Blueprint ونقاط السلاح بعد توفر أصول نهائية؛ لا تستخدم الـblockout كأنه نموذج نهائي.

## حالة التحقق
الملفات البرمجية والإعدادات في المستودع فقط. لم يتم فتح Unreal Editor أو استيراد GLB أو إنشاء UAsset/خريطة فعلية أو إجراء Compile في هذه البيئة؛ يجب تنفيذ خطوات المحرر أعلاه قبل اعتبار الخريطة قابلة للعب.
