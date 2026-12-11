import 'package:flutter/widgets.dart';

import 'app_palette.dart';

/// 4-point spacing scale.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;

  /// Horizontal padding of every screen.
  static const double screen = 20;
  static const EdgeInsetsDirectional screenPadding =
      EdgeInsetsDirectional.symmetric(horizontal: screen);
  static const EdgeInsetsDirectional cardPadding = EdgeInsetsDirectional.all(
    md,
  );
}

abstract final class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double pill = 999;

  static const BorderRadius smAll = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdAll = BorderRadius.all(Radius.circular(md));
  static const BorderRadius lgAll = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius xlAll = BorderRadius.all(Radius.circular(xl));
  static const BorderRadius pillAll = BorderRadius.all(Radius.circular(pill));
}

abstract final class AppSizes {
  /// Smallest tappable size anywhere (REQUIREMENTS NFR-A11Y-02).
  static const double minTouchTarget = 48;
  static const double buttonHeight = 56;
  static const double listItemMinHeight = 64;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 28;
  static const double iconXl = 36;
  static const double stepBadge = 40;
  static const double counterButton = 72;
  static const double navBarHeight = 72;
  static const double ritualTileMinHeight = 128;
  static const double maxContentWidth = 640;

  /// System text scaling is respected up to this factor (NFR-A11Y-06).
  static const double maxTextScale = 2.0;

  /// Line height multiplier for "enhanced readability".
  static const double readableLineHeight = 1.15;

  /// Minimum line height for UI text when the app language is Arabic.
  /// Fully diacritized Arabic (marks above and below the letters) needs
  /// more room than Latin text so marks never touch the next line.
  static const double arabicMinLineHeight = 1.5;
}

/// Shadows are subtle and only used in light mode; dark mode relies on borders.
abstract final class AppShadows {
  static List<BoxShadow> card(AppPalette palette) => palette.isDark
      ? const []
      : [
          BoxShadow(
            color: palette.shadow,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ];
}
