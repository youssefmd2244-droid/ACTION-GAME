# تحويل الصور إلى مجسمات — CAIRO SHADOWS

يستخدم المشروع الأساسي Godot 4. أضيف جسر TripoSR اختياريًا لإنتاج مجسم أولي من صورة شخصية منفردة.

## الأدوات المجانية / مفتوحة المصدر

- TripoSR: https://github.com/VAST-AI-Research/TripoSR — مناسب لمسودة Mesh سريعة من صورة واحدة، وليس نموذجًا بشريًا جاهزًا للتحريك.
- Blender: https://www.blender.org/ — تنظيف الشبكة، إعادة بناء السطوح، UV، Rig ووزن العظام.
- Godot 4: https://godotengine.org/ — استيراد GLB وتشغيل الشخصيات والمشاهد.
- Godot 3D import / retargeting: https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/retargeting_3d_skeletons.html

## تثبيت TripoSR محليًا

من مجلد المشروع:

```bash
git clone https://github.com/VAST-AI-Research/TripoSR.git tools/TripoSR
python -m venv .venv
# فعّل البيئة الافتراضية وثبّت إصدار PyTorch المناسب لنظامك وGPU.
pip install -r tools/TripoSR/requirements.txt
```

## توليد مسودة ليوسف وتوجيت

استخدم صورة واضحة لشخصية واحدة، لا لوحة تجمع عدة أشخاص:

```bash
python tools/triposr_bridge.py assets/references/main_character_burgundy.png --name hero_burgundy
python tools/triposr_bridge.py assets/references/masked_team.png --name hero_masked
```

يخرج TripoSR ملف OBJ وملفات مساعدة داخل `generated/<name>/`. الناتج تخميني، خصوصًا الجهة الخلفية والأجزاء المخفية.

## ربط النموذج باللعبة

بعد تنظيف المجسم وبناء هيكل عظمي بشري ووزن Mesh في Blender، صدّر GLB إلى:

- `generated/hero_burgundy.glb` — يوسف.
- `generated/hero_masked.glb` — توجيت.

تم تحديث `scripts/hero_models.gd` ليحمّل هذين الملفين تلقائيًا إذا وُجدا، مع الإبقاء على المجسم الإجرائي الحالي كخيار احتياطي. يفضّل أن يحتوي GLB على AnimationPlayer ومقاطع متوافقة مع أسماء حركات اللعبة؛ وإلا سيظهر النموذج المستورد دون حركات اللعبة المخصصة.

## ملاحظات الدقة والتراخيص

- صورة واحدة لا تكفي لضمان تطابق فوتوغرافي للوجه أو الجسم؛ الأفضل صور أمامية وجانبية وخلفية بإضاءة محايدة.
- TripoSR لا ينشئ Rig احترافيًا أو Motion Capture تلقائيًا.
- راجع ترخيص المستودع والأوزان وأي خدمة مستضافة قبل الاستخدام التجاري.
- Hunyuan3D-2.1 وStable Fast 3D بدائل بحثية/مفتوحة المصدر، لكن شروط الاستخدام تختلف وقد تتضمن قيودًا تجارية؛ افحص الترخيص الحالي قبل اعتمادها.
