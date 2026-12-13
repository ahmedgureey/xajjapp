import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

/// Builds light and dark [ThemeData] from the design tokens.
/// Material component themes are configured here, so screens and widgets
/// don't need hardcoded styles.
abstract final class AppTheme {
  static ThemeData light() => build(AppPalette.light);
  static ThemeData dark() => build(AppPalette.dark);

  /// The theme for the user's accessibility choices (Phase 16):
  /// [highContrast] uses the stronger palette, [readable] adds line
  /// spacing and shows secondary text in the primary text colour,
  /// [reduceMotion] replaces page transitions with an instant switch,
  /// [sepia] uses the warm "Bunni" palette for the light theme.
  static ThemeData of(
    Brightness brightness, {
    bool highContrast = false,
    bool readable = false,
    bool reduceMotion = false,
    bool arabicScript = false,
    bool sepia = false,
  }) {
    final AppPalette base = brightness == Brightness.dark
        ? AppPalette.dark
        : sepia
        ? AppPalette.sepia
        : AppPalette.light;
    return build(
      highContrast ? base.highContrast() : base,
      readable: readable,
      reduceMotion: reduceMotion,
      arabicScript: arabicScript,
    );
  }

  /// Page transitions for reduced motion: the new page appears at once.
  static final PageTransitionsTheme instantTransitions = PageTransitionsTheme(
    builders: {
      for (final TargetPlatform t in TargetPlatform.values)
        t: const _NoTransitionsBuilder(),
    },
  );

  static ThemeData build(
    AppPalette p, {
    bool readable = false,
    bool reduceMotion = false,
    bool arabicScript = false,
  }) {
    final TextTheme text = AppTypography.textTheme(
      primary: p.textPrimary,
      secondary: readable ? p.textPrimary : p.textSecondary,
      lineHeight: readable ? AppSizes.readableLineHeight : 1.0,
      minHeight: arabicScript ? AppSizes.arabicMinLineHeight : 0,
      arabicScript: arabicScript,
    );
    final ColorScheme scheme = ColorScheme(
      brightness: p.brightness,
      primary: p.primary,
      onPrimary: p.onPrimary,
      primaryContainer: p.primaryContainer,
      onPrimaryContainer: p.onPrimaryContainer,
      secondary: p.gold,
      onSecondary: p.onGold,
      secondaryContainer: p.goldContainer,
      onSecondaryContainer: p.onGoldContainer,
      tertiary: p.success,
      onTertiary: p.onPrimary,
      error: p.error,
      onError: p.isDark ? p.background : p.onPrimary,
      errorContainer: p.errorContainer,
      onErrorContainer: p.textPrimary,
      surface: p.surface,
      onSurface: p.textPrimary,
      onSurfaceVariant: p.textSecondary,
      surfaceContainerLowest: p.surface,
      surfaceContainerLow: p.surface,
      surfaceContainer: p.surface,
      surfaceContainerHigh: p.surfaceMuted,
      surfaceContainerHighest: p.surfaceMuted,
      outline: p.borderStrong,
      outlineVariant: p.border,
      shadow: p.shadow,
      scrim: const Color(0x99000000),
      surfaceTint: Colors.transparent,
    );

    const RoundedRectangleBorder buttonShape = RoundedRectangleBorder(
      borderRadius: AppRadius.mdAll,
    );
    const Size buttonMinSize = Size(
      AppSizes.minTouchTarget,
      AppSizes.buttonHeight,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: p.brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: p.background,
      canvasColor: p.background,
      fontFamily: AppFonts.uiFor(arabic: arabicScript),
      fontFamilyFallback: AppFonts.fallbackFor(arabic: arabicScript),
      textTheme: text,
      extensions: [p],
      materialTapTargetSize: MaterialTapTargetSize.padded,
      pageTransitionsTheme: reduceMotion ? instantTransitions : null,
      visualDensity: VisualDensity.standard,
      dividerTheme: DividerThemeData(color: p.border, thickness: 1, space: 1),
      iconTheme: IconThemeData(color: p.textPrimary, size: AppSizes.iconMd),
      appBarTheme: AppBarTheme(
        backgroundColor: p.background,
        foregroundColor: p.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
        titleTextStyle: text.titleLarge,
        iconTheme: IconThemeData(color: p.textPrimary, size: AppSizes.iconMd),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        elevation: 0,
        height: AppSizes.navBarHeight,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => text.labelSmall!.copyWith(
            color: states.contains(WidgetState.selected)
                ? p.navSelected
                : p.navUnselected,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: AppSizes.iconLg,
            color: states.contains(WidgetState.selected)
                ? p.navSelected
                : p.navUnselected,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: p.primary,
          foregroundColor: p.onPrimary,
          disabledBackgroundColor: p.surfaceMuted,
          disabledForegroundColor: p.textSecondary,
          minimumSize: buttonMinSize,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: buttonShape,
          textStyle: text.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: p.textPrimary,
          backgroundColor: p.surface,
          minimumSize: buttonMinSize,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
          shape: buttonShape,
          side: BorderSide(color: p.borderStrong),
          textStyle: text.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: p.primaryText,
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
          textStyle: text.labelMedium,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppSizes.minTouchTarget,
            AppSizes.minTouchTarget,
          ),
          foregroundColor: p.textPrimary,
        ),
      ),
      cardTheme: CardThemeData(
        color: p.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.lgAll,
          side: BorderSide(color: p.border),
        ),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: p.primaryText,
        textColor: p.textPrimary,
        titleTextStyle: text.titleMedium,
        subtitleTextStyle: text.bodyMedium,
        minVerticalPadding: AppSpacing.sm,
        minTileHeight: AppSizes.listItemMinHeight,
        contentPadding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.md,
        ),
        selectedColor: p.primaryText,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: p.surfaceMuted,
        hintStyle: text.bodyLarge!.copyWith(color: p.textSecondary),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: const OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: p.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadius.pillAll,
          borderSide: BorderSide(color: p.primary, width: 2),
        ),
        prefixIconColor: p.textSecondary,
        suffixIconColor: p.textSecondary,
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? p.primary
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(p.onPrimary),
        side: BorderSide(color: p.borderStrong, width: 2),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(4)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: p.success,
        linearTrackColor: p.surfaceMuted,
        circularTrackColor: p.surfaceMuted,
        linearMinHeight: 8,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: p.primary,
        inactiveTrackColor: p.surfaceMuted,
        thumbColor: p.primary,
        overlayColor: p.primary.withValues(alpha: 0.12),
        trackHeight: 6,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.xlAll),
        titleTextStyle: text.titleLarge,
        contentTextStyle: text.bodyLarge,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: p.surface,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        dragHandleColor: p.borderStrong,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppRadius.xl),
          ),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: p.textPrimary,
        contentTextStyle: text.bodyLarge!.copyWith(color: p.background),
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.mdAll),
      ),
    );
  }
}

/// Pages appear at once (reduced motion).
class _NoTransitionsBuilder extends PageTransitionsBuilder {
  const _NoTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => child;
}
