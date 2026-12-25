# تطبيق التميمي لقطع السيارات الفرنسية

## الملفات
- lib/main.dart : التطبيق كامل بملف واحد
- pubspec.yaml , codemagic.yaml , analysis_options.yaml
- assets : خط Tajawal (4 ملفات) + icon.png + icon_foreground.png
- .github/workflows/deploy-web.yml : بيبني نسخة الويب وبينشرها على GitHub Pages

مجلد android ومجلد web بينعملوا لحالهم وقت البناء، فما في داعي ترفعهم.

## اللي بتعدّله بملف lib/main.dart (قسم الإعدادات فوق)
- kShopName و kShopSubtitle : اسم المحل
- kPhone و kWhatsAppNumber : رقم الاتصال ورقم الواتساب (إذا فضّيت رقم الواتساب، الطلبات بتتأكد جوّا التطبيق بس)
- kShopLocation و kWorkingHours : عنوان المحل وساعات الدوام
- kDeliveryFeeAmman و kDeliveryFeeOther و kFreeDeliveryFrom : رسوم التوصيل
- kMakes : الشركات والموديلات
- kParts : القطع وأسعارها (الأسعار الحالية أمثلة)
