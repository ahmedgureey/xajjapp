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
  String get tabHome => 'Home';

  @override
  String get tabGuides => 'Guides';

  @override
  String get tabDuas => 'Duas';

  @override
  String get tabTools => 'Tools';

  @override
  String get tabMore => 'More';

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
}
