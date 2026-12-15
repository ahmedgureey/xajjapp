import 'package:flutter/material.dart';

import '../../core/content/content_models.dart';
import '../../core/content/content_policy.dart';
import '../../core/content/content_repository.dart';
import '../../core/content/content_types.dart';
import '../../core/state/app_scope.dart';
import '../../core/theme/design_tokens.dart';
import '../../l10n/l10n.dart';
import 'app_top_bar.dart';
import 'arabic_text.dart';
import 'bookmark_button.dart';
import 'review_status_label.dart';

/// One evidence record from the content repository: original Arabic,
/// translation of the meaning, verifiable reference, hadith grading, and
/// expandable scholarly differences and explanation.
///
/// Every text comes from `assets/data/`. The widget never supplies
/// religious wording of its own (REQUIREMENTS §7.1). Same parchment style
/// as [EvidenceCard].
class EvidenceView extends StatelessWidget {
  const EvidenceView({
    super.key,
    required this.evidence,
    required this.content,
    this.ruling,
    this.showBookmark = true,
    this.stepId,
  });

  /// The step page this is shown on: picks the piece of a long narration
  /// that concerns this step ([Evidence.excerptFor]).
  final String? stepId;

  /// S11 has the bookmark in its top bar instead.
  final bool showBookmark;

  final Evidence evidence;
  final ContentSnapshot content;

  /// The ruling of the step this evidence supports. Kept for callers; the
  /// scholarly differences section was removed at the owner's request.
  final StepRuling? ruling;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    final TextTheme t = Theme.of(context).textTheme;
    final AppLocalizations l10n = context.l10n;
    final String locale = Localizations.localeOf(context).languageCode;
    final Evidence e = evidence;
    final ResolvedTranslation? tr = content.translation(e, locale);
    final Explanation? explanation = content.explanation(e);
    final String? explanationText = explanation?.text.pick(locale);

    return Container(
      key: ValueKey('evidence-${e.id}'),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: p.evidenceBackground,
        borderRadius: AppRadius.lgAll,
        border: Border.all(color: p.evidenceBorder),
      ),
      // ExpansionTile needs a Material above it, inside the coloured box.
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Wrap(
              spacing: AppSpacing.xs,
              runSpacing: AppSpacing.xxs,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Icon(
                  AppIcons.evidence,
                  color: p.goldText,
                  size: AppSizes.iconMd,
                ),
                _Chip(
                  text: e.type == EvidenceType.hadith
                      ? l10n.evidenceTypeHadith
                      : l10n.evidenceTypeQuran,
                ),
                if (content.needsLabel(e.review)) const ReviewStatusLabel(),
              ],
            ),
            if (showBookmark)
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: BookmarkButton(
                  key: ValueKey('evidence-bookmark-${e.id}'),
                  bookmarkKey: 'evidence:${e.id}',
                ),
              ),
            if (e.arabic != null) ...[
              const SizedBox(height: AppSpacing.sm),
              _EvidenceArabic(text: e.arabic!, excerpt: e.excerptFor(stepId)),
            ],
            if (e.isExcerpt)
              Text(
                l10n.evidenceExcerpt,
                textAlign: TextAlign.center,
                style: t.labelSmall!.copyWith(color: p.textSecondary),
              ),
            // No "translation not yet approved" note: without a reviewed
            // translation only the Arabic is shown (owner's request).
            if (locale != ContentLocales.ar && tr != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                tr.text,
                key: const ValueKey('evidence-translation'),
                textAlign: TextAlign.center,
                style: t.bodyLarge,
              ),
              if (tr.isFallback) ...[
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  l10n.translationFallback,
                  key: const ValueKey('evidence-translation-fallback'),
                  textAlign: TextAlign.center,
                  style: t.bodySmall!.copyWith(color: p.textSecondary),
                ),
              ],
            ],
            const SizedBox(height: AppSpacing.xs),
            Text(
              _reference(context, e, locale),
              key: const ValueKey('evidence-reference'),
              textAlign: TextAlign.center,
              style: t.bodySmall,
            ),
            if (e.type == EvidenceType.hadith && e.grade != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                e.gradedBy == null
                    ? l10n.gradingLine(l10n.hadithGrade(e.grade!.wire))
                    : l10n.gradingLineBy(
                        l10n.hadithGrade(e.grade!.wire),
                        e.gradedBy!,
                      ),
                key: const ValueKey('evidence-grading'),
                textAlign: TextAlign.center,
                style: t.labelMedium!.copyWith(color: p.goldText),
              ),
            ],
            if (explanationText != null)
              _Expandable(
                key: const ValueKey('evidence-explanation'),
                title: l10n.explanationTitle,
                children: [
                  if (content.needsLabel(explanation!.review))
                    const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ReviewStatusLabel(),
                    ),
                  Text(explanationText, style: t.bodyMedium),
                ],
              ),
          ],
        ),
      ),
    );
  }

  /// The record's own reference in this language, else one built from the
  /// structured fields (surah/ayah, or collection, number and edition).
  String _reference(BuildContext context, Evidence e, String locale) {
    if (e.reference.has(locale)) return e.reference[locale]!;
    final AppLocalizations l10n = context.l10n;
    if (e.type == EvidenceType.quran && e.surah != null) {
      final int? a = e.ayahStart, b = e.ayahEnd;
      final String ayah = a == b || b == null ? '$a' : '$a–$b';
      return l10n.quranReference('${e.surah}', ayah);
    }
    if (e.type == EvidenceType.hadith && e.collection != null) {
      final ReligiousSource? src = content.source(e.sourceId);
      return l10n.hadithReference(
        src?.title.pick(locale) ?? e.collection!.wire,
        e.number ?? '?',
        e.numberingScheme ?? '?',
      );
    }
    return e.reference.pick(locale) ?? e.id;
  }
}

/// The Arabic wording. When the record has a piece for this page
/// ([Evidence.excerptFor]: the part that concerns it, without the chain of
/// narrators), that piece is shown first, labelled, with a button that
/// shows the whole narration (owner request). Otherwise a long narration
/// starts collapsed to a few lines. The text itself is never changed: the
/// piece is an exact part of it.
class _EvidenceArabic extends StatefulWidget {
  const _EvidenceArabic({required this.text, this.excerpt});

  final String text;
  final String? excerpt;

  /// Longer texts start collapsed.
  static const int longText = 900;
  static const int collapsedLines = 6;

  @override
  State<_EvidenceArabic> createState() => _EvidenceArabicState();
}

class _EvidenceArabicState extends State<_EvidenceArabic> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final AppLocalizations l10n = context.l10n;
    final String? piece = widget.excerpt;
    if (piece != null && piece.trim().isNotEmpty && piece != widget.text) {
      final AppPalette p = context.palette;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ArabicText(
            _open ? widget.text : piece,
            key: ValueKey(
              _open ? 'evidence-arabic-full' : 'evidence-arabic-excerpt',
            ),
            size: 26,
          ),
          if (!_open)
            Text(
              l10n.evidenceHadithPart,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.labelSmall!
                  .copyWith(color: p.textSecondary),
            ),
          Center(
            child: TextButton.icon(
              key: const ValueKey('evidence-arabic-toggle'),
              onPressed: () => setState(() => _open = !_open),
              icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
              label: Text(_open ? l10n.evidenceShowLess : l10n.evidenceShowAll),
            ),
          ),
        ],
      );
    }
    final bool long = widget.text.length > _EvidenceArabic.longText;
    if (!long) return ArabicText(widget.text, size: 26);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ArabicText(
          widget.text,
          key: const ValueKey('evidence-arabic-long'),
          size: 26,
          maxLines: _open ? null : _EvidenceArabic.collapsedLines,
        ),
        Center(
          child: TextButton.icon(
            key: const ValueKey('evidence-arabic-toggle'),
            onPressed: () => setState(() => _open = !_open),
            icon: Icon(_open ? Icons.expand_less : Icons.expand_more),
            label: Text(_open ? l10n.evidenceShowLess : l10n.evidenceShowAll),
          ),
        ),
      ],
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xs,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        borderRadius: AppRadius.smAll,
        border: Border.all(color: p.evidenceBorder),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelSmall!
            .copyWith(color: p.goldText),
      ),
    );
  }
}

class _Expandable extends StatelessWidget {
  const _Expandable({super.key, required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = context.palette;
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: const EdgeInsets.only(bottom: AppSpacing.xs),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        iconColor: p.goldText,
        collapsedIconColor: p.goldText,
        title: Text(title, style: Theme.of(context).textTheme.titleSmall),
        children: children,
      ),
    );
  }
}

class RulingPositionLine extends StatelessWidget {
  const RulingPositionLine({
    super.key,
    required this.position,
    required this.content,
  });

  final RulingPosition position;
  final ContentSnapshot content;

  @override
  Widget build(BuildContext context) {
    final String locale = Localizations.localeOf(context).languageCode;
    String label(List<LabelledItem> items, String id) =>
        items.where((i) => i.id == id).firstOrNull?.label.pick(locale) ?? id;
    final String schools = position.schools
        .map((s) => label(content.bundle.schools, s.wire))
        .join(', ');
    final String category = position.category == null
        ? '?'
        : label(content.bundle.classifications, position.category!.wire);
    final String? note = position.note.pick(locale);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            context.l10n.rulingPositionLine(schools, category),
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          if (note != null)
            Text(note, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Evidence for a step ([stepId]) or for a whole rite ([ritual]: `umrah`
/// or `hajj`), loaded from the content repository. Shows the pending
/// state while loading and when nothing may be shown yet.
class EvidenceSection extends StatelessWidget {
  const EvidenceSection({super.key, this.stepId, this.ritual, this.title})
    : assert((stepId == null) != (ritual == null));

  final String? stepId;
  final String? ritual;

  /// Optional heading, shown only when there is evidence to show.
  final String? title;

  @override
  Widget build(BuildContext context) {
    // Nothing at all (no heading, no pending box) while there is no
    // evidence to show.
    const Widget pending = SizedBox.shrink();
    return FutureBuilder<ContentSnapshot>(
      future: AppScope.of(context).content.load(),
      initialData: AppScope.of(context).content.loaded,
      builder: (context, snap) {
        final ContentSnapshot? content = snap.data;
        if (content == null) return pending;
        final List<Evidence> items = stepId != null
            ? content.evidenceForStep(stepId!)
            : content.evidenceForRitual(ritual!);
        if (items.isEmpty) return pending;
        final StepRuling? ruling = stepId == null
            ? null
            : content.rulingForStep(stepId!);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null) SectionHeader(title: title!),
            for (int i = 0; i < items.length; i++) ...[
              if (i > 0) const SizedBox(height: AppSpacing.sm),
              EvidenceView(
                evidence: items[i],
                content: content,
                ruling: ruling,
                stepId: stepId,
              ),
            ],
          ],
        );
      },
    );
  }
}
