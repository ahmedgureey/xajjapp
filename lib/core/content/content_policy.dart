/// Publication rules: what may be shown, in which channel and language.
/// docs/CONTENT_VERIFICATION_GUIDELINES.md explains the human process
/// behind these checks.
library;

import 'content_models.dart';
import 'content_types.dart';

class ContentPolicy {
  const ContentPolicy(this.channel, this.reviewers);

  /// Decision D-06: two sharia reviewers approve every religious record.
  static const int requiredShariaApprovals = 2;

  /// Decision D-06: one language reviewer per translation.
  static const int requiredLanguageApprovals = 1;

  final PublicationChannel channel;
  final Map<String, Reviewer> reviewers;

  bool _qualified(Approval a, ReviewerRole role, {String? locale}) {
    final Reviewer? r = reviewers[a.reviewerId];
    if (r == null || !r.active || !r.roles.contains(role)) return false;
    if (a.role != role || a.date == null) return false;
    if (locale != null &&
        !(a.locales.contains(locale) && r.locales.contains(locale))) {
      return false;
    }
    return true;
  }

  /// Distinct qualified sharia reviewers who approved the current revision.
  int shariaApprovals(Review review) => review.current
      .where((a) => _qualified(a, ReviewerRole.sharia))
      .map((a) => a.reviewerId)
      .toSet()
      .length;

  int languageApprovals(Review review, String locale) => review.current
      .where((a) => _qualified(a, ReviewerRole.language, locale: locale))
      .map((a) => a.reviewerId)
      .toSet()
      .length;

  /// A record is fully approved: status `approved` and the quorum of
  /// qualified approvals for its current revision.
  bool isApproved(Review review) =>
      review.status == ReviewStatus.approved &&
      shariaApprovals(review) >= requiredShariaApprovals;

  /// A translation is approved for [locale] (its own review, by a language
  /// reviewer of that language).
  bool isTranslationApproved(Translation t, String locale) =>
      t.text != null &&
      t.review.status == ReviewStatus.approved &&
      languageApprovals(t.review, locale) >= requiredLanguageApprovals;

  /// May the record be shown in this channel?
  ///
  /// * prod: only fully approved records.
  /// * dev: everything except rejected records, shown with the draft label.
  bool isVisible(Review review) => switch (channel) {
    PublicationChannel.prod => isApproved(review),
    PublicationChannel.dev => review.status != ReviewStatus.rejected,
  };

  bool isTranslationVisible(Translation t, String locale) => switch (channel) {
    PublicationChannel.prod => isTranslationApproved(t, locale),
    PublicationChannel.dev =>
      t.text != null && t.review.status != ReviewStatus.rejected,
  };

  /// Chooses the translation to show for [locale] (decision D-14):
  /// * Arabic UI: no translation; the original Arabic is shown alone.
  /// * the requested language if visible;
  /// * else Somali, marked as a fallback;
  /// * else nothing (the UI shows "translation pending").
  ResolvedTranslation? translationFor(
    Map<String, Translation> translations,
    String locale,
  ) {
    if (locale == ContentLocales.ar) return null;
    final Translation? wanted = translations[locale];
    if (wanted != null && isTranslationVisible(wanted, locale)) {
      return ResolvedTranslation(
        text: wanted.text!,
        locale: locale,
        isFallback: false,
        approved: isTranslationApproved(wanted, locale),
      );
    }
    final Translation? so = translations[ContentLocales.so];
    if (locale != ContentLocales.so &&
        so != null &&
        isTranslationVisible(so, ContentLocales.so)) {
      return ResolvedTranslation(
        text: so.text!,
        locale: ContentLocales.so,
        isFallback: true,
        approved: isTranslationApproved(so, ContentLocales.so),
      );
    }
    return null;
  }
}

class ResolvedTranslation {
  const ResolvedTranslation({
    required this.text,
    required this.locale,
    required this.isFallback,
    required this.approved,
  });

  final String text;

  /// Language of [text]; differs from the requested one when [isFallback].
  final String locale;
  final bool isFallback;
  final bool approved;
}
