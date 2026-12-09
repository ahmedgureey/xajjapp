import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

/// Notice that marks unfinished parts of the app, so placeholder layout is
/// never mistaken for approved religious content (REQUIREMENTS RC-05).
///
/// * [PendingNotice.content]: religious text (steps, evidence, duas) not
///   yet reviewed. Carries the "DRAFT — NOT REVIEWED" label.
/// * [PendingNotice.feature]: an app feature built in a later phase.
class PendingNotice extends StatelessWidget {
  const PendingNotice.content({super.key});
  const PendingNotice.feature({super.key});

  @override
  Widget build(BuildContext context) {
    // Hidden at the owner's request (after Phase 20). The widget is kept
    // so it can be shown again; the publication policy still hides
    // unapproved content in production builds.
    return const SizedBox.shrink();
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
    // Hidden at the owner's request (after Phase 20). The widget is kept
    // so it can be shown again; the publication policy still hides
    // unapproved content in production builds.
    return const SizedBox.shrink();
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
