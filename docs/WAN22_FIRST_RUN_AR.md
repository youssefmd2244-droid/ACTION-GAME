# أول تشغيل WAN 2.2 لمشروع ACTION-GAME

هذا الملف يجهّز أول تجربة بعد إتمام تسجيل الدخول إلى Comfy Cloud MCP في عميل Codex. لا يشغّل أي مهمة تلقائيًا ولا يستهلك رصيدًا.

## ملفات المرجع المعتمدة

- يوسف: `assets/wan22/characters/youssef/reference/youssef.jpg`
- توجيت: `assets/wan22/characters/togit/reference/togeet.jpg`

استخدم الصورتين كمرجع هوية فقط. لا تغيّر الوجه أو الشعر أو النظارة أو الملابس أو شكل الجسم أو أي سمة مميزة ظاهرة في المرجع. لا تدمج ملامح الشخصيتين ولا تستبدل إحداهما بالأخرى. إذا تعذّر على Workflow قبول صورتين مرجعيتين، نفّذ اختبارًا منفصلًا لكل شخصية ولا تخترع ملامح للشخصية الأخرى.

## بوابة ما قبل التشغيل (إلزامية)

1. أكمل OAuth لخادم `comfy-cloud` من عميل Codex.
2. اطلب من MCP البحث عن قوالب WAN 2.2 المتاحة، واعرض أسماء القوالب والمدخلات المطلوبة.
3. افحص إن كان الحساب يملك تشغيلات مجانية متاحة، وهل القالب سيستهلك رصيدًا أو يتطلب خطة مدفوعة.
4. لا تضغط Submit ولا تبدأ أي Job قبل أن يظهر بوضوح أن التشغيل مجاني ومتاح، أو تحصل على موافقة صريحة على أي تكلفة.
5. تحقّق من أن القالب يقبل صورة مرجعية image-to-video، ومن حدود مدة الفيديو والدقة.

## تجربة أولى مقترحة: لقطة سينمائية قصيرة

ابدأ باختبار مدته 3–5 ثوانٍ، بدقة معاينة منخفضة/متوسطة، 16:9 إن كان القالب يدعم ذلك. لا ترفع الدقة أو عدد المحاولات قبل مراجعة أول نتيجة.

### Prompt عام ليوسف

```text
Use the supplied Youssef reference image as the sole identity reference. Preserve the exact recognizable face, hairstyle, sunglasses, outfit, body proportions and silhouette from the reference. Create a short grounded cinematic game-trailer shot: subtle natural body movement, restrained camera push-in, realistic environmental lighting, physically plausible motion, detailed but believable materials, stable anatomy, consistent identity in every frame. Do not redesign the character, change clothing, add accessories, or invent facial details. No text, logos, subtitles, morphing, face drift, extra fingers, duplicate limbs, or sudden cuts.
```

### Prompt عام لتوجيت

```text
Use the supplied Togit reference image as the sole identity reference. Preserve the exact recognizable appearance, face, hair, clothing, body proportions and silhouette visible in the reference. Create a short grounded cinematic game-trailer shot: subtle natural body movement, restrained camera movement, realistic environmental lighting, physically plausible motion, detailed but believable materials, stable anatomy, consistent identity in every frame. Do not redesign the character, change clothing, add accessories, or invent details not supported by the reference. No text, logos, subtitles, morphing, identity drift, extra fingers, duplicate limbs, or sudden cuts.
```

## المراجعة بعد التوليد

ارفض النتيجة إذا تغيّرت الهوية أو الملابس، أو ظهر تشوّه تشريحي/اهتزاز/وميض، أو كان الفيديو غير صالح للاستخدام. لا تحفظ النتيجة مباشرة فوق المرجع الأصلي.

## مسارات التسليم

- مخرجات يوسف: `assets/wan22/characters/youssef/generated/`
- مخرجات توجيت: `assets/wan22/characters/togit/generated/`
- اللقطات السينمائية المعتمدة: `assets/wan22/cinematics/`

بعد تنزيل الناتج ومراجعته، أضف الملف مع اسم يوضح الشخصية والتاريخ وإعدادات القالب. ثم شغّل اختبارات Godot المناسبة وتأكد أن اللعبة لا تعتمد على اتصال Comfy Cloud وقت التشغيل.

## الحالة الحالية

- ملفات المرجع موجودة داخل المشروع.
- إعداد MCP موجود في `.codex/config.toml`.
- يلزم إتمام OAuth في عميل Codex متوافق.
- لم يتم إرسال أي Job أو توليد فيديو في هذا الإعداد.
