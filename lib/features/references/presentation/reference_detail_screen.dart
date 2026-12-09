import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/content/content_models.dart';
import '../../../l10n/l10n.dart';
import '../../../navigation/app_routes.dart';
import '../../../shared/widgets/widgets.dart';

/// S11 One piece of evidence (verse or hadith), opened from search, Saved
/// or a link (Phase 15). Shows the same [EvidenceView] as the guides,
/// unchanged and uncut, with a bookmark button and the steps it supports.
class ReferenceDetailScreen extends StatelessWidget {
  const ReferenceDetailScreen({super.key, required this.refId});

  final String refId;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final String key = 'evidence:$refId';
    return ContentBuilder(
      builder: (context, content) {
        final Evidence? e = content.evidence(refId);
        final List<GuideStep> steps = e == null
            ? const []
            : [
                for (final String id in e.relatedStepIds)
                  if (content.step(id) case (final String _, final GuideStep s))
                    s,
              ];
        return AppScrollPage(
          screenId: 'S11',
          title: e?.reference.pick(locale) ?? l10n.screenReference(refId),
          actions: [
            if (e != null)
              BookmarkButton(
                key: const ValueKey('reference-bookmark'),
                bookmarkKey: key,
              ),
          ],
          children: [
            if (e == null)
              ContentUnavailable(bookmarkKey: key)
            else ...[
              EvidenceView(evidence: e, content: content, showBookmark: false),
              if (steps.isNotEmpty) ...[
                SectionHeader(title: l10n.relatedStepsTitle),
                for (final GuideStep s in steps) ...[
                  AppListCard(
                    key: ValueKey('reference-step-${s.id}'),
                    title: s.title.pick(locale) ?? s.id,
                    onTap: () => context.push(AppRoutes.step(s.id)),
                  ),
                  const ListGap(),
                ],
              ],
            ],
          ],
        );
      },
    );
  }
}
