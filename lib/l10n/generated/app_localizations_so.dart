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
  String get tabHome => 'Hoyga';

  @override
  String get tabGuides => 'Hagaha';

  @override
  String get tabDuas => 'Ducooyinka';

  @override
  String get tabTools => 'Qalabka';

  @override
  String get tabMore => 'Wax kale';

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
}
