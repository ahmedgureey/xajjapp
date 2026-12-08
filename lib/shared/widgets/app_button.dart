import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';

enum AppButtonVariant {
  /// Filled green: the main action ("Xiga", "Bilow", "Sii wad").
  primary,

  /// Outlined on surface: the alternative action ("Ka bood").
  secondary,

  /// Filled grey: low-emphasis actions ("Dib u bilow").
  neutral,
}

/// Standard button. 56 dp high, text wraps instead of overflowing.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expand = true,
  });

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.neutral({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expand = true,
  }) : variant = AppButtonVariant.neutral;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  /// Full width when true (the default on mobile screens).
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final Widget content = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: AppSizes.iconMd),
          const SizedBox(width: AppSpacing.xs),
        ],
        Flexible(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
            child: Text(label, textAlign: TextAlign.center, softWrap: true),
          ),
        ),
      ],
    );

    final Widget button = switch (variant) {
      AppButtonVariant.primary => FilledButton(
        onPressed: onPressed,
        child: content,
      ),
      AppButtonVariant.secondary => OutlinedButton(
        onPressed: onPressed,
        child: content,
      ),
      AppButtonVariant.neutral => FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: p.neutralButton,
          foregroundColor: p.onNeutralButton,
        ),
        child: content,
      ),
    };
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }
}
