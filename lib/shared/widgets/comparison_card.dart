import 'package:flutter/material.dart';

import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';

enum ComparisonKind { correct, wrong }

/// "Habka saxda ah" / "Habka khaldan" card: green or red tinted frame with
/// an icon, a title, an illustration slot and a caption. Colour is never the
/// only signal: each kind also has its own icon and title.
class ComparisonCard extends StatelessWidget {
  const ComparisonCard({
    super.key,
    required this.kind,
    required this.caption,
    required this.illustration,
    this.title,
  });

  final ComparisonKind kind;
  final String caption;

  /// Usually an [IllustrationContainer].
  final Widget illustration;
  final String? title;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final bool ok = kind == ComparisonKind.correct;
    final Color accent = ok ? p.success : p.error;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ok ? p.successContainer : p.errorContainer,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                ok ? AppIcons.correct : AppIcons.wrong,
                color: accent,
                size: AppSizes.iconLg,
              ),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Text(
                  title ??
                      (ok ? context.l10n.correctWay : context.l10n.wrongWay),
                  style: t.titleMedium!.copyWith(color: accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          illustration,
          const SizedBox(height: AppSpacing.sm),
          Text(caption, style: t.bodyLarge),
        ],
      ),
    );
  }
}
