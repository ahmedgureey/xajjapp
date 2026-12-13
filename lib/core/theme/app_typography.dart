import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Bundled font families (declared in pubspec.yaml).
abstract final class AppFonts {
  /// IBM Plex Sans Arabic: Latin + Arabic + ﷺ in one family, so Somali,
  /// English and Arabic UI text share one look (SIL OFL 1.1).
  static const String ui = 'PlexArabic';

  /// Amiri: classical Naskh for Arabic religious text (SIL OFL 1.1).
  /// The final Quran font depends on the Quran text source (content track C1).
  static const String arabicText = 'Amiri';

  static const List<String> fallback = [ui, arabicText];

  /// When the app language is Arabic, interface text uses the phone's own
  /// Arabic font (Noto Naskh Arabic on Android), like the owner's Janaazo
  /// app (owner request). Religious Arabic text keeps [arabicText].
  static String? uiFor({required bool arabic}) => arabic ? null : ui;
  static List<String>? fallbackFor({required bool arabic}) =>
      arabic ? null : fallback;
}

/// Type scale (sizes at 100% text scale). Body text is never below 18
/// and secondary text never below 14 (REQUIREMENTS NFR-A11Y-01).
abstract final class AppTypography {
  static TextTheme textTheme({
    required Color primary,
    required Color secondary,
    double lineHeight = 1.0,
    double minHeight = 0,
    bool arabicScript = false,
  }) {
    TextStyle s(double size, FontWeight weight, double h, Color color) =>
        TextStyle(
          fontFamily: AppFonts.uiFor(arabic: arabicScript),
          fontFamilyFallback: AppFonts.fallbackFor(arabic: arabicScript),
          fontSize: size,
          fontWeight: weight,
          height: math.max(h * lineHeight, minHeight),
          color: color,
          letterSpacing: 0,
        );

    return TextTheme(
      displaySmall: s(
        32,
        FontWeight.w700,
        1.25,
        primary,
      ), // splash / hero titles
      headlineMedium: s(
        28,
        FontWeight.w700,
        1.3,
        primary,
      ), // big screen titles ("Nooca Xajka")
      headlineSmall: s(24, FontWeight.w700, 1.3, primary), // screen titles
      titleLarge: s(22, FontWeight.w700, 1.3, primary), // app bar, card titles
      titleMedium: s(19, FontWeight.w600, 1.4, primary), // list item titles
      titleSmall: s(17, FontWeight.w600, 1.4, primary), // section labels
      bodyLarge: s(18, FontWeight.w400, 1.55, primary), // body text
      bodyMedium: s(16, FontWeight.w400, 1.5, secondary), // supporting text
      bodySmall: s(
        14,
        FontWeight.w400,
        1.45,
        secondary,
      ), // captions, minimum size
      labelLarge: s(18, FontWeight.w600, 1.2, primary), // buttons
      labelMedium: s(
        16,
        FontWeight.w600,
        1.2,
        primary,
      ), // chips, segmented control
      labelSmall: s(14, FontWeight.w600, 1.2, secondary), // nav labels, badges
    );
  }

  /// Arabic religious text (Quran, duas, hadith). Larger and taller lines.
  static TextStyle arabic({
    double size = 28,
    FontWeight weight = FontWeight.w400,
    Color? color,
  }) => TextStyle(
    fontFamily: AppFonts.arabicText,
    fontFamilyFallback: const [AppFonts.ui],
    fontSize: size,
    fontWeight: weight,
    height: 1.9,
    color: color,
  );

  /// The big counter number ("4 / 7").
  static TextStyle counter(Color color) => TextStyle(
    fontFamily: AppFonts.ui,
    fontSize: 64,
    fontWeight: FontWeight.w700,
    height: 1.1,
    color: color,
    fontFeatures: const [FontFeature.tabularFigures()],
  );
}
