// Test fixtures for the content engine.
//
// Every text here is an obviously fake marker ("FIXTURE …"). No Quran,
// hadith or ruling wording is used in tests (REQUIREMENTS §7.1).
import 'dart:convert';

import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_issue.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';

const String date = '2026-12-08';

Map<String, Object?> history([int revision = 1]) => {
  'revision': revision,
  'date': date,
  'by': 'editor:fixture',
  'change': 'fixture',
};

Map<String, Object?> sharia(String reviewer, [int revision = 1]) => {
  'reviewerId': reviewer,
  'role': 'sharia',
  'revision': revision,
  'date': date,
};

Map<String, Object?> approved([int revision = 1]) => {
  'status': 'approved',
  'revision': revision,
  'approvals': [sharia('rev_a', revision), sharia('rev_b', revision)],
  'history': [for (int r = 1; r <= revision; r++) history(r)],
};

/// [approved] plus one language approval for every UI language (rule C15:
/// guides, steps, duas, rulings, mistakes, guidance, illustrations).
Map<String, Object?> approvedLocalized([int revision = 1]) => {
  ...approved(revision),
  'approvals': [
    sharia('rev_a', revision),
    sharia('rev_b', revision),
    {
      'reviewerId': 'rev_t',
      'role': 'language',
      'revision': revision,
      'date': date,
      'locales': ['so', 'en', 'ar'],
    },
  ],
};

Map<String, Object?> draft() => {
  'status': 'draft',
  'revision': 1,
  'approvals': <Object?>[],
  'history': [history()],
};

Map<String, Object?> languageApproved(String locale) => {
  'status': 'approved',
  'revision': 1,
  'approvals': [
    {
      'reviewerId': 'rev_l',
      'role': 'language',
      'revision': 1,
      'date': date,
      'locales': [locale],
    },
  ],
  'history': [history()],
};

Map<String, Object?> tri(String tag) => {
  'so': 'FIXTURE SO $tag',
  'en': 'FIXTURE EN $tag',
  'ar': 'FIXTURE AR $tag',
};

Map<String, Object?> translations(String tag) => {
  'so': {
    'text': 'FIXTURE SO TRANSLATION $tag',
    'sourceId': 'src_tr',
    'review': languageApproved('so'),
  },
  'en': {
    'text': 'FIXTURE EN TRANSLATION $tag',
    'sourceId': 'src_tr',
    'review': languageApproved('en'),
  },
};

Map<String, Object?> _source(String id, String kind, List<String> schemes) => {
  'id': id,
  'kind': kind,
  'title': tri(id),
  'numberingSchemes': schemes,
  'review': approved(),
};

Map<String, Object?> _envelope(String file, Map<String, Object?> body) => {
  'schemaVersion': 1,
  'file': file,
  'contentVersion': '9.9.9-test',
  ...body,
};

Map<String, Object?> _guide(String ritual, List<Map<String, Object?>> steps) =>
    _envelope(ritual, {
      'guide': {
        'id': 'guide_$ritual',
        'ritual': ritual,
        'title': tri(ritual),
        if (ritual.startsWith('hajj_'))
          'comparison': {
            for (final String row in Guide.comparisonRows)
              row: row == 'tawaf' ? null : tri('CMP $row'),
          },
        'steps': steps,
        'review': approvedLocalized(),
      },
    });

Map<String, Object?> step(
  String id, {
  String? rulingId,
  List<String> evidenceIds = const [],
}) => {
  'id': id,
  'order': 1,
  'title': tri(id),
  'rulingId': rulingId,
  'evidenceIds': evidenceIds,
  'instructions': <Object?>[],
  'review': approvedLocalized(),
};

/// A complete, fully approved bundle: one Quran record, one hadith, one
/// step per Umrah / Tamattu guide and a ruling with two positions.
/// Decoded through JSON so tests can mutate it freely.
Map<String, Object?> fixtureFiles() {
  final Map<String, Object?> files = {
    ContentFiles.sources: _envelope('religious_sources', {
      'sources': [
        _source('src_quran', 'quran_text', ['kufan']),
        _source('src_muslim', 'hadith_collection', ['fixture_numbering']),
        _source('src_abu_dawud', 'hadith_collection', ['fixture_numbering']),
        _source('src_tr', 'translation', []),
        _source('src_fiqh', 'scholarly_work', []),
      ],
      'reviewers': [
        {
          'id': 'rev_a',
          'name': 'FIXTURE Reviewer A',
          'roles': ['sharia'],
          'locales': ['so', 'ar'],
          'qualifications': 'fixture',
          'active': true,
        },
        {
          'id': 'rev_b',
          'name': 'FIXTURE Reviewer B',
          'roles': ['sharia'],
          'locales': ['ar'],
          'qualifications': 'fixture',
          'active': true,
        },
        {
          'id': 'rev_l',
          'name': 'FIXTURE Language Reviewer',
          'roles': ['language'],
          'locales': ['so', 'en'],
          'qualifications': 'fixture',
          'active': true,
        },
        {
          'id': 'rev_t',
          'name': 'FIXTURE Language Reviewer (all)',
          'roles': ['language'],
          'locales': ['so', 'en', 'ar'],
          'qualifications': 'fixture',
          'active': true,
        },
        {
          'id': 'rev_old',
          'name': 'FIXTURE Former Reviewer',
          'roles': ['sharia'],
          'locales': ['ar'],
          'qualifications': 'fixture',
          'active': false,
        },
      ],
    }),
    ContentFiles.quran: _envelope('quran', {
      'records': [
        {
          'id': 'q:2:1',
          'type': 'quran',
          'surah': 2,
          'ayahStart': 1,
          'ayahEnd': 1,
          'arabic': {'text': 'FIXTURE ARABIC Q', 'sourceId': 'src_quran'},
          'translations': translations('Q'),
          'sourceId': 'src_quran',
          'reference': tri('REF Q'),
          'relatedStepIds': ['tam_s1'],
          'usedBy': ['home_hero'],
          'review': approved(),
        },
      ],
    }),
    ContentFiles.hadith: _envelope('hadith', {
      'records': [
        {
          'id': 'h:muslim:1',
          'type': 'hadith',
          'collection': 'sahih_muslim',
          'number': '1',
          'numberingScheme': 'fixture_numbering',
          'narrator': tri('NARRATOR'),
          'grading': {'grade': 'sahih'},
          'arabic': {'text': 'FIXTURE ARABIC H', 'sourceId': 'src_muslim'},
          'translations': translations('H'),
          'sourceId': 'src_muslim',
          'reference': tri('REF H'),
          'relatedStepIds': <Object?>[],
          'review': approved(),
        },
      ],
    }),
    ContentFiles.umrah: _guide('umrah', [
      step('umrah_s1', rulingId: 'rul_s1', evidenceIds: ['h:muslim:1']),
    ]),
    ContentFiles.hajjTamattu: _guide('hajj_tamattu', [step('tam_s1')]),
    ContentFiles.hajjQiran: _guide('hajj_qiran', []),
    ContentFiles.hajjIfrad: _guide('hajj_ifrad', []),
    ContentFiles.duas: _envelope('duas', {
      'categories': [
        {'id': 'cat1', 'title': tri('cat1')},
      ],
      'records': <Object?>[],
    }),
    ContentFiles.adhkar: _envelope('adhkar', {'records': <Object?>[]}),
    ContentFiles.audioManifest: _envelope('audio_manifest', {
      'records': <Object?>[],
    }),
    ContentFiles.rulings: _envelope('rulings', {
      'classifications': [
        for (final RulingCategory c in RulingCategory.values)
          {'id': c.wire, 'label': tri('CAT ${c.wire}')},
      ],
      'schools': [
        for (final Madhhab m in Madhhab.values)
          {'id': m.wire, 'label': tri('SCHOOL ${m.wire}')},
      ],
      'records': [
        {
          'id': 'rul_s1',
          'stepId': 'umrah_s1',
          'positions': [
            {
              'schools': ['hanafi'],
              'category': 'wajib',
              'evidenceIds': ['h:muslim:1'],
              'scholarlySourceIds': ['src_fiqh'],
            },
            {
              'schools': ['maliki', 'shafii', 'hanbali'],
              'category': 'rukn',
              'evidenceIds': ['h:muslim:1'],
              'scholarlySourceIds': ['src_fiqh'],
            },
          ],
          'review': approvedLocalized(),
        },
      ],
    }),
    ContentFiles.mistakes: _envelope('common_mistakes', {
      'records': <Object?>[],
    }),
    ContentFiles.circumstances: _envelope('special_circumstances', {
      'records': <Object?>[],
    }),
    ContentFiles.illustrations: _envelope('illustrations', {
      'records': <Object?>[],
    }),
    ContentFiles.menGuidance: _envelope('men_guidance', {
      'records': <Object?>[],
    }),
    ContentFiles.womenGuidance: _envelope('women_guidance', {
      'records': <Object?>[],
    }),
    ContentFiles.prohibitions: _envelope('ihram_prohibitions', {
      'records': <Object?>[],
    }),
    ContentFiles.fidya: _envelope('fidya_rulings', {'records': <Object?>[]}),
    ContentFiles.homeHero: {
      'schemaVersion': 1,
      'surah': 2,
      'ayahFrom': 1,
      'ayahTo': 1,
      'textAr': 'FIXTURE ARABIC Q',
    },
  };
  return jsonDecode(jsonEncode(files)) as Map<String, Object?>;
}

// ---------------------------------------------------------------- helpers

Map<String, dynamic> obj(Object? v) => v! as Map<String, dynamic>;
List<dynamic> list(Object? v) => v! as List<dynamic>;

Map<String, dynamic> quranRecord(Map<String, Object?> f) =>
    obj(list(obj(f[ContentFiles.quran])['records']).first);
Map<String, dynamic> hadithRecord(Map<String, Object?> f) =>
    obj(list(obj(f[ContentFiles.hadith])['records']).first);
Map<String, dynamic> umrahStep(Map<String, Object?> f) =>
    obj(list(obj(obj(f[ContentFiles.umrah])['guide'])['steps']).first);
Map<String, dynamic> ruling(Map<String, Object?> f) =>
    obj(list(obj(f[ContentFiles.rulings])['records']).first);
List<dynamic> reviewers(Map<String, Object?> f) =>
    list(obj(f[ContentFiles.sources])['reviewers']);

ValidationReport validate(
  Map<String, Object?> files, [
  PublicationChannel channel = PublicationChannel.dev,
]) => ContentValidator(ContentBundle.parse(files), channel).validate();

/// Issue codes of the errors (or of every issue with [warnings]).
Set<String> codes(ValidationReport r, {bool warnings = false}) => {
  for (final ContentIssue i in r.issues)
    if (warnings || i.isError) i.code,
};
