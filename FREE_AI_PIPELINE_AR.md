# خط إنتاج مجاني للشخصيات ثلاثية الأبعاد — ACTION-GAME

## ما تم التحقق منه داخل المشروع
المستودع يحتوي بالفعل على:
- جسر TripoSR وسكربت تجميع الشخصيات: `tools/triposr_bridge.py` و`tools/generate_heroes.py`.
- سكربت Blender لإنشاء هيكل عظمي مبدئي ومقاطع idle/walk/run/melee/hit-react: `tools/blender_rig_export.py`.
- محمّل GLB مع بديل إجرائي في Godot: `scripts/hero_models.gd`.
- مسارات الإدخال: `assets/references/generation_inputs/youssef.jpg` و`togeet.jpg`.
- اختبارات smoke وCI لتشغيل Godot headless.

## المسار المجاني المقترح
1. افتح [دفتر Colab من المستودع](https://github.com/youssefmd2244-droid/ACTION-GAME/blob/main/notebooks/free_gpu_hero_pipeline_colab.ipynb) عبر Google Colab.
2. اختر GPU من Runtime > Change runtime type. توفر GPU مجاني غير مضمون والحصص تتغير.
3. ارفع صورتين منفصلتين للشخصيتين. صورة يوسف المنفردة أفضل من لوحة المجموعة. قصّ شخصية واحدة من صورة توجيت قبل رفعها.
4. شغّل الخلايا بالترتيب. الناتج المتوقع هو `generated/hero_burgundy.glb` و`generated/hero_masked.glb`.
5. نزّل ZIP وافحص النماذج في Blender ثم أضف ملفات GLB إلى مجلد `generated/` في هذا المستودع. سيحاول Godot تحميلهما تلقائيًا.

## حدود مهمة بصراحة
- TripoSR يعيد بناء شكل تقريبي من صورة واحدة؛ لا يضمن تطابق الوجه أو الشعر أو الجسم فوتوغرافيًا، ويخمّن الأجزاء غير الظاهرة.
- Rigging التلقائي في Blender مسودة، وليس تحريكًا احترافيًا مضمونًا. يجب مراجعة الأوزان، المفاصل، اتجاه العظام، الخامات والأنيميشن يدويًا.
- Hunyuan3D-2.1 خيار أعلى جودة للخامات/الشكل لكنه أثقل على الذاكرة والـGPU، وتجب مراجعة ترخيص الأوزان والاستخدام التجاري قبل اعتماده.
- Google Colab المجاني وKaggle يوفران موارد GPU وفق الحصة والتوافر؛ لا يوجد ضمان لاستمرار الجلسة أو تشغيل نموذج ثقيل مجانًا.
- لا تضع مفاتيح API أو GitHub tokens في ملفات المستودع أو الدفتر.

## روابط الأدوات
- [TripoSR — MIT](https://github.com/VAST-AI-Research/TripoSR)
- [Hunyuan3D-2.1](https://github.com/Tencent-Hunyuan/Hunyuan3D-2.1)
- [Blender](https://www.blender.org/)
- [Godot](https://godotengine.org/)
- [Google Colab FAQ والقيود](https://research.google.com/colaboratory/faq.html)
- [Kaggle Notebooks](https://www.kaggle.com/code)
