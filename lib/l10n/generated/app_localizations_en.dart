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
}
