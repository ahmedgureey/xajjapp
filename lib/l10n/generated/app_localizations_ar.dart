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
  String get screenDuas => 'الأدعية والأذكار';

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

  @override
  String get comingSoon => 'قريبًا';

  @override
  String get pendingFeatureTitle => 'هذا القسم غير جاهز بعد';

  @override
  String get pendingFeatureBody =>
      'سيُضاف في تحديث لاحق. ما تراه هنا الآن هو تصميم فقط.';

  @override
  String get contentPendingTitle => 'المحتوى بانتظار المراجعة';

  @override
  String get contentPendingBody =>
      'ستُضاف التعليمات والأدلة بعد أن يراجعها العلماء. لا تُعرض هنا أي تعليمات شرعية.';

  @override
  String get placeholderSampleLabel => 'مثال — ليس محتوى معتمدًا';

  @override
  String get onboardingContinue => 'متابعة';

  @override
  String get homeCardHajj => 'الحج';

  @override
  String get homeCardUmrah => 'العمرة';

  @override
  String get homeCardHajjHint => 'الأنواع والخطوات';

  @override
  String get homeCardUmrahHint => 'خطوات العمرة';

  @override
  String get homeContinueTitle => 'تابع التعلّم';

  @override
  String ritualName(String ritual) {
    String _temp0 = intl.Intl.selectLogic(ritual, {
      'umrah': 'العمرة',
      'hajj': 'الحج',
      'hajj_tamattu': 'حج التمتع',
      'hajj_qiran': 'حج القِران',
      'hajj_ifrad': 'حج الإفراد',
      'other': 'الدليل',
    });
    return '$_temp0';
  }

  @override
  String stepsDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'اكتملت $count خطوة',
      many: 'اكتملت $count خطوة',
      few: 'اكتملت $count خطوات',
      two: 'اكتملت خطوتان',
      one: 'اكتملت خطوة واحدة',
      zero: 'لم تكتمل أي خطوة',
    );
    return '$_temp0';
  }

  @override
  String get homeModesTitle => 'اختر الوضع';

  @override
  String get modeLearning => 'وضع التعلّم';

  @override
  String get modeLearningHint => 'اقرأ الخطوات وأدلتها لتتعلّم';

  @override
  String get modeGuided => 'وضع الأداء';

  @override
  String get modeGuidedHint => 'إرشاد خطوة بخطوة أثناء أداء المناسك';

  @override
  String get homeQuickTitle => 'وصول سريع';

  @override
  String get hajjGuideTitle => 'دليل الحج';

  @override
  String get umrahGuideTitle => 'دليل العمرة';

  @override
  String hajjTypeArabic(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'التمتّع',
      'qiran': 'القِران',
      'ifrad': 'الإفراد',
      'other': 'الحج',
    });
    return '$_temp0';
  }

  @override
  String get sectionOverview => 'نظرة عامة';

  @override
  String get sectionSteps => 'الخطوات';

  @override
  String get sectionMore => 'مزيد من الإرشاد';

  @override
  String get guidanceMenWomen => 'إرشادات للرجال والنساء';

  @override
  String get commonMistakes => 'الأخطاء الشائعة';

  @override
  String get specialCircumstances => 'الحالات الخاصة';

  @override
  String evidenceFor(String ritual) {
    String _temp0 = intl.Intl.selectLogic(ritual, {
      'umrah': 'أدلة العمرة',
      'hajj': 'أدلة الحج',
      'other': 'الأدلة',
    });
    return '$_temp0';
  }

  @override
  String get audienceMen => 'الرجال';

  @override
  String get audienceWomen => 'النساء';

  @override
  String stepTitle(String step) {
    String _temp0 = intl.Intl.selectLogic(step, {
      'umrah_prep': 'الاستعداد للعمرة',
      'umrah_miqat': 'الميقات',
      'umrah_ihram': 'الإحرام',
      'umrah_talbiyah': 'التلبية',
      'umrah_arrival': 'الوصول إلى المسجد الحرام',
      'umrah_tawaf': 'الطواف',
      'umrah_sai': 'السعي',
      'umrah_hair': 'الحلق أو التقصير',
      'other': 'خطوة',
    });
    return '$_temp0';
  }

  @override
  String stepOfTotal(int number, int total) {
    return 'الخطوة $number من $total';
  }

  @override
  String get previousStep => 'الخطوة السابقة';

  @override
  String get nextStep => 'الخطوة التالية';

  @override
  String get illustrationPending => 'الرسم التوضيحي بانتظار المراجعة';

  @override
  String illustrationPlaceholderLabel(String title) {
    return 'مكان الرسم التوضيحي: $title';
  }

  @override
  String get evidencePendingBody =>
      'سيُضاف الدليل (آية أو حديث) بعد التحقق من مصدره ونصّه.';

  @override
  String get guidedModeIntro =>
      'اتبع حجك أو عمرتك خطوة بخطوة دون إنترنت، وأنت من يحدد كل خطوة عند إتمامها.';

  @override
  String get guidedChooseRitual => 'ماذا تؤدي؟';

  @override
  String get duaCategoriesSection => 'الأقسام';

  @override
  String duaCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'travel': 'السفر',
      'miqat_ihram': 'الميقات والإحرام',
      'talbiyah': 'التلبية',
      'mosque': 'دخول المسجد',
      'tawaf': 'الطواف',
      'safa_marwah': 'الصفا والمروة',
      'arafah': 'عرفة',
      'muzdalifah': 'مزدلفة',
      'mina_jamarat': 'منى والجمرات',
      'general': 'أدعية عامة',
      'morning_evening': 'أذكار الصباح والمساء',
      'return_travel': 'الرجوع من السفر',
      'other': 'أدعية',
      'other': 'أدعية',
    });
    return '$_temp0';
  }

  @override
  String duaSampleTitle(int number) {
    return 'دعاء تجريبي $number';
  }

  @override
  String get arabicTextLabel => 'النص العربي';

  @override
  String get duaArabicPending => 'سيُضاف النص العربي بعد التحقق.';

  @override
  String get translationLabel => 'الترجمة';

  @override
  String get translationPending => 'الترجمة قيد الإعداد.';

  @override
  String get referenceLabel => 'المرجع';

  @override
  String get referencePending => 'المرجع بانتظار التحقق.';

  @override
  String get audioPendingNote => 'سيُضاف الصوت في تحديث لاحق.';

  @override
  String get bookmarkComingSoon => 'الحفظ متاح قريبًا';

  @override
  String searchFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'all': 'الكل',
      'hajj': 'الحج',
      'umrah': 'العمرة',
      'duas': 'الأدعية',
      'evidence': 'الأدلة',
      'rulings': 'الأحكام',
      'special': 'الحالات الخاصة',
      'other': 'الكل',
    });
    return '$_temp0';
  }

  @override
  String get searchStartTitle => 'عمّ تبحث؟';

  @override
  String get searchStartBody =>
      'ابحث في الخطوات والأدعية والأدلة والأحكام والحالات الخاصة. يمكنك الكتابة بالصومالية أو الإنجليزية أو العربية.';

  @override
  String get searchNoResultsTitle => 'لا توجد نتائج';

  @override
  String searchNoResultsBody(String query) {
    return 'لا توجد نتائج لـ “$query”. جرّب كلمة أو تهجئة أو تصفية أخرى.';
  }

  @override
  String searchResultsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count نتيجة',
      many: '$count نتيجة',
      few: '$count نتائج',
      two: 'نتيجتان',
      one: 'نتيجة واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get searchSuggestions => 'كلمات مقترحة';

  @override
  String bookmarkFilter(String filter) {
    String _temp0 = intl.Intl.selectLogic(filter, {
      'all': 'الكل',
      'hajj': 'الحج',
      'umrah': 'العمرة',
      'duas': 'الأدعية',
      'evidence': 'الأدلة',
      'rulings': 'الأحكام',
      'special': 'الحالات الخاصة',
      'other': 'الكل',
    });
    return '$_temp0';
  }

  @override
  String get bookmarksEmptyTitle => 'لم تحفظ شيئًا بعد';

  @override
  String get bookmarksEmptyBody =>
      'ستظهر هنا الخطوات والأدعية والأدلة والأحكام التي تحفظها. اضغط زر الحفظ في الصفحة لحفظها.';

  @override
  String get settingsTextSize => 'حجم الخط';

  @override
  String get settingsAudio => 'الصوت';

  @override
  String get settingsInfo => 'معلومات';

  @override
  String get screenPrivacy => 'الخصوصية';

  @override
  String get screenGuidedMode => 'وضع الأداء';

  @override
  String get privacyOfflineTitle => 'يعمل دون إنترنت بالكامل';

  @override
  String get privacyOfflineBody =>
      'كل المحتوى داخل التطبيق، ولا يحتاج التطبيق إلى الإنترنت.';

  @override
  String get privacyNoAccountTitle => 'لا حاجة إلى حساب';

  @override
  String get privacyNoAccountBody => 'لا يوجد إنشاء حساب ولا تسجيل دخول.';

  @override
  String get privacyNoTrackingTitle => 'لا تتبّع';

  @override
  String get privacyNoTrackingBody =>
      'لا يجمع التطبيق أي بيانات عنك ولا يرسلها، ولا يستخدم أدوات تحليل.';

  @override
  String get privacyLocalTitle => 'بياناتك محفوظة على هاتفك';

  @override
  String get privacyLocalBody =>
      'تُحفظ اللغة والمظهر والتقدّم على هذا الجهاز، ولا يرسلها التطبيق إلى أي مكان. إذا كان النسخ الاحتياطي للهاتف (Google أو iCloud) مفعّلًا، فقد يُدرجها الهاتف في تلك النسخة. وتُحذف من هذا الجهاز عند إزالة التطبيق.';

  @override
  String get sectionPending => 'سيُضاف هذا القسم بعد مراجعة العلماء.';

  @override
  String get evidenceTypeQuran => 'قرآن';

  @override
  String get evidenceTypeHadith => 'حديث';

  @override
  String get evidenceExcerpt => 'جزء من الآية';

  @override
  String get evidenceTranslationPending => 'ترجمة المعنى لم تُعتمد بعد.';

  @override
  String get translationFallback =>
      'لا توجد ترجمة معتمدة بهذه اللغة بعد. تُعرض الترجمة الصومالية.';

  @override
  String quranReference(String surah, String ayah) {
    return 'القرآن، سورة $surah، الآية $ayah';
  }

  @override
  String hadithReference(String collection, String number, String scheme) {
    return '$collection، رقم $number ($scheme)';
  }

  @override
  String hadithGrade(String grade) {
    String _temp0 = intl.Intl.selectLogic(grade, {
      'sahih': 'صحيح',
      'hasan': 'حسن',
      'daif': 'ضعيف',
      'mawdu': 'موضوع',
      'other': 'غير مُقيَّم',
    });
    return '$_temp0';
  }

  @override
  String gradingLine(String grade) {
    return 'الدرجة: $grade';
  }

  @override
  String gradingLineBy(String grade, String scholar) {
    return 'الدرجة: $grade — $scholar';
  }

  @override
  String get scholarlyDifferences => 'خلاف العلماء';

  @override
  String rulingPositionLine(String schools, String category) {
    return '$schools: $category';
  }

  @override
  String get explanationTitle => 'الشرح';

  @override
  String evidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دليل',
      many: '$count دليلًا',
      few: '$count أدلة',
      two: 'دليلان',
      one: 'دليل واحد',
      zero: 'لا أدلة',
    );
    return '$_temp0';
  }

  @override
  String get hajjCompareTitle => 'مقارنة أنواع الحج';

  @override
  String get hajjCompareHint => 'النية والإحرام والطواف والسعي والهدي';

  @override
  String comparisonRow(String row) {
    String _temp0 = intl.Intl.selectLogic(row, {
      'intention': 'النية',
      'ihram': 'الإحرام',
      'umrah': 'العمرة',
      'tawaf': 'الطواف',
      'sai': 'السعي',
      'hady': 'الهدي',
      'sequence': 'ترتيب المناسك',
      'other': 'أخرى',
    });
    return '$_temp0';
  }

  @override
  String hajjTypeShort(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'عمرة ثم حج',
      'qiran': 'حج وعمرة بإحرام واحد',
      'ifrad': 'حج فقط',
      'other': 'حج',
    });
    return '$_temp0';
  }

  @override
  String get chooseHajjType => 'اختر نوع حجك';

  @override
  String openGuideOf(String name) {
    return 'افتح الدليل: $name';
  }

  @override
  String get rulingPendingReview => 'الحكم بانتظار مراجعة العلماء.';

  @override
  String get sectionMeaning => 'المعنى';

  @override
  String get sectionIntention => 'النية';

  @override
  String get sectionTimeline => 'جدول الحج';

  @override
  String get stepWhatToDo => 'ما تفعله';

  @override
  String get sectionDuas => 'الأدعية والأذكار';

  @override
  String get duasPendingBody =>
      'ستُضاف أدعية هذه الخطوة بعد التحقق من نصها ومصدرها.';

  @override
  String get sectionClassification => 'الحكم';

  @override
  String get sectionWarnings => 'تنبيهات مهمة';

  @override
  String get sectionOrderNote => 'الترتيب والتوقيت';

  @override
  String get draftContentNotice =>
      'هذه التعليمات مسودة لم يراجعها العلماء بعد. تحقّق من أهل العلم قبل الاعتماد عليها.';

  @override
  String stepDayLocation(String day, String location) {
    return '$day · $location';
  }

  @override
  String get finishUmrah => 'إتمام العمرة';

  @override
  String get umrahCompleteTitle => 'تمّت عمرتك';

  @override
  String get umrahCompleteBody => 'أتممت خطوات العمرة في هذا الدليل.';

  @override
  String get umrahCompleteSteps => 'الخطوات التي أتممتها';

  @override
  String get umrahCompleteDoubt =>
      'إن شككت في خطوة أو تركتها أو وقع منك خطأ فاسأل عالمًا مؤهلًا. وتجد هنا إرشادات الأخطاء والحالات الخاصة.';

  @override
  String get backToGuides => 'العودة إلى الأدلة';

  @override
  String get illustrationEnlarge => 'اضغط لتكبير الرسم';

  @override
  String get illustrationCorrect => 'صحيح';

  @override
  String get illustrationIncorrect => 'خطأ';

  @override
  String get illustrationDraftNote =>
      'هذا الرسم مسودة لم يراجعها العلماء والمختصون بعد.';

  @override
  String get sectionIllustrations => 'رسوم تعليمية';

  @override
  String get guidanceMen => 'إرشادات الرجال';

  @override
  String get guidanceWomen => 'إرشادات النساء';

  @override
  String get ihramProhibitions => 'محظورات الإحرام';

  @override
  String get fidyaDamHady => 'الفدية والدم والهدي';

  @override
  String get guidanceIntro =>
      'هذه الإرشادات مسودة لم يراجعها العلماء بعد، وحيث اختلفت المذاهب عُرض كل رأي.';

  @override
  String get sectionPracticalGuidance => 'الإرشاد العملي';

  @override
  String get sectionRelatedSteps => 'الخطوات ذات الصلة';

  @override
  String get askScholarNote =>
      'هذا إرشاد عام، فاسأل في حالتك الخاصة عالمًا متخصصًا بالمناسك.';

  @override
  String get tagAskScholar => 'اسأل عالمًا';

  @override
  String get tagGeneralGuidance => 'إرشاد عام';

  @override
  String guidanceDetail(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'applies_to': 'على من ينطبق',
      'conditions': 'الشروط',
      'exceptions': 'الاستثناءات',
      'consequence': 'الأثر والجزاء',
      'deliberate': 'إن فُعل عمدًا',
      'forgetful': 'إن فُعل نسيانًا',
      'ignorance': 'إن فُعل جهلًا',
      'necessity': 'عند الضرورة',
      'differences': 'الخلاف الفقهي',
      'other': 'تفاصيل',
    });
    return '$_temp0';
  }

  @override
  String mistakeCategory(String category) {
    String _temp0 = intl.Intl.selectLogic(category, {
      'miqat': 'الميقات',
      'ihram': 'الإحرام',
      'talbiyah': 'التلبية',
      'tawaf': 'الطواف',
      'sai': 'السعي',
      'arafah': 'عرفة',
      'muzdalifah': 'مزدلفة',
      'mina': 'منى',
      'jamarat': 'الجمرات',
      'hair': 'الحلق والتقصير',
      'other': 'أخرى',
    });
    return '$_temp0';
  }

  @override
  String riteName(String rite) {
    String _temp0 = intl.Intl.selectLogic(rite, {
      'umrah': 'العمرة',
      'tamattu': 'التمتع',
      'qiran': 'القران',
      'ifrad': 'الإفراد',
      'other': 'الحج',
    });
    return '$_temp0';
  }

  @override
  String mistakeAppliesTo(String rites) {
    return 'ينطبق على: $rites';
  }

  @override
  String get mistakeWhy => 'التعليل';

  @override
  String get mistakesIntro =>
      'لا يُعدّ الرأي الفقهي المعتبر خطأً لمجرد مخالفة رأي آخر له.';

  @override
  String get topicUnavailable => 'هذا الموضوع غير متاح.';

  @override
  String topicEvidenceHeader(int count) {
    return 'الأدلة ($count)';
  }

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count دعاء',
      many: '$count دعاءً',
      few: '$count أدعية',
      two: 'دعاءان',
      one: 'دعاء واحد',
      zero: 'لا أدعية بعد',
    );
    return '$_temp0';
  }

  @override
  String duaKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'ritual': 'مرتبط بهذا النسك بدليله',
      'general': 'دعاء عام في كل وقت',
      'other': 'دعاء',
    });
    return '$_temp0';
  }

  @override
  String get duaGeneralNote =>
      'هذا دعاء عام صحيح، وليس جزءًا واجبًا من أي نسك.';

  @override
  String get duaContextLabel => 'متى يقال';

  @override
  String get duaCopy => 'نسخ النص العربي';

  @override
  String get duaCopied => 'تم نسخ النص العربي';

  @override
  String get bookmarkAdd => 'حفظ';

  @override
  String get bookmarkRemove => 'إزالة من المحفوظات';

  @override
  String get bookmarkSavedNote => 'تم الحفظ';

  @override
  String get bookmarkRemovedNote => 'أزيل من المحفوظات';

  @override
  String get duaRelatedSteps => 'خطوات الحج والعمرة المرتبطة';

  @override
  String get duaPrevious => 'الدعاء السابق';

  @override
  String get duaNext => 'الدعاء التالي';

  @override
  String get audioNotAvailable =>
      'لا يوجد تسجيل بعد. لا يضاف تسجيل إلا بعد مطابقة صوت قارئ مرخّص لهذا النص.';

  @override
  String get audioError => 'تعذّر تشغيل هذا التسجيل.';

  @override
  String get audioRestart => 'من البداية';

  @override
  String get audioRepeat => 'تكرار';

  @override
  String audioReciter(String name) {
    return 'القارئ: $name';
  }

  @override
  String get audioLoading => 'جارٍ تحميل التسجيل…';

  @override
  String get bookmarksFilterEmpty => 'لا محفوظات في هذا التصنيف بعد.';

  @override
  String get guidedActiveTitle => 'دليلك';

  @override
  String get guidedContinue => 'متابعة الدليل';

  @override
  String get guidedResume => 'استئناف الدليل';

  @override
  String get guidedPausedNote => 'متوقف مؤقتًا';

  @override
  String get guidedFinishedNote => 'منتهٍ';

  @override
  String guidedProgress(int done, int total) {
    return 'حُدِّدت $done من $total خطوات كمكتملة';
  }

  @override
  String guidedStepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count خطوة',
      many: '$count خطوة',
      few: '$count خطوات',
      two: 'خطوتان',
      one: 'خطوة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get guidedReset => 'إعادة ضبط الدليل';

  @override
  String get guidedResetTitle => 'إعادة ضبط هذا الدليل؟';

  @override
  String guidedResetBody(String ritual) {
    return 'ستُحذف الخطوات التي حدّدتها في $ritual، ولا يمكن التراجع عن ذلك.';
  }

  @override
  String get guidedResetConfirm => 'إعادة الضبط';

  @override
  String get guidedChangeTitle => 'تغيير النسك؟';

  @override
  String guidedChangeBody(String current, String next) {
    return 'سيُوقف دليل $current مؤقتًا ويُحفظ، ويمكنك العودة إليه في أي وقت. هل تبدأ $next؟';
  }

  @override
  String get guidedChangeConfirm => 'تبديل';

  @override
  String guidedReviewIntro(String ritual) {
    return 'هذه خطوات $ritual بالترتيب. يمكنك فتح أي خطوة والرجوع، وأنت من يحدد الخطوات. بعض الخطوات يجوز أداؤها بترتيب أو وقت آخر، وتبيّن الخطوة ذلك.';
  }

  @override
  String get guidedStart => 'ابدأ الدليل';

  @override
  String get guidedMarkComplete => 'تحديد كمكتملة';

  @override
  String get guidedCompleted => 'مكتملة';

  @override
  String get guidedUndoHint => 'اضغط مرة أخرى للتراجع';

  @override
  String get guidedSteps => 'كل الخطوات';

  @override
  String get guidedMenu => 'خيارات الدليل';

  @override
  String get guidedPause => 'إيقاف الدليل مؤقتًا';

  @override
  String get guidedExit => 'الخروج من الدليل';

  @override
  String get guidedDetails => 'الشرح الكامل';

  @override
  String get guidedEvidence => 'الدليل والحكم';

  @override
  String get guidedOpenLearning => 'اقرأ في وضع التعلّم';

  @override
  String get guidedFinish => 'إنهاء الدليل';

  @override
  String get guidedCompleteTitle => 'نهاية الدليل';

  @override
  String guidedCompleteBody(String ritual) {
    return 'وصلت إلى نهاية دليل $ritual. التطبيق يسجّل فقط الخطوات التي حدّدتها، ولا يمكنه الحكم بصحة حجك أو عمرتك أو قبولهما. إن شككت في خطوة فاسأل عالمًا مؤهلًا.';
  }

  @override
  String get guidedNotMarked => 'خطوات لم تُحدَّد كمكتملة';

  @override
  String get guidedAllMarked => 'حُدِّدت جميع الخطوات كمكتملة.';

  @override
  String get guidedBackHome => 'العودة إلى الرئيسية';

  @override
  String get guidedMarkingNote =>
      'تحديد الخطوات يساعدك على المتابعة، ولا يؤكد صحة مناسكك.';

  @override
  String get guidedInGuide => 'المتابعة في وضع الأداء';

  @override
  String get guidedNoContent => 'هذا الدليل غير متاح في هذا الإصدار بعد.';

  @override
  String get learningContinue => 'متابعة القراءة';

  @override
  String get learningNoCompletion =>
      'قراءة الخطوة لا تجعلها مكتملة. استخدم وضع الأداء أثناء أداء المناسك.';

  @override
  String get guidedPrevShort => 'السابق';

  @override
  String get guidedNextShort => 'التالي';

  @override
  String guidedTypeSummary(String summary, int count) {
    return '$summary · $count خطوة';
  }

  @override
  String get counterPractice => 'تدريب — لا يُحفظ';

  @override
  String get counterPracticeOpen => 'تدرّب على العدّاد';

  @override
  String get counterPracticeNote =>
      'هذا تدريب. لا يُحفظ العدّ ولا يؤثر في عدّك الحقيقي أو دليلك.';

  @override
  String get counterChange => 'تغيير';

  @override
  String get counterChooseTitle => 'اختر ما تعدّه';

  @override
  String get counterChooseIntro => 'لكل عدّ خطوته الخاصة، ولا يغيّر عدًّا آخر.';

  @override
  String get counterChooseEmpty =>
      'لا توجد بعدُ خطوات بعدّاد في هذا الإصدار. يمكنك استخدام التدريب.';

  @override
  String get counterNotStarted => 'لم يبدأ';

  @override
  String get counterCompleteShort => 'مكتمل';

  @override
  String counterFraction(int count, int total) {
    return '$count / $total';
  }

  @override
  String counterStepLine(String ritual, String step) {
    return '$ritual · $step';
  }

  @override
  String counterResumeNote(int count, int total) {
    return 'هذا العدّ غير مكتمل ($count / $total). تابع من هنا أو ابدأ من جديد.';
  }

  @override
  String get counterResetTitle => 'إعادة العدّ من البداية؟';

  @override
  String counterResetBody(int count, int total) {
    return 'سيعود العدّ الحالي ($count / $total) إلى 0.';
  }

  @override
  String get counterUndo => 'تراجع';

  @override
  String get counterTawafInstruction =>
      'اضغط + فقط بعد إتمام شوط كامل: من الحجر الأسود حتى تصل إليه مرة أخرى.';

  @override
  String get counterTawafStartEnd => 'يبدأ كل شوط وينتهي عند الحجر الأسود.';

  @override
  String get counterTawafDirection =>
      'تكون الكعبة عن يسارك (عكس اتجاه عقارب الساعة).';

  @override
  String saiPlace(String place) {
    String _temp0 = intl.Intl.selectLogic(place, {
      'safa': 'الصفا',
      'marwah': 'المروة',
      'other': '-',
    });
    return '$_temp0';
  }

  @override
  String counterSaiInstruction(String place) {
    return 'اضغط + عند وصولك إلى $place.';
  }

  @override
  String counterSaiPassage(int number, String from, String to) {
    return 'الشوط $number: من $from إلى $to';
  }

  @override
  String counterSaiAt(String place) {
    return 'أنت الآن عند $place';
  }

  @override
  String get counterSaiOneWay =>
      'كل شوط باتجاه واحد: من الصفا إلى المروة شوط، ومن المروة إلى الصفا شوط آخر.';

  @override
  String get counterSaiStart => 'يبدأ السعي من الصفا.';

  @override
  String passagesLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count شوط',
      many: 'بقي $count شوطًا',
      few: 'بقيت $count أشواط',
      two: 'بقي شوطان',
      one: 'بقي شوط واحد',
      zero: 'لم يبقَ شوط',
    );
    return '$_temp0';
  }

  @override
  String get counterIncreaseSai => 'أضف شوطًا';

  @override
  String get counterDecreaseSai => 'أنقص شوطًا';

  @override
  String get counterTawafDone => 'عُدّت الأشواط السبعة.';

  @override
  String get counterSaiDone => 'عُدّت الأشواط السبعة. انتهيت عند المروة.';

  @override
  String get counterNoValidity =>
      'العدّاد يساعدك على العدّ فقط، ولا يؤكد صحة النسك أو قبوله.';

  @override
  String get counterIgnoredTap =>
      'تم تجاهل ضغطة ثانية سريعة حتى لا يُعدّ شيء مرتين.';

  @override
  String get counterUnsure => 'هل أنت غير متأكد من العدد؟';

  @override
  String get counterBackToGuide => 'العودة إلى الدليل';

  @override
  String get counterStepMarked => 'هذه الخطوة محدّدة كمكتملة في دليلك.';

  @override
  String get counterMarkHint =>
      'الوصول إلى 7 لا يحدّد الخطوة كمكتملة. القرار لك.';

  @override
  String get counterFeedback => 'تنبيه الضغط';

  @override
  String get counterVibrate => 'اهتزاز';

  @override
  String get counterSound => 'صوت';

  @override
  String get counterSoundHint => 'مغلق افتراضيًا.';

  @override
  String get counterOpen => 'افتح العدّاد';

  @override
  String get screenSaiCounterShort => 'السعي';

  @override
  String get screenTawafCounterShort => 'الطواف';

  @override
  String get progressEmpty =>
      'لا تتبع دليلًا بعد. ابدأ دليلًا في وضع الأداء وسيظهر تقدّمك هنا.';

  @override
  String get progressStartGuide => 'افتح وضع الأداء';

  @override
  String get progressCurrentTitle => 'الدليل الحالي';

  @override
  String get progressStatusActive => 'قيد التقدّم';

  @override
  String get progressStatusPaused => 'متوقّف مؤقتًا';

  @override
  String get progressStatusFinished => 'منتهٍ';

  @override
  String progressStepsLine(int done, int total) {
    return 'حُدِّدت $done من $total خطوة';
  }

  @override
  String get progressCompletedLabel => 'محدّدة';

  @override
  String get progressRemainingLabel => 'متبقية';

  @override
  String progressCurrentStep(String step) {
    return 'الخطوة الحالية: $step';
  }

  @override
  String get progressManageSteps => 'تحديد الخطوات';

  @override
  String get progressReset => 'إعادة ضبط التقدّم';

  @override
  String get progressResetTitle => 'حذف هذا التقدّم؟';

  @override
  String progressResetBody(String ritual) {
    return 'ستُحذف جلسة $ritual هذه والخطوات التي حدّدتها. يُحتفظ بعدّ الطواف والسعي وبقية السجل. لا يمكن التراجع عن ذلك.';
  }

  @override
  String get progressResetConfirm => 'حذف';

  @override
  String get progressNoValidity =>
      'يعرض التقدّم ما حدّدته في هذا التطبيق فقط. حتى 100٪ لا تُثبت صحة حجّك أو عمرتك أو قبولهما.';

  @override
  String get progressOtherOpen => 'أدلة مفتوحة أخرى';

  @override
  String get progressCountersTitle => 'عدّ الطواف والسعي';

  @override
  String get progressCountersNote =>
      'كل عدّ مستقل. 7/7 لا تحدّد الخطوة كمكتملة.';

  @override
  String get progressLearningTitle => 'التعلّم';

  @override
  String get progressLearningNote =>
      'التعلّم قراءة ودراسة فقط، ولا يُحسب أداءً للمناسك.';

  @override
  String get progressLearningEmpty => 'لم تفتح أي درس بعد.';

  @override
  String progressLearningCounts(int studied, int total, int viewed) {
    return '$studied / $total مدروسة · $viewed مُطّلع عليها';
  }

  @override
  String progressLastStudied(String step) {
    return 'الأخيرة: $step';
  }

  @override
  String get progressHistoryTitle => 'المناسك المنتهية';

  @override
  String get progressHistoryEmpty => 'لا توجد أدلة منتهية بعد.';

  @override
  String progressFinishedOn(String date) {
    return 'انتهى في $date';
  }

  @override
  String progressCountersKept(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عدّ محفوظ',
      many: '$count عدًّا محفوظًا',
      few: '$count عدّات محفوظة',
      two: 'عدّان محفوظان',
      one: 'عدّ واحد محفوظ',
    );
    return '$_temp0';
  }

  @override
  String get progressDelete => 'حذف';

  @override
  String get progressDeleteTitle => 'حذف هذا السجل؟';

  @override
  String progressDeleteBody(String ritual) {
    return 'ستُحذف جلسة $ritual المنتهية وما حُدِّد فيها. لا يمكن التراجع عن ذلك.';
  }

  @override
  String get progressReadOnly =>
      'حُفظت هذه البيانات بإصدار أحدث من التطبيق. تُعرض، لكن لا تُحفظ التغييرات حتى لا تضيع.';

  @override
  String get progressStepsTitle => 'تحديد الخطوات';

  @override
  String get progressStepsIntro =>
      'حدّد الخطوة عند إتمامها أو ألغِ تحديدها. يمكن ترك الخطوات المسنونة أو المشروطة إن لم تؤدّها.';

  @override
  String get progressNeedOptional => 'سنّة أو مباح (مسودّة) · غير لازمة';

  @override
  String get progressNeedConditional => 'مشروطة · تُحسب فقط إن انطبقت عليك';

  @override
  String get progressExcluded => 'لن أؤدّيها';

  @override
  String get progressExclude => 'لن أؤدّيها';

  @override
  String get progressInclude => 'إعادة الإدراج';

  @override
  String get progressCurrentMarker => 'أنت هنا';

  @override
  String get learningMarkStudied => 'حدّد كمدروسة';

  @override
  String get learningStudied => 'مدروسة · تراجع';

  @override
  String get checklistLoadError =>
      'تعذّر فتح القائمة. يُرجى إعادة تشغيل التطبيق.';

  @override
  String checklistDoneLine(int done, int total) {
    return '$done من $total جاهزة';
  }

  @override
  String checklistRemaining(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'بقي $count عنصر',
      many: 'بقي $count عنصرًا',
      few: 'بقيت $count عناصر',
      two: 'بقي عنصران',
      one: 'بقي عنصر واحد',
      zero: 'لم يبقَ شيء',
    );
    return '$_temp0';
  }

  @override
  String get checklistOfficialNote =>
      'تتغيّر متطلبات السفر والتأشيرة والتطعيم. تحقّق من المتطلبات الرسمية الحالية قبل السفر. هذه القائمة ليست قواعد دائمة.';

  @override
  String get checklistPracticalNote =>
      'هذه القائمة نصائح عملية وليست واجبات شرعية. لأحكام الإحرام والمناسك راجع الدليل.';

  @override
  String get checklistIhramLink => 'محظورات الإحرام';

  @override
  String get checklistFilterAll => 'الكل';

  @override
  String get checklistHideDone => 'إخفاء المكتمل';

  @override
  String get checklistCategoryDone => 'لا شيء لعرضه في هذه الفئة.';

  @override
  String get checklistItemDone => 'جاهز';

  @override
  String get checklistKindOfficial => 'تحقّق من المتطلبات الرسمية';

  @override
  String get checklistKindIhram => 'متعلّق بالإحرام · راجع الدليل';

  @override
  String get checklistKindCustom => 'أضفتَه أنت';

  @override
  String get checklistItemActions => 'تعديل أو حذف';

  @override
  String get checklistAdd => 'إضافة عنصر';

  @override
  String get checklistEdit => 'تعديل';

  @override
  String get checklistEditTitle => 'تعديل العنصر';

  @override
  String get checklistDelete => 'حذف';

  @override
  String get checklistDeleteTitle => 'حذف هذا العنصر؟';

  @override
  String checklistDeleteBody(String item) {
    return 'سيُزال «$item» من القائمة.';
  }

  @override
  String get checklistItemLabel => 'العنصر';

  @override
  String get checklistCategoryLabel => 'الفئة';

  @override
  String get checklistSave => 'حفظ';

  @override
  String get checklistReset => 'إعادة ضبط القائمة';

  @override
  String get checklistResetTitle => 'إعادة ضبط القائمة؟';

  @override
  String get checklistResetBody =>
      'ستُزال كل العلامات. تبقى العناصر التي أضفتها.';

  @override
  String get checklistResetConfirm => 'إعادة الضبط';

  @override
  String get progressRingLabel => 'التقدّم';

  @override
  String get checklistRingLabel => 'جاهز';

  @override
  String get searchSuggestionTerms =>
      'طواف, سعي, إحرام, عرفة, تلبية, حيض, ميقات, طواف الوداع';

  @override
  String get searchRecent => 'عمليات البحث الأخيرة';

  @override
  String get searchClearHistory => 'مسح السجل';

  @override
  String get searchClearHistoryTitle => 'مسح سجل البحث؟';

  @override
  String get searchClearHistoryBody =>
      'ستُحذف عمليات البحث الأخيرة من هذا الجهاز.';

  @override
  String get searchClearHistoryConfirm => 'مسح';

  @override
  String searchRemoveRecent(String query) {
    return 'إزالة “$query”';
  }

  @override
  String searchKind(String kind) {
    String _temp0 = intl.Intl.selectLogic(kind, {
      'guide': 'دليل المناسك',
      'step': 'خطوة',
      'ruling': 'حكم',
      'dua': 'دعاء',
      'evidence': 'دليل شرعي',
      'topic': 'موضوع',
      'mistake': 'خطأ شائع',
      'page': 'صفحة',
      'other': 'صفحة',
    });
    return '$_temp0';
  }

  @override
  String get searchMatchInText => 'ورد في نص الآية أو الحديث أو الدعاء';

  @override
  String searchResultLabel(String kind, String title) {
    return '$kind: $title';
  }

  @override
  String bookmarksCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count عنصرًا محفوظًا',
      few: '$count عناصر محفوظة',
      two: 'عنصران محفوظان',
      one: 'عنصر محفوظ واحد',
      zero: 'لا توجد عناصر محفوظة',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksSearchHint => 'ابحث في المحفوظات…';

  @override
  String bookmarksSort(String sort) {
    String _temp0 = intl.Intl.selectLogic(sort, {
      'recent': 'الأحدث',
      'title': 'العنوان',
      'other': 'الأحدث',
    });
    return '$_temp0';
  }

  @override
  String get bookmarksSortLabel => 'الترتيب حسب';

  @override
  String get bookmarksClearAll => 'حذف الكل';

  @override
  String get bookmarksClearTitle => 'حذف جميع المحفوظات؟';

  @override
  String bookmarksClearBody(int count) {
    return 'ستتم إزالة $count من المحفوظات. لا يتأثر المحتوى نفسه.';
  }

  @override
  String bookmarksUnavailable(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count من العناصر المحفوظة غير متاحة: تم تغييرها أو غير معتمدة في هذا الإصدار.',
      few:
          '$count عناصر محفوظة غير متاحة: تم تغييرها أو غير معتمدة في هذا الإصدار.',
      two: 'عنصران محفوظان غير متاحين: تم تغييرهما أو غير معتمدين في هذا الإصدار.',
      one: 'عنصر محفوظ واحد غير متاح: تم تغييره أو غير معتمد في هذا الإصدار.',
    );
    return '$_temp0';
  }

  @override
  String get bookmarksRemoveUnavailable => 'إزالة';

  @override
  String get bookmarksNoMatch => 'لا يوجد عنصر محفوظ مطابق.';

  @override
  String get contentUnavailableTitle => 'هذا المحتوى غير متاح';

  @override
  String get contentUnavailableBody =>
      'ربما تم تغييره أو أنه غير معتمد في هذا الإصدار. إن كنت حفظته فيمكنك إزالته من المحفوظات.';

  @override
  String get mistakeDetailTitle => 'خطأ شائع';

  @override
  String get relatedStepsTitle => 'الخطوات ذات الصلة';

  @override
  String get rulingBookmarkLabel => 'احفظ هذا الحكم';

  @override
  String get rulingBookmarkRemove => 'إزالة هذا الحكم من المحفوظات';

  @override
  String get settingsAppearance => 'المظهر';

  @override
  String get settingsThemeTitle => 'السمة';

  @override
  String textSizeOption(String size) {
    String _temp0 = intl.Intl.selectLogic(size, {
      'small': 'صغير',
      'normal': 'افتراضي',
      'large': 'كبير',
      'extraLarge': 'كبير جدًا',
      'other': 'افتراضي',
    });
    return '$_temp0';
  }

  @override
  String get textSizeHint =>
      'يُحافظ على حجم خط الهاتف ويُضاف إليه هذا الاختيار.';

  @override
  String get textSizePreviewTitle => 'معاينة';

  @override
  String get textSizePreviewBody => 'يعرض هذا النص الحجم الذي اخترته.';

  @override
  String get textSizePreviewArabic => 'هَذَا نَصٌّ عَرَبِيٌّ لِلتَّجْرِبَةِ';

  @override
  String get audioDefaultSpeed => 'سرعة التشغيل';

  @override
  String audioSpeedValue(String speed) {
    return '$speed×';
  }

  @override
  String get audioRepeatSetting => 'تكرار التشغيل';

  @override
  String get audioRepeatHint => 'يتكرر الدعاء حتى توقفه.';

  @override
  String get audioVolumeSetting => 'مستوى الصوت';

  @override
  String get audioVolumeHint => 'نسبةً إلى مستوى صوت الهاتف.';

  @override
  String audioVolumeValue(int percent) {
    return '$percent٪';
  }

  @override
  String get audioNeverAutoplay =>
      'لا يبدأ الصوت تلقائيًا أبدًا. اضغط تشغيل للاستماع.';

  @override
  String get counterSoundSetting => 'صوت العدّاد';

  @override
  String get counterSoundSettingHint =>
      'نقرة قصيرة عند كل عدّ. مُطفأ افتراضيًا.';

  @override
  String get counterVibrateSetting => 'اهتزاز العدّاد';

  @override
  String get counterVibrateSettingHint => 'اهتزاز قصير عند كل عدّ.';

  @override
  String get settingsAccessibility => 'إمكانية الوصول';

  @override
  String get a11yLargeText => 'نص أكبر';

  @override
  String get a11yLargeTextHint => 'يكبّر كل النصوص في التطبيق.';

  @override
  String get a11yHighContrast => 'تباين عالٍ';

  @override
  String get a11yHighContrastHint => 'نصوص وحدود وأزرار أوضح.';

  @override
  String get a11yReduceMotion => 'تقليل الحركة';

  @override
  String get a11yReduceMotionHint =>
      'يوقف انتقالات الصفحات والحركة غير الضرورية.';

  @override
  String get a11ySystemMotionOn =>
      'هاتفك يطلب تقليل الحركة، والتطبيق يلتزم بذلك.';

  @override
  String get a11yReadable => 'قراءة أسهل';

  @override
  String get a11yReadableHint => 'مسافة أكبر بين الأسطر ونص أغمق.';

  @override
  String get settingsData => 'إدارة البيانات';

  @override
  String get dataContentKept =>
      'تحذف هذه الإجراءات بياناتك فقط. لا يُحذف المحتوى الديني في التطبيق أبدًا.';

  @override
  String dataAction(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'search': 'مسح سجل البحث',
      'bookmarks': 'مسح المحفوظات',
      'checklist': 'إعادة تعيين قائمة السفر',
      'learning': 'إعادة تعيين تقدم التعلم',
      'ritual': 'إعادة تعيين تقدم المناسك',
      'preferences': 'استعادة الإعدادات الافتراضية',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String dataActionBody(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'search': 'ستُحذف عمليات البحث الأخيرة من هذا الجهاز.',
      'bookmarks':
          'ستُزال كل العناصر المحفوظة من القائمة. لا يتأثر المحتوى نفسه.',
      'checklist':
          'ستُزال كل العلامات من قائمة السفر. تبقى العناصر التي أضفتها.',
      'learning': 'ستُحذف الخطوات التي قرأتها أو درستها في وضع التعلم.',
      'ritual': 'ستُحذف جلسات الدليل خطوة بخطوة (الجارية والمكتملة) وعدّادات الطواف والسعي.',
      'preferences': 'يعود المظهر وحجم النص وإمكانية الوصول والصوت وتنبيهات العدّاد إلى الإعدادات الافتراضية. تبقى لغتك ومحفوظاتك وتقدمك.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get dataCannotUndo => 'لا يمكن التراجع عن هذا.';

  @override
  String dataConfirm(String action) {
    String _temp0 = intl.Intl.selectLogic(action, {
      'preferences': 'استعادة',
      'other': 'حذف',
    });
    return '$_temp0';
  }

  @override
  String get dataDone => 'تم.';

  @override
  String get settingsAboutSection => 'حول التطبيق';

  @override
  String aboutAppVersion(String version) {
    return 'إصدار التطبيق: $version';
  }

  @override
  String get aboutAppBody =>
      'دليل يعمل دون إنترنت يشرح الحج والعمرة خطوة بخطوة مع الأدعية والأدلة والأحكام، بالصومالية والإنجليزية والعربية.';

  @override
  String get aboutSources => 'المصادر الشرعية';

  @override
  String get aboutVerification => 'التحقق من المحتوى';

  @override
  String get aboutAcknowledgments => 'الصوتيات والرسوم والخطوط';

  @override
  String get aboutLicenses => 'تراخيص البرمجيات المفتوحة';

  @override
  String get sourcesIntro =>
      'هذه هي المصادر التي يرجع إليها محتوى التطبيق كما هي مسجلة في بياناته، مع حالة مراجعة كل مصدر.';

  @override
  String get sourcesEmpty =>
      'لا توجد مصادر للعرض. لم تُعتمد المصادر بعد وهي مخفية في هذا الإصدار.';

  @override
  String get verifyStatusTitle => 'الحالة الحالية';

  @override
  String get verifyStatusBody =>
      'المحتوى الديني في هذا التطبيق ما زال مسودة، ولم تراجعه أو تعتمده لجنة علمية مؤهلة. كل نص غير معتمد يُوسم بـ«مسودة — لم يُتحقق منها» ولا يظهر في الإصدار العام حتى يُعتمد.';

  @override
  String verifyApprovedCount(int approved, int total) {
    return 'المعتمد: $approved من $total';
  }

  @override
  String verifyReviewerCount(int count) {
    return 'المراجعون المسجلون: $count';
  }

  @override
  String get verifyProcessTitle => 'كيف يُعتمد المحتوى';

  @override
  String get verifyProcessBody =>
      'يحتاج كل نص إلى مراجعة واعتماد من مراجعين مؤهلين يُسجَّلون في بيانات التطبيق. لا يعتمد التطبيق المحتوى بنفسه ولا يدّعي اعتمادًا لم يحدث.';

  @override
  String get ackIllustrationsTitle => 'الرسوم التعليمية';

  @override
  String ackIllustrationsCount(int count) {
    return '$count رسمًا';
  }

  @override
  String get ackAudioTitle => 'تسجيلات الأدعية';

  @override
  String get ackAudioNone =>
      'لا توجد تسجيلات أدعية بعد. عند إضافتها سيُذكر القارئ والترخيص هنا.';

  @override
  String ackAudioCount(int count) {
    return '$count تسجيلًا';
  }

  @override
  String get ackFontsTitle => 'الخطوط';

  @override
  String get ackFontsBody =>
      'IBM Plex Sans Arabic وAmiri، بترخيص SIL Open Font License 1.1.';

  @override
  String get privacyIntro =>
      'تشرح هذه السياسة كيف يتعامل التطبيق مع البيانات، كما هو مبني فعلًا.';

  @override
  String get privacyNoAdsTitle => 'لا إعلانات';

  @override
  String get privacyNoAdsBody =>
      'لا يعرض التطبيق إعلانات ولا يشارك بيانات مع المعلنين.';

  @override
  String get privacyNoLocationTitle => 'لا تتبّع للموقع';

  @override
  String get privacyNoLocationBody => 'لا يستخدم التطبيق GPS ولا يطلب موقعك.';

  @override
  String get privacyStoredTitle => 'ما يُحفظ على هذا الجهاز';

  @override
  String get privacyStoredBody =>
      'لغتك وإعداداتك، والعناصر المحفوظة، وعمليات البحث الأخيرة، وقائمة السفر، وتقدم التعلم والدليل، وعدّادات الطواف والسعي. لا يرسل التطبيق هذه البيانات إلى أي مكان، لكن النسخ الاحتياطي لهاتفك، إن فعّلته، قد ينسخها.';

  @override
  String get privacyDeleteTitle => 'كيف تحذف بياناتك';

  @override
  String get privacyDeleteBody =>
      'الإعدادات ← إدارة البيانات، أو احذف التطبيق.';

  @override
  String get privacyChangesTitle => 'التغييرات';

  @override
  String get privacyChangesBody =>
      'إذا بدأ التطبيق باستخدام الإنترنت أو بيانات جديدة، فستُحدّث هذه السياسة أولًا.';

  @override
  String get settingsOn => 'مفعّل';

  @override
  String get settingsOff => 'غير مفعّل';

  @override
  String get placesTitle => 'أماكن الزيارة';

  @override
  String get placesCityMakkah => 'مكة المكرمة';

  @override
  String get placesCityMadinah => 'المدينة المنورة';

  @override
  String placesCityCount(String count) {
    return '$count موقعًا';
  }

  @override
  String get placesCitiesSection => 'المدن';

  @override
  String get placesToolsSection => 'الخرائط والأدوات';

  @override
  String get placesCategoriesTitle => 'التصنيفات';

  @override
  String get placesAll => 'كل الأماكن';

  @override
  String get placesCatMosque => 'المساجد';

  @override
  String get placesCatHistorical => 'أماكن تاريخية';

  @override
  String get placesCatRitual => 'مشاعر الحج';

  @override
  String get placesCatMiqat => 'المواقيت';

  @override
  String get placesCatCemetery => 'المقابر';

  @override
  String get placesCatServices => 'الخدمات الأساسية';

  @override
  String get placesNearby => 'الأماكن القريبة';

  @override
  String get placesSaved => 'الأماكن المحفوظة';

  @override
  String get placesVisited => 'الأماكن التي زرتها';

  @override
  String get placesPlan => 'قائمتي للزيارة';

  @override
  String get placesSearchHint => 'ابحث عن مكان';

  @override
  String get placesSearchTitle => 'البحث عن الأماكن';

  @override
  String get placesNoResults => 'لم يُعثر على أماكن.';

  @override
  String get placesListView => 'قائمة';

  @override
  String get placesMapView => 'خريطة';

  @override
  String get placesViewDetails => 'التفاصيل';

  @override
  String get placesDirections => 'الاتجاه';

  @override
  String get placesSave => 'حفظ';

  @override
  String get placesUnsave => 'محفوظ';

  @override
  String get placesViewOnMap => 'عرض على الخريطة';

  @override
  String get placesShare => 'نسخ الموقع';

  @override
  String get placesShareCopied => 'تم نسخ الموقع، ويمكنك لصقه لمشاركته.';

  @override
  String get placesAddPlan => 'أضف إلى قائمتي';

  @override
  String get placesRemovePlan => 'إزالة من قائمتي';

  @override
  String get placesMarkVisited => 'تمت الزيارة';

  @override
  String get placesUnmarkVisited => 'تمت الزيارة ✓';

  @override
  String get placesVisitNote => 'الزيارة لا تؤثر على تقدمك في الحج أو العمرة.';

  @override
  String get placesEmptySaved => 'لا توجد أماكن محفوظة بعد.';

  @override
  String get placesEmptyVisited => 'لم تحدد أي مكان كمَزور بعد.';

  @override
  String get placesSectionLocation => 'الموقع';

  @override
  String get placesSectionHistory => 'التاريخ';

  @override
  String get placesSectionSignificance => 'الأهمية';

  @override
  String get placesSectionGuidance => 'الإرشادات';

  @override
  String get placesSectionReferences => 'المراجع';

  @override
  String get placesSectionAccess => 'إمكانية الوصول';

  @override
  String get placesSectionPhoto => 'الصورة';

  @override
  String get placesGuidanceSunnah => 'ما ثبت في السنة';

  @override
  String get placesGuidanceEtiquette => 'الآداب';

  @override
  String get placesGuidanceMistake => 'أخطاء ومفاهيم خاطئة';

  @override
  String get placesGuidanceSafety => 'السلامة';

  @override
  String get placesNoSpecialWorship =>
      'لا يوجد دليل صحيح على فضل خاص أو عبادة مخصوصة لزيارة هذا المكان.';

  @override
  String get placesNotRequired => 'الزيارة ليست شرطًا للحج أو العمرة.';

  @override
  String get placesClassRitual => 'موضع من مناسك الحج أو العمرة';

  @override
  String get placesClassSunnah => 'زيارة ثابتة في السنة';

  @override
  String get placesClassHistorical => 'مكان تاريخي بلا عبادة مخصوصة';

  @override
  String get placesClassService => 'موقع خدمة';

  @override
  String placesCoordinates(String coords) {
    return 'الإحداثيات: $coords';
  }

  @override
  String get placesCoordSource => 'مصدر الموقع: OpenStreetMap (ODbL)';

  @override
  String placesPhotoCredit(String author, String license) {
    return 'الصورة: $author · $license · Wikimedia Commons';
  }

  @override
  String get placesNoPhoto => 'لا تتوفر صورة مرخصة';

  @override
  String placesDistance(String distance) {
    return '$distance · خط مستقيم';
  }

  @override
  String placesMeters(String value) {
    return '$value م';
  }

  @override
  String placesKm(String value) {
    return '$value كم';
  }

  @override
  String get placesStraightLineNote =>
      'المسافات خطوط مستقيمة وليست طرق مشي، وقد يكون الطريق الفعلي أطول.';

  @override
  String placesReferenceQuran(String ref) {
    return 'القرآن $ref';
  }

  @override
  String placesReferenceHadith(String collection, String number) {
    return '$collection، رقم $number (يُتحقق منه)';
  }

  @override
  String placesCollectionName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'bukhari': 'صحيح البخاري',
      'muslim': 'صحيح مسلم',
      'tirmidhi': 'سنن الترمذي',
      'abu_dawud': 'سنن أبي داود',
      'ibn_majah': 'سنن ابن ماجه',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String placesBookName(String name) {
    String _temp0 = intl.Intl.selectLogic(name, {
      'ibn_saad': 'ابن سعد، الطبقات الكبرى (يُتحقق منه)',
      'ibn_hisham': 'ابن هشام، السيرة النبوية (يُتحقق منه)',
      'other': '$name',
    });
    return '$_temp0';
  }

  @override
  String placesLastVerified(String date) {
    return 'بيانات الموقع: $date';
  }

  @override
  String get mapTitle => 'الخرائط دون اتصال';

  @override
  String mapAreaName(String area) {
    String _temp0 = intl.Intl.selectLogic(area, {
      'makkah': 'مكة المكرمة',
      'mina': 'منى',
      'muzdalifah': 'مزدلفة',
      'arafat': 'عرفات',
      'madinah': 'المدينة المنورة',
      'other': '$area',
    });
    return '$_temp0';
  }

  @override
  String get mapZoomIn => 'تكبير';

  @override
  String get mapZoomOut => 'تصغير';

  @override
  String get mapMyLocation => 'توسيط موقعي';

  @override
  String mapAttribution(String date) {
    return '© مساهمو OpenStreetMap (ODbL) · بيانات $date';
  }

  @override
  String get mapOfflineWarning =>
      'لا تُظهر الخريطة الإغلاقات المؤقتة ولا ترتيبات تنظيم الحشود في الحج ولا المناطق المحظورة. اتبع تعليمات الجهات الرسمية.';

  @override
  String get mapOutsideArea => 'موقعك خارج هذه الخريطة.';

  @override
  String get mapShowServices => 'الخدمات';

  @override
  String serviceType(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'hospital': 'مستشفى',
      'clinic': 'مستوصف',
      'pharmacy': 'صيدلية',
      'wudu': 'مكان الوضوء',
      'restroom': 'دورة مياه',
      'zamzam': 'ماء زمزم',
      'bus': 'موقف حافلات',
      'transport': 'محطة نقل',
      'emergency': 'خدمات الطوارئ',
      'other': 'خدمة',
    });
    return '$_temp0';
  }

  @override
  String get servicesAll => 'كل الخدمات';

  @override
  String servicesLastVerified(String date) {
    return 'بيانات OpenStreetMap بتاريخ $date. لم يُتحقق منها ميدانيًا، ولا ندّعي أن أي مرفق مفتوح الآن.';
  }

  @override
  String get servicesNearestFirst => 'الأقرب أولًا';

  @override
  String servicesUnnamed(String type) {
    return '$type (بلا اسم)';
  }

  @override
  String servicesGender(String gender) {
    String _temp0 = intl.Intl.selectLogic(gender, {
      'men': 'للرجال',
      'women': 'للنساء',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String servicesShowing(String shown, String total) {
    return '$shown من $total';
  }

  @override
  String get servicesShowMore => 'عرض المزيد';

  @override
  String get locationTitle => 'الموقع وGPS';

  @override
  String get locationStatusOff => 'خدمة الموقع (GPS) في الهاتف مغلقة.';

  @override
  String get locationStatusDenied => 'لم يُمنح إذن الموقع.';

  @override
  String get locationStatusDeniedForever =>
      'إذن الموقع محظور؛ غيّره من إعدادات الهاتف.';

  @override
  String get locationStatusWaiting => 'بانتظار إشارة GPS…';

  @override
  String locationStatusReady(String accuracy) {
    return 'تم تحديد موقعك (بدقة ±$accuracy م).';
  }

  @override
  String get locationStatusUnsupported => 'لا يستطيع هذا الجهاز تحديد الموقع.';

  @override
  String get locationStatusStale => 'آخر موقع قديم؛ بانتظار موقع جديد.';

  @override
  String get locationAccuracyLow => 'الدقة منخفضة؛ المسافات تقريبية.';

  @override
  String get locationAllow => 'السماح بالموقع';

  @override
  String get locationOpenSettings => 'فتح الإعدادات';

  @override
  String get locationTurnOn => 'تشغيل GPS';

  @override
  String get locationPrivacy =>
      'يُستخدم موقعك داخل الهاتف فقط، ولا يُرسل إلى أي جهة ولا يُخزن.';

  @override
  String get locationBrowseWithout =>
      'يمكنك تصفح جميع الأماكن والخرائط دون تحديد موقعك.';

  @override
  String get locationOffline => 'لا يحتاج GPS إلى الإنترنت.';

  @override
  String get directionsTitle => 'الاتجاه والمسافة';

  @override
  String directionsBearing(String degrees, String point) {
    return '$degrees° من الشمال · $point';
  }

  @override
  String compassPoint(String point) {
    String _temp0 = intl.Intl.selectLogic(point, {
      'n': 'شمال',
      'ne': 'شمال شرق',
      'e': 'شرق',
      'se': 'جنوب شرق',
      's': 'جنوب',
      'sw': 'جنوب غرب',
      'w': 'غرب',
      'nw': 'شمال غرب',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get directionsArrowNote =>
      'يشير السهم إلى الاتجاه بالنسبة إلى الشمال الحقيقي، لا إلى اتجاه الهاتف.';

  @override
  String get directionsNoRoute =>
      'لا يتوفر طريق مشي موثق. هذا ليس طريقًا، بل اتجاه ومسافة بخط مستقيم.';

  @override
  String directionsTo(String name) {
    return 'إلى: $name';
  }

  @override
  String get directionsFrom => 'من: موقعك الحالي';

  @override
  String get directionsNear => 'أنت قريب من المكان.';

  @override
  String get directionsNeedLocation => 'يلزم موقعك لعرض الاتجاه.';

  @override
  String get hotelTitle => 'اعثر على فندقي';

  @override
  String get hotelSaveTitle => 'حفظ موقع الفندق';

  @override
  String get hotelNone => 'لم تحفظ فندقًا بعد.';

  @override
  String get hotelAdd => 'احفظ فندقي';

  @override
  String get hotelEdit => 'تعديل';

  @override
  String get hotelName => 'اسم الفندق';

  @override
  String get hotelNote => 'ملاحظة (غرفة، طابق، بوابة)';

  @override
  String get hotelUseGps => 'استخدم موقعي الحالي';

  @override
  String get hotelLat => 'خط العرض';

  @override
  String get hotelLng => 'خط الطول';

  @override
  String get hotelInvalidCoords => 'أدخل إحداثيات صحيحة.';

  @override
  String get hotelNameRequired => 'أدخل اسم الفندق.';

  @override
  String get hotelRemove => 'حذف الفندق';

  @override
  String get hotelRemoveConfirm => 'هل تريد حذف الفندق المحفوظ؟';

  @override
  String hotelGpsUsed(String accuracy) {
    return 'تم استخدام موقع GPS (±$accuracy م).';
  }

  @override
  String get hotelLocalOnly =>
      'تُحفظ بيانات الفندق على هذا الهاتف فقط ولا تُرسل إلى أي جهة.';

  @override
  String get hotelSaved => 'تم حفظ الفندق.';
}
