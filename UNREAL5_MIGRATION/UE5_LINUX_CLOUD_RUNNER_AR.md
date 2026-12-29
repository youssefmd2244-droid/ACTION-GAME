# ربط خادم Linux سحابي ببناء Unreal Engine 5 وAndroid

## ما أُضيف
ملف workflow مستقل: `.github/workflows/ue5-linux-cloud-android.yml`.
يعمل على Linux x64، ويقوم بالترتيب التالي:
1. يتحقق من وجود Unreal Engine 5 وAndroid SDK/JDK.
2. يفحص ملف المشروع ومصدر C++.
3. يجمع هدف CairoShadowsEditor على Linux.
4. يشغّل اختبار إقلاع UnrealEditor-Cmd.
5. يجهز/يتحقق من Android SDK عبر Turnkey.
6. ينفذ BuildCookRun لإنتاج APK ويرفعه كـ Artifact.

## مواصفات الخادم المقترحة
- Linux x86_64 (Ubuntu LTS مناسب).
- 32GB RAM موصى بها لأعمال المحرر.
- 200GB SSD كحد عملي مبدئي للمحرك وملفات المشروع وAndroid toolchain.
- GPU اختياري للتجميع والتغليف headless، لكنه مطلوب لتجربة المحرر الرسومية/اللعب عن بعد.
- مساحة إضافية حسب إصدار Unreal والمكونات المثبتة.

هذه توصية عملية وليست ضمانًا أن أي خطة مجانية ستوفر الموارد.

## ربط GitHub self-hosted runner
1. أنشئ خادم Linux تملك صلاحية إدارته، وثبّت عليه إصدار Unreal Engine المطابق للمشروع وAndroid toolchain.
2. من المستودع: Settings > Actions > Runners > New self-hosted runner > Linux > x64.
3. اتبع أوامر GitHub الرسمية على الخادم. أثناء الإعداد أضف labels:
   `unreal-engine-5` و `android`.
4. عرّف متغير البيئة `UE_ROOT` لمسار تثبيت المحرك، مثل `/opt/UnrealEngine`.
5. عرّف `ANDROID_HOME` أو `ANDROID_SDK_ROOT`، وتأكد من توفر `java` و `adb` في PATH.
6. شغّل خدمة Actions Runner ثم من Actions اختر **UE5 Linux Cloud Build and Android APK** واضغط Run workflow.

## تنبيه أمني ومالي
- لا تضع رموز GitHub أو مفاتيح توقيع Android في ملفات المستودع.
- لا تشغل runner على خادم غير موثوق؛ runner يملك صلاحيات تنفيذ أوامر من المستودع.
- لا يوجد في هذا المستودع تسجيل تلقائي لدى Nubes أو أي مزود سحابي، ولا يتم إنشاء خادم أو تفعيل تجربة مدفوعة/مجانية نيابة عن صاحب الحساب.
- عروض التجربة وشروط الأهلية والتحقق من الهوية والدفع يجب مراجعتها بواسطة ولي الأمر/صاحب الحساب قبل إنشاء أي مورد.
- هذا workflow لا يعمل على GitHub-hosted runner العام؛ ينتظر runner ذاتيًا عليه المحرك مثبتًا بالفعل.
