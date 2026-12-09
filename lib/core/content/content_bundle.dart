/// All religious content files, parsed. Built from decoded JSON, so the
/// same code runs in the app (asset bundle) and in the command-line
/// validator (files on disk).
library;

import 'content_issue.dart';
import 'content_models.dart';
import 'content_types.dart';

/// File names in `assets/data/` (docs/RELIGIOUS_CONTENT_MODEL.md §2).
abstract final class ContentFiles {
  static const int schemaVersion = 1;
  static const String dir = 'assets/data';

  static const String sources = 'religious_sources.json';
  static const String quran = 'quran.json';
  static const String hadith = 'hadith.json';
  static const String umrah = 'umrah.json';
  static const String hajjTamattu = 'hajj_tamattu.json';
  static const String hajjQiran = 'hajj_qiran.json';
  static const String hajjIfrad = 'hajj_ifrad.json';
  static const String duas = 'duas.json';
  static const String adhkar = 'adhkar.json';
  static const String audioManifest = 'audio_manifest.json';
  static const String rulings = 'rulings.json';
  static const String mistakes = 'common_mistakes.json';
  static const String circumstances = 'special_circumstances.json';
  static const String menGuidance = 'men_guidance.json';
  static const String womenGuidance = 'women_guidance.json';
  static const String prohibitions = 'ihram_prohibitions.json';
  static const String fidya = 'fidya_rulings.json';
  static const String illustrations = 'illustrations.json';

  /// Not a content file; checked for consistency with `quran.json` (C12).
  static const String homeHero = 'home_hero.json';

  static const List<String> guides = [umrah, hajjTamattu, hajjQiran, hajjIfrad];

  /// Ritual icons a step may use (`assets/icons/home/<name>.svg`).
  static const List<String> ritualIcons = [
    'checklist',
    'duas',
    'miqat',
    'ihram',
    'tawaf_counter',
    'sai_counter',
    'hair',
    'umrah',
    'tent',
    'hajj',
    'muzdalifah',
    'jamarat',
    'sacrifice',
    'farewell',
  ];

  static const List<String> all = [
    sources,
    quran,
    hadith,
    ...guides,
    duas,
    rulings,
    mistakes,
    circumstances,
    illustrations,
    menGuidance,
    womenGuidance,
    prohibitions,
    fidya,
    adhkar,
    audioManifest,
  ];

  static String path(String name) => '$dir/$name';
}

/// A file that could not be read (missing asset, invalid JSON, …).
class ContentLoadFailure {
  const ContentLoadFailure(this.message);
  final String message;
}

class ContentBundle {
  ContentBundle._({
    required this.contentVersions,
    required this.evidence,
    required this.sources,
    required this.reviewers,
    required this.guides,
    required this.duaCategories,
    required this.duas,
    required this.audio,
    required this.classifications,
    required this.schools,
    required this.rulings,
    required this.mistakes,
    required this.topics,
    required this.illustrations,
    required this.homeHero,
    required this.parseIssues,
    required this.idOccurrences,
  });

  /// [files] maps a file name to its decoded JSON (a `Map`) or to a
  /// [ContentLoadFailure]. Missing entries count as missing files.
  factory ContentBundle.parse(Map<String, Object?> files) {
    final List<ContentIssue> issues = [];
    final Map<String, String> versions = {};
    final Map<String, List<String>> ids = {};

    void seen(String id, String file) => (ids[id] ??= []).add(file);

    Map<String, Object?>? root(String file) {
      final Object? raw = files[file];
      final JsonReader r = JsonReader(file, issues);
      if (raw == null) {
        r.problem('file is missing');
        return null;
      }
      if (raw is ContentLoadFailure) {
        r.problem(raw.message);
        return null;
      }
      if (raw is! Map<String, Object?>) {
        r.problem('top level must be a JSON object');
        return null;
      }
      final Object? schema = raw['schemaVersion'];
      if (schema != ContentFiles.schemaVersion) {
        r.problem(
          'unsupported schemaVersion $schema '
          '(expected ${ContentFiles.schemaVersion})',
        );
        return null;
      }
      final Object? version = raw['contentVersion'];
      if (version is String) versions[file] = version;
      return raw;
    }

    // Sources and reviewers
    final Map<String, ReligiousSource> sources = {};
    final Map<String, Reviewer> reviewers = {};
    final Map<String, Object?>? src = root(ContentFiles.sources);
    if (src != null) {
      final JsonReader r = JsonReader(ContentFiles.sources, issues);
      for (final Map<String, Object?> m in r.objects(
        src['sources'],
        'sources',
      )) {
        final ReligiousSource s = ReligiousSource.read(r, m);
        sources[s.id] = s;
        seen(s.id, r.file);
      }
      for (final Map<String, Object?> m in r.objects(
        src['reviewers'],
        'reviewers',
      )) {
        final Reviewer v = Reviewer.read(r, m);
        reviewers[v.id] = v;
        seen(v.id, r.file);
      }
    }

    // Evidence
    final Map<String, Evidence> evidence = {};
    for (final (String file, EvidenceType type) in [
      (ContentFiles.quran, EvidenceType.quran),
      (ContentFiles.hadith, EvidenceType.hadith),
    ]) {
      final Map<String, Object?>? m = root(file);
      if (m == null) continue;
      final JsonReader r = JsonReader(file, issues);
      for (final Map<String, Object?> rec in r.objects(
        m['records'],
        'records',
      )) {
        final Evidence e = Evidence.read(r, rec);
        if (e.type != null && e.type != type) {
          r.problem(
            'type "${e.type!.wire}" does not belong in $file',
            id: e.id,
            code: IssueCode.invalidValue,
          );
        }
        evidence[e.id] = e;
        seen(e.id, file);
      }
    }

    // Guides
    final Map<String, Guide> guides = {};
    for (final String file in ContentFiles.guides) {
      final Map<String, Object?>? m = root(file);
      if (m == null) continue;
      final JsonReader r = JsonReader(file, issues);
      final Map<String, Object?>? g = r.map(m['guide'], 'guide');
      if (g == null) {
        r.problem('missing "guide"');
        continue;
      }
      final Guide guide = Guide.read(r, g);
      if (guide.ritual != null) guides[guide.ritual!] = guide;
      seen(guide.id, file);
      for (final GuideStep s in guide.steps) {
        seen(s.id, file);
      }
    }

    // Duas
    final List<LabelledItem> duaCategories = [];
    final Map<String, Dua> duas = {};
    final Map<String, Object?>? d = root(ContentFiles.duas);
    if (d != null) {
      final JsonReader r = JsonReader(ContentFiles.duas, issues);
      for (final Map<String, Object?> m in r.objects(
        d['categories'],
        'categories',
      )) {
        final LabelledItem c = LabelledItem.read(r, m, key: 'title');
        duaCategories.add(c);
        seen('dua_category:${c.id}', r.file);
      }
      for (final Map<String, Object?> m in r.objects(d['records'], 'records')) {
        final Dua dua = Dua.read(r, m);
        duas[dua.id] = dua;
        seen(dua.id, r.file);
      }
    }
    // Adhkar (Phase 11): same shape, categories listed in duas.json.
    final Map<String, Object?>? ad = root(ContentFiles.adhkar);
    if (ad != null) {
      final JsonReader r = JsonReader(ContentFiles.adhkar, issues);
      for (final Map<String, Object?> m in r.objects(
        ad['records'],
        'records',
      )) {
        final Dua dua = Dua.read(r, m);
        duas[dua.id] = dua;
        seen(dua.id, r.file);
      }
    }

    // Audio manifest (Phase 11)
    final Map<String, AudioRecord> audio = {};
    final Map<String, Object?>? au = root(ContentFiles.audioManifest);
    if (au != null) {
      final JsonReader r = JsonReader(ContentFiles.audioManifest, issues);
      for (final Map<String, Object?> m in r.objects(
        au['records'],
        'records',
      )) {
        final AudioRecord x = AudioRecord.read(r, m);
        audio[x.id] = x;
        seen(x.id, r.file);
      }
    }

    // Rulings
    final List<LabelledItem> classifications = [];
    final List<LabelledItem> schools = [];
    final Map<String, StepRuling> rulings = {};
    final Map<String, Object?>? ru = root(ContentFiles.rulings);
    if (ru != null) {
      final JsonReader r = JsonReader(ContentFiles.rulings, issues);
      for (final Map<String, Object?> m in r.objects(
        ru['classifications'],
        'classifications',
      )) {
        final LabelledItem c = LabelledItem.read(r, m);
        if (RulingCategory.parse(c.id) == null) {
          r.problem(
            'unknown classification "${c.id}"',
            id: c.id,
            code: IssueCode.invalidValue,
          );
        }
        classifications.add(c);
      }
      for (final Map<String, Object?> m in r.objects(
        ru['schools'],
        'schools',
      )) {
        final LabelledItem s = LabelledItem.read(r, m);
        if (Madhhab.parse(s.id) == null) {
          r.problem(
            'unknown school "${s.id}"',
            id: s.id,
            code: IssueCode.invalidValue,
          );
        }
        schools.add(s);
      }
      for (final Map<String, Object?> m in r.objects(
        ru['records'],
        'records',
      )) {
        final StepRuling sr = StepRuling.read(r, m);
        rulings[sr.id] = sr;
        seen(sr.id, r.file);
      }
    }

    // Mistakes and special circumstances
    final Map<String, Mistake> mistakes = {};
    final Map<String, Object?>? mi = root(ContentFiles.mistakes);
    if (mi != null) {
      final JsonReader r = JsonReader(ContentFiles.mistakes, issues);
      for (final Map<String, Object?> m in r.objects(
        mi['records'],
        'records',
      )) {
        final Mistake x = Mistake.read(r, m);
        mistakes[x.id] = x;
        seen(x.id, r.file);
      }
    }
    // Guidance (Phase 10): men, women, prohibitions, special, fidya
    final Map<String, GuidanceTopic> topics = {};
    for (final GuidanceSection section in GuidanceSection.values) {
      final Map<String, Object?>? g = root(section.file);
      if (g == null) continue;
      final JsonReader r = JsonReader(section.file, issues);
      for (final Map<String, Object?> m in r.objects(g['records'], 'records')) {
        final GuidanceTopic x = GuidanceTopic.read(r, m, section);
        topics[x.id] = x;
        seen(x.id, r.file);
      }
    }

    // Educational illustrations (Phase 09)
    final Map<String, Illustration> illustrations = {};
    final Map<String, Object?>? il = root(ContentFiles.illustrations);
    if (il != null) {
      final JsonReader r = JsonReader(ContentFiles.illustrations, issues);
      for (final Map<String, Object?> m in r.objects(
        il['records'],
        'records',
      )) {
        final Illustration x = Illustration.read(r, m);
        illustrations[x.id] = x;
        seen(x.id, r.file);
      }
    }

    final Object? hero = files[ContentFiles.homeHero];
    return ContentBundle._(
      contentVersions: versions,
      evidence: evidence,
      sources: sources,
      reviewers: reviewers,
      guides: guides,
      duaCategories: duaCategories,
      duas: duas,
      audio: audio,
      classifications: classifications,
      schools: schools,
      rulings: rulings,
      mistakes: mistakes,
      topics: topics,
      illustrations: illustrations,
      homeHero: hero is Map<String, Object?> ? hero : null,
      parseIssues: issues,
      idOccurrences: ids,
    );
  }

  /// `contentVersion` of each file (should all be equal).
  final Map<String, String> contentVersions;
  final Map<String, Evidence> evidence;
  final Map<String, ReligiousSource> sources;
  final Map<String, Reviewer> reviewers;

  /// Keyed by ritual: `umrah`, `hajj_tamattu`, `hajj_qiran`, `hajj_ifrad`.
  final Map<String, Guide> guides;
  final List<LabelledItem> duaCategories;
  final Map<String, Dua> duas;

  /// Bundled recordings by id (Phase 11).
  final Map<String, AudioRecord> audio;
  final List<LabelledItem> classifications;
  final List<LabelledItem> schools;
  final Map<String, StepRuling> rulings;
  final Map<String, Mistake> mistakes;

  /// Guidance topics of every [GuidanceSection], by id.
  final Map<String, GuidanceTopic> topics;
  final Map<String, Illustration> illustrations;
  final Map<String, Object?>? homeHero;

  /// Structure problems found while reading.
  final List<ContentIssue> parseIssues;

  /// Every record ID and the files it appears in (for duplicate checks).
  final Map<String, List<String>> idOccurrences;

  late final Map<String, GuideStep> steps = {
    for (final Guide g in guides.values)
      for (final GuideStep s in g.steps) s.id: s,
  };

  /// The ritual whose guide contains [stepId].
  String? ritualOfStep(String stepId) {
    for (final MapEntry<String, Guide> e in guides.entries) {
      if (e.value.steps.any((s) => s.id == stepId)) return e.key;
    }
    return null;
  }
}
