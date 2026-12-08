// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Hajj and Umrah Guide';

  @override
  String placeholderNotice(String screenId) {
    return 'Placeholder screen ($screenId). The final design comes in a later phase.';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsTheme => 'Appearance';

  @override
  String get themeSystem => 'Same as phone';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String aboutContentVersion(String version) {
    return 'Content version: $version';
  }

  @override
  String get pageNotFound => 'Page not found.';

  @override
  String get navHome => 'Home';

  @override
  String get navSearch => 'Search';

  @override
  String get navBookmarks => 'Saved';

  @override
  String get navSettings => 'Settings';

  @override
  String get back => 'Back';

  @override
  String progressLabel(int done, int total, int percent) {
    return 'Progress: $done / $total ($percent%)';
  }

  @override
  String stepNumber(int number) {
    return 'Step $number';
  }

  @override
  String get stepDone => 'Completed';

  @override
  String get stepNotDone => 'Not completed';

  @override
  String get howToDoIt => 'How to do it';

  @override
  String get evidenceTitle => 'Evidence';

  @override
  String get correctWay => 'Correct way';

  @override
  String get wrongWay => 'Wrong way';

  @override
  String get draftNotReviewed => 'DRAFT — NOT REVIEWED';

  @override
  String get audioPlay => 'Play';

  @override
  String get audioPause => 'Pause';

  @override
  String get audioPrevious => 'Previous';

  @override
  String get audioNext => 'Next';

  @override
  String audioSpeed(String speed) {
    return 'Speed $speed';
  }

  @override
  String get counterIncrease => 'Add one round';

  @override
  String get counterDecrease => 'Remove one round';

  @override
  String get counterReset => 'Start over';

  @override
  String counterValue(int count, int total) {
    return '$count of $total';
  }

  @override
  String get searchHint => 'Search…';

  @override
  String get clearSearch => 'Clear';

  @override
  String get dialogCancel => 'Cancel';

  @override
  String get dialogConfirm => 'Yes';

  @override
  String get errorTitle => 'Something went wrong';

  @override
  String get retry => 'Try again';

  @override
  String get emptyTitle => 'Nothing here yet';

  @override
  String pageIndicator(int current, int total) {
    return 'Page $current of $total';
  }

  @override
  String get designSystemTitle => 'Design system (dev)';

  @override
  String get screenHome => 'Home';

  @override
  String get screenGuides => 'Guides';

  @override
  String get screenUmrah => 'Umrah';

  @override
  String get screenHajj => 'Hajj';

  @override
  String get screenHajjTypes => 'Hajj types';

  @override
  String hajjTypeTitle(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'tamattu': 'Tamattu\' Hajj',
      'qiran': 'Qiran Hajj',
      'ifrad': 'Ifrad Hajj',
      'other': 'Hajj',
    });
    return '$_temp0';
  }

  @override
  String get screenDuas => 'Duas';

  @override
  String get screenTools => 'Tools';

  @override
  String get screenTawafCounter => 'Tawaf counter';

  @override
  String get screenSaiCounter => 'Sa\'i counter';

  @override
  String get screenChecklist => 'Checklist';

  @override
  String get screenProgress => 'My progress';

  @override
  String get screenSearch => 'Search';

  @override
  String get screenBookmarks => 'Saved';

  @override
  String get screenLanguage => 'Choose language';

  @override
  String get screenAbout => 'About';

  @override
  String screenStep(String id) {
    return 'Step: $id';
  }

  @override
  String screenDua(String id) {
    return 'Dua: $id';
  }

  @override
  String screenReference(String id) {
    return 'Reference: $id';
  }

  @override
  String screenTopic(String id) {
    return 'Topic: $id';
  }

  @override
  String screenGuidedSession(String id) {
    return 'Guided session: $id';
  }

  @override
  String get linkOnboardingLanguage => 'Onboarding: language';

  @override
  String get sampleStep => 'Step (sample)';

  @override
  String get sampleDua => 'Dua (sample)';

  @override
  String get sampleReference => 'Reference (sample)';

  @override
  String get sampleTopic => 'Topic (sample)';

  @override
  String get sampleGuidedSession => 'Guided session (sample)';

  @override
  String aboutContentChannel(String channel) {
    return 'Content channel: $channel';
  }

  @override
  String get languageSomali => 'Somali';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageArabic => 'Arabic';

  @override
  String get languageSelectorHint =>
      'Choose your language. It changes right away.';

  @override
  String percentValue(int percent) {
    return '$percent%';
  }

  @override
  String progressRingSemantics(String label, int percent, int done, int total) {
    return '$label: $percent%, $done of $total';
  }

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count steps',
      one: '1 step',
      zero: 'No steps',
    );
    return '$_temp0';
  }

  @override
  String roundsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rounds left',
      one: '1 round left',
      zero: 'No rounds left',
    );
    return '$_temp0';
  }

  @override
  String get homeProgressHint => 'See the steps you have completed';
}
