# تحويل مرجع الشخصيات إلى نماذج 3D — TripoSR → Blender → Godot

هذا المسار مجاني ومفتوح المصدر محليًا. لا يحتاج اشتراكًا سحابيًا، لكنه يحتاج جهازًا قادرًا على تشغيل PyTorch (يوصى ببطاقة NVIDIA وذاكرة VRAM تقارب 6GB على الأقل لمرحلة TripoSR).

## مهم قبل البدء

الصورة المرجعية الحالية لوحة واحدة تضم أكثر من شخص وزوايا مكررة. لا تمرر اللوحة كاملة إلى TripoSR: سيعاملها غالبًا كجسم واحد مشوه. جهّز صورتين منفصلتين على الأقل:
- \`youssef_front.png\`: قصّ يوسف بالبدلة النبيتي وحده، من الرأس إلى الحذاء، دون الشخص المجاور.
- \`togeet_front.png\`: قصّ توجيت بالقناع والملابس السوداء وحده، من الرأس إلى الحذاء.

يفضل توفير صورة جانبية وخلفية لكل شخصية أيضًا. إعادة البناء من صورة واحدة تقديرية؛ الظهر والملامح المخفية لا يمكن استعادتها بدقة من الصورة وحدها.

## 1) تشغيل TripoSR مجانًا

المصدر الرسمي: https://github.com/VAST-AI-Research/TripoSR (ترخيص MIT).

\`\`\`bash
git clone https://github.com/VAST-AI-Research/TripoSR.git tools/TripoSR
cd tools/TripoSR
python -m venv .venv
# Linux/macOS:
source .venv/bin/activate
# Windows PowerShell:
# .venv\\Scripts\\Activate.ps1
pip install --upgrade pip setuptools
# ثبّت PyTorch المطابق لنظامك من https://pytorch.org/get-started/locally/
pip install -r requirements.txt
python run.py ../../assets/models/heroes/source/youssef_front.png --output-dir ../../assets/models/heroes/generated/youssef
python run.py ../../assets/models/heroes/source/togeet_front.png --output-dir ../../assets/models/heroes/generated/togeet
\`\`\`

قد تختلف سرعة التنفيذ والذاكرة حسب الجهاز. يذكر المشروع الرسمي أن التشغيل الافتراضي يحتاج نحو 6GB VRAM للصورة. المخرجات الأولية ليست جاهزة للعبة مباشرة.

## 2) تنظيف النموذج في Blender

افتح كل Mesh ناتج في Blender ثم:
1. احذف الأجزاء الشاردة وأصلح الثقوب والـ normals.
2. استخدم Remesh/Retopology لتقليل التشوهات، ثم UV unwrap.
3. اخبز/أنشئ خامات PBR مناسبة. لا ترفع دقة الخامات دون داعٍ.
4. اضبط مقياس الشخصية إلى قرابة 1.8m، والقدمين عند مستوى الأرض، والاتجاه الأمامي نحو -Z.
5. أنشئ Armature بشريًا (Humanoid)، اربط الـ mesh، ثم اختبر وزن العظام.
6. أضف Idle/Walk/Run/Attack/Hit/Jump إن توفرت حركات مرخصة، أو حرّك الهيكل يدويًا.
7. صدّر كل شخصية منفصلة بصيغة glTF Binary (.glb).

ملاحظة: TripoSR لا ينتج هيكلًا عظميًا أو أنيميشن بشريًا جاهزًا؛ هذه مراحل مستقلة في Blender.

## 3) الدمج في Godot

ضع الملفات النهائية بالمسارات:
- \`assets/models/heroes/youssef.glb\`
- \`assets/models/heroes/togeet.glb\`

يحمّل المشروع هذين المسارين تلقائيًا عبر \`scripts/hero_models.gd\`، ويحتفظ بالنموذج الإجرائي كخطة احتياطية إذا لم توجد ملفات GLB. يجب أن يحتوي كل ملف على Skeleton3D وAnimationPlayer (يمكن أن يكونا داخل عقد فرعية)، وأن تتضمن مكتبة الأنيميشن أسماء متوافقة مثل \`idle\`, \`walk\`, \`run\`, \`melee\`, \`hit_react\`, \`jump\`, \`dodge\`, \`reload\`, \`shoot\`.

بعد وضع الملفات:
- افتح المشروع في Godot 4.4.1 وانتظر الاستيراد.
- افحص اتجاه الشخصية والارتفاع والـ root motion والـ animation tracks.
- شغّل اختبارات \`tests/*.gd\` ثم صدّر Android.
- اختبر على هاتف فعلي. ابدأ بخامات 1K/2K، وقلّل عدد المواد والمضلعات، ثم قِس الأداء قبل رفع الجودة.

## حدود ما تم ربطه حاليًا

المشروع يحتوي بالفعل على محمّل GLB اختياري وخطة احتياطية إجرائية. إضافة هذا الدليل توثّق مسار الإنتاج المجاني، لكنها لا تعني أن TripoSR نُفّذ على الصورة أو أن ملفات GLB النهائية أُنتجت/أُضيفت. يلزم تشغيل الاستدلال محليًا ثم مراجعة النتيجة وإصلاحها قبل اعتمادها.
