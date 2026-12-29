# ربط أدوات بناء واختبار Unreal Engine 5

## ما أُضيف
- Workflow يدوي لتجميع هدف `CairoShadowsEditor` باستخدام UnrealBuildTool.
- اختبار إقلاع سريع للمحرر باستخدام `UnrealEditor-Cmd`.
- إعداد/التحقق من Android SDK عبر Unreal Turnkey.
- تغليف Android Development APK ورفعه كـ GitHub Actions Artifact.

## المتطلبات الفعلية على جهاز البناء
هذا المسار لا يستخدم GitHub-hosted runner؛ Unreal Engine غير مثبت تلقائيًا على runners العامة. يلزم جهاز Windows موثوق تملكه أو تتحكم فيه، مع:
1. Unreal Engine 5 مثبتًا وإصدار المحرك الذي يفتح المشروع.
2. Visual Studio 2022 أو Build Tools مع C++ workload وWindows SDK.
3. Python 3 لإجراء فحوص المشروع.
4. لتغليف Android: Android SDK/NDK/JDK المتوافقة مع إصدار UE، ويفضل تثبيتها/التحقق منها عبر Turnkey.

## إعداد Runner
1. أضف GitHub self-hosted runner للمستودع من Settings > Actions > Runners.
2. أثناء إعداد runner، أضف label إضافيًا: `unreal-engine-5`.
3. عرّف متغير بيئة على جهاز runner باسم `UE_ROOT` يشير إلى مجلد المحرك، مثل:
   `C:\\Program Files\\Epic Games\\UE_5.5`
4. شغّل خدمة runner تحت حساب Windows يملك صلاحية الوصول إلى المحرك وأدوات Android.
5. من Actions شغّل workflow: **UE5 Build, Smoke Test and Android APK**.

## حدود التحقق
- نجاح فحوص GitHub/Linux لا يعني أن C++ تم تجميعه.
- نجاح Editor smoke test يعني أن المحرر بدأ وأغلق دون خطأ؛ لا يثبت أن اللعب أو الذكاء الاصطناعي أو الأنيميشن صحيح بصريًا.
- نجاح تغليف APK لا يثبت أن التطبيق يعمل على كل الهواتف؛ يلزم تثبيته وتجربته على جهاز Android فعلي.
- لا تضع مفاتيح توقيع خاصة أو أسرار داخل المستودع. الملف الناتج هنا Development APK مخصص للاختبار.

## ملاحظة
ملف `.github/workflows/android-debug-apk.yml` القديم خاص بمشروع Godot، ولا يمثل بناء نسخة Unreal. هذا المسار الجديد منفصل ولا يحذف أو يغيّر مسار Godot.
