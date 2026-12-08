// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دليل الحج والعمرة';

  @override
  String placeholderNotice(String screenId) {
    return 'شاشة مؤقتة ($screenId). سيأتي التصميم النهائي في مرحلة لاحقة.';
  }

  @override
  String get settingsTitle => 'الإعدادات';

  @override
  String get settingsLanguage => 'اللغة';

  @override
  String get settingsTheme => 'المظهر';

  @override
  String get themeSystem => 'حسب الهاتف';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeDark => 'داكن';

  @override
  String aboutContentVersion(String version) {
    return 'إصدار المحتوى: $version';
  }

  @override
  String get pageNotFound => 'الصفحة غير موجودة.';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navSearch => 'بحث';

  @override
  String get navBookmarks => 'المحفوظات';

  @override
  String get navSettings => 'الإعدادات';

  @override
  String get back => 'رجوع';

  @override
  String progressLabel(int done, int total, int percent) {
    return 'التقدم: $done / $total ($percent٪)';
  }

  @override
  String stepNumber(int number) {
    return 'الخطوة $number';
  }

  @override
  String get stepDone => 'مكتملة';

  @override
  String get stepNotDone => 'غير مكتملة';

  @override
  String get howToDoIt => 'طريقة الأداء';

  @override
  String get evidenceTitle => 'الدليل';

  @override
  String get correctWay => 'الطريقة الصحيحة';

  @override
  String get wrongWay => 'الطريقة الخاطئة';

  @override
  String get draftNotReviewed => 'مسودة — لم تُراجع';

  @override
  String get audioPlay => 'تشغيل';

  @override
  String get audioPause => 'إيقاف مؤقت';

  @override
  String get audioPrevious => 'السابق';

  @override
  String get audioNext => 'التالي';

  @override
  String audioSpeed(String speed) {
    return 'السرعة $speed';
  }

  @override
  String get counterIncrease => 'أضف شوطًا';

  @override
  String get counterDecrease => 'أنقص شوطًا';

  @override
  String get counterReset => 'إعادة البدء';

  @override
  String counterValue(int count, int total) {
    return '$count من $total';
  }

  @override
  String get searchHint => 'ابحث…';

  @override
  String get clearSearch => 'مسح';

  @override
  String get dialogCancel => 'إلغاء';

  @override
  String get dialogConfirm => 'نعم';

  @override
  String get errorTitle => 'حدث خطأ';

  @override
  String get retry => 'حاول مرة أخرى';

  @override
  String get emptyTitle => 'لا يوجد شيء بعد';

  @override
  String pageIndicator(int current, int total) {
    return 'الصفحة $current من $total';
  }

  @override
  String get designSystemTitle => 'نظام التصميم (للمطورين)';
}
