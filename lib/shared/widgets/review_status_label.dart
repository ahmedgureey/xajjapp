import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

/// "DRAFT — NOT REVIEWED" marker for placeholder or unapproved content.
/// Shown on evidence, Arabic text and illustration components whenever
/// `approved` is false (REQUIREMENTS RC-05).
class ReviewStatusLabel extends StatelessWidget {
  const ReviewStatusLabel({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: p.errorContainer,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: p.error),
      ),
      child: Text(
        context.l10n.draftNotReviewed,
        style: Theme.of(context).textTheme.labelSmall!.copyWith(color: p.error),
      ),
    );
  }
}
