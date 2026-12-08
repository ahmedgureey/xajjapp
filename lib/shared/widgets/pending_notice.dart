import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'review_status_label.dart';

enum _PendingKind { content, feature }

/// Notice that marks unfinished parts of the app, so placeholder layout is
/// never mistaken for approved religious content (REQUIREMENTS RC-05).
///
/// * [PendingNotice.content]: religious text (steps, evidence, duas) not
///   yet reviewed. Carries the "DRAFT — NOT REVIEWED" label.
/// * [PendingNotice.feature]: an app feature built in a later phase.
class PendingNotice extends StatelessWidget {
  const PendingNotice.content({super.key}) : _kind = _PendingKind.content;
  const PendingNotice.feature({super.key}) : _kind = _PendingKind.feature;

  final _PendingKind _kind;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    final bool content = _kind == _PendingKind.content;
    return Container(
      key: ValueKey(content ? 'pending-content' : 'pending-feature'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.goldContainer.withValues(alpha: p.isDark ? 0.14 : 0.55),
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: p.evidenceBorder),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            content ? AppIcons.pendingReview : AppIcons.pendingFeature,
            color: p.goldText,
            size: AppSizes.iconMd,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  content ? l10n.contentPendingTitle : l10n.pendingFeatureTitle,
                  style: t.titleSmall,
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  content ? l10n.contentPendingBody : l10n.pendingFeatureBody,
                  style: t.bodyMedium!.copyWith(color: p.textSecondary),
                ),
                if (content) ...[
                  const SizedBox(height: AppSpacing.xs),
                  const ReviewStatusLabel(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// A titled block whose text is not written yet: a muted box with a
/// short "will be added" line. Used for overview, steps, evidence, Arabic
/// text, translation and reference areas.
class PendingSection extends StatelessWidget {
  const PendingSection({super.key, this.text, this.icon});

  /// Defaults to "This section will be added after scholarly review."
  final String? text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: p.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon ?? AppIcons.pendingReview,
            color: p.textSecondary,
            size: AppSizes.iconMd,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text ?? context.l10n.sectionPending,
              style: Theme.of(context).textTheme.bodyMedium!
                  .copyWith(color: p.textSecondary),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small "Coming soon" pill for settings and features not built yet.
class ComingSoonBadge extends StatelessWidget {
  const ComingSoonBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: AppRadius.smAll,
        border: Border.all(color: p.border),
      ),
      child: Text(
        context.l10n.comingSoon,
        style: Theme.of(context).textTheme.labelSmall!
            .copyWith(color: p.textSecondary),
      ),
    );
  }
}
