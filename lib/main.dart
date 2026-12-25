// تطبيق «التميمي لقطع السيارات الفرنسية»: قطع بيجو وستروين، جديد ومستعمل.
// ملف واحد فيه كل التطبيق: الإعدادات، القطع، السلة، طلب القطع، والشاشات.
// الأسعار والقطع بالتطبيق أمثلة، عدّلها من قسم الإعدادات تحت.

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:url_launcher/url_launcher.dart';

// =====================================================================
// الإعدادات (عدّلها براحتك)
// =====================================================================

const String kShopName = 'التميمي';
const String kShopSubtitle = 'لقطع السيارات الفرنسية';
const String kShopFullName = '$kShopName $kShopSubtitle';
const String kTagline = 'قطع بيجو وستروين، جديد ومستعمل';
const String kOwnerName = 'محمد التميمي';

/// رقم المحل للاتصال.
const String kPhone = '0798650932';

/// رقم واتساب بالصيغة الدولية بدون + وبدون مسافات.
/// إذا خليته فاضي، الطلبات بتتأكد جوّا التطبيق بس.
const String kWhatsAppNumber = '962798650932';

/// عنوان المحل وساعات الدوام (اكتبهم صح).
const String kShopLocation = 'عمّان، القويسمة، مقابل الشركة العالمية';
const String kWorkingHours = 'من السبت للخميس، من 9 الصبح لـ 6 المسا';

const String kCurrency = 'د.أ';

/// رسوم التوصيل بالدينار.
const double kDeliveryFeeAmman = 2.00;
const double kDeliveryFeeOther = 4.00;

/// التوصيل ببلاش إذا الطلب من هالمبلغ وفوق.
const double kFreeDeliveryFrom = 50.00;

const String kDisclaimer =
    '$kShopFullName محل قطع مستقل، مش وكيل ولا تابع لشركة بيجو أو ستروين. أسماء السيارات موجودة بس عشان توضّح أي قطعة بتركب على أي سيارة.';

const List<String> kGovernorates = [
  'عمّان',
  'إربد',
  'الزرقاء',
  'البلقاء',
  'مادبا',
  'المفرق',
  'جرش',
  'عجلون',
  'الكرك',
  'الطفيلة',
  'معان',
  'العقبة',
];

/// السيارات اللي بنخدمها: الشركة وموديلاتها.
const Map<String, List<String>> kMakes = {
  'بيجو': [
    '206',
    '207',
    '208',
    '2008',
    '301',
    '307',
    '308',
    '3008',
    '508',
    '5008',
    'Partner',
  ],
  'ستروين': ['C3', 'C4', 'C-Elysée', 'C5', 'Berlingo'],
};

const int kMinYear = 2003;
const int kMaxYear = 2026;

/// أقسام القطع.
const List<PartCategory> kCategories = [
  PartCategory('oil', 'زيوت وفلاتر', Icons.oil_barrel_outlined, Color(0xFFE59A1A)),
  PartCategory('brakes', 'فرامل', Icons.album_outlined, Color(0xFFE0362F)),
  PartCategory('electric', 'كهرباء', Icons.electric_bolt, Color(0xFF2F6BFF)),
  PartCategory('suspension', 'تعليق', Icons.compress, Color(0xFF7A5CF0)),
  PartCategory('engine', 'محرك وجير', Icons.settings, Color(0xFF12A189)),
  PartCategory('body', 'بودي وإضاءة', Icons.lightbulb_outline, Color(0xFF0EA5E9)),
];

/// القطع (أسعار تجريبية). fits فاضية يعني بتركب على كل السيارات.
const List<Part> kParts = [
  Part(
    id: 'oil-5w30',
    name: 'زيت محرك 5W-30',
    category: 'oil',
    type: PartCondition.newOriginal,
    price: 28.00,
    fits: [],
    warranty: 'مختوم من المصنع',
    description:
        '4 لتر زيت تخليقي كامل، مناسب لمحركات بيجو وستروين البنزين والديزل. بتكفي غيار كامل لأغلب الموديلات.',
    popular: true,
  ),
  Part(
    id: 'oil-filter',
    name: 'فلتر زيت',
    category: 'oil',
    type: PartCondition.newOriginal,
    price: 6.00,
    fits: [],
    warranty: 'ضمان 3 شهور',
    description: 'بيتغيّر مع كل غيار زيت عشان يحمي المحرك من الأوساخ.',
    popular: true,
  ),
  Part(
    id: 'air-filter',
    name: 'فلتر هوا',
    category: 'oil',
    type: PartCondition.newAftermarket,
    price: 9.00,
    fits: ['206', '207', '208', '2008', '301', '307', '308', 'C3', 'C4', 'C-Elysée'],
    warranty: 'ضمان 3 شهور',
    description: 'فلتر هوا للمحرك، بيحسّن سحب السيارة وصرف البنزين.',
  ),
  Part(
    id: 'cabin-filter',
    name: 'فلتر مكيف',
    category: 'oil',
    type: PartCondition.newAftermarket,
    price: 7.00,
    fits: [],
    warranty: 'ضمان 3 شهور',
    description: 'بيمنع الغبرة والريحة من الدخول للسيارة عن طريق المكيف.',
  ),
  Part(
    id: 'front-pads',
    name: 'فحمات فرامل أمامية',
    category: 'brakes',
    type: PartCondition.newOriginal,
    price: 32.00,
    fits: ['208', '2008', '301', '308', '3008', '508', 'C4', 'C-Elysée'],
    warranty: 'ضمان 6 شهور',
    description: 'طقم فحمات أمامي كامل للعجلتين، بدون صوت وبعمر طويل.',
    popular: true,
  ),
  Part(
    id: 'front-discs',
    name: 'ديسكات أمامية (زوج)',
    category: 'brakes',
    type: PartCondition.newAftermarket,
    price: 55.00,
    fits: ['206', '207', '208', '301', '307', '308', 'C3', 'C-Elysée'],
    warranty: 'ضمان 6 شهور',
    description: 'زوج ديسكات أمامي. بننصح تغيّر الفحمات معهم.',
  ),
  Part(
    id: 'battery-70',
    name: 'بطارية 70 أمبير',
    category: 'electric',
    type: PartCondition.newAftermarket,
    price: 75.00,
    fits: [],
    warranty: 'ضمان سنة',
    description: 'بطارية بدون صيانة، مناسبة لأغلب سيارات بيجو وستروين.',
    popular: true,
  ),
  Part(
    id: 'spark-plugs',
    name: 'بواجي (طقم 4)',
    category: 'electric',
    type: PartCondition.newOriginal,
    price: 24.00,
    fits: ['206', '207', '208', '301', '307', '308', 'C3', 'C4', 'C-Elysée'],
    warranty: 'ضمان 6 شهور',
    description: 'طقم بواجي لمحركات البنزين، بيرجّع السيارة ناعمة ع التشغيل.',
  ),
  Part(
    id: 'ignition-coil',
    name: 'كويل',
    category: 'electric',
    type: PartCondition.newAftermarket,
    price: 38.00,
    fits: ['206', '207', '301', '307', '308', 'C3', 'C4', 'C-Elysée'],
    warranty: 'ضمان 6 شهور',
    description: 'إذا السيارة بترجف أو ضاوية لمبة المحرك، ممكن يكون الكويل.',
  ),
  Part(
    id: 'alternator-used',
    name: 'دينامو',
    category: 'electric',
    type: PartCondition.used,
    price: 45.00,
    fits: ['206', '207', '301', '307', 'C3', 'C-Elysée', 'Partner', 'Berlingo'],
    warranty: 'فحص 3 أيام',
    description: 'دينامو مستعمل مفحوص وشغّال، شيل وركّب.',
    popular: true,
  ),
  Part(
    id: 'front-shocks',
    name: 'مساعدات أمامية (زوج)',
    category: 'suspension',
    type: PartCondition.newAftermarket,
    price: 95.00,
    fits: ['206', '207', '208', '2008', '301', '307', '308', 'C3', 'C4', 'C-Elysée'],
    warranty: 'ضمان سنة',
    description: 'زوج مساعدات أمامي، بيرجّع ثبات السيارة ع المطبات والكوع.',
    popular: true,
  ),
  Part(
    id: 'control-arm-bush',
    name: 'جلدة مقص',
    category: 'suspension',
    type: PartCondition.newAftermarket,
    price: 18.00,
    fits: ['206', '207', '208', '301', '307', 'C3', 'C-Elysée'],
    warranty: 'ضمان 3 شهور',
    description: 'إذا في طقطقة من قدّام ع المطبات، غالبًا جلدة المقص.',
  ),
  Part(
    id: 'thermostat',
    name: 'بلف حرارة (ثرموستات)',
    category: 'engine',
    type: PartCondition.newOriginal,
    price: 22.00,
    fits: ['206', '207', '301', '307', '308', 'Partner', 'Berlingo', 'C3'],
    warranty: 'ضمان 6 شهور',
    description: 'إذا الحرارة بتطلع وبتنزل بسرعة، ممكن يكون بلف الحرارة.',
  ),
  Part(
    id: 'ecu-used',
    name: 'كمبيوتر محرك',
    category: 'engine',
    type: PartCondition.used,
    price: 120.00,
    fits: ['207', '307', '308', 'C4'],
    warranty: 'فحص 3 أيام',
    description: 'كمبيوتر محرك مستعمل مفحوص. بنتأكد من الرقم قبل البيع.',
  ),
  Part(
    id: 'gearbox-used',
    name: 'جير أوتوماتيك',
    category: 'engine',
    type: PartCondition.used,
    price: 450.00,
    fits: ['206', '207', '307', '308', '3008', 'C4', 'C-Elysée'],
    warranty: 'فحص أسبوع',
    description: 'جير أوتوماتيك مستعمل مفحوص على السيارة قبل الفك.',
  ),
  Part(
    id: 'radiator-fan-used',
    name: 'مروحة ردياتير',
    category: 'engine',
    type: PartCondition.used,
    price: 40.00,
    fits: ['206', '207', '301', '307'],
    warranty: 'فحص 3 أيام',
    description: 'مروحة كاملة مع الموتور، مستعملة ونضيفة.',
  ),
  Part(
    id: 'headlight-used',
    name: 'ضو أمامي',
    category: 'body',
    type: PartCondition.used,
    price: 35.00,
    fits: ['208', '301', 'C-Elysée'],
    warranty: 'فحص 3 أيام',
    description: 'ضو أمامي مستعمل بدون كسر، بنحدد معك اليمين أو الشمال.',
  ),
  Part(
    id: 'mirror-used',
    name: 'مراية جانبية',
    category: 'body',
    type: PartCondition.used,
    price: 25.00,
    fits: ['207', '307', '308', 'C3'],
    warranty: 'فحص 3 أيام',
    description: 'مراية جانبية كهربا مستعملة، بنحدد معك الجهة واللون.',
  ),
  Part(
    id: 'h7-bulbs',
    name: 'لمبات أمامية H7 (زوج)',
    category: 'body',
    type: PartCondition.newAftermarket,
    price: 12.00,
    fits: ['207', '208', '2008', '301', '308', '3008', '508', '5008', 'C4', 'C5'],
    warranty: 'ضمان 3 شهور',
    description: 'إضاءة أقوى من اللمبات العادية.',
  ),
];

/// تذكير الصيانة التقريبي حسب الكيلومترات، وكل بند بيفتح قسم القطع تبعه.
const List<ScheduleItem> kSchedule = [
  ScheduleItem('غيار زيت وفلتر زيت', 10000, Icons.oil_barrel_outlined, 'oil'),
  ScheduleItem('فلتر هوا وفلتر مكيف', 20000, Icons.air, 'oil'),
  ScheduleItem('فحص الفحمات', 20000, Icons.album_outlined, 'brakes'),
  ScheduleItem('بواجي', 40000, Icons.electric_bolt, 'electric'),
  ScheduleItem('ماي ردياتير وبلف حرارة', 60000, Icons.thermostat, 'engine'),
  ScheduleItem('مساعدات وجلود', 80000, Icons.compress, 'suspension'),
];

// =====================================================================
// الألوان والتنسيق (من ألوان يافطة المحل: أزرق وأبيض وأحمر)
// =====================================================================

class AppColors {
  static const Color blue = Color(0xFF1F35B8);
  static const Color blueDark = Color(0xFF13217A);
  static const Color blueLight = Color(0xFF3550E0);
  static const Color red = Color(0xFFE02A2A);
  static const Color redSoft = Color(0xFFFFE3E3);
  static const Color bg = Color(0xFFF2F4FA);
  static const Color card = Colors.white;
  static const Color text = Color(0xFF111827);
  static const Color muted = Color(0xFF6B7280);
  static const Color line = Color(0xFFE3E6EF);
  static const Color green = Color(0xFF16A34A);
  static const Color orange = Color(0xFFE59A1A);
}

String money(double value) => '${value.toStringAsFixed(2)} $kCurrency';

String formatKm(int km) {
  final s = km.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return '${b.toString()} كم';
}

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.blue,
    primary: AppColors.blue,
    secondary: AppColors.red,
    surface: AppColors.bg,
  );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.bg,
    fontFamily: 'Tajawal',
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.blueDark,
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: AppColors.blue.withValues(alpha: 0.12),
      labelTextStyle: WidgetStateProperty.all(
        const TextStyle(
          fontFamily: 'Tajawal',
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    ),
    chipTheme: const ChipThemeData(
      labelStyle: TextStyle(
        fontFamily: 'Tajawal',
        fontWeight: FontWeight.w600,
        color: AppColors.text,
      ),
    ),
  );
}

ButtonStyle primaryButtonStyle() => FilledButton.styleFrom(
      backgroundColor: AppColors.blue,
      foregroundColor: Colors.white,
      minimumSize: const Size.fromHeight(54),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 16,
        fontWeight: FontWeight.w700,
      ),
    );

ButtonStyle redButtonStyle() => FilledButton.styleFrom(
      backgroundColor: AppColors.red,
      foregroundColor: Colors.white,
      minimumSize: const Size(0, 46),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      textStyle: const TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 15,
        fontWeight: FontWeight.w800,
      ),
    );

ButtonStyle outlineButtonStyle() => OutlinedButton.styleFrom(
      foregroundColor: AppColors.blue,
      minimumSize: const Size.fromHeight(50),
      side: const BorderSide(color: AppColors.blue),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      textStyle: const TextStyle(
        fontFamily: 'Tajawal',
        fontSize: 15,
        fontWeight: FontWeight.w700,
      ),
    );

PreferredSizeWidget buildAppBar(String title, {List<Widget>? actions}) {
  return AppBar(
    title: Text(
      title,
      style: const TextStyle(
        fontWeight: FontWeight.w800,
        fontSize: 19,
        color: AppColors.text,
      ),
    ),
    centerTitle: true,
    backgroundColor: AppColors.bg,
    foregroundColor: AppColors.text,
    elevation: 0,
    scrolledUnderElevation: 0,
    actions: actions,
  );
}

InputDecoration fieldDecoration(String label, IconData icon, {String? hint}) {
  OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: width == 0
            ? BorderSide.none
            : BorderSide(color: color, width: width),
      );
  return InputDecoration(
    labelText: label,
    hintText: hint,
    prefixIcon: Icon(icon, color: AppColors.muted),
    filled: true,
    fillColor: AppColors.bg,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    border: border(Colors.transparent, 0),
    enabledBorder: border(Colors.transparent, 0),
    focusedBorder: border(AppColors.blue, 1.5),
    errorBorder: border(Colors.red.shade300, 1),
    focusedErrorBorder: border(Colors.red.shade400, 1.5),
  );
}

Future<bool> openExternal(String url) async {
  try {
    return await launchUrl(
      Uri.parse(url),
      mode: kIsWeb ? LaunchMode.platformDefault : LaunchMode.externalApplication,
    );
  } catch (_) {
    return false;
  }
}

Future<void> callShop() => openExternal('tel:$kPhone');

Future<bool> openWhatsApp(String message) {
  if (kWhatsAppNumber.isEmpty) return Future.value(false);
  final text = message.isEmpty ? '' : '?text=${Uri.encodeComponent(message)}';
  return openExternal('https://wa.me/$kWhatsAppNumber$text');
}

/// بيرجّع الرقم بصيغة 07XXXXXXXX إذا كان رقم موبايل أردني صحيح، وإلا null.
String? normalizePhone(String input) {
  const arabicDigits = '٠١٢٣٤٥٦٧٨٩';
  const persianDigits = '۰۱۲۳۴۵۶۷۸۹';
  final buffer = StringBuffer();
  for (final ch in input.split('')) {
    final a = arabicDigits.indexOf(ch);
    final p = persianDigits.indexOf(ch);
    if (a >= 0) {
      buffer.write(a);
    } else if (p >= 0) {
      buffer.write(p);
    } else if (RegExp(r'[0-9]').hasMatch(ch)) {
      buffer.write(ch);
    }
  }
  var digits = buffer.toString();
  if (digits.startsWith('00962')) {
    digits = '0${digits.substring(5)}';
  } else if (digits.startsWith('962')) {
    digits = '0${digits.substring(3)}';
  }
  if (RegExp(r'^07[789][0-9]{7}$').hasMatch(digits)) {
    return digits;
  }
  return null;
}

String makeNumber(String prefix) {
  final millis = DateTime.now().millisecondsSinceEpoch.toString();
  return '$prefix-${millis.substring(millis.length - 6)}';
}

// =====================================================================
// النماذج
// =====================================================================

enum PartCondition { newOriginal, newAftermarket, used }

extension PartConditionText on PartCondition {
  String get label => switch (this) {
        PartCondition.newOriginal => 'جديد أصلي',
        PartCondition.newAftermarket => 'جديد بديل',
        PartCondition.used => 'مستعمل',
      };

  bool get isUsed => this == PartCondition.used;
}

/// فلتر الحالة بشاشة القطع.
enum ConditionFilter { all, newOnly, usedOnly }

class PartCategory {
  final String id;
  final String name;
  final IconData icon;
  final Color color;
  const PartCategory(this.id, this.name, this.icon, this.color);
}

PartCategory categoryOf(String id) =>
    kCategories.firstWhere((c) => c.id == id, orElse: () => kCategories.first);

class Part {
  final String id;
  final String name;
  final String category;
  final PartCondition type;
  final double price;

  /// الموديلات اللي بتركب عليها. فاضية يعني بتركب على الكل.
  final List<String> fits;
  final String warranty;
  final String description;
  final bool popular;

  const Part({
    required this.id,
    required this.name,
    required this.category,
    required this.type,
    required this.price,
    required this.fits,
    required this.warranty,
    required this.description,
    this.popular = false,
  });

  bool fitsModel(String? model) =>
      model == null || fits.isEmpty || fits.contains(model);

  String get fitsText =>
      fits.isEmpty ? 'بتركب على كل السيارات' : fits.join('، ');
}

class ScheduleItem {
  final String name;
  final int everyKm;
  final IconData icon;
  final String categoryId;
  const ScheduleItem(this.name, this.everyKm, this.icon, this.categoryId);

  int nextDue(int km) => (km ~/ everyKm + 1) * everyKm;
  int remaining(int km) => nextDue(km) - km;
  double progress(int km) => (km % everyKm) / everyKm;
}

class CarProfile {
  final String make;
  final String model;
  final int year;
  final int km;
  const CarProfile(this.make, this.model, this.year, this.km);

  String get label => '$make $model';
  String get fullLabel => '$make $model موديل $year';
}

class CartLine {
  final Part part;
  int qty;
  CartLine(this.part, this.qty);
  double get total => part.price * qty;
}

/// طلب قطعة مش موجودة بالتطبيق.
class PartRequest {
  final String number;
  final String car;
  final String part;
  final String condition;
  final String chassis;
  final String name;
  final String phone;
  final String notes;

  const PartRequest({
    required this.number,
    required this.car,
    required this.part,
    required this.condition,
    required this.chassis,
    required this.name,
    required this.phone,
    required this.notes,
  });

  String toMessage() {
    final b = StringBuffer();
    b.writeln('طلب قطعة من تطبيق $kShopFullName');
    b.writeln('رقم الطلب: $number');
    b.writeln();
    b.writeln('السيارة: $car');
    if (chassis.isNotEmpty) b.writeln('رقم الشاصي: $chassis');
    b.writeln('القطعة: $part');
    b.writeln('الحالة: $condition');
    if (notes.isNotEmpty) b.writeln('ملاحظات: $notes');
    b.writeln();
    b.writeln('الاسم: $name');
    b.writeln('الموبايل: $phone');
    return b.toString();
  }
}

class Order {
  final String number;
  final String name;
  final String phone;
  final bool delivery;
  final String? governorate;
  final String area;
  final String notes;
  final List<CartLine> lines;
  final double subtotal;
  final double deliveryFee;

  const Order({
    required this.number,
    required this.name,
    required this.phone,
    required this.delivery,
    required this.governorate,
    required this.area,
    required this.notes,
    required this.lines,
    required this.subtotal,
    required this.deliveryFee,
  });

  double get total => subtotal + deliveryFee;

  String get deliveryText {
    if (!delivery) return 'استلام من المحل';
    return deliveryFee == 0 ? 'ببلاش' : money(deliveryFee);
  }

  String toMessage() {
    final b = StringBuffer();
    b.writeln('طلب قطع من تطبيق $kShopFullName');
    b.writeln('رقم الطلب: $number');
    b.writeln();
    for (final l in lines) {
      b.writeln(
          '• ${l.qty} × ${l.part.name} (${l.part.type.label}) = ${money(l.total)}');
    }
    b.writeln();
    b.writeln('المجموع: ${money(subtotal)}');
    b.writeln('التوصيل: $deliveryText');
    b.writeln('الإجمالي: ${money(total)}');
    b.writeln();
    b.writeln('الاسم: $name');
    b.writeln('الموبايل: $phone');
    if (delivery) {
      b.writeln('العنوان: ${governorate ?? ''} - $area');
    } else {
      b.writeln('الاستلام: من المحل ($kShopLocation)');
    }
    if (notes.isNotEmpty) b.writeln('ملاحظات: $notes');
    b.writeln('الدفع: كاش عند الاستلام');
    return b.toString();
  }
}

double deliveryFeeFor({
  required bool delivery,
  required String? governorate,
  required double subtotal,
}) {
  if (!delivery) return 0;
  if (subtotal >= kFreeDeliveryFrom) return 0;
  return governorate == 'عمّان' ? kDeliveryFeeAmman : kDeliveryFeeOther;
}

/// حالة التطبيق كلها: السيارة، السلة، طلبات القطع، والتبويب المفتوح.
class AppState extends ChangeNotifier {
  CarProfile? car;
  final List<CartLine> _lines = [];
  final List<PartRequest> requests = [];
  int tab = 0;
  String? _pendingCategory;

  List<CartLine> get lines => List.unmodifiable(_lines);
  bool get cartEmpty => _lines.isEmpty;
  int get cartCount => _lines.fold<int>(0, (sum, l) => sum + l.qty);
  double get subtotal => _lines.fold<double>(0, (sum, l) => sum + l.total);

  void setCar(CarProfile value) {
    car = value;
    notifyListeners();
  }

  void setTab(int value) {
    tab = value;
    notifyListeners();
  }

  /// بيفتح تبويب القطع على قسم معيّن.
  void openCategory(String categoryId) {
    _pendingCategory = categoryId;
    tab = 1;
    notifyListeners();
  }

  String? takePendingCategory() {
    final id = _pendingCategory;
    _pendingCategory = null;
    return id;
  }

  void add(Part part, [int qty = 1]) {
    final index = _lines.indexWhere((l) => l.part.id == part.id);
    if (index >= 0) {
      _lines[index].qty += qty;
    } else {
      _lines.add(CartLine(part, qty));
    }
    notifyListeners();
  }

  void setQty(CartLine line, int qty) {
    if (qty <= 0) {
      _lines.remove(line);
    } else {
      line.qty = qty;
    }
    notifyListeners();
  }

  void clearCart() {
    _lines.clear();
    notifyListeners();
  }

  void addRequest(PartRequest request) {
    requests.insert(0, request);
    notifyListeners();
  }
}

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required AppState state, required super.child})
      : super(notifier: state);

  /// للقراءة مع إعادة البناء لما الحالة تتغيّر.
  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;

  /// للقراءة بدون إعادة بناء (للأزرار).
  static AppState read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

// =====================================================================
// التطبيق
// =====================================================================

void main() {
  runApp(const TamimiPartsApp());
}

class TamimiPartsApp extends StatefulWidget {
  const TamimiPartsApp({super.key, this.state});

  /// اختياري: حالة جاهزة (للتجربة والصور).
  final AppState? state;

  @override
  State<TamimiPartsApp> createState() => _TamimiPartsAppState();
}

class _TamimiPartsAppState extends State<TamimiPartsApp> {
  late final AppState _state = widget.state ?? AppState();

  @override
  void dispose() {
    if (widget.state == null) _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      state: _state,
      child: MaterialApp(
        title: kShopFullName,
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        locale: const Locale('ar'),
        supportedLocales: const [Locale('ar')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // على الكمبيوتر بنخلي عرض التطبيق مثل الموبايل.
        builder: (context, child) => ColoredBox(
          color: const Color(0xFFDCE1EE),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: child ?? const SizedBox.shrink(),
            ),
          ),
        ),
        home: const MainShell(),
      ),
    );
  }
}

class MainShell extends StatelessWidget {
  const MainShell({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: IndexedStack(
        index: app.tab,
        children: const [HomeTab(), PartsTab(), RequestTab(), CarTab()],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: app.tab,
        onDestinationSelected: app.setTab,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home, color: AppColors.blue),
            label: 'الرئيسية',
          ),
          NavigationDestination(
            icon: Icon(Icons.inventory_2_outlined),
            selectedIcon: Icon(Icons.inventory_2, color: AppColors.blue),
            label: 'القطع',
          ),
          NavigationDestination(
            icon: Icon(Icons.manage_search),
            selectedIcon: Icon(Icons.manage_search, color: AppColors.blue),
            label: 'اطلب قطعة',
          ),
          NavigationDestination(
            icon: Icon(Icons.directions_car_outlined),
            selectedIcon: Icon(Icons.directions_car, color: AppColors.blue),
            label: 'سيارتي',
          ),
        ],
      ),
    );
  }
}

void openCart(BuildContext context) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => const CartScreen()),
  );
}

void openPart(BuildContext context, Part part) {
  Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => PartScreen(part: part)),
  );
}

void showSnack(BuildContext context, String text, {bool withCart = false}) {
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(text, style: const TextStyle(fontFamily: 'Tajawal')),
      duration: const Duration(seconds: 2),
      action: withCart
          ? SnackBarAction(
              label: 'السلة',
              textColor: Colors.white,
              onPressed: () => navigator.push(
                MaterialPageRoute<void>(builder: (_) => const CartScreen()),
              ),
            )
          : null,
    ),
  );
}

// =====================================================================
// قطع صغيرة مشتركة
// =====================================================================

class WhiteCard extends StatelessWidget {
  const WhiteCard({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.line),
      ),
      child: child,
    );
  }
}

/// شعار بسيط بألوان اليافطة (بدون شعارات الشركات).
class ShopLogo extends StatelessWidget {
  const ShopLogo({super.key, this.size = 48});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.blueLight, AppColors.blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'ت',
            style: TextStyle(
              color: Colors.white,
              fontSize: size * 0.44,
              fontWeight: FontWeight.w800,
              height: 1.0,
            ),
          ),
          SizedBox(height: size * 0.06),
          Container(
            width: size * 0.42,
            height: size * 0.07,
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(size),
            ),
          ),
        ],
      ),
    );
  }
}

class CartButton extends StatelessWidget {
  const CartButton({super.key});

  @override
  Widget build(BuildContext context) {
    final count = AppScope.of(context).cartCount;
    return IconButton(
      tooltip: 'السلة',
      onPressed: () => openCart(context),
      icon: Badge(
        isLabelVisible: count > 0,
        label: Text('$count'),
        backgroundColor: AppColors.red,
        textColor: Colors.white,
        child: const Icon(Icons.shopping_bag_outlined, color: AppColors.text),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.action, this.onAction});

  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
          ),
          if (action != null)
            TextButton(
              onPressed: onAction,
              style: TextButton.styleFrom(foregroundColor: AppColors.blue),
              child: Text(
                action!,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
        ],
      ),
    );
  }
}

class PartIconTile extends StatelessWidget {
  const PartIconTile({super.key, required this.part, this.size = 64});

  final Part part;
  final double size;

  @override
  Widget build(BuildContext context) {
    final cat = categoryOf(part.category);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: cat.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(size * 0.28),
      ),
      child: Icon(cat.icon, color: cat.color, size: size * 0.5),
    );
  }
}

class TypeBadge extends StatelessWidget {
  const TypeBadge(this.type, {super.key});

  final PartCondition type;

  @override
  Widget build(BuildContext context) {
    final color = switch (type) {
      PartCondition.newOriginal => AppColors.green,
      PartCondition.newAftermarket => AppColors.blue,
      PartCondition.used => AppColors.orange,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        type.label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class FitBadge extends StatelessWidget {
  const FitBadge({super.key, required this.fits});

  final bool fits;

  @override
  Widget build(BuildContext context) {
    final color = fits ? AppColors.green : AppColors.red;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          fits ? Icons.check_circle : Icons.cancel,
          size: 15,
          color: color,
        ),
        const SizedBox(width: 4),
        Text(
          fits ? 'بتركب على سيارتك' : 'ما بتركب على سيارتك',
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class QtyStepper extends StatelessWidget {
  const QtyStepper({
    super.key,
    required this.qty,
    required this.onChanged,
    this.min = 1,
    this.compact = false,
  });

  final int qty;
  final int min;
  final bool compact;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 42.0;
    Widget button(IconData icon, VoidCallback? onTap) => SizedBox(
          width: size,
          height: size,
          child: IconButton.filledTonal(
            padding: EdgeInsets.zero,
            iconSize: compact ? 16 : 20,
            onPressed: onTap,
            icon: Icon(icon),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(Icons.add, () => onChanged(qty + 1)),
        SizedBox(
          width: compact ? 30 : 40,
          child: Text(
            '$qty',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: compact ? 15 : 18,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        button(Icons.remove, qty > min ? () => onChanged(qty - 1) : null),
      ],
    );
  }
}

class SummaryRow extends StatelessWidget {
  const SummaryRow(this.label, this.value, {super.key, this.bold = false});

  final String label;
  final String value;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: bold ? 17 : 15,
      fontWeight: bold ? FontWeight.w800 : FontWeight.w500,
      color: bold ? AppColors.text : AppColors.muted,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: style)),
          Text(value, style: style.copyWith(color: AppColors.text)),
        ],
      ),
    );
  }
}

// =====================================================================
// اختيار السيارة
// =====================================================================

Future<void> showCarSheet(BuildContext context) {
  final app = AppScope.read(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.white,
    showDragHandle: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (sheetContext) => CarSheet(
      initial: app.car,
      onSave: (car) {
        app.setCar(car);
        Navigator.of(sheetContext).pop();
      },
    ),
  );
}

class CarSheet extends StatefulWidget {
  const CarSheet({super.key, required this.initial, required this.onSave});

  final CarProfile? initial;
  final ValueChanged<CarProfile> onSave;

  @override
  State<CarSheet> createState() => _CarSheetState();
}

class _CarSheetState extends State<CarSheet> {
  late String _make = widget.initial?.make ?? kMakes.keys.first;
  late String? _model = widget.initial?.model;
  late int _year = widget.initial?.year ?? 2018;
  late final TextEditingController _km = TextEditingController(
    text: widget.initial == null ? '' : '${widget.initial!.km}',
  );
  String? _error;

  @override
  void dispose() {
    _km.dispose();
    super.dispose();
  }

  void _save() {
    final model = _model;
    final km = int.tryParse(_km.text.trim());
    if (model == null) {
      setState(() => _error = 'اختار موديل سيارتك');
      return;
    }
    if (km == null || km > 900000) {
      setState(() => _error = 'اكتب عدد الكيلومترات صح');
      return;
    }
    widget.onSave(CarProfile(_make, model, _year, km));
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).viewInsets.bottom;
    final models = kMakes[_make] ?? const <String>[];
    return Padding(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'سيارتك',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'عشان نفرجيك القطع اللي بتركب عليها ونذكّرك بمواعيد الصيانة.',
              style: TextStyle(color: AppColors.muted),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                segments: [
                  for (final make in kMakes.keys)
                    ButtonSegment(value: make, label: Text(make)),
                ],
                selected: {_make},
                showSelectedIcon: false,
                onSelectionChanged: (s) => setState(() {
                  _make = s.first;
                  _model = null;
                  _error = null;
                }),
              ),
            ),
            const SizedBox(height: 16),
            const Text('الموديل', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final m in models)
                  ChoiceChip(
                    label: Text(m),
                    selected: _model == m,
                    selectedColor: AppColors.redSoft,
                    onSelected: (_) => setState(() {
                      _model = m;
                      _error = null;
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'سنة الصنع',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _year < kMaxYear
                      ? () => setState(() => _year++)
                      : null,
                  icon: const Icon(Icons.add),
                ),
                SizedBox(
                  width: 64,
                  child: Text(
                    '$_year',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                IconButton.filledTonal(
                  onPressed: _year > kMinYear
                      ? () => setState(() => _year--)
                      : null,
                  icon: const Icon(Icons.remove),
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _km,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              decoration: fieldDecoration(
                'عدّاد السيارة (كم)',
                Icons.speed,
                hint: 'مثلًا 85000',
              ),
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
            ),
            if (_error != null) ...[
              const SizedBox(height: 10),
              Text(
                _error!,
                style: const TextStyle(
                  color: AppColors.red,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
            const SizedBox(height: 18),
            FilledButton(
              style: primaryButtonStyle(),
              onPressed: _save,
              child: const Text('احفظ السيارة'),
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// الرئيسية
// =====================================================================

class HomeTab extends StatelessWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final car = app.car;
    final popular = kParts
        .where((p) => p.popular && p.fitsModel(car?.model))
        .toList();
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            const _HomeHeader(),
            const _HeroCard(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: car == null
                  ? const _AddCarCard()
                  : _NextServiceCard(car: car),
            ),
            const SectionTitle('الأقسام'),
            const _CategoryGrid(),
            SectionTitle(
              car == null ? 'الأكثر طلبًا' : 'الأكثر طلبًا لسيارتك',
              action: 'كل القطع',
              onAction: () => AppScope.read(context).setTab(1),
            ),
            SizedBox(
              height: 212,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: popular.length,
                separatorBuilder: (context, index) => const SizedBox(width: 12),
                itemBuilder: (context, i) => _PopularCard(part: popular[i]),
              ),
            ),
            const SectionTitle('ليش التميمي؟'),
            const _WhyUs(),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 14, 20, 0),
              child: ContactCard(),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(24, 18, 24, 0),
              child: Text(
                kDisclaimer,
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.muted, fontSize: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  const _HomeHeader();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 12, 4),
      child: Row(
        children: [
          ShopLogo(size: 46),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kShopName,
                  style: TextStyle(
                    fontSize: 21,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    color: AppColors.blue,
                  ),
                ),
                Text(
                  kShopSubtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.red,
                  ),
                ),
              ],
            ),
          ),
          CartButton(),
        ],
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard();

  @override
  Widget build(BuildContext context) {
    Widget pill(String text, Color color) => Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            text,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.blueLight, AppColors.blue, AppColors.blueDark],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
        ),
        child: Stack(
          children: [
            // خطوط خفيفة مثل خلفية اليافطة.
            Positioned.fill(child: CustomPaint(painter: _DiagonalLines())),
            PositionedDirectional(
              end: -14,
              bottom: -18,
              child: Icon(
                Icons.directions_car_filled,
                size: 130,
                color: Colors.white.withValues(alpha: 0.09),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      pill('جديد', AppColors.red),
                      const SizedBox(width: 6),
                      pill('مستعمل', Colors.white.withValues(alpha: 0.2)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'قطع بيجو وستروين\nبسعر منيح وضمان',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 23,
                      height: 1.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'ما لقيت القطعة؟ اطلبها وإحنا بندوّرلك عليها.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.8),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      FilledButton.icon(
                        style: redButtonStyle(),
                        onPressed: () => AppScope.read(context).setTab(2),
                        icon: const Icon(Icons.manage_search, size: 20),
                        label: const Text('اطلب قطعة'),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          minimumSize: const Size(0, 46),
                          side: BorderSide(
                            color: Colors.white.withValues(alpha: 0.6),
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          textStyle: const TextStyle(
                            fontFamily: 'Tajawal',
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        onPressed: callShop,
                        icon: const Icon(Icons.call, size: 18),
                        label: const Text('اتصل فينا'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DiagonalLines extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.06)
      ..strokeWidth = 1.2;
    for (double x = -size.height; x < size.width; x += 28) {
      canvas.drawLine(Offset(x, size.height), Offset(x + size.height, 0), paint);
      canvas.drawLine(Offset(x, 0), Offset(x + size.height, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _AddCarCard extends StatelessWidget {
  const _AddCarCard();

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.redSoft,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.directions_car, color: AppColors.red),
          ),
          const SizedBox(width: 12),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ضيف سيارتك',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                ),
                Text(
                  'بنفرجيك القطع اللي بتركب عليها بس.',
                  style: TextStyle(color: AppColors.muted, fontSize: 13),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () => showCarSheet(context),
            child: const Text(
              'ضيف',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _NextServiceCard extends StatelessWidget {
  const _NextServiceCard({required this.car});

  final CarProfile car;

  @override
  Widget build(BuildContext context) {
    final items = [...kSchedule]
      ..sort((a, b) => a.remaining(car.km).compareTo(b.remaining(car.km)));
    final next = items.first;
    final remaining = next.remaining(car.km);
    final soon = remaining <= 1500;
    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.directions_car, color: AppColors.blue),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${car.fullLabel} • ${formatKm(car.km)}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              InkWell(
                onTap: () => showCarSheet(context),
                child: const Padding(
                  padding: EdgeInsets.all(4),
                  child: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color: AppColors.muted,
                  ),
                ),
              ),
            ],
          ),
          const Divider(height: 22),
          Row(
            children: [
              Icon(next.icon, color: soon ? AppColors.red : AppColors.orange),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'الصيانة الجاية: ${next.name}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      soon
                          ? 'ضايل ${formatKm(remaining)} بس'
                          : 'بعد ${formatKm(remaining)}',
                      style: TextStyle(
                        color: soon ? AppColors.red : AppColors.muted,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.blue,
                  textStyle: const TextStyle(
                    fontFamily: 'Tajawal',
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onPressed: () =>
                    AppScope.read(context).openCategory(next.categoryId),
                child: const Text('القطع'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 3,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 1.05,
        children: [
          for (final c in kCategories)
            InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => AppScope.read(context).openCategory(c.id),
              child: Ink(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppColors.line),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(13),
                      ),
                      child: Icon(c.icon, color: c.color),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      c.name,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _PopularCard extends StatelessWidget {
  const _PopularCard({required this.part});

  final Part part;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 160,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => openPart(context, part),
        child: Ink(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.line),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PartIconTile(part: part, size: 52),
                  const Spacer(),
                  TypeBadge(part.type),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                part.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  height: 1.3,
                ),
              ),
              const Spacer(),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      money(part.price),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: AppColors.blue,
                      ),
                    ),
                  ),
                  AddToCartButton(part: part),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AddToCartButton extends StatelessWidget {
  const AddToCartButton({super.key, required this.part});

  final Part part;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 36,
      height: 36,
      child: IconButton.filled(
        padding: EdgeInsets.zero,
        style: IconButton.styleFrom(
          backgroundColor: AppColors.red,
          foregroundColor: Colors.white,
        ),
        tooltip: 'ضيف للسلة',
        onPressed: () {
          AppScope.read(context).add(part);
          showSnack(context, 'انضافت ${part.name} للسلة', withCart: true);
        },
        icon: const Icon(Icons.add, size: 20),
      ),
    );
  }
}

class _WhyUs extends StatelessWidget {
  const _WhyUs();

  static const _items = [
    (Icons.verified_outlined, 'جديد ومستعمل', 'أصلي أو بديل أو مستعمل مفحوص'),
    (Icons.manage_search, 'بندوّرلك', 'اطلب أي قطعة مش موجودة'),
    (Icons.local_shipping_outlined, 'توصيل', 'ببلاش فوق 50 دينار'),
    (Icons.payments_outlined, 'كاش عند الاستلام', 'بدون دفع مسبق'),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: GridView.count(
        crossAxisCount: 2,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        mainAxisSpacing: 10,
        crossAxisSpacing: 10,
        childAspectRatio: 2.1,
        children: [
          for (final (icon, title, sub) in _items)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.line),
              ),
              child: Row(
                children: [
                  Icon(icon, color: AppColors.red, size: 26),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13,
                          ),
                        ),
                        Text(
                          sub,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// كرت التواصل: اتصال وواتساب.
class ContactCard extends StatelessWidget {
  const ContactCard({super.key});

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              ShopLogo(size: 38),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      kShopFullName,
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                    Text(
                      kOwnerName,
                      style: TextStyle(color: AppColors.muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _InfoLine(Icons.location_on_outlined, kShopLocation),
          const _InfoLine(Icons.schedule, kWorkingHours),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.blue,
                    minimumSize: const Size(0, 46),
                    textStyle: const TextStyle(
                      fontFamily: 'Tajawal',
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  onPressed: callShop,
                  icon: const Icon(Icons.call, size: 18),
                  label: const Text(kPhone),
                ),
              ),
              if (kWhatsAppNumber.isNotEmpty) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.green,
                      minimumSize: const Size(0, 46),
                      textStyle: const TextStyle(
                        fontFamily: 'Tajawal',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    onPressed: () => openWhatsApp(''),
                    icon: const Icon(Icons.chat_outlined, size: 18),
                    label: const Text('واتساب'),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.muted),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: const TextStyle(color: AppColors.text)),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// القطع
// =====================================================================

class PartsTab extends StatefulWidget {
  const PartsTab({super.key});

  @override
  State<PartsTab> createState() => _PartsTabState();
}

class _PartsTabState extends State<PartsTab> {
  final TextEditingController _search = TextEditingController();
  String? _category;
  ConditionFilter _condition = ConditionFilter.all;
  bool _onlyMyCar = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final pending = AppScope.of(context).takePendingCategory();
    if (pending != null) {
      _category = pending;
      _search.clear();
    }
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final car = app.car;
    final query = _search.text.trim();
    final parts = kParts.where((p) {
      if (_category != null && p.category != _category) return false;
      if (_condition == ConditionFilter.newOnly && p.type.isUsed) return false;
      if (_condition == ConditionFilter.usedOnly && !p.type.isUsed) {
        return false;
      }
      if (car != null && _onlyMyCar && !p.fitsModel(car.model)) return false;
      if (query.isNotEmpty &&
          !p.name.contains(query) &&
          !categoryOf(p.category).name.contains(query)) {
        return false;
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: buildAppBar('قطع الغيار', actions: const [CartButton()]),
      bottomNavigationBar: app.cartEmpty ? null : const CartBar(),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              controller: _search,
              onChanged: (_) => setState(() {}),
              decoration: fieldDecoration(
                'دوّر على قطعة',
                Icons.search,
                hint: 'مثلًا: فحمات، دينامو',
              ).copyWith(fillColor: Colors.white),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: SizedBox(
              width: double.infinity,
              child: SegmentedButton<ConditionFilter>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: ConditionFilter.all, label: Text('الكل')),
                  ButtonSegment(
                    value: ConditionFilter.newOnly,
                    label: Text('جديد'),
                  ),
                  ButtonSegment(
                    value: ConditionFilter.usedOnly,
                    label: Text('مستعمل'),
                  ),
                ],
                selected: {_condition},
                onSelectionChanged: (s) =>
                    setState(() => _condition = s.first),
              ),
            ),
          ),
          SizedBox(
            height: 46,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                _chip('كل الأقسام', _category == null, () {
                  setState(() => _category = null);
                }),
                for (final c in kCategories)
                  _chip(c.name, _category == c.id, () {
                    setState(() => _category = c.id);
                  }),
              ],
            ),
          ),
          if (car != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SwitchListTile(
                dense: true,
                value: _onlyMyCar,
                activeThumbColor: AppColors.red,
                onChanged: (v) => setState(() => _onlyMyCar = v),
                title: Text(
                  'بس اللي بتركب على ${car.label}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            )
          else
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 4),
              child: InkWell(
                onTap: () => showCarSheet(context),
                child: const Row(
                  children: [
                    Icon(Icons.info_outline, size: 18, color: AppColors.muted),
                    SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        'ضيف سيارتك عشان نفرجيك اللي بتركب عليها بس',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          Expanded(
            child: parts.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(32),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Text(
                            'ما لقينا هالقطعة بالتطبيق، بس ممكن تكون عنا بالمحل.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.muted),
                          ),
                          const SizedBox(height: 12),
                          FilledButton(
                            style: redButtonStyle(),
                            onPressed: () => AppScope.read(context).setTab(2),
                            child: const Text('اطلبها منّا'),
                          ),
                        ],
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: parts.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, i) =>
                        PartTile(part: parts[i], carModel: car?.model),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        selectedColor: AppColors.blue,
        labelStyle: TextStyle(
          fontFamily: 'Tajawal',
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColors.text,
        ),
        showCheckmark: false,
        backgroundColor: Colors.white,
        onSelected: (_) => onTap(),
      ),
    );
  }
}

class PartTile extends StatelessWidget {
  const PartTile({super.key, required this.part, required this.carModel});

  final Part part;
  final String? carModel;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => openPart(context, part),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: AppColors.line),
        ),
        child: Row(
          children: [
            PartIconTile(part: part, size: 60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          part.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TypeBadge(part.type),
                    ],
                  ),
                  const SizedBox(height: 4),
                  if (carModel != null)
                    FitBadge(fits: part.fitsModel(carModel))
                  else
                    Text(
                      part.fitsText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.muted,
                        fontSize: 12,
                      ),
                    ),
                  const SizedBox(height: 6),
                  Text(
                    money(part.price),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.blue,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            AddToCartButton(part: part),
          ],
        ),
      ),
    );
  }
}

class CartBar extends StatelessWidget {
  const CartBar({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
        child: Material(
          color: AppColors.blue,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => openCart(context),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${app.cartCount}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'شوف السلة',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  Text(
                    money(app.subtotal),
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// صفحة القطعة
// =====================================================================

class PartScreen extends StatefulWidget {
  const PartScreen({super.key, required this.part});

  final Part part;

  @override
  State<PartScreen> createState() => _PartScreenState();
}

class _PartScreenState extends State<PartScreen> {
  int _qty = 1;

  @override
  Widget build(BuildContext context) {
    final part = widget.part;
    final car = AppScope.of(context).car;
    final cat = categoryOf(part.category);
    return Scaffold(
      appBar: buildAppBar(cat.name, actions: const [CartButton()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: cat.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(26),
            ),
            child: Center(child: Icon(cat.icon, size: 96, color: cat.color)),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              TypeBadge(part.type),
              const SizedBox(width: 8),
              const Icon(Icons.inventory_2_outlined,
                  size: 16, color: AppColors.green),
              const SizedBox(width: 4),
              const Text(
                'متوفرة',
                style: TextStyle(
                  color: AppColors.green,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            part.name,
            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            money(part.price),
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.blue,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            part.description,
            style: const TextStyle(
              color: AppColors.muted,
              height: 1.6,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 16),
          WhiteCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.shield_outlined,
                        color: AppColors.red, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      part.warranty,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const Divider(height: 24),
                const Text(
                  'بتركب على',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                if (part.fits.isEmpty)
                  const Text(
                    'كل موديلات بيجو وستروين',
                    style: TextStyle(color: AppColors.muted),
                  )
                else
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final m in part.fits)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: m == car?.model
                                ? AppColors.redSoft
                                : AppColors.bg,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            m,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                        ),
                    ],
                  ),
                if (car != null) ...[
                  const SizedBox(height: 12),
                  FitBadge(fits: part.fitsModel(car.model)),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'الكمية',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              const Spacer(),
              QtyStepper(qty: _qty, onChanged: (v) => setState(() => _qty = v)),
            ],
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            style: primaryButtonStyle(),
            onPressed: () {
              AppScope.read(context).add(part, _qty);
              showSnack(context, 'انضافت ${part.name} للسلة', withCart: true);
              Navigator.of(context).pop();
            },
            child: Text('ضيف للسلة • ${money(part.price * _qty)}'),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// السلة
// =====================================================================

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final car = app.car;
    final remainingForFree = kFreeDeliveryFrom - app.subtotal;
    return Scaffold(
      appBar: buildAppBar('السلة'),
      body: app.cartEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.shopping_bag_outlined,
                        size: 72, color: AppColors.muted),
                    const SizedBox(height: 12),
                    const Text(
                      'السلة فاضية',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      style: redButtonStyle(),
                      onPressed: () {
                        AppScope.read(context).setTab(1);
                        Navigator.of(context).pop();
                      },
                      child: const Text('تصفّح القطع'),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                for (final line in app.lines) ...[
                  _CartLineTile(line: line, carModel: car?.model),
                  const SizedBox(height: 10),
                ],
                const SizedBox(height: 6),
                if (remainingForFree > 0)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.blue.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.local_shipping_outlined,
                            color: AppColors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'ضيف بـ ${money(remainingForFree)} كمان والتوصيل ببلاش',
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.check_circle, color: AppColors.green),
                        SizedBox(width: 8),
                        Text(
                          'التوصيل ببلاش لطلبك',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: AppColors.green,
                          ),
                        ),
                      ],
                    ),
                  ),
                const SizedBox(height: 14),
                WhiteCard(
                  child: Column(
                    children: [
                      SummaryRow('عدد القطع', '${app.cartCount}'),
                      SummaryRow('المجموع', money(app.subtotal), bold: true),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: app.cartEmpty
          ? null
          : SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: FilledButton(
                  style: primaryButtonStyle(),
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const CheckoutScreen(),
                    ),
                  ),
                  child: const Text('كمّل الطلب'),
                ),
              ),
            ),
    );
  }
}

class _CartLineTile extends StatelessWidget {
  const _CartLineTile({required this.line, required this.carModel});

  final CartLine line;
  final String? carModel;

  @override
  Widget build(BuildContext context) {
    final app = AppScope.read(context);
    return WhiteCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          PartIconTile(part: line.part, size: 54),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.part.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  money(line.total),
                  style: const TextStyle(
                    color: AppColors.blue,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                if (carModel != null && !line.part.fitsModel(carModel)) ...[
                  const SizedBox(height: 4),
                  const FitBadge(fits: false),
                ],
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              QtyStepper(
                qty: line.qty,
                min: 0,
                compact: true,
                onChanged: (v) => app.setQty(line, v),
              ),
              TextButton(
                onPressed: () => app.setQty(line, 0),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.red,
                  visualDensity: VisualDensity.compact,
                ),
                child: const Text('شيل'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// معلومات الطلب
// =====================================================================

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _area = TextEditingController();
  final _notes = TextEditingController();
  bool _delivery = true;
  String? _governorate = 'عمّان';
  bool _sending = false;

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _area.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    if (_delivery && _governorate == null) {
      showSnack(context, 'اختار المحافظة');
      return;
    }
    final app = AppScope.read(context);
    final subtotal = app.subtotal;
    final order = Order(
      number: makeNumber('TM'),
      name: _name.text.trim(),
      phone: normalizePhone(_phone.text)!,
      delivery: _delivery,
      governorate: _delivery ? _governorate : null,
      area: _area.text.trim(),
      notes: _notes.text.trim(),
      lines: app.lines
          .map((l) => CartLine(l.part, l.qty))
          .toList(growable: false),
      subtotal: subtotal,
      deliveryFee: deliveryFeeFor(
        delivery: _delivery,
        governorate: _governorate,
        subtotal: subtotal,
      ),
    );
    setState(() => _sending = true);
    final message = order.toMessage();
    var sentToWhatsApp = false;
    if (kWhatsAppNumber.isNotEmpty) {
      sentToWhatsApp = await openExternal(
        'https://wa.me/$kWhatsAppNumber?text=${Uri.encodeComponent(message)}',
      );
    }
    if (!mounted) return;
    app.clearCart();
    setState(() => _sending = false);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(
        builder: (_) => SuccessScreen(
          title: 'وصلنا طلبك',
          subtitle: sentToWhatsApp
              ? 'فتحنالك واتساب والرسالة جاهزة، بس ابعتها.'
              : 'رح نتصل فيك خلال ساعة لنأكد الطلب.',
          number: order.number,
          rows: [
            ('عدد القطع', '${order.lines.fold<int>(0, (s, l) => s + l.qty)}'),
            ('الاستلام', _delivery ? 'توصيل إلى ${order.governorate}' : 'من المحل'),
            ('التوصيل', order.deliveryText),
            ('الإجمالي', money(order.total)),
            ('الدفع', 'كاش عند الاستلام'),
          ],
          message: message,
        ),
      ),
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final subtotal = app.subtotal;
    final fee = deliveryFeeFor(
      delivery: _delivery,
      governorate: _governorate,
      subtotal: subtotal,
    );
    return Scaffold(
      appBar: buildAppBar('معلومات الطلب'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            WhiteCard(
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: fieldDecoration('الاسم', Icons.person_outline),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'اكتب اسمك'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    textInputAction: TextInputAction.next,
                    decoration: fieldDecoration(
                      'رقم الموبايل',
                      Icons.phone_outlined,
                      hint: '07XXXXXXXX',
                    ),
                    validator: (v) => normalizePhone(v ?? '') == null
                        ? 'اكتب رقم موبايل أردني صحيح'
                        : null,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            WhiteCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'كيف بدك تستلم؟',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(
                          value: true,
                          label: Text('توصيل'),
                          icon: Icon(Icons.local_shipping_outlined),
                        ),
                        ButtonSegment(
                          value: false,
                          label: Text('من المحل'),
                          icon: Icon(Icons.storefront_outlined),
                        ),
                      ],
                      selected: {_delivery},
                      onSelectionChanged: (s) =>
                          setState(() => _delivery = s.first),
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (_delivery) ...[
                    const Text(
                      'المحافظة',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final g in kGovernorates)
                          ChoiceChip(
                            label: Text(g),
                            selected: _governorate == g,
                            selectedColor: AppColors.redSoft,
                            onSelected: (_) =>
                                setState(() => _governorate = g),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _area,
                      decoration: fieldDecoration(
                        'المنطقة والشارع',
                        Icons.location_on_outlined,
                      ),
                      validator: (v) => _delivery &&
                              (v == null || v.trim().length < 3)
                          ? 'اكتب العنوان'
                          : null,
                    ),
                  ] else
                    const Row(
                      children: [
                        Icon(Icons.storefront_outlined, color: AppColors.muted),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            '$kShopLocation\n$kWorkingHours',
                            style: TextStyle(color: AppColors.muted, height: 1.5),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: fieldDecoration(
                      'ملاحظات (اختياري)',
                      Icons.notes_outlined,
                      hint: 'مثلًا رقم الشاصي إذا بدك نتأكد من القطعة',
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            WhiteCard(
              child: Column(
                children: [
                  SummaryRow('المجموع', money(subtotal)),
                  SummaryRow(
                    'التوصيل',
                    !_delivery
                        ? 'بدون'
                        : fee == 0
                            ? 'ببلاش'
                            : money(fee),
                  ),
                  const Divider(),
                  SummaryRow('الإجمالي', money(subtotal + fee), bold: true),
                  const SizedBox(height: 4),
                  const Row(
                    children: [
                      Icon(Icons.payments_outlined,
                          size: 18, color: AppColors.muted),
                      SizedBox(width: 6),
                      Text(
                        'الدفع كاش عند الاستلام',
                        style: TextStyle(color: AppColors.muted),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton(
            style: primaryButtonStyle(),
            onPressed: _sending || app.cartEmpty ? null : _send,
            child: Text(
              kWhatsAppNumber.isNotEmpty ? 'ابعت الطلب ع واتساب' : 'أكّد الطلب',
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================================
// اطلب قطعة (للقطع اللي مش موجودة بالتطبيق)
// =====================================================================

class RequestTab extends StatefulWidget {
  const RequestTab({super.key});

  @override
  State<RequestTab> createState() => _RequestTabState();
}

class _RequestTabState extends State<RequestTab> {
  final _formKey = GlobalKey<FormState>();
  final _part = TextEditingController();
  final _chassis = TextEditingController();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _notes = TextEditingController();
  String _condition = 'ما بتفرق';
  bool _sending = false;

  static const _conditions = ['جديد', 'مستعمل', 'ما بتفرق'];

  @override
  void dispose() {
    _part.dispose();
    _chassis.dispose();
    _name.dispose();
    _phone.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final app = AppScope.read(context);
    final car = app.car;
    if (car == null) {
      showSnack(context, 'اختار سيارتك أول');
      await showCarSheet(context);
      return;
    }
    if (!_formKey.currentState!.validate()) return;

    final request = PartRequest(
      number: makeNumber('RQ'),
      car: car.fullLabel,
      part: _part.text.trim(),
      condition: _condition,
      chassis: _chassis.text.trim().toUpperCase(),
      name: _name.text.trim(),
      phone: normalizePhone(_phone.text)!,
      notes: _notes.text.trim(),
    );
    setState(() => _sending = true);
    final message = request.toMessage();
    final sentToWhatsApp = await openWhatsApp(message);
    if (!mounted) return;
    app.addRequest(request);
    setState(() {
      _sending = false;
      _part.clear();
      _chassis.clear();
      _notes.clear();
      _condition = 'ما بتفرق';
    });
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SuccessScreen(
          title: 'وصلنا طلبك',
          subtitle: sentToWhatsApp
              ? 'فتحنالك واتساب والرسالة جاهزة، بس ابعتها.'
              : 'بندوّر على القطعة وبنرجعلك بالسعر.',
          number: request.number,
          rows: [
            ('السيارة', request.car),
            ('القطعة', request.part),
            ('الحالة', request.condition),
          ],
          message: message,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final car = AppScope.of(context).car;
    return Scaffold(
      appBar: buildAppBar('اطلب قطعة'),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.blue.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.manage_search, color: AppColors.blue),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'مش لاقي القطعة بالتطبيق؟ اكتبلنا شو بدك، وإحنا بندوّرلك عليها جديد أو مستعمل وبنرجعلك بالسعر.',
                      style: TextStyle(height: 1.5, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const _StepTitle(number: 1, title: 'سيارتك'),
            WhiteCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  InkWell(
                    onTap: () => showCarSheet(context),
                    child: Row(
                      children: [
                        const Icon(Icons.directions_car, color: AppColors.blue),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            car == null ? 'اختار سيارتك' : car.fullLabel,
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color:
                                  car == null ? AppColors.red : AppColors.text,
                            ),
                          ),
                        ),
                        Text(
                          car == null ? 'اختار' : 'غيّر',
                          style: const TextStyle(
                            color: AppColors.blue,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _chassis,
                    textCapitalization: TextCapitalization.characters,
                    decoration: fieldDecoration(
                      'رقم الشاصي (اختياري)',
                      Icons.pin_outlined,
                      hint: 'بيساعدنا نجيب القطعة الصح',
                    ),
                  ),
                ],
              ),
            ),
            const _StepTitle(number: 2, title: 'شو القطعة؟'),
            WhiteCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _part,
                    decoration: fieldDecoration(
                      'اسم القطعة',
                      Icons.build_outlined,
                      hint: 'مثلًا: كمبروسر مكيف',
                    ),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'اكتب اسم القطعة'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'بدك ياها',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<String>(
                      showSelectedIcon: false,
                      segments: [
                        for (final c in _conditions)
                          ButtonSegment(value: c, label: Text(c)),
                      ],
                      selected: {_condition},
                      onSelectionChanged: (s) =>
                          setState(() => _condition = s.first),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notes,
                    maxLines: 2,
                    decoration: fieldDecoration(
                      'تفاصيل (اختياري)',
                      Icons.notes_outlined,
                      hint: 'مثلًا الجهة اليمين، أو لون المراية',
                    ),
                  ),
                ],
              ),
            ),
            const _StepTitle(number: 3, title: 'معلوماتك'),
            WhiteCard(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  TextFormField(
                    controller: _name,
                    textInputAction: TextInputAction.next,
                    decoration: fieldDecoration('الاسم', Icons.person_outline),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'اكتب اسمك'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: fieldDecoration(
                      'رقم الموبايل',
                      Icons.phone_outlined,
                      hint: '07XXXXXXXX',
                    ),
                    validator: (v) => normalizePhone(v ?? '') == null
                        ? 'اكتب رقم موبايل أردني صحيح'
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            style: primaryButtonStyle(),
            onPressed: _sending ? null : _send,
            icon: const Icon(Icons.send),
            label: Text(
              kWhatsAppNumber.isNotEmpty ? 'ابعت الطلب ع واتساب' : 'ابعت الطلب',
            ),
          ),
        ),
      ),
    );
  }
}

class _StepTitle extends StatelessWidget {
  const _StepTitle({required this.number, required this.title});

  final int number;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              color: AppColors.red,
              shape: BoxShape.circle,
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// سيارتي
// =====================================================================

class CarTab extends StatelessWidget {
  const CarTab({super.key});

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    final car = app.car;
    return Scaffold(
      appBar: buildAppBar('سيارتي'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          if (car == null)
            WhiteCard(
              child: Column(
                children: [
                  const Icon(Icons.directions_car,
                      size: 64, color: AppColors.muted),
                  const SizedBox(height: 8),
                  const Text(
                    'لسا ما ضفت سيارتك',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'ضيفها وبنذكّرك بمواعيد تغيير القطع حسب العدّاد.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.muted),
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    style: redButtonStyle(),
                    onPressed: () => showCarSheet(context),
                    child: const Text('ضيف سيارتك'),
                  ),
                ],
              ),
            )
          else ...[
            _CarCard(car: car),
            const SizedBox(height: 18),
            const Text(
              'تذكير الصيانة',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 4),
            const Text(
              'مواعيد تقريبية حسب العدّاد. ارجع لدفتر صيانة سيارتك للتفاصيل.',
              style: TextStyle(color: AppColors.muted, fontSize: 12),
            ),
            const SizedBox(height: 10),
            for (final item in kSchedule) ...[
              _ScheduleTile(item: item, km: car.km),
              const SizedBox(height: 8),
            ],
          ],
          const SizedBox(height: 14),
          const Text(
            'طلباتي',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          if (app.requests.isEmpty)
            const WhiteCard(
              child: Text(
                'ما طلبت قطع لهسا. اطلب من تبويب «اطلب قطعة».',
                style: TextStyle(color: AppColors.muted),
              ),
            )
          else
            for (final r in app.requests) ...[
              _RequestTile(request: r),
              const SizedBox(height: 8),
            ],
          const SizedBox(height: 18),
          const ContactCard(),
          const SizedBox(height: 14),
          const Text(
            kDisclaimer,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted, fontSize: 12, height: 1.5),
          ),
        ],
      ),
    );
  }
}

class _CarCard extends StatelessWidget {
  const _CarCard({required this.car});

  final CarProfile car;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.blueLight, AppColors.blueDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: AppColors.red,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.directions_car,
                color: Colors.white, size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  car.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  'موديل ${car.year} • ${formatKm(car.km)}',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'عدّل',
            onPressed: () => showCarSheet(context),
            icon: const Icon(Icons.edit_outlined, color: Colors.white),
          ),
        ],
      ),
    );
  }
}

class _ScheduleTile extends StatelessWidget {
  const _ScheduleTile({required this.item, required this.km});

  final ScheduleItem item;
  final int km;

  @override
  Widget build(BuildContext context) {
    final remaining = item.remaining(km);
    final soon = remaining <= 1500;
    final color = soon ? AppColors.red : AppColors.blue;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => AppScope.read(context).openCategory(item.categoryId),
      child: Ink(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: soon ? AppColors.red : AppColors.line),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(item.icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          item.name,
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                      ),
                      Text(
                        soon ? 'قرّب موعدها' : 'بعد ${formatKm(remaining)}',
                        style: TextStyle(
                          color: soon ? AppColors.red : AppColors.muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: item.progress(km),
                      minHeight: 7,
                      color: color,
                      backgroundColor: AppColors.bg,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'كل ${formatKm(item.everyKm)} • الجاي ع ${formatKm(item.nextDue(km))}',
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RequestTile extends StatelessWidget {
  const _RequestTile({required this.request});

  final PartRequest request;

  @override
  Widget build(BuildContext context) {
    return WhiteCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.orange.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.hourglass_top, color: AppColors.orange),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  request.part,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text(
                  '${request.condition} • ${request.car}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 13),
                ),
                Text(
                  'رقم الطلب ${request.number} • عم ندوّر عليها',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// تم بنجاح (للطلب وللحجز)
// =====================================================================

class SuccessScreen extends StatelessWidget {
  const SuccessScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.number,
    required this.rows,
    required this.message,
  });

  final String title;
  final String subtitle;
  final String number;
  final List<(String, String)> rows;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 24),
          children: [
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.green.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.check_circle,
                    color: AppColors.green, size: 64),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.muted, fontSize: 15),
            ),
            const SizedBox(height: 18),
            Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.red.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  'الرقم: $number',
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    color: AppColors.blue,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            WhiteCard(
              child: Column(
                children: [
                  for (final (label, value) in rows) SummaryRow(label, value),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              style: outlineButtonStyle(),
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: message));
                if (context.mounted) showSnack(context, 'انسخت التفاصيل');
              },
              icon: const Icon(Icons.copy),
              label: const Text('انسخ التفاصيل'),
            ),
            const SizedBox(height: 10),
            FilledButton(
              style: primaryButtonStyle(),
              onPressed: () {
                AppScope.read(context).setTab(0);
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
              child: const Text('رجوع للرئيسية'),
            ),
          ],
        ),
      ),
    );
  }
}
