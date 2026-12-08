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
  String get tabHome => 'الرئيسية';

  @override
  String get tabGuides => 'الأدلة';

  @override
  String get tabDuas => 'الأدعية';

  @override
  String get tabTools => 'الأدوات';

  @override
  String get tabMore => 'المزيد';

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
}
