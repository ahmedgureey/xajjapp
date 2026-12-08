import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';

/// Base card: surface colour, 16 dp radius, hairline border, subtle shadow
/// in light mode only. Tappable when [onTap] is set (with ink ripple).
class AppSurface extends StatelessWidget {
  const AppSurface({
    super.key,
    required this.child,
    this.onTap,
    this.padding = AppSpacing.cardPadding,
    this.color,
    this.borderColor,
    this.radius = AppRadius.lgAll,
    this.semanticLabel,
    this.semanticSelected,
    this.inMutuallyExclusiveGroup,
  });

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final BorderRadius radius;
  final String? semanticLabel;

  /// Selected state for screen readers (radio-style option lists).
  final bool? semanticSelected;
  final bool? inMutuallyExclusiveGroup;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Widget body = Padding(padding: padding, child: child);
    return Semantics(
      label: semanticLabel,
      button: onTap != null,
      selected: semanticSelected,
      inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: radius,
          boxShadow: AppShadows.card(p),
        ),
        child: Material(
          color: color ?? p.surface,
          shape: RoundedRectangleBorder(
            borderRadius: radius,
            side: BorderSide(color: borderColor ?? p.border),
          ),
          clipBehavior: Clip.antiAlias,
          child: onTap == null ? body : InkWell(onTap: onTap, child: body),
        ),
      ),
    );
  }
}
