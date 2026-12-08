// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Somali (`so`).
class AppLocalizationsSo extends AppLocalizations {
  AppLocalizationsSo([String locale = 'so']) : super(locale);

  @override
  String get appTitle => 'Hagaha Xajka iyo Cumrada';

  @override
  String placeholderNotice(String screenId) {
    return 'Shaashad ku meel gaar ah ($screenId). Naqshadda kama dambaysta ah waxay iman doontaa weji dambe.';
  }

  @override
  String get settingsTitle => 'Dejinta';

  @override
  String get settingsLanguage => 'Luqadda';

  @override
  String get settingsTheme => 'Muuqaalka';

  @override
  String get themeSystem => 'Sida taleefanka';

  @override
  String get themeLight => 'Iftiin';

  @override
  String get themeDark => 'Mugdi';

  @override
  String aboutContentVersion(String version) {
    return 'Nooca nuxurka: $version';
  }

  @override
  String get pageNotFound => 'Boggan lama helin.';

  @override
  String get navHome => 'Hoyga';

  @override
  String get navSearch => 'Raadi';

  @override
  String get navBookmarks => 'Kaydi';

  @override
  String get navSettings => 'Dejin';

  @override
  String get back => 'Dib u noqo';

  @override
  String progressLabel(int done, int total, int percent) {
    return 'Horumarka: $done / $total ($percent%)';
  }

  @override
  String stepNumber(int number) {
    return 'Tallaabada $number';
  }

  @override
  String get stepDone => 'La dhammeeyay';

  @override
  String get stepNotDone => 'Lama dhammayn';

  @override
  String get howToDoIt => 'Sida loo sameeyo';

  @override
  String get evidenceTitle => 'Daliilka';

  @override
  String get correctWay => 'Habka saxda ah';

  @override
  String get wrongWay => 'Habka khaldan';

  @override
  String get draftNotReviewed => 'QABYO — LAMA HUBIN';

  @override
  String get audioPlay => 'Daar';

  @override
  String get audioPause => 'Jooji';

  @override
  String get audioPrevious => 'Kii hore';

  @override
  String get audioNext => 'Kan xiga';

  @override
  String audioSpeed(String speed) {
    return 'Xawaaraha $speed';
  }

  @override
  String get counterIncrease => 'Ku dar hal wareeg';

  @override
  String get counterDecrease => 'Ka jar hal wareeg';

  @override
  String get counterReset => 'Dib u bilow';

  @override
  String counterValue(int count, int total) {
    return '$count ka mid ah $total';
  }

  @override
  String get searchHint => 'Raadi…';

  @override
  String get clearSearch => 'Tirtir';

  @override
  String get dialogCancel => 'Ka noqo';

  @override
  String get dialogConfirm => 'Haa';

  @override
  String get errorTitle => 'Wax baa khaldamay';

  @override
  String get retry => 'Isku day mar kale';

  @override
  String get emptyTitle => 'Wax lama helin';

  @override
  String pageIndicator(int current, int total) {
    return 'Bogga $current ee $total';
  }

  @override
  String get designSystemTitle => 'Nidaamka naqshadda (dev)';

  @override
  String get screenHome => 'Hoyga';

  @override
  String get screenGuides => 'Hagaha';

  @override
  String get screenUmrah => 'Cumrada';

  @override
  String get screenHajj => 'Xajka';

  @override
  String get screenHajjTypes => 'Noocyada Xajka';

  @override
  String hajjTypeTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'Xajka Tamattuc',
      'qiran': 'Xajka Qiraan',
      'ifrad': 'Xajka Ifraad',
      'other': 'Xajka',
    });
    return '$_temp0';
  }

  @override
  String get screenDuas => 'Ducooyinka';

  @override
  String get screenTools => 'Qalabka';

  @override
  String get screenTawafCounter => 'Tiriyaha Dawaafka';

  @override
  String get screenSaiCounter => 'Tiriyaha Saciga';

  @override
  String get screenChecklist => 'Liiska diyaargarowga';

  @override
  String get screenProgress => 'Horumarkayga';

  @override
  String get screenSearch => 'Raadi';

  @override
  String get screenBookmarks => 'Waxa aan kaydiyey';

  @override
  String get screenLanguage => 'Dooro luqadda';

  @override
  String get screenAbout => 'Ku saabsan';

  @override
  String screenStep(String id) {
    return 'Tallaabo: $id';
  }

  @override
  String screenDua(String id) {
    return 'Duco: $id';
  }

  @override
  String screenReference(String id) {
    return 'Tixraac: $id';
  }

  @override
  String screenTopic(String id) {
    return 'Mawduuc: $id';
  }

  @override
  String screenGuidedSession(String id) {
    return 'Hagid tallaabo-tallaabo: $id';
  }

  @override
  String get linkOnboardingLanguage => 'Bilowga: luqadda';

  @override
  String get sampleStep => 'Tallaabo (tusaale)';

  @override
  String get sampleDua => 'Duco (tusaale)';

  @override
  String get sampleReference => 'Tixraac (tusaale)';

  @override
  String get sampleTopic => 'Mawduuc (tusaale)';

  @override
  String get sampleGuidedSession => 'Hagid (tusaale)';

  @override
  String aboutContentChannel(String channel) {
    return 'Kanaalka nuxurka: $channel';
  }

  @override
  String get languageSomali => 'Soomaali';

  @override
  String get languageEnglish => 'Ingiriisi';

  @override
  String get languageArabic => 'Carabi';

  @override
  String get languageSelectorHint =>
      'Dooro luqadda aad rabto. Isla markiiba way is beddeshaa.';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String progressRingSemantics(String label, int percent, int done, int total) {
    return '$label: $percent%, $done ka mid ah $total';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tallaabo',
      one: '1 tallaabo',
      zero: 'Tallaabo ma jirto',
    );
    return '$_temp0';
  }

  @override
  String roundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count wareeg ayaa haray',
      one: 'Hal wareeg ayaa haray',
      zero: 'Wareeg kale ma harin',
    );
    return '$_temp0';
  }

  @override
  String get homeProgressHint => 'Eeg tallaabooyinka aad dhammaysay';
}
