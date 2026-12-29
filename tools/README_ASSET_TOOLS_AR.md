# CAIRO SHADOWS — ربط أدوات 3D المجانية

كل الإضافات في هذا المجلد مخصصة **للبيئات والمباني والتضاريس والخامات والأغراض غير المرتبطة بالأسلحة**. لا يتم تضمين أكواد الأدوات الخارجية داخل اللعبة ولا تشغيلها تلقائيًا.

## الأدوات السبعة

| الأداة | الاستخدام | الترخيص / القيد | حالة الربط |
|---|---|---|---|
| TripoSR | صورة إلى Mesh أولي | MIT | تنزيل المصدر اختياري |
| Shape Studio | واجهة محلية للصورة إلى 3D وتصدير GLB/OBJ | Apache-2.0؛ تراخيص النماذج منفصلة | تنزيل المصدر اختياري |
| Meshroom | Photogrammetry من صور متعددة | MPL-2.0 | تنزيل المصدر اختياري؛ يحتاج AliceVision |
| Stable Fast 3D | Mesh بخامات UV | Stability AI Community License، وصول gated | متوقف حتى قبول الترخيص والتحقق من الشروط |
| Procgen Maps | توليد شوارع ومدن وتضاريس | GPL-3.0-or-later | تنزيل المصدر اختياري؛ Blender 4.2+ |
| Seele Scatter Regions | توزيع مجسمات البيئة داخل محرر Unreal | MIT للمصدر؛ Beta | تنزيل المصدر اختياري؛ توافق upstream الموثق UE 5.5/5.8 على Windows |
| Mat-Baker | تحويل مواد Blender إلى خرائط PBR | GPL-3.0-or-later | تنزيل المصدر اختياري؛ Blender 4.2+ |

## التثبيت الآمن

من جذر المشروع:

```bash
python tools/install_asset_tools.py
```

هذا الأمر ينزّل **المصدر فقط** إلى `ExternalTools/` ولا يثبت حزم Python، ولا ينزّل أوزان AI، ولا يشغّل أي كود من المستودعات الخارجية.

Stable Fast 3D متوقف افتراضيًا. لا تفعّله إلا بعد قراءة وقبول الترخيص الحالي بنفسك:

```bash
# Windows PowerShell
$env:ACCEPT_STABILITY_COMMUNITY_LICENSE="1"
python tools/install_asset_tools.py --include-gated
```

لا تضع أي Token أو كلمة مرور في المستودع. لا يوجد تنزيل تلقائي لأوزان النماذج.

## مسار العمل

1. **صورة أو صور مرجعية:** استخدم TripoSR أو Shape Studio لصورة مفردة، أو Meshroom لمجموعة صور متعددة لنفس المبنى/المكان.
2. **Blender:** تنظيف المجسم، تطبيق Transform، إصلاح normals، تقليل polygons، إنشاء UV، وضبط المقاييس.
3. **Procgen Maps:** توليد blockout للمدينة والشوارع والتضاريس، ثم استبدال العناصر الإجرائية بأصول أنظف.
4. **Mat-Baker:** خبز Base Color وNormal وRoughness وMetallic وAO وخرائط ORM حسب الحاجة.
5. **GLB/FBX:** تصدير الأصول إلى مجلد وسيط `generated/environment/`.
6. **Unreal:** استيراد Static Meshes والخامات، إنشاء Materials، إعداد Nanite عند ملاءمته، وCollision وLODs.
7. **Seele Scatter Regions:** استخدامه من Unreal Editor لتوزيع الأشجار والعناصر البيئية فقط.

## حدود مهمة

- GitHub Actions لا يوفر تلقائيًا Unreal Editor أو GPU مناسبًا لتشغيل نماذج 3D الثقيلة.
- استنساخ المصدر لا يعني أن الأداة ثُبّتت أو أن أوزانها نُزّلت أو أن نتيجة Mesh تم توليدها.
- Meshroom قد يحتاج GPU متوافقًا مع متطلبات AliceVision؛ افحص متطلبات الإصدار على جهاز التشغيل.
- Stable Fast 3D gated ولا يُستخدم قبل مراجعة الترخيص، صلاحية الوصول، وأي شروط تجارية.
- Procgen Maps وMat-Baker تحت GPL؛ احتفظ بمصدرهما منفصلًا كأدوات إنتاج ولا تدمج شيفرتهما في ملفات اللعبة دون مراجعة التزامات GPL.
- Seele Scatter Regions إصدار Beta، وتوليده داخل المحرر وليس أثناء اللعب.
- لا تُستخدم الأداة لتوليد أو استيراد أسلحة أو ملحقاتها؛ نطاق هذا الربط هو البيئة والخامات والأغراض العامة غير القتالية.

## التحقق

```bash
python tools/install_asset_tools.py --list
```

يعرض حالة كل أداة دون تنزيل أي شيء.
