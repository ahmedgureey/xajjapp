/// Typed records of the religious content model. Parsing never throws:
/// problems are collected as [ContentIssue]s by [JsonReader], and a record
/// with a missing required field is still built (with nulls) so the
/// validator can report every problem at once.
library;

import 'content_issue.dart';
import 'content_types.dart';

/// Reads JSON values and records structure problems.
class JsonReader {
  JsonReader(this.file, this.issues);

  final String file;
  final List<ContentIssue> issues;

  void problem(String message, {String? id, String? code}) => issues.add(
    ContentIssue(
      code: code ?? IssueCode.invalidJson,
      severity: IssueSeverity.error,
      file: file,
      itemId: id,
      message: message,
    ),
  );

  Map<String, Object?>? map(Object? v, String what, {String? id}) {
    if (v == null) return null;
    if (v is Map<String, Object?>) return v;
    problem('$what must be an object', id: id);
    return null;
  }

  List<Map<String, Object?>> objects(Object? v, String what, {String? id}) {
    if (v == null) return const [];
    if (v is! List) {
      problem('$what must be a list', id: id);
      return const [];
    }
    final List<Map<String, Object?>> out = [];
    for (final Object? e in v) {
      if (e is Map<String, Object?>) {
        out.add(e);
      } else {
        problem('every entry of $what must be an object', id: id);
      }
    }
    return out;
  }

  String? string(
    Map<String, Object?> m,
    String key, {
    String? id,
    bool required = false,
  }) {
    final Object? v = m[key];
    if (v == null) {
      if (required) problem('missing "$key"', id: id);
      return null;
    }
    if (v is String && v.trim().isNotEmpty) return v;
    problem('"$key" must be a non-empty string', id: id);
    return null;
  }

  int? integer(
    Map<String, Object?> m,
    String key, {
    String? id,
    bool required = false,
  }) {
    final Object? v = m[key];
    if (v == null) {
      if (required) problem('missing "$key"', id: id);
      return null;
    }
    if (v is int) return v;
    problem('"$key" must be an integer', id: id);
    return null;
  }

  bool flag(Map<String, Object?> m, String key, {String? id}) {
    final Object? v = m[key];
    if (v == null) return false;
    if (v is bool) return v;
    problem('"$key" must be true or false', id: id);
    return false;
  }

  List<String> strings(Map<String, Object?> m, String key, {String? id}) {
    final Object? v = m[key];
    if (v == null) return const [];
    if (v is List && v.every((e) => e is String)) return v.cast<String>();
    problem('"$key" must be a list of strings', id: id);
    return const [];
  }

  LocalizedText text(Map<String, Object?> m, String key, {String? id}) {
    final Object? v = m[key];
    if (v == null) return LocalizedText.empty;
    if (v is! Map<String, Object?>) {
      problem('"$key" must be an object of language → text', id: id);
      return LocalizedText.empty;
    }
    final Map<String, String> values = {};
    v.forEach((locale, value) {
      if (!ContentLocales.all.contains(locale)) {
        problem('"$key" has unknown language "$locale"', id: id);
      } else if (value is String) {
        if (value.trim().isEmpty) {
          problem('"$key.$locale" is empty; leave the key out', id: id);
        } else {
          values[locale] = value;
        }
      } else {
        problem('"$key.$locale" must be a string', id: id);
      }
    });
    return LocalizedText(values);
  }

  /// Reads an enum value; an unknown value is reported as C05.
  T? enumValue<T>(
    Map<String, Object?> m,
    String key,
    T? Function(Object?) parse, {
    String? id,
    bool required = false,
  }) {
    final Object? raw = m[key];
    if (raw == null) {
      if (required) problem('missing "$key"', id: id);
      return null;
    }
    final T? v = parse(raw);
    if (v == null) {
      problem(
        '"$key" has invalid value "$raw"',
        id: id,
        code: IssueCode.invalidValue,
      );
    }
    return v;
  }
}

// ------------------------------------------------------------------ review

class Approval {
  const Approval({
    required this.reviewerId,
    required this.role,
    required this.revision,
    required this.date,
    this.locales = const [],
  });

  factory Approval.read(JsonReader r, Map<String, Object?> m, String id) =>
      Approval(
        reviewerId: r.string(m, 'reviewerId', id: id, required: true),
        role: r.enumValue(
          m,
          'role',
          ReviewerRole.parse,
          id: id,
          required: true,
        ),
        revision: r.integer(m, 'revision', id: id, required: true),
        date: r.string(m, 'date', id: id, required: true),
        locales: r.strings(m, 'locales', id: id),
      );

  final String? reviewerId;
  final ReviewerRole? role;

  /// The revision this approval was given for. An approval of an older
  /// revision does not count.
  final int? revision;
  final String? date;

  /// For language approvals: the languages checked.
  final List<String> locales;
}

class RevisionEntry {
  const RevisionEntry({this.revision, this.date, this.by, this.change});

  factory RevisionEntry.read(JsonReader r, Map<String, Object?> m, String id) =>
      RevisionEntry(
        revision: r.integer(m, 'revision', id: id, required: true),
        date: r.string(m, 'date', id: id, required: true),
        by: r.string(m, 'by', id: id, required: true),
        change: r.string(m, 'change', id: id),
      );

  final int? revision;
  final String? date;
  final String? by;
  final String? change;
}

/// Review block of a record or translation.
class Review {
  const Review({
    required this.status,
    required this.rawStatus,
    required this.revision,
    this.approvals = const [],
    this.history = const [],
  });

  static const Review missing = Review(
    status: null,
    rawStatus: null,
    revision: null,
  );

  factory Review.read(JsonReader r, Object? raw, String id) {
    final Map<String, Object?>? m = r.map(raw, 'review', id: id);
    if (m == null) {
      r.problem('missing "review" block', id: id);
      return missing;
    }
    return Review(
      status: r.enumValue(
        m,
        'status',
        ReviewStatus.parse,
        id: id,
        required: true,
      ),
      rawStatus: m['status'] is String ? m['status']! as String : null,
      revision: r.integer(m, 'revision', id: id, required: true),
      approvals: [
        for (final Map<String, Object?> a in r.objects(
          m['approvals'],
          'approvals',
          id: id,
        ))
          Approval.read(r, a, id),
      ],
      history: [
        for (final Map<String, Object?> h in r.objects(
          m['history'],
          'history',
          id: id,
        ))
          RevisionEntry.read(r, h, id),
      ],
    );
  }

  final ReviewStatus? status;
  final String? rawStatus;
  final int? revision;
  final List<Approval> approvals;
  final List<RevisionEntry> history;

  /// Approvals given for the current revision.
  Iterable<Approval> get current =>
      approvals.where((a) => a.revision != null && a.revision == revision);
}

/// A translation of an Arabic source text, with its own approval.
class Translation {
  const Translation({required this.text, this.sourceId, required this.review});

  factory Translation.read(JsonReader r, Map<String, Object?> m, String id) =>
      Translation(
        text: r.string(m, 'text', id: id, required: true),
        sourceId: r.string(m, 'sourceId', id: id),
        review: Review.read(r, m['review'], id),
      );

  final String? text;

  /// Translation source (translator / edition) in `religious_sources.json`.
  final String? sourceId;
  final Review review;
}

Map<String, Translation> _translations(
  JsonReader r,
  Map<String, Object?> m,
  String id,
) {
  final Map<String, Object?>? raw = r.map(
    m['translations'],
    'translations',
    id: id,
  );
  if (raw == null) return const {};
  final Map<String, Translation> out = {};
  raw.forEach((locale, value) {
    if (!ContentLocales.translated.contains(locale)) {
      r.problem(
        'translations.$locale: only ${ContentLocales.translated.join('/')} '
        'are translated; Arabic is the original text',
        id: id,
        code: IssueCode.invalidValue,
      );
      return;
    }
    final Map<String, Object?>? t = r.map(
      value,
      'translations.$locale',
      id: id,
    );
    if (t != null) out[locale] = Translation.read(r, t, '$id/$locale');
  });
  return out;
}

/// A scholarly explanation, kept apart from the original text and from
/// app instructions, with its own sources and approval.
class Explanation {
  const Explanation({
    required this.text,
    required this.sourceIds,
    required this.review,
  });

  static Explanation? read(JsonReader r, Object? raw, String id) {
    final Map<String, Object?>? m = r.map(raw, 'explanation', id: id);
    if (m == null) return null;
    return Explanation(
      text: r.text(m, 'text', id: id),
      sourceIds: r.strings(m, 'sourceIds', id: id),
      review: Review.read(r, m['review'], '$id/explanation'),
    );
  }

  final LocalizedText text;
  final List<String> sourceIds;
  final Review review;
}

// ---------------------------------------------------------------- evidence

/// A Quran verse (range) or a hadith used as evidence.
class Evidence {
  const Evidence({
    required this.id,
    required this.file,
    required this.type,
    required this.arabic,
    required this.arabicSourceId,
    required this.isExcerpt,
    required this.translations,
    required this.sourceId,
    required this.reference,
    required this.relatedStepIds,
    required this.review,
    this.surah,
    this.ayahStart,
    this.ayahEnd,
    this.collection,
    this.number,
    this.numberingScheme,
    this.narrator = LocalizedText.empty,
    this.grade,
    this.gradedBy,
    this.gradingSourceId,
    this.explanation,
    this.usedBy = const [],
  });

  factory Evidence.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    final EvidenceType? type = r.enumValue(
      m,
      'type',
      EvidenceType.parse,
      id: id,
      required: true,
    );
    final Map<String, Object?> arabic =
        r.map(m['arabic'], 'arabic', id: id) ?? const {};
    final Map<String, Object?> grading =
        r.map(m['grading'], 'grading', id: id) ?? const {};
    return Evidence(
      id: id,
      file: r.file,
      type: type,
      arabic: r.string(arabic, 'text', id: id),
      arabicSourceId: r.string(arabic, 'sourceId', id: id),
      isExcerpt: r.flag(arabic, 'isExcerpt', id: id),
      translations: _translations(r, m, id),
      sourceId: r.string(m, 'sourceId', id: id, required: true),
      reference: r.text(m, 'reference', id: id),
      relatedStepIds: r.strings(m, 'relatedStepIds', id: id),
      review: Review.read(r, m['review'], id),
      surah: r.integer(m, 'surah', id: id),
      ayahStart: r.integer(m, 'ayahStart', id: id),
      ayahEnd: r.integer(m, 'ayahEnd', id: id),
      collection: r.enumValue(m, 'collection', HadithCollection.parse, id: id),
      number: r.string(m, 'number', id: id),
      numberingScheme: r.string(m, 'numberingScheme', id: id),
      narrator: r.text(m, 'narrator', id: id),
      grade: r.enumValue(grading, 'grade', HadithGrade.parse, id: id),
      gradedBy: r.string(grading, 'gradedBy', id: id),
      gradingSourceId: r.string(grading, 'sourceId', id: id),
      explanation: Explanation.read(r, m['explanation'], id),
      usedBy: r.strings(m, 'usedBy', id: id),
    );
  }

  final String id;
  final String file;
  final EvidenceType? type;

  /// Original Arabic wording, imported from [arabicSourceId]. Never
  /// rewritten by the app.
  final String? arabic;
  final String? arabicSourceId;
  final bool isExcerpt;

  /// `so` / `en` translations, each approved separately.
  final Map<String, Translation> translations;
  final String? sourceId;

  /// Human-readable, verifiable reference (e.g. book, chapter, number).
  final LocalizedText reference;
  final List<String> relatedStepIds;
  final Review review;

  // Quran
  final int? surah;
  final int? ayahStart;
  final int? ayahEnd;

  // Hadith
  final HadithCollection? collection;
  final String? number;
  final String? numberingScheme;
  final LocalizedText narrator;
  final HadithGrade? grade;

  /// Scholar responsible for the grading.
  final String? gradedBy;
  final String? gradingSourceId;

  final Explanation? explanation;

  /// Other bundled files that show the same text (kept in sync by C12).
  final List<String> usedBy;
}

// ----------------------------------------------------------------- sources

class ReligiousSource {
  const ReligiousSource({
    required this.id,
    required this.kind,
    required this.title,
    required this.author,
    required this.edition,
    required this.numberingSchemes,
    required this.selectedNumberingScheme,
    required this.review,
  });

  factory ReligiousSource.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    return ReligiousSource(
      id: id,
      kind: r.string(m, 'kind', id: id, required: true),
      title: r.text(m, 'title', id: id),
      author: r.text(m, 'author', id: id),
      edition: r.string(m, 'edition', id: id),
      numberingSchemes: r.strings(m, 'numberingSchemes', id: id),
      selectedNumberingScheme: r.string(m, 'selectedNumberingScheme', id: id),
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;
  final String? kind;
  final LocalizedText title;
  final LocalizedText author;
  final String? edition;
  final List<String> numberingSchemes;
  final String? selectedNumberingScheme;
  final Review review;
}

/// A qualified reviewer. Contact details are never stored.
class Reviewer {
  const Reviewer({
    required this.id,
    required this.name,
    required this.roles,
    required this.locales,
    required this.qualifications,
    required this.active,
  });

  factory Reviewer.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    final List<ReviewerRole> roles = [];
    for (final String raw in r.strings(m, 'roles', id: id)) {
      final ReviewerRole? role = ReviewerRole.parse(raw);
      if (role == null) {
        r.problem('unknown role "$raw"', id: id, code: IssueCode.invalidValue);
      } else {
        roles.add(role);
      }
    }
    return Reviewer(
      id: id,
      name: r.string(m, 'name', id: id, required: true),
      roles: roles,
      locales: r.strings(m, 'locales', id: id),
      qualifications: r.string(m, 'qualifications', id: id, required: true),
      active: r.flag(m, 'active', id: id),
    );
  }

  final String id;
  final String? name;
  final List<ReviewerRole> roles;
  final List<String> locales;
  final String? qualifications;
  final bool active;
}

// ------------------------------------------------------------ guides, duas

List<LocalizedText> _textList(
  JsonReader r,
  Map<String, Object?> m,
  String key,
  String id,
) => [
  for (final Map<String, Object?> i in r.objects(m[key], key, id: id))
    r.text(i, 'text', id: id),
];

class GuideStep {
  const GuideStep({
    required this.id,
    required this.order,
    required this.title,
    required this.rulingId,
    required this.evidenceIds,
    required this.instructions,
    required this.review,
    this.sectionId,
    this.icon,
    this.location = LocalizedText.empty,
    this.condition = LocalizedText.empty,
    this.actions = const [],
    this.warnings = const [],
    this.orderNote = LocalizedText.empty,
    this.duaIds = const [],
  });

  factory GuideStep.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    return GuideStep(
      id: id,
      order: r.integer(m, 'order', id: id, required: true),
      title: r.text(m, 'title', id: id),
      rulingId: r.string(m, 'rulingId', id: id),
      evidenceIds: r.strings(m, 'evidenceIds', id: id),
      instructions: _textList(r, m, 'instructions', id),
      review: Review.read(r, m['review'], id),
      sectionId: r.string(m, 'sectionId', id: id),
      icon: r.string(m, 'icon', id: id),
      location: r.text(m, 'location', id: id),
      condition: r.text(m, 'condition', id: id),
      actions: _textList(r, m, 'actions', id),
      warnings: _textList(r, m, 'warnings', id),
      orderNote: r.text(m, 'orderNote', id: id),
      duaIds: r.strings(m, 'duaIds', id: id),
    );
  }

  final String id;
  final int? order;
  final LocalizedText title;
  final String? rulingId;
  final List<String> evidenceIds;

  /// App instructions (how to do it), separate from evidence text.
  final List<LocalizedText> instructions;
  final Review review;

  /// Timeline section of the guide (`day9`, …).
  final String? sectionId;

  /// Bundled ritual icon (`assets/icons/home/<icon>.svg`).
  final String? icon;
  final LocalizedText location;

  /// When the step applies only in some cases ("If you stay on the 13th").
  final LocalizedText condition;

  /// Checklist: what the pilgrim does.
  final List<LocalizedText> actions;
  final List<LocalizedText> warnings;

  /// Permitted variation in order or timing, as scholars explain it.
  final LocalizedText orderNote;
  final List<String> duaIds;
}

/// A day or stage of a guide's timeline.
class GuideSection {
  const GuideSection({
    required this.id,
    required this.title,
    required this.day,
  });

  factory GuideSection.read(JsonReader r, Map<String, Object?> m, String g) {
    final String id = r.string(m, 'id', id: g, required: true) ?? '?';
    return GuideSection(
      id: id,
      title: r.text(m, 'title', id: '$g/$id'),
      day: r.text(m, 'day', id: '$g/$id'),
    );
  }

  final String id;
  final LocalizedText title;
  final LocalizedText day;
}

class Guide {
  const Guide({
    required this.id,
    required this.ritual,
    required this.title,
    required this.steps,
    required this.review,
    this.intro = LocalizedText.empty,
    this.intention = LocalizedText.empty,
    this.sections = const [],
    this.comparison = const {},
  });

  /// Rows of the Hajj comparison screen, in display order.
  static const List<String> comparisonRows = [
    'intention',
    'ihram',
    'umrah',
    'tawaf',
    'sai',
    'hady',
    'sequence',
  ];

  factory Guide.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    final Map<String, LocalizedText?> comparison = {};
    final Map<String, Object?>? cmp = r.map(
      m['comparison'],
      'comparison',
      id: id,
    );
    cmp?.forEach((row, value) {
      if (!comparisonRows.contains(row)) {
        r.problem(
          'unknown comparison row "$row"',
          id: id,
          code: IssueCode.invalidValue,
        );
        return;
      }
      comparison[row] = value == null ? null : r.text(cmp, row, id: id);
    });
    return Guide(
      id: id,
      ritual: r.string(m, 'ritual', id: id, required: true),
      title: r.text(m, 'title', id: id),
      intro: r.text(m, 'intro', id: id),
      intention: r.text(m, 'intention', id: id),
      sections: [
        for (final Map<String, Object?> s in r.objects(
          m['sections'],
          'sections',
          id: id,
        ))
          GuideSection.read(r, s, id),
      ],
      comparison: comparison,
      steps: [
        for (final Map<String, Object?> s in r.objects(
          m['steps'],
          'steps',
          id: id,
        ))
          GuideStep.read(r, s),
      ],
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;
  final String? ritual;
  final LocalizedText title;

  /// Meaning of the rite (practical overview, not a ruling).
  final LocalizedText intro;
  final LocalizedText intention;
  final List<GuideSection> sections;

  /// Comparison row → text. A row present with `null` is a ruling that is
  /// still pending review.
  final Map<String, LocalizedText?> comparison;
  final List<GuideStep> steps;
  final Review review;

  GuideSection? section(String? id) =>
      sections.where((s) => s.id == id).firstOrNull;
}

class LabelledItem {
  const LabelledItem({
    required this.id,
    required this.label,
    this.note = LocalizedText.empty,
  });

  factory LabelledItem.read(
    JsonReader r,
    Map<String, Object?> m, {
    String key = 'label',
  }) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    return LabelledItem(
      id: id,
      label: r.text(m, key, id: id),
      note: r.text(m, 'note', id: id),
    );
  }

  final String id;
  final LocalizedText label;

  /// Optional short note (for example "no supplication per round").
  final LocalizedText note;
}

/// How a dua relates to the rites (Phase 11).
abstract final class DuaKind {
  /// Tied to a rite, place or time of Hajj or Umrah by its evidence.
  static const String ritual = 'ritual';

  /// Authentic and may be said at any time; never presented as a required
  /// part of a rite.
  static const String general = 'general';

  static const List<String> values = [ritual, general];
}

/// A supplication or remembrance from `duas.json` or `adhkar.json`.
class Dua {
  const Dua({
    required this.id,
    required this.file,
    required this.categoryId,
    required this.kind,
    required this.title,
    required this.arabic,
    required this.arabicEvidenceId,
    required this.translations,
    required this.context,
    required this.evidenceIds,
    required this.relatedStepIds,
    required this.audioId,
    required this.review,
  });

  factory Dua.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    final Map<String, Object?> arabic =
        r.map(m['arabic'], 'arabic', id: id) ?? const {};
    return Dua(
      id: id,
      file: r.file,
      categoryId: r.string(m, 'categoryId', id: id, required: true),
      kind: r.string(m, 'kind', id: id),
      title: r.text(m, 'title', id: id),
      arabic: r.string(arabic, 'text', id: id),
      arabicEvidenceId: r.string(arabic, 'evidenceId', id: id),
      translations: _translations(r, m, id),
      context: r.text(m, 'context', id: id),
      evidenceIds: r.strings(m, 'evidenceIds', id: id),
      relatedStepIds: r.strings(m, 'relatedStepIds', id: id),
      audioId: r.string(m, 'audioId', id: id),
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;

  /// The file it comes from (`duas.json` or `adhkar.json`).
  final String file;
  final String? categoryId;

  /// One of [DuaKind.values].
  final String? kind;
  final LocalizedText title;

  /// Original wording: an exact excerpt of [arabicEvidenceId]'s text.
  final String? arabic;
  final String? arabicEvidenceId;
  final Map<String, Translation> translations;

  /// When it is recited, as the evidence supports (no invented counts).
  final LocalizedText context;

  /// The Quran or hadith records the wording comes from.
  final List<String> evidenceIds;
  final List<String> relatedStepIds;

  /// Its recording in `audio_manifest.json`, if one is bundled.
  final String? audioId;
  final Review review;

  bool get isRitual => kind == DuaKind.ritual;

  /// Stable key for saving the dua as a bookmark.
  String get bookmarkKey => 'dua:$id';
}

/// A sentence of a recording, with manually verified timestamps, used to
/// highlight [start]..[end] (UTF-16 offsets) of the dua's Arabic text.
class AudioSegment {
  const AudioSegment({
    required this.startMs,
    required this.endMs,
    required this.start,
    required this.end,
  });

  factory AudioSegment.read(JsonReader r, Map<String, Object?> m, String id) =>
      AudioSegment(
        startMs: r.integer(m, 'startMs', id: id) ?? -1,
        endMs: r.integer(m, 'endMs', id: id) ?? -1,
        start: r.integer(m, 'start', id: id) ?? -1,
        end: r.integer(m, 'end', id: id) ?? -1,
      );

  final int startMs;
  final int endMs;
  final int start;
  final int end;
}

/// A bundled human recitation (`audio_manifest.json`).
class AudioRecord {
  const AudioRecord({
    required this.id,
    required this.duaId,
    required this.path,
    required this.reciter,
    required this.durationMs,
    required this.license,
    required this.segments,
    required this.review,
  });

  factory AudioRecord.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    final Map<String, Object?> license =
        r.map(m['license'], 'license', id: id) ?? const {};
    return AudioRecord(
      id: id,
      duaId: r.string(m, 'duaId', id: id, required: true),
      path: r.string(m, 'path', id: id, required: true),
      reciter: r.text(m, 'reciter', id: id),
      durationMs: r.integer(m, 'durationMs', id: id),
      license: AudioLicense(
        type: r.string(license, 'type', id: id),
        holder: r.string(license, 'holder', id: id),
        permission: r.string(license, 'permission', id: id),
      ),
      segments: [
        for (final Map<String, Object?> x in r.objects(
          m['segments'],
          'segments',
          id: id,
        ))
          AudioSegment.read(r, x, id),
      ],
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;
  final String? duaId;

  /// Asset path under one of [AudioManifest.folders].
  final String? path;
  final LocalizedText reciter;
  final int? durationMs;
  final AudioLicense license;
  final List<AudioSegment> segments;

  /// Covers the match with the Arabic text, the audio quality and the
  /// licence; reviewers are listed in its approvals.
  final Review review;

  Duration? get duration =>
      durationMs == null ? null : Duration(milliseconds: durationMs!);
}

class AudioLicense {
  const AudioLicense({this.type, this.holder, this.permission});

  final String? type;
  final String? holder;

  /// Where the written permission is kept (document reference).
  final String? permission;

  bool get isComplete => type != null && holder != null && permission != null;
}

/// Allowed folders and extensions for recordings.
abstract final class AudioManifest {
  static const List<String> folders = [
    'assets/audio/duas/',
    'assets/audio/adhkar/',
    'assets/audio/talbiyah/',
    'assets/audio/hajj/',
    'assets/audio/umrah/',
  ];
  static const List<String> extensions = ['.mp3', '.m4a'];
}

// ----------------------------------------------------------------- rulings

/// One school's (or group of schools') classification of a step.
class RulingPosition {
  const RulingPosition({
    required this.schools,
    required this.category,
    required this.evidenceIds,
    required this.scholarlySourceIds,
    required this.note,
  });

  factory RulingPosition.read(JsonReader r, Map<String, Object?> m, String id) {
    final List<Madhhab> schools = [];
    for (final String raw in r.strings(m, 'schools', id: id)) {
      final Madhhab? s = Madhhab.parse(raw);
      if (s == null) {
        r.problem(
          'unknown school "$raw"',
          id: id,
          code: IssueCode.invalidValue,
        );
      } else {
        schools.add(s);
      }
    }
    return RulingPosition(
      schools: schools,
      category: r.enumValue(
        m,
        'category',
        RulingCategory.parse,
        id: id,
        required: true,
      ),
      evidenceIds: r.strings(m, 'evidenceIds', id: id),
      scholarlySourceIds: r.strings(m, 'scholarlySourceIds', id: id),
      note: r.text(m, 'note', id: id),
    );
  }

  final List<Madhhab> schools;
  final RulingCategory? category;
  final List<String> evidenceIds;

  /// Works that document this position.
  final List<String> scholarlySourceIds;
  final LocalizedText note;
}

/// The ruling of one step. Several positions mean a recognised scholarly
/// difference; the app must show them, never just one.
class StepRuling {
  const StepRuling({
    required this.id,
    required this.stepId,
    required this.positions,
    required this.review,
  });

  factory StepRuling.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    final List<RulingPosition> positions = [
      for (final Map<String, Object?> p in r.objects(
        m['positions'],
        'positions',
        id: id,
      ))
        RulingPosition.read(r, p, id),
    ];
    if (positions.isEmpty) {
      r.problem('a ruling needs at least one position', id: id);
    }
    return StepRuling(
      id: id,
      stepId: r.string(m, 'stepId', id: id, required: true),
      positions: positions,
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;
  final String? stepId;
  final List<RulingPosition> positions;
  final Review review;

  bool get hasDifference => positions.map((p) => p.category).toSet().length > 1;
}

// ------------------------------------------------- mistakes, guidance

/// Category of a common mistake (Phase 10), in display order.
abstract final class MistakeCategory {
  static const List<String> all = [
    'miqat',
    'ihram',
    'talbiyah',
    'tawaf',
    'sai',
    'arafah',
    'muzdalifah',
    'mina',
    'jamarat',
    'hair',
  ];
}

/// Who a mistake or guidance topic is for.
abstract final class Audience {
  static const String all = 'all';
  static const String men = 'men';
  static const String women = 'women';
  static const List<String> values = [all, men, women];
}

/// The rites a mistake applies to.
abstract final class Rite {
  static const List<String> values = ['umrah', 'tamattu', 'qiran', 'ifrad'];
}

class Mistake {
  const Mistake({
    required this.id,
    required this.category,
    required this.stepIds,
    required this.rites,
    required this.audience,
    required this.mistake,
    required this.correct,
    required this.explanation,
    required this.evidenceIds,
    required this.illustrationIds,
    required this.review,
  });

  factory Mistake.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    return Mistake(
      id: id,
      category: r.string(m, 'category', id: id),
      stepIds: r.strings(m, 'stepIds', id: id),
      rites: r.strings(m, 'rites', id: id),
      audience: r.string(m, 'audience', id: id) ?? Audience.all,
      mistake: r.text(m, 'mistake', id: id),
      correct: r.text(m, 'correct', id: id),
      explanation: r.text(m, 'explanation', id: id),
      evidenceIds: r.strings(m, 'evidenceIds', id: id),
      illustrationIds: r.strings(m, 'illustrationIds', id: id),
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;

  /// One of [MistakeCategory.all].
  final String? category;
  final List<String> stepIds;

  /// Hajj or Umrah types it applies to ([Rite.values]).
  final List<String> rites;
  final String audience;
  final LocalizedText mistake;
  final LocalizedText correct;
  final LocalizedText explanation;
  final List<String> evidenceIds;
  final List<String> illustrationIds;
  final Review review;
}

/// The Phase 10 guidance areas; each has its own file.
enum GuidanceSection {
  men('men_guidance.json'),
  women('women_guidance.json'),
  prohibitions('ihram_prohibitions.json'),
  special('special_circumstances.json'),
  fidya('fidya_rulings.json');

  const GuidanceSection(this.file);
  final String file;

  static GuidanceSection? parse(String? name) {
    for (final GuidanceSection s in values) {
      if (s.name == name) return s;
    }
    return null;
  }
}

/// A labelled part of a guidance topic (who it applies to, exceptions,
/// consequence, deliberate / forgetful / ignorance / necessity cases,
/// scholarly differences, conditions).
class GuidanceDetail {
  const GuidanceDetail({required this.kind, required this.text});

  factory GuidanceDetail.read(JsonReader r, Map<String, Object?> m, String id) {
    final String kind = r.string(m, 'kind', id: id, required: true) ?? '?';
    if (!kinds.contains(kind)) {
      r.problem(
        'unknown detail kind "$kind"',
        id: id,
        code: IssueCode.invalidValue,
      );
    }
    return GuidanceDetail(
      kind: kind,
      text: r.text(m, 'text', id: id),
    );
  }

  static const List<String> kinds = [
    'applies_to',
    'conditions',
    'exceptions',
    'consequence',
    'deliberate',
    'forgetful',
    'ignorance',
    'necessity',
    'differences',
  ];

  final String kind;
  final LocalizedText text;
}

/// One guidance topic (men, women, ihram prohibitions, special
/// circumstances, fidya): practical points, labelled details, ruling
/// positions per school, warnings and links.
class GuidanceTopic {
  const GuidanceTopic({
    required this.id,
    required this.section,
    required this.order,
    required this.title,
    required this.summary,
    required this.audience,
    required this.points,
    required this.details,
    required this.positions,
    required this.warnings,
    required this.evidenceIds,
    required this.relatedStepIds,
    required this.illustrationIds,
    required this.mistakeIds,
    required this.askScholar,
    required this.review,
  });

  factory GuidanceTopic.read(
    JsonReader r,
    Map<String, Object?> m,
    GuidanceSection section,
  ) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    List<LocalizedText> texts(String key) => [
      for (final Map<String, Object?> v in r.objects(m[key], key, id: id))
        r.text({'t': v}, 't', id: id),
    ];
    return GuidanceTopic(
      id: id,
      section: section,
      order: r.integer(m, 'order', id: id) ?? 0,
      title: r.text(m, 'title', id: id),
      summary: r.text(m, 'summary', id: id),
      audience: r.string(m, 'audience', id: id) ?? Audience.all,
      points: texts('points'),
      details: [
        for (final Map<String, Object?> d in r.objects(
          m['details'],
          'details',
          id: id,
        ))
          GuidanceDetail.read(r, d, id),
      ],
      positions: [
        for (final Map<String, Object?> p in r.objects(
          m['positions'],
          'positions',
          id: id,
        ))
          RulingPosition.read(r, p, id),
      ],
      warnings: texts('warnings'),
      evidenceIds: r.strings(m, 'evidenceIds', id: id),
      relatedStepIds: r.strings(m, 'relatedStepIds', id: id),
      illustrationIds: r.strings(m, 'illustrationIds', id: id),
      mistakeIds: r.strings(m, 'mistakeIds', id: id),
      askScholar: r.flag(m, 'askScholar', id: id),
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;
  final GuidanceSection section;
  final int order;
  final LocalizedText title;
  final LocalizedText summary;
  final String audience;

  /// Concise practical guidance.
  final List<LocalizedText> points;
  final List<GuidanceDetail> details;

  /// Classification per school, with evidence and the works cited.
  final List<RulingPosition> positions;
  final List<LocalizedText> warnings;
  final List<String> evidenceIds;
  final List<String> relatedStepIds;
  final List<String> illustrationIds;
  final List<String> mistakeIds;

  /// Show "ask a qualified scholar about your own case".
  final bool askScholar;
  final Review review;

  /// Stable key for saving the topic as a bookmark.
  String get bookmarkKey => 'topic:$id';
}

// ------------------------------------------------------------- illustrations

/// Category of an educational illustration (Phase 09); also its folder
/// under `assets/images/`.
abstract final class IllustrationCategory {
  static const String hajj = 'hajj';
  static const String umrah = 'umrah';
  static const String diagram = 'diagram';
  static const String commonMistake = 'common_mistake';
  static const String men = 'men';
  static const String women = 'women';

  static const Map<String, String> folders = {
    hajj: 'hajj',
    umrah: 'umrah',
    diagram: 'diagrams',
    commonMistake: 'common_mistakes',
    men: 'men',
    women: 'women',
  };
}

/// One legend row: a numbered marker in the drawing, or the correct /
/// incorrect panel of a side-by-side comparison.
class IllustrationLegend {
  const IllustrationLegend({this.marker, this.kind, required this.text});

  factory IllustrationLegend.read(
    JsonReader r,
    Map<String, Object?> m,
    String id,
  ) {
    final String? kind = r.string(m, 'kind', id: id);
    if (kind != null && kind != correct && kind != incorrect) {
      r.problem(
        'legend kind must be "$correct" or "$incorrect"',
        id: id,
        code: IssueCode.invalidValue,
      );
    }
    return IllustrationLegend(
      marker: r.string(m, 'marker', id: id),
      kind: kind,
      text: r.text(m, 'text', id: id),
    );
  }

  static const String correct = 'correct';
  static const String incorrect = 'incorrect';

  final String? marker;
  final String? kind;
  final LocalizedText text;
}

/// Where an illustration came from and under which terms it is used.
class IllustrationSource {
  const IllustrationSource({
    required this.kind,
    required this.createdBy,
    required this.license,
    this.generator,
    this.rightsHolder,
  });

  factory IllustrationSource.read(JsonReader r, Object? raw, String id) {
    final Map<String, Object?> m =
        r.map(raw, 'source', id: id) ?? const <String, Object?>{};
    if (raw == null) r.problem('missing "source"', id: id);
    return IllustrationSource(
      kind: r.string(m, 'kind', id: id, required: true) ?? '?',
      createdBy: r.string(m, 'createdBy', id: id, required: true) ?? '?',
      license: r.string(m, 'license', id: id, required: true) ?? '?',
      generator: r.string(m, 'generator', id: id),
      rightsHolder: r.string(m, 'rightsHolder', id: id),
    );
  }

  final String kind;
  final String createdBy;
  final String license;
  final String? generator;
  final String? rightsHolder;
}

/// An educational illustration (`illustrations.json`). [primaryFor] lists
/// the steps that show it at the top; on its other [stepIds] it appears
/// with the step's other illustrations.
class Illustration {
  const Illustration({
    required this.id,
    required this.category,
    required this.title,
    required this.asset,
    required this.order,
    required this.stepIds,
    required this.primaryFor,
    required this.description,
    required this.legend,
    required this.evidenceIds,
    required this.mistakeIds,
    required this.source,
    required this.review,
  });

  factory Illustration.read(JsonReader r, Map<String, Object?> m) {
    final String id = r.string(m, 'id', required: true) ?? '?';
    return Illustration(
      id: id,
      category: r.string(m, 'category', id: id, required: true) ?? '?',
      title: r.text(m, 'title', id: id),
      asset: r.string(m, 'asset', id: id, required: true) ?? '',
      order: r.integer(m, 'order', id: id) ?? 0,
      stepIds: r.strings(m, 'stepIds', id: id),
      primaryFor: r.strings(m, 'primaryFor', id: id),
      description: r.text(m, 'description', id: id),
      legend: [
        for (final Map<String, Object?> l in r.objects(
          m['legend'],
          'legend',
          id: id,
        ))
          IllustrationLegend.read(r, l, id),
      ],
      evidenceIds: r.strings(m, 'evidenceIds', id: id),
      mistakeIds: r.strings(m, 'mistakeIds', id: id),
      source: IllustrationSource.read(r, m['source'], id),
      review: Review.read(r, m['review'], id),
    );
  }

  final String id;
  final String category;

  /// Short caption, per language.
  final LocalizedText title;

  /// Bundled asset path, e.g. `assets/images/diagrams/tawaf_top_view.svg`.
  final String asset;
  final int order;
  final List<String> stepIds;
  final List<String> primaryFor;

  /// Accessibility description (alt text), per language.
  final LocalizedText description;
  final List<IllustrationLegend> legend;
  final List<String> evidenceIds;
  final List<String> mistakeIds;
  final IllustrationSource source;
  final Review review;

  /// A side-by-side correct / incorrect comparison.
  bool get isComparison => legend.any((l) => l.kind != null);
}
