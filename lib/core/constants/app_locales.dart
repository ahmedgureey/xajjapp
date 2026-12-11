import 'package:flutter/widgets.dart';

/// Supported app languages. Somali is the default (REQUIREMENTS C-06).
abstract final class AppLocales {
  static const Locale somali = Locale('so');
  static const Locale english = Locale('en');
  static const Locale arabic = Locale('ar');

  static const Locale fallback = somali;
  static const List<Locale> all = [somali, english, arabic];

  /// Each language's name in its own script, never translated.
  static const Map<String, String> nativeNames = {
    'so': 'Soomaali',
    'en': 'English',
    'ar': 'الْعَرَبِيَّةُ',
  };

  static bool isSupported(String code) =>
      all.any((l) => l.languageCode == code);
}
