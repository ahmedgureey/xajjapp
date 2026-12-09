/// Structural validation of the religious content (rules C01–C14,
/// docs/CONTENT_VALIDATION_REPORT.md).
///
/// A clean report means the files are well-formed and consistent. It is
/// NOT scholarly verification: only the review board can verify content.
library;

import 'content_bundle.dart';
import 'content_issue.dart';
import 'content_models.dart';
import 'content_policy.dart';
import 'content_types.dart';

/// A record (or a translation / explanation inside one) that carries a
/// review block.
class ReviewedItem {
  const ReviewedItem({
    required this.file,
    required this.id,
    required this.kind,
    required this.review,
    this.locale,
  });

  final String file;
  final String id;

  /// `evidence`, `translation`, `explanation`, `source`, `guide`, `step`,
  /// `dua`, `ruling`, `mistake`, `circumstance`.
  final String kind;
  final Review review;

  /// For translations: their language.
  final String? locale;
}

class ValidationReport {
  ValidationReport(this.channel, this.issues, this.items);

  final PublicationChannel channel;
  final List<ContentIssue> issues;
  final List<ReviewedItem> items;

  List<ContentIssue> get errors => [
    for (final ContentIssue i in issues)
      if (i.isError) i,
  ];
  List<ContentIssue> get warnings => [
    for (final ContentIssue i in issues)
      if (!i.isError) i,
  ];
  bool get hasErrors => issues.any((i) => i.isError);

  /// Item IDs with at least one error (hidden in production). A
  /// translation or explanation has its own ID (`q:2:1/en`), so an error
  /// there hides only that part.
  late final Set<String> idsWithErrors = {
    for (final ContentIssue i in issues)
      if (i.isError && i.itemId != null) i.itemId!,
  };

  /// Number of reviewed items per status (`invalid` for a bad status).
  Map<String, int> get statusCounts {
    final Map<String, int> out = {};
    for (final ReviewedItem i in items) {
      final String k = i.review.status?.wire ?? 'invalid';
      out[k] = (out[k] ?? 0) + 1;
    }
    return out;
  }
}

class ContentValidator {
  ContentValidator(this.bundle, this.channel)
    : policy = ContentPolicy(channel, bundle.reviewers);

  final ContentBundle bundle;
  final PublicationChannel channel;
  final ContentPolicy policy;
  final List<ContentIssue> _issues = [];

  static final RegExp _quranId = RegExp(r'^q:(\d+):(\d+)(?:-(\d+))?$');

  ValidationReport validate() {
    _issues
      ..clear()
      ..addAll(bundle.parseIssues);
    final List<ReviewedItem> items = reviewedItems(bundle);
    _duplicates();
    _versions();
    _references();
    _evidence();
    _translations();
    _rulings();
    _illustrations();
    _guidance();
    _duas();
    _audio();
    _reviewers();
    for (final ReviewedItem i in items) {
      _review(i);
    }
    _homeHero();
    return ValidationReport(channel, List.unmodifiable(_issues), items);
  }

  void _add(
    String code,
    String file,
    String? id,
    String message, {
    bool error = true,
  }) => _issues.add(
    ContentIssue(
      code: code,
      severity: error ? IssueSeverity.error : IssueSeverity.warning,
      file: file,
      itemId: id,
      message: message,
    ),
  );

  /// Error once the record is approved (or in prod); a warning while it is
  /// still being drafted.
  bool _strict(Review r) =>
      r.status == ReviewStatus.approved || channel == PublicationChannel.prod;

  // ------------------------------------------------------------ C02, C05

  void _duplicates() {
    bundle.idOccurrences.forEach((id, files) {
      if (files.length > 1) {
        _add(
          IssueCode.duplicateId,
          files.first,
          id,
          'ID used ${files.length} times (${files.join(', ')})',
        );
      }
    });
  }

  void _versions() {
    final Set<String> versions = bundle.contentVersions.values.toSet();
    if (versions.length > 1) {
      _add(
        IssueCode.invalidValue,
        ContentFiles.sources,
        null,
        'files carry different contentVersion values: '
        '${bundle.contentVersions}',
      );
    }
  }

  // ------------------------------------------------------------------ C03

  void _ref(
    String file,
    String id,
    String what,
    String? target,
    bool Function(String) exists,
  ) {
    if (target != null && !exists(target)) {
      _add(
        IssueCode.brokenReference,
        file,
        id,
        '$what "$target" does not exist',
      );
    }
  }

  void _references() {
    final Map<String, GuideStep> steps = bundle.steps;
    bool isSource(String s) => bundle.sources.containsKey(s);
    bool isEvidence(String s) => bundle.evidence.containsKey(s);
    bool isStep(String s) => steps.containsKey(s);

    for (final Evidence e in bundle.evidence.values) {
      _ref(e.file, e.id, 'sourceId', e.sourceId, isSource);
      _ref(e.file, e.id, 'arabic.sourceId', e.arabicSourceId, isSource);
      _ref(e.file, e.id, 'grading.sourceId', e.gradingSourceId, isSource);
      for (final String s in e.relatedStepIds) {
        _ref(e.file, e.id, 'relatedStepIds', s, isStep);
      }
      e.translations.forEach((locale, t) {
        _ref(e.file, '${e.id}/$locale', 'sourceId', t.sourceId, isSource);
      });
      for (final String s in e.explanation?.sourceIds ?? const <String>[]) {
        _ref(e.file, e.id, 'explanation.sourceIds', s, isSource);
      }
    }

    bundle.guides.forEach((ritual, g) {
      final String file = _guideFile(ritual);
      final Set<String> sections = {
        for (final GuideSection x in g.sections) x.id,
      };
      int? lastOrder;
      for (final GuideStep s in g.steps) {
        _ref(file, s.id, 'rulingId', s.rulingId, bundle.rulings.containsKey);
        for (final String ev in s.evidenceIds) {
          _ref(file, s.id, 'evidenceIds', ev, isEvidence);
        }
        for (final String d in s.duaIds) {
          _ref(file, s.id, 'duaIds', d, bundle.duas.containsKey);
        }
        if (g.sections.isNotEmpty || s.sectionId != null) {
          _ref(file, s.id, 'sectionId', s.sectionId ?? '', sections.contains);
        }
        if (s.icon != null && !ContentFiles.ritualIcons.contains(s.icon)) {
          _add(
            IssueCode.invalidValue,
            file,
            s.id,
            'unknown icon "${s.icon}" (${ContentFiles.ritualIcons.join(', ')})',
          );
        }
        if (s.order != null && lastOrder != null && s.order! <= lastOrder) {
          _add(
            IssueCode.invalidValue,
            file,
            s.id,
            'step order must increase (after $lastOrder)',
          );
        }
        lastOrder = s.order ?? lastOrder;
      }
      if (ritual.startsWith('hajj_') && g.steps.isNotEmpty) {
        for (final String row in Guide.comparisonRows) {
          if (!g.comparison.containsKey(row)) {
            _add(
              IssueCode.brokenReference,
              file,
              g.id,
              'comparison row "$row" is missing (use null while pending)',
            );
          }
        }
      }
    });

    for (final StepRuling r in bundle.rulings.values) {
      _ref(ContentFiles.rulings, r.id, 'stepId', r.stepId, isStep);
      final GuideStep? step = r.stepId == null ? null : steps[r.stepId];
      if (step != null && step.rulingId != r.id) {
        _add(
          IssueCode.brokenReference,
          ContentFiles.rulings,
          r.id,
          'step "${step.id}" does not point back to this ruling',
        );
      }
      for (final RulingPosition p in r.positions) {
        for (final String ev in p.evidenceIds) {
          _ref(ContentFiles.rulings, r.id, 'evidenceIds', ev, isEvidence);
        }
        for (final String s in p.scholarlySourceIds) {
          _ref(ContentFiles.rulings, r.id, 'scholarlySourceIds', s, isSource);
        }
      }
    }

    final Set<String> categories = {
      for (final LabelledItem c in bundle.duaCategories) c.id,
    };
    for (final Dua d in bundle.duas.values) {
      _ref(d.file, d.id, 'categoryId', d.categoryId, categories.contains);
      for (final String ev in d.evidenceIds) {
        _ref(d.file, d.id, 'evidenceIds', ev, isEvidence);
      }
      for (final String st in d.relatedStepIds) {
        _ref(d.file, d.id, 'relatedStepIds', st, isStep);
      }
      _ref(d.file, d.id, 'audioId', d.audioId, bundle.audio.containsKey);
    }
    for (final AudioRecord a in bundle.audio.values) {
      _ref(
        ContentFiles.audioManifest,
        a.id,
        'duaId',
        a.duaId,
        bundle.duas.containsKey,
      );
    }
    bool isIllustration(String s) => bundle.illustrations.containsKey(s);
    for (final Mistake m in bundle.mistakes.values) {
      const String file = ContentFiles.mistakes;
      for (final String s in m.stepIds) {
        _ref(file, m.id, 'stepIds', s, isStep);
      }
      for (final String ev in m.evidenceIds) {
        _ref(file, m.id, 'evidenceIds', ev, isEvidence);
      }
      for (final String i in m.illustrationIds) {
        _ref(file, m.id, 'illustrationIds', i, isIllustration);
      }
      _ref(file, m.id, 'category', m.category, MistakeCategory.all.contains);
      _ref(file, m.id, 'audience', m.audience, Audience.values.contains);
      for (final String rite in m.rites) {
        _ref(file, m.id, 'rites', rite, Rite.values.contains);
      }
    }
    for (final GuidanceTopic t in bundle.topics.values) {
      final String file = t.section.file;
      for (final String s in t.relatedStepIds) {
        _ref(file, t.id, 'relatedStepIds', s, isStep);
      }
      for (final String ev in [
        ...t.evidenceIds,
        for (final RulingPosition p in t.positions) ...p.evidenceIds,
      ]) {
        _ref(file, t.id, 'evidenceIds', ev, isEvidence);
      }
      for (final RulingPosition p in t.positions) {
        for (final String src in p.scholarlySourceIds) {
          _ref(file, t.id, 'scholarlySourceIds', src, isSource);
        }
      }
      for (final String i in t.illustrationIds) {
        _ref(file, t.id, 'illustrationIds', i, isIllustration);
      }
      for (final String m in t.mistakeIds) {
        _ref(file, t.id, 'mistakeIds', m, bundle.mistakes.containsKey);
      }
      _ref(file, t.id, 'audience', t.audience, Audience.values.contains);
    }
  }

  String _guideFile(String ritual) => switch (ritual) {
    'umrah' => ContentFiles.umrah,
    'hajj_tamattu' => ContentFiles.hajjTamattu,
    'hajj_qiran' => ContentFiles.hajjQiran,
    'hajj_ifrad' => ContentFiles.hajjIfrad,
    _ => ritual,
  };

  // ------------------------------------------------------------ C09, C10

  void _evidence() {
    for (final Evidence e in bundle.evidence.values) {
      final bool strict = _strict(e.review);
      if (e.arabic == null || e.arabicSourceId == null) {
        _add(
          e.type == EvidenceType.hadith
              ? IssueCode.hadithRules
              : IssueCode.quranRules,
          e.file,
          e.id,
          'original Arabic text and its sourceId are required',
          error: strict,
        );
      }
      if (e.reference.values.isEmpty) {
        _add(
          IssueCode.brokenReference,
          e.file,
          e.id,
          'a verifiable reference is required',
          error: strict,
        );
      }
      switch (e.type) {
        case EvidenceType.quran:
          _quran(e);
        case EvidenceType.hadith:
          _hadith(e, strict);
        case null:
          break;
      }
    }
  }

  void _quran(Evidence e) {
    void bad(String m) => _add(IssueCode.quranRules, e.file, e.id, m);
    final int? s = e.surah, a = e.ayahStart, b = e.ayahEnd;
    if (s == null || s < 1 || s > 114) bad('surah must be 1–114');
    if (a == null || a < 1) bad('ayahStart must be ≥ 1');
    if (b == null || (a != null && b < a)) bad('ayahEnd must be ≥ ayahStart');
    if (e.collection != null || e.grade != null || e.number != null) {
      bad('a Quran record has no hadith fields');
    }
    final RegExpMatch? m = _quranId.firstMatch(e.id);
    final String expected = a == b ? 'q:$s:$a' : 'q:$s:$a-$b';
    if (m == null || e.id != expected) {
      _add(
        IssueCode.invalidValue,
        e.file,
        e.id,
        'Quran IDs are stable "q:surah:ayah[-ayah]"; expected "$expected"',
      );
    }
  }

  void _hadith(Evidence e, bool strict) {
    void bad(String m, {bool error = true}) =>
        _add(IssueCode.hadithRules, e.file, e.id, m, error: error);
    final HadithCollection? c = e.collection;
    if (c == null) {
      bad('collection is required');
      return;
    }
    if (e.sourceId != c.sourceId) {
      bad('sourceId must be "${c.sourceId}" for ${c.wire}');
    }
    if (e.number == null) bad('hadith number is required');
    final ReligiousSource? src = bundle.sources[c.sourceId];
    if (e.numberingScheme == null) {
      bad('numberingScheme is required (numbers differ between editions)');
    } else if (src != null &&
        !src.numberingSchemes.contains(e.numberingScheme)) {
      bad(
        'numberingScheme "${e.numberingScheme}" is not listed for '
        '${c.sourceId} (${src.numberingSchemes.join(', ')})',
      );
    }
    if (e.narrator.values.isEmpty) bad('narrator is required', error: strict);
    if (e.grade == null) {
      bad('grade is required (graded individually)', error: strict);
    } else if (!e.grade!.acceptableAsEvidence &&
        e.review.status == ReviewStatus.approved) {
      bad('a ${e.grade!.wire} narration cannot be approved as evidence');
    }
    if (!c.isSahihCollection &&
        (e.gradedBy == null || e.gradingSourceId == null)) {
      bad(
        'narrations outside Bukhari and Muslim need gradedBy and '
        'grading.sourceId',
        error: strict,
      );
    }
  }

  // --------------------------------------------------------------- C04

  void _translations() {
    for (final Evidence e in bundle.evidence.values) {
      final List<String> missing = [
        for (final String l in ContentLocales.translated)
          if (e.translations[l]?.text == null) l,
      ];
      if (missing.isNotEmpty) {
        _add(
          IssueCode.missingTranslation,
          e.file,
          e.id,
          'no ${missing.join('/')} translation',
          error: e.review.status == ReviewStatus.approved,
        );
      }
    }
    void titles(String file, String id, LocalizedText t, Review? r) {
      final List<String> missing = t.missing(ContentLocales.all);
      if (missing.isNotEmpty) {
        _add(
          IssueCode.missingTranslation,
          file,
          id,
          'title missing in ${missing.join('/')}',
          error: r?.status == ReviewStatus.approved,
        );
      }
    }

    /// Optional texts: when present, every language is required.
    void texts(
      String file,
      String id,
      Review r,
      Map<String, List<LocalizedText>> fields,
    ) {
      fields.forEach((name, values) {
        for (final LocalizedText t in values) {
          if (t.values.isEmpty) continue;
          final List<String> m = t.missing(ContentLocales.all);
          if (m.isNotEmpty) {
            _add(
              IssueCode.missingTranslation,
              file,
              id,
              '$name missing in ${m.join('/')}',
              error: r.status == ReviewStatus.approved,
            );
          }
        }
      });
    }

    bundle.guides.forEach((ritual, g) {
      final String file = _guideFile(ritual);
      titles(file, g.id, g.title, g.review);
      for (final GuideStep s in g.steps) {
        titles(file, s.id, s.title, s.review);
        for (final LocalizedText i in s.instructions) {
          final List<String> m = i.missing(ContentLocales.all);
          if (m.isNotEmpty) {
            _add(
              IssueCode.missingTranslation,
              file,
              s.id,
              'instruction missing in ${m.join('/')}',
              error: s.review.status == ReviewStatus.approved,
            );
          }
        }
        texts(file, s.id, s.review, {
          'location': [s.location],
          'condition': [s.condition],
          'orderNote': [s.orderNote],
          'actions': s.actions,
          'warnings': s.warnings,
        });
      }
      texts(file, g.id, g.review, {
        'intro': [g.intro],
        'intention': [g.intention],
        for (final GuideSection x in g.sections)
          'section ${x.id}': [x.title, x.day],
        for (final MapEntry<String, LocalizedText?> c in g.comparison.entries)
          if (c.value != null) 'comparison ${c.key}': [c.value!],
      });
    });
    for (final LabelledItem c in bundle.duaCategories) {
      titles(ContentFiles.duas, c.id, c.label, null);
    }
    for (final LabelledItem c in [
      ...bundle.classifications,
      ...bundle.schools,
    ]) {
      titles(ContentFiles.rulings, c.id, c.label, null);
    }
    for (final ReligiousSource s in bundle.sources.values) {
      titles(ContentFiles.sources, s.id, s.title, s.review);
    }
    for (final Dua d in bundle.duas.values) {
      titles(d.file, d.id, d.title, d.review);
    }
  }

  // ------------------------------------------------------ duas (Phase 11)

  void _duas() {
    for (final Dua d in bundle.duas.values) {
      final bool strict = _strict(d.review);
      if (d.kind == null || !DuaKind.values.contains(d.kind)) {
        _add(
          IssueCode.invalidValue,
          d.file,
          d.id,
          'kind must be one of ${DuaKind.values}',
          error: strict,
        );
      }
      if (d.evidenceIds.isEmpty) {
        _add(
          IssueCode.rulingEvidence,
          d.file,
          d.id,
          'a dua needs at least one evidence record',
          error: strict,
        );
      }
      // The wording must be an exact excerpt of the record it cites.
      final String? from = d.arabicEvidenceId;
      final String? source = from == null
          ? null
          : bundle.evidence[from]?.arabic;
      if (d.arabic == null ||
          from == null ||
          !d.evidenceIds.contains(from) ||
          source == null ||
          !source.contains(d.arabic!)) {
        _add(
          IssueCode.duplicatedText,
          d.file,
          d.id,
          'arabic.text must be an exact excerpt of the linked record '
          'arabic.evidenceId (also listed in evidenceIds)',
        );
      }
      // Steps that list the dua and the dua's relatedStepIds agree.
      for (final String st in d.relatedStepIds) {
        final GuideStep? step = bundle.steps[st];
        if (step != null && !step.duaIds.contains(d.id)) {
          _add(
            IssueCode.brokenReference,
            d.file,
            d.id,
            'step "$st" does not list this dua in duaIds',
            error: false,
          );
        }
      }
    }
  }

  void _audio() {
    const String file = ContentFiles.audioManifest;
    final Map<String, String> paths = {};
    final Map<String, String> byDua = {};
    for (final AudioRecord a in bundle.audio.values) {
      final bool strict = _strict(a.review);
      final String path = a.path ?? '';
      if (!AudioManifest.folders.any(path.startsWith) ||
          !AudioManifest.extensions.any(path.toLowerCase().endsWith)) {
        _add(
          IssueCode.invalidValue,
          file,
          a.id,
          'path must be an .mp3 or .m4a file under ${AudioManifest.folders}',
        );
      }
      final String? other = paths[path];
      if (other != null) {
        _add(IssueCode.duplicateId, file, a.id, 'same path as "$other"');
      }
      paths[path] = a.id;
      final String? twin = a.duaId == null ? null : byDua[a.duaId!];
      if (twin != null) {
        _add(
          IssueCode.duplicateId,
          file,
          a.id,
          'dua "${a.duaId}" already has recording "$twin"',
        );
      }
      if (a.duaId != null) byDua[a.duaId!] = a.id;
      final Dua? d = a.duaId == null ? null : bundle.duas[a.duaId!];
      if (d != null && d.audioId != a.id) {
        _add(
          IssueCode.brokenReference,
          file,
          a.id,
          'dua "${d.id}" must name this recording in audioId',
        );
      }
      if (!a.license.isComplete) {
        _add(
          IssueCode.approvalIncomplete,
          file,
          a.id,
          'licence type, holder and permission reference are required',
          error: strict,
        );
      }
      if (a.durationMs == null || a.durationMs! <= 0) {
        _add(
          IssueCode.invalidValue,
          file,
          a.id,
          'durationMs must be a positive number',
          error: strict,
        );
      }
      final int textLength = d?.arabic?.length ?? 0;
      int lastEnd = 0;
      for (final AudioSegment g in a.segments) {
        final bool ok =
            g.startMs >= lastEnd &&
            g.endMs > g.startMs &&
            (a.durationMs == null || g.endMs <= a.durationMs!) &&
            g.start >= 0 &&
            g.end > g.start &&
            g.end <= textLength;
        if (!ok) {
          _add(
            IssueCode.invalidValue,
            file,
            a.id,
            'segment ${g.startMs}-${g.endMs} ms / ${g.start}-${g.end} is out '
            'of order or outside the recording or the Arabic text',
          );
        }
        lastEnd = g.endMs;
      }
    }
  }

  // --------------------------------------------------------------- C13

  void _rulings() {
    for (final StepRuling r in bundle.rulings.values) {
      for (final RulingPosition p in r.positions) {
        if ((p.category?.needsEvidence ?? false) && p.evidenceIds.isEmpty) {
          _add(
            IssueCode.rulingEvidence,
            ContentFiles.rulings,
            r.id,
            '"${p.category!.wire}" position needs evidence',
            error: _strict(r.review),
          );
        }
        if (p.scholarlySourceIds.isEmpty) {
          _add(
            IssueCode.rulingEvidence,
            ContentFiles.rulings,
            r.id,
            'position must cite the scholarly work that documents it',
            error: _strict(r.review),
          );
        }
        if (r.positions.length > 1 && p.schools.isEmpty) {
          _add(
            IssueCode.rulingEvidence,
            ContentFiles.rulings,
            r.id,
            'with several positions, each must name its schools',
          );
        }
      }
    }
  }

  // ------------------------------------------------- C05, C09 (guidance)

  /// Guidance topics and mistakes: text in every language, evidence, and
  /// the scholarly work behind each position.
  void _guidance() {
    void needs(String file, String id, LocalizedText t, String what, Review r) {
      for (final String l in ContentLocales.all) {
        if (!t.has(l)) {
          _add(
            IssueCode.missingTranslation,
            file,
            id,
            '$what has no "$l" text',
            error: _strict(r),
          );
        }
      }
    }

    // A gap blocks approval; unapproved records are already kept out of
    // production by C08.
    void noEvidence(String file, String id, String what, Review r) => _add(
      IssueCode.rulingEvidence,
      file,
      id,
      what,
      error: r.status == ReviewStatus.approved,
    );

    for (final GuidanceTopic t in bundle.topics.values) {
      final String file = t.section.file;
      needs(file, t.id, t.title, 'title', t.review);
      needs(file, t.id, t.summary, 'summary', t.review);
      for (final LocalizedText p in [...t.points, ...t.warnings]) {
        needs(file, t.id, p, 'point', t.review);
      }
      for (final GuidanceDetail d in t.details) {
        needs(file, t.id, d.text, d.kind, t.review);
      }
      for (final RulingPosition p in t.positions) {
        needs(file, t.id, p.note, 'position note', t.review);
        if (p.scholarlySourceIds.isEmpty) {
          noEvidence(
            file,
            t.id,
            'position must cite the scholarly work that documents it',
            t.review,
          );
        }
        if (t.positions.length > 1 && p.schools.isEmpty) {
          noEvidence(
            file,
            t.id,
            'with several positions, each must name its schools',
            t.review,
          );
        }
      }
      if (t.evidenceIds.isEmpty) {
        noEvidence(file, t.id, 'topic has no evidence', t.review);
      }
    }
    for (final Mistake m in bundle.mistakes.values) {
      const String file = ContentFiles.mistakes;
      needs(file, m.id, m.mistake, 'mistake', m.review);
      needs(file, m.id, m.correct, 'correct', m.review);
      needs(file, m.id, m.explanation, 'explanation', m.review);
      if (m.evidenceIds.isEmpty) {
        noEvidence(file, m.id, 'mistake has no evidence', m.review);
      }
    }
  }

  // ------------------------------------------------- C03, C04, C05 (art)

  static final RegExp _imageFile = RegExp(r'\.(svg|webp|png)$');

  /// Illustrations: a bundled asset in the folder of its category, known
  /// steps, evidence and mistakes, and a description in every language.
  void _illustrations() {
    const String file = ContentFiles.illustrations;
    final Map<String, GuideStep> steps = bundle.steps;
    for (final Illustration i in bundle.illustrations.values) {
      void bad(String message) =>
          _add(IssueCode.invalidValue, file, i.id, message);
      final String? folder = IllustrationCategory.folders[i.category];
      if (folder == null) {
        bad('unknown category "${i.category}"');
      } else if (!i.asset.startsWith('assets/images/$folder/')) {
        bad('asset must be under assets/images/$folder/');
      }
      if (!_imageFile.hasMatch(i.asset)) bad('asset must be svg, webp or png');
      if (i.asset.contains('://')) bad('remote images are not allowed');
      if (i.stepIds.isEmpty) bad('no stepIds');
      for (final String s in i.stepIds) {
        _ref(file, i.id, 'stepIds', s, steps.containsKey);
      }
      for (final String s in i.primaryFor) {
        if (!i.stepIds.contains(s)) bad('primaryFor "$s" is not in stepIds');
      }
      for (final String e in i.evidenceIds) {
        _ref(file, i.id, 'evidenceIds', e, bundle.evidence.containsKey);
      }
      for (final String m in i.mistakeIds) {
        _ref(file, i.id, 'mistakeIds', m, bundle.mistakes.containsKey);
      }
      for (final String l in ContentLocales.all) {
        if (!i.description.has(l)) {
          _add(
            IssueCode.missingTranslation,
            file,
            i.id,
            'description has no "$l" text',
            error: _strict(i.review),
          );
        }
      }
    }
  }

  // --------------------------------------------------------------- C11

  void _reviewers() {
    for (final Reviewer v in bundle.reviewers.values) {
      if (v.roles.isEmpty) {
        _add(
          IssueCode.reviewerInvalid,
          ContentFiles.sources,
          v.id,
          'reviewer has no role',
        );
      }
      if (v.roles.contains(ReviewerRole.language) && v.locales.isEmpty) {
        _add(
          IssueCode.reviewerInvalid,
          ContentFiles.sources,
          v.id,
          'language reviewer must list their languages',
        );
      }
    }
  }

  // ----------------------------------------- C06, C07, C08, C11, C14

  /// Item kinds whose display texts are written per UI language.
  static const Set<String> _localizedKinds = {
    'guide',
    'step',
    'dua',
    'ruling',
    'mistake',
    'guidance',
    'illustration',
  };

  void _review(ReviewedItem item) {
    final Review r = item.review;
    final String f = item.file, id = item.id;
    if (r.status == null) return; // reported while parsing (C01 / C05)
    final int? rev = r.revision;
    if (rev == null || rev < 1) {
      _add(IssueCode.revisionHistory, f, id, 'revision must be ≥ 1');
    } else if (!r.history.any((h) => h.revision == rev)) {
      _add(
        IssueCode.revisionHistory,
        f,
        id,
        'history has no entry for the current revision $rev',
      );
    }
    for (int i = 1; i < r.history.length; i++) {
      final int? a = r.history[i - 1].revision, b = r.history[i].revision;
      if (a != null && b != null && b < a) {
        _add(IssueCode.revisionHistory, f, id, 'history is out of order');
      }
    }

    for (final Approval a in r.approvals) {
      final Reviewer? v = a.reviewerId == null
          ? null
          : bundle.reviewers[a.reviewerId];
      if (a.reviewerId != null && v == null) {
        _add(
          IssueCode.reviewerInvalid,
          f,
          id,
          'approval by unregistered reviewer "${a.reviewerId}"',
        );
      } else if (v != null) {
        if (!v.active) {
          _add(
            IssueCode.reviewerInvalid,
            f,
            id,
            'reviewer "${v.id}" is not active',
          );
        }
        if (a.role != null && !v.roles.contains(a.role)) {
          _add(
            IssueCode.reviewerInvalid,
            f,
            id,
            'reviewer "${v.id}" does not hold the ${a.role!.wire} role',
          );
        }
        for (final String l in a.locales) {
          if (!v.locales.contains(l)) {
            _add(
              IssueCode.reviewerInvalid,
              f,
              id,
              'reviewer "${v.id}" is not registered for language "$l"',
            );
          }
        }
      }
      if (rev != null && a.revision != null && a.revision! > rev) {
        _add(
          IssueCode.approvalIncomplete,
          f,
          id,
          'approval for revision ${a.revision} is newer than the record',
        );
      }
    }

    if (item.kind == 'translation') {
      _translationReview(item);
    } else if (r.status == ReviewStatus.approved && !policy.isApproved(r)) {
      _add(
        IssueCode.approvalIncomplete,
        f,
        id,
        'marked approved but has ${policy.shariaApprovals(r)} of '
        '${ContentPolicy.requiredShariaApprovals} sharia approvals by active '
        'registered reviewers for revision $rev',
      );
    } else if (r.status == ReviewStatus.verified &&
        policy.shariaApprovals(r) < 1) {
      _add(
        IssueCode.approvalIncomplete,
        f,
        id,
        'marked verified but no sharia reviewer has signed revision $rev',
      );
    }

    // C15 (Phase 19, BUG-004): records whose own texts are shown in every
    // UI language (guides, steps, duas, rulings, mistakes, guidance topics,
    // illustration captions)
    // need one language approval per language before they are approved.
    // isApproved checks only the sharia quorum, so without this an approved
    // step could ship English or Arabic text no language reviewer read.
    if (r.status == ReviewStatus.approved &&
        _localizedKinds.contains(item.kind)) {
      final List<String> missing = [
        for (final String l in ContentLocales.all)
          if (policy.languageApprovals(r, l) <
              ContentPolicy.requiredLanguageApprovals)
            l,
      ];
      if (missing.isNotEmpty) {
        _add(
          IssueCode.languageApproval,
          f,
          id,
          'approved without a language approval for ${missing.join(', ')}',
        );
      }
    }

    if (channel == PublicationChannel.prod &&
        r.status != ReviewStatus.approved) {
      _add(
        IssueCode.unapprovedInProduction,
        f,
        id,
        '${item.kind} is "${r.status!.wire}"; production only ships '
        'approved content',
      );
    }
  }

  void _translationReview(ReviewedItem item) {
    final Review r = item.review;
    final String locale = item.locale!;
    if (r.status == ReviewStatus.approved &&
        policy.languageApprovals(r, locale) <
            ContentPolicy.requiredLanguageApprovals) {
      _add(
        IssueCode.translationApproval,
        item.file,
        item.id,
        'translation marked approved without a "$locale" language approval '
        'for revision ${r.revision}',
      );
    }
  }

  // --------------------------------------------------------------- C12

  void _homeHero() {
    final Map<String, Object?>? hero = bundle.homeHero;
    for (final Evidence e in bundle.evidence.values) {
      if (!e.usedBy.contains('home_hero')) continue;
      void bad(String m) =>
          _add(IssueCode.duplicatedText, ContentFiles.homeHero, e.id, m);
      if (hero == null) {
        bad('home_hero.json is missing or invalid');
        continue;
      }
      if (hero['textAr'] != e.arabic) {
        bad('Arabic text differs from ${e.file}');
      }
      if (hero['surah'] != e.surah ||
          hero['ayahFrom'] != e.ayahStart ||
          hero['ayahTo'] != e.ayahEnd) {
        bad('surah/ayah differ from ${e.file}');
      }
      // Phase 19, BUG-015: the Home verse is read from home_hero.json, not
      // through the publication policy, so the release gate never saw it.
      // A production build may ship it only once the board has approved
      // the linked Quran record. The screen itself is unchanged.
      if (channel == PublicationChannel.prod && !policy.isApproved(e.review)) {
        _add(
          IssueCode.unapprovedInProduction,
          ContentFiles.homeHero,
          e.id,
          'the Home verse is shown in production but its Quran record '
          '${e.id} is not approved',
        );
      }
    }
  }
}

/// Every review block in the bundle.
List<ReviewedItem> reviewedItems(ContentBundle b) {
  final List<ReviewedItem> out = [];
  void add(String file, String id, String kind, Review r, {String? locale}) =>
      out.add(
        ReviewedItem(file: file, id: id, kind: kind, review: r, locale: locale),
      );
  void translations(String file, String id, Map<String, Translation> ts) {
    ts.forEach(
      (l, t) => add(file, '$id/$l', 'translation', t.review, locale: l),
    );
  }

  for (final ReligiousSource s in b.sources.values) {
    add(ContentFiles.sources, s.id, 'source', s.review);
  }
  for (final Evidence e in b.evidence.values) {
    add(e.file, e.id, 'evidence', e.review);
    translations(e.file, e.id, e.translations);
    if (e.explanation != null) {
      add(e.file, '${e.id}/explanation', 'explanation', e.explanation!.review);
    }
  }
  for (final String file in ContentFiles.guides) {
    final Guide? g = b.guides.values
        .where((g) => _fileOfRitual(g.ritual) == file)
        .firstOrNull;
    if (g == null) continue;
    add(file, g.id, 'guide', g.review);
    for (final GuideStep s in g.steps) {
      add(file, s.id, 'step', s.review);
    }
  }
  for (final Dua d in b.duas.values) {
    add(d.file, d.id, 'dua', d.review);
    translations(d.file, d.id, d.translations);
  }
  for (final AudioRecord a in b.audio.values) {
    add(ContentFiles.audioManifest, a.id, 'audio', a.review);
  }
  for (final StepRuling r in b.rulings.values) {
    add(ContentFiles.rulings, r.id, 'ruling', r.review);
  }
  for (final Mistake m in b.mistakes.values) {
    add(ContentFiles.mistakes, m.id, 'mistake', m.review);
  }
  for (final GuidanceTopic t in b.topics.values) {
    add(t.section.file, t.id, 'guidance', t.review);
  }
  for (final Illustration i in b.illustrations.values) {
    add(ContentFiles.illustrations, i.id, 'illustration', i.review);
  }
  return out;
}

String? _fileOfRitual(String? ritual) => ritual == null ? null : '$ritual.json';
