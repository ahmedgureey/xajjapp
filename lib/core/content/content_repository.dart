/// Loads the bundled religious content once and answers the questions the
/// screens ask: evidence for a step, translation for a language, what may be
/// shown in this build. Offline only: every file comes from the asset bundle.
library;

import '../config/app_config.dart';
import '../data/asset_json_loader.dart';
import 'content_bundle.dart';
import 'content_models.dart';
import 'content_policy.dart';
import 'content_types.dart';
import 'content_validator.dart';
import 'merged_topics.dart';

PublicationChannel publicationChannelOf(ContentChannel c) => switch (c) {
  ContentChannel.dev => PublicationChannel.dev,
  ContentChannel.prod => PublicationChannel.prod,
};

class ContentRepository {
  ContentRepository(this._loader, {PublicationChannel? channel})
    : channel = channel ?? publicationChannelOf(AppConfig.contentChannel);

  final AssetJsonLoader _loader;
  final PublicationChannel channel;
  Future<ContentSnapshot>? _snapshot;

  /// The snapshot once [load] has finished (screens opened later build
  /// with it at once, without a loading frame).
  ContentSnapshot? loaded;

  /// Loads, parses and validates every file (once; later calls reuse it).
  /// A failed load is not cached (Phase 19, BUG-008), so Retry can try
  /// again instead of keeping every content screen on its placeholder.
  Future<ContentSnapshot> load() => _snapshot ??= _load().then(
    (ContentSnapshot s) => s,
    onError: (Object e, StackTrace st) {
      _snapshot = null;
      Error.throwWithStackTrace(e, st);
    },
  );

  Future<ContentSnapshot> _load() async {
    // Files are read in parallel (Phase 18); a failure stays per file.
    final List<String> names = [...ContentFiles.all, ContentFiles.homeHero];
    final List<Object?> results = await Future.wait([
      for (final String name in names)
        _loader
            .loadObject(ContentFiles.path(name))
            .then<Object?>(
              (v) => v,
              onError: (Object e) => ContentLoadFailure('could not load: $e'),
            ),
    ]);
    final Map<String, Object?> files = {
      for (int i = 0; i < names.length; i++) names[i]: results[i],
    };
    return loaded = ContentSnapshot.build(ContentBundle.parse(files), channel);
  }
}

/// Parsed, validated content with the publication rules applied.
class ContentSnapshot {
  ContentSnapshot._(this.bundle, this.report, this.policy);

  factory ContentSnapshot.build(
    ContentBundle bundle,
    PublicationChannel channel,
  ) => ContentSnapshot._(
    bundle,
    ContentValidator(bundle, channel).validate(),
    ContentPolicy(channel, bundle.reviewers),
  );

  final ContentBundle bundle;
  final ValidationReport report;
  final ContentPolicy policy;

  PublicationChannel get channel => policy.channel;

  /// `contentVersion` shared by the files (or the first one found).
  String? get contentVersion => bundle.contentVersions.values.firstOrNull;

  /// May this record be shown? In production a record with any validation
  /// error is hidden as well, even if marked approved.
  bool isVisible(String id, Review review) {
    if (!policy.isVisible(review)) return false;
    return channel == PublicationChannel.dev ||
        !report.idsWithErrors.contains(id);
  }

  /// Not fully approved: the UI shows the review-status label.
  bool needsLabel(Review review) => !policy.isApproved(review);

  Evidence? evidence(String id) {
    final Evidence? e = bundle.evidence[id];
    return e != null && isVisible(e.id, e.review) ? e : null;
  }

  /// Evidence linked to [stepId], from the step's `evidenceIds` (in order)
  /// and from evidence that names the step in `relatedStepIds`.
  List<Evidence> evidenceForStep(String stepId) {
    final List<String> ids = [
      ...?bundle.steps[stepId]?.evidenceIds,
      for (final Evidence e in bundle.evidence.values)
        if (e.relatedStepIds.contains(stepId)) e.id,
    ];
    final Set<String> seen = {};
    return [
      for (final String id in ids)
        if (seen.add(id) && evidence(id) != null) evidence(id)!,
    ];
  }

  /// Evidence linked to any step of a ritual: `umrah`, or `hajj` for all
  /// three Hajj types.
  List<Evidence> evidenceForRitual(String ritual) {
    final Set<String> seen = {};
    final List<Evidence> out = [];
    bundle.guides.forEach((key, guide) {
      if (key != ritual && !(ritual == 'hajj' && key.startsWith('hajj_'))) {
        return;
      }
      for (final GuideStep s in guide.steps) {
        for (final Evidence e in evidenceForStep(s.id)) {
          if (seen.add(e.id)) out.add(e);
        }
      }
    });
    return out;
  }

  /// The guide of [ritual] (`hajj_tamattu`, …) if it may be shown.
  Guide? guide(String ritual) {
    final Guide? g = bundle.guides[ritual];
    return g != null && isVisible(g.id, g.review) ? g : null;
  }

  /// The visible steps of [ritual], in order. Empty when the guide is hidden.
  List<GuideStep> stepsOf(String ritual) => [
    for (final GuideStep s in guide(ritual)?.steps ?? const <GuideStep>[])
      if (isVisible(s.id, s.review)) s,
  ];

  /// A visible step and the ritual it belongs to.
  (String, GuideStep)? step(String stepId) {
    final String? ritual = bundle.ritualOfStep(stepId);
    if (ritual == null) return null;
    final GuideStep? s = stepsOf(ritual)
        .where((s) => s.id == stepId)
        .firstOrNull;
    return s == null ? null : (ritual, s);
  }

  /// Illustrations of a step that may be shown: the one marked primary for
  /// the step first, then the others in file order.
  List<Illustration> illustrationsForStep(String stepId) {
    final List<Illustration> list = [
      for (final Illustration i in bundle.illustrations.values)
        if (i.stepIds.contains(stepId) && isVisible(i.id, i.review)) i,
    ];
    int rank(Illustration i) => i.primaryFor.contains(stepId) ? 0 : 1;
    list.sort((a, b) {
      final int r = rank(a).compareTo(rank(b));
      return r != 0 ? r : a.order.compareTo(b.order);
    });
    return list;
  }

  /// Visible guidance topics of a section, in file order.
  List<GuidanceTopic> topicsOf(GuidanceSection section) {
    final List<GuidanceTopic> list = [
      for (final GuidanceTopic t in bundle.topics.values)
        if (t.section == section && isVisible(t.id, t.review)) t,
    ]..sort((a, b) => a.order.compareTo(b.order));
    return list;
  }

  /// A visible guidance topic, or null. A topic merged into a fuller one
  /// gives that one, as long as it is visible too.
  GuidanceTopic? topic(String id) =>
      _visibleTopic(mergedTopics[id]) ?? _visibleTopic(id);

  /// The visible topics merged into the topic [id].
  List<GuidanceTopic> topicsMergedInto(String id) => [
    for (final MapEntry<String, String> e in mergedTopics.entries)
      if (e.value == id) ?_visibleTopic(e.key),
  ];

  GuidanceTopic? _visibleTopic(String? id) {
    final GuidanceTopic? t = bundle.topics[id];
    return t != null && isVisible(t.id, t.review) ? t : null;
  }

  /// Visible mistakes, optionally of one category, in file order.
  List<Mistake> mistakes({String? category}) => [
    for (final Mistake m in bundle.mistakes.values)
      if ((category == null || m.category == category) &&
          isVisible(m.id, m.review))
        m,
  ];

  /// A visible illustration by id, or null.
  Illustration? illustration(String id) {
    final Illustration? i = bundle.illustrations[id];
    return i != null && isVisible(i.id, i.review) ? i : null;
  }

  List<Mistake> mistakesForStep(String stepId) => [
    for (final Mistake m in bundle.mistakes.values)
      if (m.stepIds.contains(stepId) && isVisible(m.id, m.review)) m,
  ];

  StepRuling? rulingForStep(String stepId) {
    final String? id = bundle.steps[stepId]?.rulingId;
    final StepRuling? r = id == null ? null : bundle.rulings[id];
    return r != null && isVisible(r.id, r.review) ? r : null;
  }

  ReligiousSource? source(String? id) => id == null ? null : bundle.sources[id];

  /// The dua [id], if it may be shown.
  Dua? dua(String id) {
    final Dua? d = bundle.duas[id];
    return d != null && isVisible(d.id, d.review) ? d : null;
  }

  /// Visible duas of [categoryId], in file order.
  List<Dua> duasIn(String categoryId) => [
    for (final Dua d in bundle.duas.values)
      if (d.categoryId == categoryId && isVisible(d.id, d.review)) d,
  ];

  /// The category [id] (title and optional note), if listed.
  LabelledItem? duaCategory(String id) =>
      bundle.duaCategories.where((c) => c.id == id).firstOrNull;

  /// The guide [stepId] belongs to.
  Guide? guideOfStep(String stepId) => bundle.guides.values
      .where((g) => g.steps.any((s) => s.id == stepId))
      .firstOrNull;

  /// Visible guide steps that list [d], in guide order.
  List<GuideStep> stepsOfDua(Dua d) => [
    for (final GuideStep s in bundle.steps.values)
      if (s.duaIds.contains(d.id) && isVisible(s.id, s.review)) s,
  ];

  /// The translation of [e] to show in [locale] (null: none available).
  /// In production a translation with a validation error is skipped (the
  /// Somali fallback may then apply).
  ResolvedTranslation? translation(Evidence e, String locale) =>
      policy.translationFor({
        for (final MapEntry<String, Translation> t in e.translations.entries)
          if (channel == PublicationChannel.dev ||
              !report.idsWithErrors.contains('${e.id}/${t.key}'))
            t.key: t.value,
      }, locale);

  /// The translation of [d] to show in [locale], with the same production
  /// rule as [translation]: a translation with a validation error is
  /// skipped (Phase 19, BUG-007; duas used to bypass this check).
  ResolvedTranslation? duaTranslation(Dua d, String locale) =>
      policy.translationFor({
        for (final MapEntry<String, Translation> t in d.translations.entries)
          if (channel == PublicationChannel.dev ||
              !report.idsWithErrors.contains('${d.id}/${t.key}'))
            t.key: t.value,
      }, locale);

  /// The explanation of [e], if it may be shown.
  Explanation? explanation(Evidence e) {
    final Explanation? x = e.explanation;
    return x != null && isVisible('${e.id}/explanation', x.review) ? x : null;
  }
}
