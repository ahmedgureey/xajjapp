import 'package:flutter/material.dart';

import '../../../core/content/content_models.dart';
import '../../../core/theme/design_tokens.dart';
import '../../../l10n/l10n.dart';
import '../../../shared/widgets/widgets.dart';

/// S30b Religious sources: the sources recorded in
/// `religious_sources.json`, with the visibility rules of every other
/// record (production shows approved sources only).
class SourcesScreen extends StatelessWidget {
  const SourcesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    return AppScrollPage(
      screenId: 'S30b',
      title: l10n.aboutSources,
      children: [
        Text(l10n.sourcesIntro, style: Theme.of(context).textTheme.bodyLarge),
        const SizedBox(height: AppSpacing.md),
        ContentBuilder(
          builder: (context, content) {
            final List<ReligiousSource> sources = [
              for (final ReligiousSource s in content.bundle.sources.values)
                if (content.isVisible(s.id, s.review)) s,
            ];
            if (sources.isEmpty) {
              return InfoNote(
                key: const ValueKey('sources-empty'),
                text: l10n.sourcesEmpty,
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final ReligiousSource s in sources) ...[
                  AppListCard(
                    key: ValueKey('source-${s.id}'),
                    leading: const Icon(AppIcons.sources),
                    title: s.title.pick(locale) ?? s.id,
                    subtitle: [
                      s.author.pick(locale),
                      s.edition,
                    ].whereType<String>().join(' · '),
                    badge: content.needsLabel(s.review)
                        ? const ReviewStatusLabel()
                        : null,
                    showChevron: false,
                  ),
                  const ListGap(),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}

/// S31 Content verification: the real review state of the bundled
/// content, read from the data. It never names reviewers who are not
/// recorded and never claims an approval that is not recorded.
class VerificationScreen extends StatelessWidget {
  const VerificationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S31',
      title: l10n.aboutVerification,
      children: [
        ContentBuilder(
          builder: (context, content) {
            final int total = content.report.items.length;
            final int approved = content.report.items
                .where((i) => content.policy.isApproved(i.review))
                .length;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppListCard(
                  key: const ValueKey('verify-status'),
                  leading: const Icon(AppIcons.pendingReview),
                  title: l10n.verifyStatusTitle,
                  description: l10n.verifyStatusBody,
                  showChevron: false,
                ),
                const ListGap(),
                AppListCard(
                  key: const ValueKey('verify-counts'),
                  leading: const Icon(AppIcons.verification),
                  title: l10n.verifyApprovedCount(approved, total),
                  subtitle: l10n.verifyReviewerCount(
                    content.bundle.reviewers.length,
                  ),
                  showChevron: false,
                ),
                const ListGap(),
                AppListCard(
                  leading: const Icon(AppIcons.info),
                  title: l10n.verifyProcessTitle,
                  description: l10n.verifyProcessBody,
                  showChevron: false,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// S30c Audio, illustrations and fonts: credits read from the data
/// (`illustrations.json`, `audio_manifest.json`) and the bundled font
/// licences. Nothing here is typed by hand except the font names.
class AcknowledgmentsScreen extends StatelessWidget {
  const AcknowledgmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    return AppScrollPage(
      screenId: 'S30c',
      title: l10n.aboutAcknowledgments,
      children: [
        ContentBuilder(
          builder: (context, content) {
            final List<Illustration> pictures = content
                .bundle
                .illustrations
                .values
                .toList();
            final Set<String> licences = {
              for (final Illustration i in pictures)
                [
                  i.source.license,
                  i.source.rightsHolder,
                ].whereType<String>().join(' — '),
            };
            final List<AudioRecord> audio = content.bundle.audio.values
                .toList();
            final Set<String> audioCredits = {
              for (final AudioRecord a in audio)
                [
                  a.license.type,
                  a.license.holder,
                ].whereType<String>().join(' — '),
            };
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppListCard(
                  key: const ValueKey('ack-illustrations'),
                  leading: const Icon(AppIcons.illustration),
                  title: l10n.ackIllustrationsTitle,
                  subtitle: l10n.ackIllustrationsCount(pictures.length),
                  description: licences.join('\n'),
                  showChevron: false,
                ),
                const ListGap(),
                AppListCard(
                  key: const ValueKey('ack-audio'),
                  leading: const Icon(AppIcons.audio),
                  title: l10n.ackAudioTitle,
                  subtitle: audio.isEmpty
                      ? null
                      : l10n.ackAudioCount(audio.length),
                  description: audio.isEmpty
                      ? l10n.ackAudioNone
                      : audioCredits.join('\n'),
                  showChevron: false,
                ),
                const ListGap(),
                AppListCard(
                  key: const ValueKey('ack-fonts'),
                  leading: const Icon(AppIcons.font),
                  title: l10n.ackFontsTitle,
                  description: l10n.ackFontsBody,
                  showChevron: false,
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
