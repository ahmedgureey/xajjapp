import 'package:flutter/material.dart';

/// Light and dark theme infrastructure.
///
/// Placeholder values only. The real design tokens, typography and
/// bundled fonts arrive in Phase 03 (Design system & theming).
abstract final class AppTheme {
  static const Color _seed = Color(0xFF0F6B5C);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final ColorScheme scheme = ColorScheme.fromSeed(
      seedColor: _seed,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }
}
