import 'package:flutter/painting.dart';

/// Raw colour values sampled from the official design reference
/// (`docs/design/reference_ui_showcase.png`) and tuned for contrast.
/// Widgets never use these directly; they read [AppPalette] from the theme.
/// HEX values are documented in docs/DESIGN_SYSTEM.md §2.
abstract final class AppColors {
  // Brand
  static const Color green700 = Color(
    0xFF123D32,
  ); // brand primary (owner palette 2026-12-08)
  static const Color green800 = Color(0xFF0C2B23); // pressed primary
  static const Color green600 = Color(
    0xFF24634F,
  ); // brand secondary; primary in dark mode
  static const Color green300 = Color(0xFF8CCFA6); // green text/icons on dark
  /// Dark green scrim over hero artwork, for text on images.
  static const Color scrim = Color(0xFF0B231D);
  static const Color green50 = Color(0xFFE6EFEA); // primary container (light)
  static const Color gold600 = Color(
    0xFFC5A46D,
  ); // brand accent; decorative or with dark text
  static const Color gold700 = Color(0xFF8A6420); // accent text/icons on light
  static const Color gold300 = Color(0xFFC5A46D); // accent on dark
  static const Color gold100 = Color(0xFFF3EAD3); // Cumro tile (light)
  static const Color gold200 = Color(0xFFE7CB95); // Cumro tile (dark mode)

  // Neutrals — light
  static const Color cream50 = Color(
    0xFFF7F5EF,
  ); // screen background (owner palette)
  static const Color white = Color(
    0xFFFFFFFF,
  ); // cards / surface (owner palette)
  static const Color cream100 = Color(
    0xFFEFEADF,
  ); // search field, segmented track
  static const Color sand200 = Color(0xFFE5DDCC); // borders
  static const Color sand300 = Color(
    0xFFC9BEA7,
  ); // strong borders, unchecked boxes
  static const Color ink900 = Color(0xFF202B27); // primary text (owner palette)
  static const Color ink600 = Color(0xFF545E58); // secondary text
  static const Color grey600 = Color(
    0xFF5F6963,
  ); // neutral button ("Dib u bilow")

  // Neutrals — dark
  static const Color night950 = Color(0xFF0E1713);
  static const Color night900 = Color(0xFF17221D);
  static const Color night800 = Color(0xFF213029);
  static const Color night700 = Color(0xFF30413A);
  static const Color night600 = Color(0xFF465A51);
  static const Color mist50 = Color(0xFFF1EEE6);
  static const Color mist300 = Color(0xFFB8C1BB);
  static const Color grey400 = Color(0xFF8E9A93);

  // Status
  static const Color success700 = Color(0xFF276E3E);
  static const Color success300 = Color(0xFF79CC93);
  static const Color successTintLight = Color(0xFFE8F3E9);
  static const Color successTintDark = Color(0xFF1C3325);
  static const Color error700 = Color(0xFFB0302B);
  static const Color error300 = Color(0xFFF0928A);
  static const Color errorTintLight = Color(0xFFFBECEA);
  static const Color errorTintDark = Color(0xFF3A1F1C);

  // Evidence / info (warm parchment)
  static const Color parchmentLight = Color(0xFFFCF5E6);
  static const Color parchmentBorderLight = Color(0xFFEEDDB9);
  static const Color parchmentDark = Color(0xFF2A2417);
  static const Color parchmentBorderDark = Color(0xFF4D4127);

  // Sepia ("Bunni") reading theme: warm paper and brown ink.
  static const Color sepia50 = Color(0xFFF4ECD8); // background
  static const Color sepia25 = Color(0xFFFBF6EA); // cards
  static const Color sepia100 = Color(0xFFEADFC6); // tracks, fields
  static const Color sepia200 = Color(0xFFDCCBA8); // borders
  static const Color sepia300 = Color(0xFFC6B08A); // strong borders
  static const Color sepiaInk900 = Color(0xFF3B2F20); // text
  static const Color sepiaInk600 = Color(0xFF5F4D36); // secondary text

  // Step number badge
  static const Color badgeLight = Color(0xFFEFE5CF);
  static const Color onBadgeLight = Color(0xFF5A4720);
  static const Color badgeDark = Color(0xFF2C3A33);
  static const Color onBadgeDark = Color(0xFFE6D5A8);

  // High contrast (Phase 16): same hues, stronger values.
  static const Color hcInk700 = Color(0xFF2B3430); // secondary text (light)
  static const Color hcBorderLight = Color(0xFF8A7F69);
  static const Color hcBorderStrongLight = Color(0xFF4E4738);
  static const Color hcGoldTextLight = Color(0xFF6A4B12);
  static const Color hcNight1000 = Color(0xFF060C09); // background (dark)
  static const Color hcBorderDark = Color(0xFF6E8579);
  static const Color hcBorderStrongDark = Color(0xFFC9D2CC);
  static const Color hcWhite = Color(0xFFFFFFFF);

  static const Color shadowLight = Color(0x141E2A23);
  static const Color transparent = Color(0x00000000);
}
