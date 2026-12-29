# خريطة نقل CAIRO SHADOWS من Godot 4 إلى Unreal Engine 5

## 1. ملخص المشروع الحالي
المستودع الحالي مشروع Godot 4 باسم CAIRO SHADOWS. ملف project.godot يحدد main.tscn كمشهد البداية، وmain.tscn ينشئ مشهدًا ثلاثي الأبعاد يشغّل scripts/main.gd. وثائق التصميم تصف لعبة أكشن سينمائية بمنظور الشخص الثالث في نسخة خيالية من القاهرة، مع أولوية Android.

قرار الكاميرا المعتمد هو Third Person Over-the-Shoulder (TPS)، وليس منظور الشخص الأول.

## 2. الأنظمة المطلوب إعادة بنائها

| النظام الحالي في Godot | المقابل المقترح في Unreal 5 | ملاحظات النقل |
|---|---|---|
| Player/Character movement | ACharacter + CharacterMovementComponent | إعادة تنفيذ الحركة والقفز والانزلاق والمراوغة والركض |
| Camera Pivot + Camera3D | SpringArmComponent + CameraComponent | كاميرا كتف، تصادم الكاميرا، Aim framing |
| يوسف وتوجيت وتبديل البطل | شخصيتان مشتقتان من ACharacter أو Pawn مع PlayerController | حفظ حالة كل شخصية ومزامنة الكاميرا |
| إطلاق النار وRayCast | Line Trace / Weapon component | إعادة بناء السلاح والضرر والمؤثرات |
| Health / Ammo / Reload | Actor Components أو Attributes | صحة اللاعب والعدو والذخيرة والتلقيم |
| Combo / Finisher / Parry | Combat Component + Anim Montages | يتطلب أنيميشن وأصولًا مناسبة |
| Enemy roles and behavior | AIController + Behavior Tree أو StateTree | Runner وEnforcer وFlanker وSniper |
| رؤية اللاعب والبحث عن آخر موقع | AI Perception + Blackboard/StateTree | إعادة بناء فقدان الرؤية والبحث |
| Cover stance | Character state + collision/camera adjustments | وضع احتماء أولي؛ الانتقالات المتقدمة لاحقًا |
| HUD واللمس | UMG + Enhanced Input | أزرار Android وعصا افتراضية ودعم اللمس المتعدد |
| Lock-on | Targeting component | اختيار أقرب عدو ظاهر وتبديل الهدف |
| Mission 01 | Mission/Objective Manager | المقهى والحوار والحراس والزعيم |
| Save/load | SaveGame system | حفظ يوسف وتوجيت والمرحلة والبطل النشط |
| 15 لغة | Unreal Localization Dashboard / String Tables | نقل النصوص ومراجعة RTL والخطوط العربية |
| Bullet Time | Global time dilation مع استثناءات محسوبة | اختبار تأثيره على AI والأنيميشن |
| Gamepad / keyboard | Enhanced Input | الحفاظ على تعيينات الكيبورد واليد |

## 3. ترتيب التنفيذ المقترح
### المرحلة A — أساس TPS
- ThirdPersonCharacter.
- حركة مشي/ركض وقفز.
- Spring Arm وكاميرا كتف مع منع اختراق الجدران.
- Enhanced Input للكيبورد واليد واللمس.
- اختبار مساحة اللعب قبل إضافة الأنظمة الأخرى.

### المرحلة B — البطلان
- إنشاء يوسف وتوجيت كشخصيتين قابلتين للتبديل.
- حفظ الحالة المستقلة لكل بطل.
- ربط الكاميرا بالشخصية النشطة.
- استخدام نماذج مؤقتة فقط إلى أن تتوفر أصول بشرية نهائية ومرخصة.

### المرحلة C — القتال
- سلاح جانبي وإطلاق Line Trace.
- الصحة والذخيرة والتلقيم.
- الضرر ورد فعل الإصابة.
- Lock-on ثم Combo وParry وFinisher.
- Bullet Time بعد استقرار حلقة القتال الأساسية.

### المرحلة D — الأعداء والمهمة
- AI للأدوار الأربعة.
- الرؤية والحواجز وآخر موقع معروف.
- مهمة المقهى والحوار والحراس والزعيم.
- نقاط حفظ وإعادة تشغيل المهمة.

### المرحلة E — Android
- UMG touch controls.
- تحسين الأداء وجودة الرسومات.
- اختبار اللمس المتعدد ودقات العرض.
- إعداد Android packaging بعد نجاح الاختبار في محرر Unreal.

## 4. الأصول والملفات
- ملفات .gd و .tscn و project.godot هي ملفات Godot وليست ملفات Unreal.
- لا يمكن تحويلها بمجرد تغيير الامتداد.
- ملفات GLB/FBX والصور والصوت يمكن تقييمها وإعادة استيراد المناسب منها، مع مراجعة الخامات والهيكل العظمي والتراخيص.
- ملفات UAsset وخرائط Unreal يجب إنشاؤها/استيرادها داخل Unreal Editor.
- لا ترفع ملفات Unreal الثنائية الكبيرة قبل وضع سياسة Git LFS ومراجعة الحصة.

## 5. قيود التشغيل الحالية
- لا يوجد PC لدى المستخدم.
- الوصول المطلوب من Android browser.
- الميزانية المتاحة: مجانية فقط.
- GitHub مفيد لحفظ المصدر والوثائق وإدارة التغييرات، لكنه ليس GPU ولا يشغّل Unreal Editor الرسومي.
- Pixel Streaming ينقل صورة وتفاعل تطبيق Unreal يعمل مسبقًا على جهاز مضيف؛ لا ينشئ مضيف Unreal مجانيًا من تلقاء نفسه.
- لذلك لا نعلن عن نسخة قابلة للعب أو محرر UE5 سحابي قبل التحقق من وجود مضيف مناسب وتشغيل بناء تجريبي فعلي.

## 6. شروط اعتبار النقل ناجحًا
- مشروع Unreal فعلي بملف .uproject ومجلدات Source وContent.
- يفتح في إصدار Unreal محدد دون أخطاء.
- شخصية TPS قابلة للتحكم وكاميرا مستقرة.
- يوسف وتوجيت قابلان للتبديل.
- حلقة قتال أولية تعمل.
- واجهة لمس Android تعمل.
- اختبار بناء وتشغيل موثق؛ لا يكفي وجود ملفات المصدر وحدها.

## 7. مصادر المشروع المرجعية
- README_AR.md
- GAME_DESIGN_AR.md
- TPS_CAMERA_DECISION_AR.md
- MISSION_01_IMPLEMENTATION_STATUS_AR.md
- CHARACTER_SYSTEM_YOUSSEF_TOGET.md
- HERO_COMBAT_AND_MOBILE_CONTROLS_AR.md
- STORY_WORLD_CAMPAIGN_BIBLE_AR.md
- PLATFORM_RELEASE_MATRIX_AR.md

هذه الخريطة وثيقة تخطيط وتحليل وليست ادعاءً بأن النقل أو التشغيل قد اكتمل.