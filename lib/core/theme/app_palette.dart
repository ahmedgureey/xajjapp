import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Semantic colours of the design system, available through
/// `context.palette`. Light and dark values live side by side.
@immutable
class AppPalette extends ThemeExtension<AppPalette> {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.border,
    required this.borderStrong,
    required this.textPrimary,
    required this.textSecondary,
    required this.primary,
    required this.primaryPressed,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.primaryText,
    required this.gold,
    required this.onGold,
    required this.goldContainer,
    required this.onGoldContainer,
    required this.goldText,
    required this.success,
    required this.successContainer,
    required this.error,
    required this.errorContainer,
    required this.neutralButton,
    required this.onNeutralButton,
    required this.evidenceBackground,
    required this.evidenceBorder,
    required this.badgeBackground,
    required this.onBadge,
    required this.navSelected,
    required this.navUnselected,
    required this.scrim,
    required this.featureIcon,
    required this.shadow,
  });

  final Brightness brightness;

  /// Screen background (cream / near-black green).
  final Color background;

  /// Cards, sheets, list items, navigation bar.
  final Color surface;

  /// Search field, segmented-control track, progress track.
  final Color surfaceMuted;
  final Color border;
  final Color borderStrong;
  final Color textPrimary;
  final Color textSecondary;

  /// Filled buttons, selected items, Xaj tile.
  final Color primary;
  final Color primaryPressed;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;

  /// Green used for text and icons on [background]/[surface].
  final Color primaryText;

  /// Accent: + counter button, gold rings, location pins.
  final Color gold;
  final Color onGold;

  /// Cumro tile.
  final Color goldContainer;
  final Color onGoldContainer;

  /// Gold used for text and icons on [background]/[surface].
  final Color goldText;
  final Color success;
  final Color successContainer;
  final Color error;
  final Color errorContainer;

  /// "Dib u bilow" (reset) style button.
  final Color neutralButton;
  final Color onNeutralButton;
  final Color evidenceBackground;
  final Color evidenceBorder;
  final Color badgeBackground;
  final Color onBadge;
  final Color navSelected;
  final Color navUnselected;

  /// Overlay colour for text placed on artwork (Home hero, Xaj/Cumro cards).
  final Color scrim;

  /// Main colour of the Home feature icons (SVG currentColor).
  final Color featureIcon;
  final Color shadow;

  bool get isDark => brightness == Brightness.dark;

  /// Text and icons on a [success] fill (Phase 18: white failed on the
  /// light dark-mode green).
  Color get onSuccess => isDark ? background : onPrimary;

  /// Text and icons on an [error] fill.
  Color get onError => isDark ? background : onPrimary;

  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    background: AppColors.cream50,
    surface: AppColors.white,
    surfaceMuted: AppColors.cream100,
    border: AppColors.sand200,
    borderStrong: AppColors.sand300,
    textPrimary: AppColors.ink900,
    textSecondary: AppColors.ink600,
    primary: AppColors.green700,
    primaryPressed: AppColors.green800,
    onPrimary: Colors.white,
    primaryContainer: AppColors.green50,
    onPrimaryContainer: AppColors.green700,
    primaryText: AppColors.green600,
    gold: AppColors.gold600,
    onGold: AppColors.ink900,
    goldContainer: AppColors.gold100,
    onGoldContainer: AppColors.ink900,
    goldText: AppColors.gold700,
    success: AppColors.success700,
    successContainer: AppColors.successTintLight,
    error: AppColors.error700,
    errorContainer: AppColors.errorTintLight,
    neutralButton: AppColors.grey600,
    onNeutralButton: Colors.white,
    evidenceBackground: AppColors.parchmentLight,
    evidenceBorder: AppColors.parchmentBorderLight,
    badgeBackground: AppColors.badgeLight,
    onBadge: AppColors.onBadgeLight,
    navSelected: AppColors.green700,
    navUnselected: AppColors.ink600,
    scrim: AppColors.scrim,
    featureIcon: AppColors.green700,
    shadow: AppColors.shadowLight,
  );

  /// "Bunni" (sepia): the light palette on warm paper with brown ink, for
  /// long reading. Brand green and gold are unchanged.
  static const AppPalette sepia = AppPalette(
    brightness: Brightness.light,
    background: AppColors.sepia50,
    surface: AppColors.sepia25,
    surfaceMuted: AppColors.sepia100,
    border: AppColors.sepia200,
    borderStrong: AppColors.sepia300,
    textPrimary: AppColors.sepiaInk900,
    textSecondary: AppColors.sepiaInk600,
    primary: AppColors.green700,
    primaryPressed: AppColors.green800,
    onPrimary: Colors.white,
    primaryContainer: AppColors.green50,
    onPrimaryContainer: AppColors.green700,
    primaryText: AppColors.green700,
    gold: AppColors.gold600,
    onGold: AppColors.ink900,
    goldContainer: AppColors.gold100,
    onGoldContainer: AppColors.ink900,
    goldText: AppColors.gold700,
    success: AppColors.success700,
    successContainer: AppColors.successTintLight,
    error: AppColors.error700,
    errorContainer: AppColors.errorTintLight,
    neutralButton: AppColors.grey600,
    onNeutralButton: Colors.white,
    evidenceBackground: AppColors.parchmentLight,
    evidenceBorder: AppColors.parchmentBorderLight,
    badgeBackground: AppColors.badgeLight,
    onBadge: AppColors.onBadgeLight,
    navSelected: AppColors.green700,
    navUnselected: AppColors.sepiaInk600,
    scrim: AppColors.scrim,
    featureIcon: AppColors.green700,
    shadow: AppColors.shadowLight,
  );

  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    background: AppColors.night950,
    surface: AppColors.night900,
    surfaceMuted: AppColors.night800,
    border: AppColors.night700,
    borderStrong: AppColors.night600,
    textPrimary: AppColors.mist50,
    textSecondary: AppColors.mist300,
    primary: AppColors.green600,
    primaryPressed: AppColors.green700,
    onPrimary: Colors.white,
    primaryContainer: AppColors.successTintDark,
    onPrimaryContainer: AppColors.green300,
    primaryText: AppColors.green300,
    gold: AppColors.gold300,
    onGold: AppColors.night950,
    goldContainer: AppColors.gold200,
    onGoldContainer: AppColors.night950,
    goldText: AppColors.gold300,
    success: AppColors.success300,
    successContainer: AppColors.successTintDark,
    error: AppColors.error300,
    errorContainer: AppColors.errorTintDark,
    neutralButton: AppColors.night700,
    onNeutralButton: AppColors.mist50,
    evidenceBackground: AppColors.parchmentDark,
    evidenceBorder: AppColors.parchmentBorderDark,
    badgeBackground: AppColors.badgeDark,
    onBadge: AppColors.onBadgeDark,
    navSelected: AppColors.gold300,
    navUnselected: AppColors.mist300,
    scrim: AppColors.scrim,
    featureIcon: AppColors.green300,
    shadow: AppColors.transparent,
  );

  /// The high-contrast variant: stronger secondary text, borders,
  /// unselected navigation and accent text. Brand hues are unchanged.
  AppPalette highContrast() => isDark
      ? _with(
          background: AppColors.hcNight1000,
          textPrimary: AppColors.hcWhite,
          textSecondary: AppColors.mist50,
          border: AppColors.hcBorderDark,
          borderStrong: AppColors.hcBorderStrongDark,
          goldText: AppColors.gold200,
          primaryText: AppColors.green300,
          navUnselected: AppColors.mist50,
        )
      : _with(
          textSecondary: AppColors.hcInk700,
          border: AppColors.hcBorderLight,
          borderStrong: AppColors.hcBorderStrongLight,
          goldText: AppColors.hcGoldTextLight,
          primaryText: AppColors.green700,
          navUnselected: AppColors.hcInk700,
        );

  AppPalette _with({
    Color? background,
    Color? textPrimary,
    Color? textSecondary,
    Color? border,
    Color? borderStrong,
    Color? goldText,
    Color? primaryText,
    Color? navUnselected,
  }) => AppPalette(
    brightness: brightness,
    background: background ?? this.background,
    surface: surface,
    surfaceMuted: surfaceMuted,
    border: border ?? this.border,
    borderStrong: borderStrong ?? this.borderStrong,
    textPrimary: textPrimary ?? this.textPrimary,
    textSecondary: textSecondary ?? this.textSecondary,
    primary: primary,
    primaryPressed: primaryPressed,
    onPrimary: onPrimary,
    primaryContainer: primaryContainer,
    onPrimaryContainer: onPrimaryContainer,
    primaryText: primaryText ?? this.primaryText,
    gold: gold,
    onGold: onGold,
    goldContainer: goldContainer,
    onGoldContainer: onGoldContainer,
    goldText: goldText ?? this.goldText,
    success: success,
    successContainer: successContainer,
    error: error,
    errorContainer: errorContainer,
    neutralButton: neutralButton,
    onNeutralButton: onNeutralButton,
    evidenceBackground: evidenceBackground,
    evidenceBorder: evidenceBorder,
    badgeBackground: badgeBackground,
    onBadge: onBadge,
    navSelected: navSelected,
    navUnselected: navUnselected ?? this.navUnselected,
    scrim: scrim,
    featureIcon: featureIcon,
    shadow: shadow,
  );

  @override
  AppPalette copyWith() => this;

  /// Palettes switch instantly; no blended in-between colours.
  @override
  AppPalette lerp(AppPalette? other, double t) =>
      (other == null || t < 0.5) ? this : other;
}

extension AppPaletteContext on BuildContext {
  AppPalette get palette =>
      Theme.of(this).extension<AppPalette>() ?? AppPalette.light;
}
