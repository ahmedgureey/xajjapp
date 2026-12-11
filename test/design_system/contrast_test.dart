import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/theme/app_palette.dart';
import 'package:xajjapp/core/theme/contrast.dart';

/// WCAG 2.2: text ≥ 4.5:1; large text, icons and UI parts ≥ 3:1.
void main() {
  for (final AppPalette p in [
    AppPalette.light,
    AppPalette.dark,
    AppPalette.sepia,
  ]) {
    final String mode = p.isDark ? 'dark' : 'light';

    final Map<String, (Color, Color, double)> pairs = {
      'textPrimary on background': (p.textPrimary, p.background, 7.0),
      'textPrimary on surface': (p.textPrimary, p.surface, 7.0),
      'textSecondary on background': (p.textSecondary, p.background, 4.5),
      'textSecondary on surface': (p.textSecondary, p.surface, 4.5),
      'textSecondary on surfaceMuted': (p.textSecondary, p.surfaceMuted, 4.5),
      'onPrimary on primary': (p.onPrimary, p.primary, 4.5),
      'onGoldContainer on goldContainer': (
        p.onGoldContainer,
        p.goldContainer,
        4.5,
      ),
      'onNeutralButton on neutralButton': (
        p.onNeutralButton,
        p.neutralButton,
        4.5,
      ),
      'primaryText on surface': (p.primaryText, p.surface, 4.5),
      'goldText on evidence': (p.goldText, p.evidenceBackground, 4.5),
      'textPrimary on evidence': (p.textPrimary, p.evidenceBackground, 7.0),
      'onBadge on badge': (p.onBadge, p.badgeBackground, 4.5),
      'success on successContainer': (p.success, p.successContainer, 4.5),
      'error on errorContainer': (p.error, p.errorContainer, 4.5),
      'navSelected on surface': (p.navSelected, p.surface, 4.5),
      'navUnselected on surface': (p.navUnselected, p.surface, 4.5),
      'onGold icon on gold (large)': (p.onGold, p.gold, 3.0),
      'success icon on surface': (p.success, p.surface, 3.0),
      'onSuccess text on success': (p.onSuccess, p.success, 4.5),
      'onError icon on error': (p.onError, p.error, 3.0),
      'white text on artwork scrim': (const Color(0xFFFFFFFF), p.scrim, 4.5),
      'accent on artwork scrim': (p.gold, p.scrim, 4.5),
      'featureIcon on surface': (p.featureIcon, p.surface, 3.0),
    };

    for (final MapEntry<String, (Color, Color, double)> e in pairs.entries) {
      test('$mode: ${e.key} ≥ ${e.value.$3}:1', () {
        final double ratio = contrastRatio(e.value.$1, e.value.$2);
        expect(
          ratio,
          greaterThanOrEqualTo(e.value.$3),
          reason: '${e.key} is ${ratio.toStringAsFixed(2)}:1',
        );
      });
    }
  }
}
