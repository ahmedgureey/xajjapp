import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../core/content/content_types.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S16 Duas of one category. Duas from the content files are listed with
/// their review label. A category with none yet shows sample cards (dev
/// channel only; never in production) that are labelled "SAMPLE — NOT APPROVED CONTENT" on every card. Phase 11
/// adds the category note, each dua's kind and, only when a recording is
/// bundled, an audio mark.
class DuaListScreen extends StatelessWidget {
  const DuaListScreen({super.key, required this.category});

  final String category;

  /// Number of layout-only sample cards per empty category.
  static const int sampleCount = 3;

  static String sampleId(String category, int number) =>
      '${category}_sample_$number';

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return ContentBuilder(
      builder: (context, content) {
        final List<Dua> duas = content.duasIn(category);
        final String? note = content.duaCategory(category)?.note.pick(locale);
        return AppScrollPage(
          screenId: 'S16',
          title: l10n.duaCategory(category),
          children: [
            if (duas.isEmpty)
              const PendingNotice.content()
            else
              const DraftContentNotice(),
            if (note != null && duas.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              InfoNote(key: const ValueKey('dua-category-note'), text: note),
            ],
            const SizedBox(height: AppSpacing.md),
            for (final Dua d in duas) ...[
              AppListCard(
                key: ValueKey('dua-${d.id}'),
                leading: const SvgIconBadge('duas'),
                title: d.title.pick(locale) ?? d.id,
                subtitle: l10n.duaKind(d.kind ?? ''),
                description: content.needsLabel(d.review)
                    ? l10n.draftNotReviewed
                    : null,
                // The audio mark appears only when a recording is bundled.
                trailing: content.audioFor(d) == null
                    ? null
                    : Icon(
                        AppIcons.audio,
                        key: ValueKey('dua-has-audio-${d.id}'),
                        color: context.palette.textSecondary,
                      ),
                onTap: () => context.push(AppRoutes.dua(d.id)),
              ),
              const ListGap(),
            ],
            // Phase 20: sample cards are layout-only and never appear in a
            // production build; there the pending notice above is enough.
            if (duas.isEmpty &&
                content.policy.channel != PublicationChannel.prod)
              for (int n = 1; n <= sampleCount; n++) ...[
                AppListCard(
                  key: ValueKey('dua-sample-$n'),
                  leading: const Icon(AppIcons.duas),
                  title: l10n.duaSampleTitle(n),
                  subtitle: l10n.placeholderSampleLabel,
                  onTap: () =>
                      context.push(AppRoutes.dua(sampleId(category, n))),
                ),
                const ListGap(),
              ],
          ],
        );
      },
    );
  }
}
