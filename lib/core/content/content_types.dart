/// Enumerations and small value types of the religious content model
/// (docs/RELIGIOUS_CONTENT_MODEL.md). Pure Dart, no Flutter import, so the
/// command-line validator (`tool/validate_content.dart`) can use it.
library;

/// Review status of a record or of one translation.
///
/// Only [approved] content may appear in production, and only when the
/// approval rules hold (see `ContentPolicy`).
enum ReviewStatus implements WireValue {
  draft('draft'),
  pendingReview('pending_review'),
  verified('verified'),
  approved('approved'),
  rejected('rejected');

  const ReviewStatus(this.wire);

  /// Value used in JSON.
  @override
  final String wire;

  static ReviewStatus? parse(Object? value) => _byWire(values, value);
}

enum EvidenceType implements WireValue {
  quran('quran'),
  hadith('hadith');

  const EvidenceType(this.wire);
  @override
  final String wire;

  static EvidenceType? parse(Object? value) => _byWire(values, value);
}

/// Ruling classifications. Wire names follow the brief: Rukun (ركن),
/// Waajib (واجب), Sunnah (سنة), Permissible (مباح), Disliked (مكروه),
/// Prohibited (حرام). `shart` (شرط, condition) records a school that holds
/// an act to be a condition of validity rather than a pillar (e.g. the
/// Hanafi view of ihram).
enum RulingCategory implements WireValue {
  shart('shart'),
  rukn('rukn'),
  wajib('wajib'),
  sunnah('sunnah'),
  mubah('mubah'),
  makruh('makruh'),
  haram('haram');

  const RulingCategory(this.wire);
  @override
  final String wire;

  /// Categories that must carry evidence before approval.
  bool get needsEvidence =>
      this == shart || this == rukn || this == wajib || this == haram;

  static RulingCategory? parse(Object? value) => _byWire(values, value);
}

enum Madhhab implements WireValue {
  hanafi('hanafi'),
  maliki('maliki'),
  shafii('shafii'),
  hanbali('hanbali');

  const Madhhab(this.wire);
  @override
  final String wire;

  static Madhhab? parse(Object? value) => _byWire(values, value);
}

/// Hadith grades. Only [sahih] and [hasan] may be used as evidence; the
/// others exist so a weak narration can be documented as weak.
enum HadithGrade implements WireValue {
  sahih('sahih'),
  hasan('hasan'),
  daif('daif'),
  mawdu('mawdu');

  const HadithGrade(this.wire);
  @override
  final String wire;

  bool get acceptableAsEvidence => this == sahih || this == hasan;

  static HadithGrade? parse(Object? value) => _byWire(values, value);
}

enum HadithCollection implements WireValue {
  sahihBukhari('sahih_bukhari', 'src_bukhari'),
  sahihMuslim('sahih_muslim', 'src_muslim'),
  sunanAbiDawud('sunan_abi_dawud', 'src_abu_dawud'),
  jamiTirmidhi('jami_tirmidhi', 'src_tirmidhi'),
  sunanNasai('sunan_nasai', 'src_nasai'),
  sunanIbnMajah('sunan_ibn_majah', 'src_ibn_majah');

  const HadithCollection(this.wire, this.sourceId);
  @override
  final String wire;

  /// Matching entry in `religious_sources.json`.
  final String sourceId;

  /// The two Sahih collections. A narration from the other books needs an
  /// individual grading with the grading scholar named.
  bool get isSahihCollection => this == sahihBukhari || this == sahihMuslim;

  static HadithCollection? parse(Object? value) => _byWire(values, value);
}

enum ReviewerRole implements WireValue {
  sharia('sharia'),
  language('language'),
  editor('editor');

  const ReviewerRole(this.wire);
  @override
  final String wire;

  static ReviewerRole? parse(Object? value) => _byWire(values, value);
}

/// Where the app runs: `dev` shows drafts with a label; `prod` shows only
/// approved content.
enum PublicationChannel { dev, prod }

/// Supported content languages. Somali is the default.
abstract final class ContentLocales {
  static const String so = 'so';
  static const String en = 'en';
  static const String ar = 'ar';
  static const List<String> all = [so, en, ar];

  /// Languages that need a translation of an Arabic source text.
  static const List<String> translated = [so, en];
}

/// Text in up to three languages. Empty strings are treated as missing.
class LocalizedText {
  const LocalizedText(this.values);

  static const LocalizedText empty = LocalizedText({});

  final Map<String, String> values;

  String? operator [](String locale) => values[locale];

  bool has(String locale) => (values[locale] ?? '').trim().isNotEmpty;

  /// Locales from [required] that have no text.
  List<String> missing(Iterable<String> required) => [
    for (final String l in required)
      if (!has(l)) l,
  ];

  /// Text in [locale], else Somali, else any language.
  String? pick(String locale) {
    if (has(locale)) return values[locale];
    if (has(ContentLocales.so)) return values[ContentLocales.so];
    for (final String v in values.values) {
      if (v.trim().isNotEmpty) return v;
    }
    return null;
  }
}

/// An enum value with its JSON spelling.
abstract interface class WireValue {
  String get wire;
}

T? _byWire<T extends WireValue>(List<T> values, Object? value) {
  if (value is! String) return null;
  for (final T v in values) {
    if (v.wire == value) return v;
  }
  return null;
}
