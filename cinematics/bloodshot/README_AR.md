# ربط Bloodshot بمشروع CAIRO SHADOWS

## الحالة

- المصدر الرسمي: https://github.com/anomalyco/bloodshot
- المسار داخل المشروع: `vendor/bloodshot` (Git submodule).
- النسخة المثبتة: `fdb63f553a41497c4aac94d79197ad6786ad1d55`.
- الترخيص المعلن في المستودع: MIT؛ تم الاحتفاظ بالمصدر كرابط submodule مع ملف الترخيص الأصلي.
- الحالة الحالية: تم ربط المصدر كتبع Git submodule وتثبيت نسخته، وإضافة تعليمات الإنتاج وفحص CI يتحقق من نفس commit. **لم يتم بعد بناء Bloodshot أو تشغيل Render فعلي للمشروع.**

## دوره في اللعبة

نستخدم Bloodshot كاستوديو إنتاج سينمائي مكتوب بالكود من أجل:
- مقدمات اللعبة والإعلانات والـTrailers.
- مشاهد سينمائية مسبقة الرندر ولقطات كاميرا وإضاءة.
- مؤثرات بصرية ومحاكاة وغبار/حطام وMotion Graphics.
- نماذج أولية لبعض العناصر الثابتة وتصدير GLB ثابت عند ملاءمة الحالة.

Godot 4.4.1 يظل محرك اللعبة الفعلي: الحركة والقتال والأعداء والتحكم واللعب اللحظي لا تنتقل إلى Bloodshot.

## جلب المصدر

من جذر المستودع:

```bash
git submodule update --init --recursive vendor/bloodshot
git -C vendor/bloodshot rev-parse HEAD
```

يجب أن تكون النتيجة:

```
fdb63f553a41497c4aac94d79197ad6786ad1d55
```

## متطلبات التشغيل

راجع `vendor/bloodshot/docs/setup.md` قبل التثبيت. مسار Linux x86_64 يحتاج متطلبات upstream محددة، منها CPU يدعم x86-64-v3، وVulkan، وClang/C23، وglslc، وFFmpeg 8+ مع development headers، وwgpu-native v29، والخطوط ومكتبات النظام المطلوبة.

Windows x64 ما زال تجريبيًا. لا تفترض أن GitHub runner أو الهاتف يملك GPU متوافقًا. لا يوجد حاليًا إعداد GPU دائم أو استضافة مجانية مضمونة لهذا المسار.

## أول اختبار محلي بعد تجهيز جهاز متوافق

```bash
cd vendor/bloodshot
./scripts/bloodshot setup
./scripts/bloodshot verify copper_relay
```

لا تبدأ فيلم اللعبة قبل نجاح المثال الأساسي. بعد ذلك اتبع `vendor/bloodshot/skills/bloodshot/SKILL.md` ومراجع الكاميرا والإضاءة والهندسة والرندر وQA.

## تسليم المخرجات إلى Godot

1. الفيديو الناتج يستخدم كمشهد سينمائي مسبق الرندر فقط بعد اختبار تشغيله ومزامنة الصوت والأداء على Android.
2. تصدير GLB الموثق في Bloodshot يخص **static instances**؛ لا تعتبره تصديرًا لشخصية بشرية مربوطة أو Animation Clips.
3. أي GLB ثابت يمر عبر `assets/incoming/cinematic/` مع ملف provenance جانبي `<asset>.glb.asset.json`، ثم فحص glTF وBlender وGodot ومراجعة الترخيص والجودة.
4. لا تنقل أي أصل تلقائيًا إلى مشاهد اللعب ولا تستبدل نماذج يوسف أو توجيت الحالية.

## الملفات

- تعليمات الوكيل: `.github/skills/bloodshot/SKILL.md`
- سجل الأدوات: `config/cinematic_toolchain.json`
- فحص سجل الأدوات: `tools/asset_pipeline/validate_cinematic_toolchain.py`
- فحص submodule: `.github/workflows/ai-asset-intake.yml`

كل التغييرات تبقى على فرع `feature/cloud-3d-asset-pipeline` ولا تدمج في `main`.
