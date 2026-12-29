# Blender Asset Pipeline — CAIRO SHADOWS

هذا المجلد يربط إنتاج الأصول ثلاثية الأبعاد بمستودع ACTION-GAME.

## الروابط الرسمية
- Blender (التنزيل والمعلومات الرسمية): https://www.blender.org/
- Blender Manual: https://docs.blender.org/manual/en/latest/
- Blender Python API: https://docs.blender.org/api/current/
- Blender GitHub source: https://github.com/blender/blender
- Mixos Studio (محرر 3D منفصل يعمل في المتصفح، وليس Blender): https://www.mixos.io/blender-online

## مهم بخصوص Android
Blender الرسمي لا يقدم محررًا كاملًا رسميًا داخل Chrome. تشغيل Blender الحقيقي في المتصفح يتطلب جهازًا بعيدًا يشغّله أو خدمة سحابية. الخدمات السحابية قد تكون مدفوعة، لذلك لا نعتمد على أي خدمة قبل التأكد من أنها مجانية فعلًا وتسمح بحفظ وتصدير الملفات.

Mixos يتيح بدء النمذجة في المتصفح مجانًا بحسب صفحة الخدمة، لكن تصدير ملفات الإنتاج مثل GLB/FBX مدفوع؛ لذلك ليس بديلًا مجانيًا كاملًا لمسار أصول اللعبة.

## مسار العمل المعتمد
1. كتابة وتعديل سكريبتات Blender Python داخل هذا المجلد عبر GitHub من Android.
2. تشغيل السكريبت داخل Blender عندما تتوفر بيئة Blender فعلية.
3. إنشاء الأصول وحفظ ملفات العمل بصيغة .blend في مجلد العمل المحلي.
4. تصدير الأصول النهائية بصيغة glTF/GLB أو FBX حسب احتياج Unreal.
5. مراجعة الحجم والخامات والعظام والـ scale قبل إدخال الأصول إلى Unreal.

## الملفات
- create_cairo_blockout.py: سكريبت أولي يبني شارعًا مصريًا رماديًا (Blockout) باستخدام مجسمات بسيطة وخامات مؤقتة.
- ASSET_NAMING_AR.md: قواعد تسمية وتنظيم الأصول.

## هيكل الأصول المقترح لاحقًا
Content/Environment/Cairo/
Content/Characters/Youssef/
Content/Characters/Toget/
Content/Props/Weapons/
Content/Materials/
Content/Animations/

لا يتم رفع ملفات .blend أو .fbx أو .glb كبيرة إلى GitHub قبل مراجعة الحجم وسياسة Git LFS. لا تحذف ملفات Godot الحالية.