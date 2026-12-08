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

  @override
  String get screenHome => 'الرئيسية';

  @override
  String get screenGuides => 'الأدلة';

  @override
  String get screenUmrah => 'العمرة';

  @override
  String get screenHajj => 'الحج';

  @override
  String get screenHajjTypes => 'أنواع الحج';

  @override
  String hajjTypeTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'حج التمتع',
      'qiran': 'حج القِران',
      'ifrad': 'حج الإفراد',
      'other': 'الحج',
    });
    return '$_temp0';
  }

  @override
  String get screenDuas => 'الأدعية';

  @override
  String get screenTools => 'الأدوات';

  @override
  String get screenTawafCounter => 'عدّاد الطواف';

  @override
  String get screenSaiCounter => 'عدّاد السعي';

  @override
  String get screenChecklist => 'قائمة التجهيز';

  @override
  String get screenProgress => 'تقدّمي';

  @override
  String get screenSearch => 'البحث';

  @override
  String get screenBookmarks => 'المحفوظات';

  @override
  String get screenLanguage => 'اختر اللغة';

  @override
  String get screenAbout => 'حول التطبيق';

  @override
  String screenStep(String id) {
    return 'خطوة: $id';
  }

  @override
  String screenDua(String id) {
    return 'دعاء: $id';
  }

  @override
  String screenReference(String id) {
    return 'مرجع: $id';
  }

  @override
  String screenTopic(String id) {
    return 'موضوع: $id';
  }

  @override
  String screenGuidedSession(String id) {
    return 'جلسة إرشاد: $id';
  }

  @override
  String get linkOnboardingLanguage => 'البداية: اللغة';

  @override
  String get sampleStep => 'خطوة (مثال)';

  @override
  String get sampleDua => 'دعاء (مثال)';

  @override
  String get sampleReference => 'مرجع (مثال)';

  @override
  String get sampleTopic => 'موضوع (مثال)';

  @override
  String get sampleGuidedSession => 'جلسة إرشاد (مثال)';

  @override
  String aboutContentChannel(String channel) {
    return 'قناة المحتوى: $channel';
  }

  @override
  String get languageSomali => 'الصومالية';

  @override
  String get languageEnglish => 'الإنجليزية';

  @override
  String get languageArabic => 'العربية';

  @override
  String get languageSelectorHint => 'اختر لغتك. يتغيّر التطبيق فورًا.';

  @override
  String percentValue(int percent) {
    return '$percent٪';
  }

  @override
  String progressRingSemantics(String label, int percent, int done, int total) {
    return '$label: $percent٪، $done من $total';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطوة',
      many: '$count خطوة',
      few: '$count خطوات',
      two: 'خطوتان',
      one: 'خطوة واحدة',
      zero: 'لا توجد خطوات',
    );
    return '$_temp0';
  }

  @override
  String roundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count شوط',
      many: 'بقي $count شوطًا',
      few: 'بقيت $count أشواط',
      two: 'بقي شوطان',
      one: 'بقي شوط واحد',
      zero: 'لم يبقَ أي شوط',
    );
    return '$_temp0';
  }

  @override
  String get homeProgressHint => 'اطّلع على الخطوات التي أكملتها';
}
