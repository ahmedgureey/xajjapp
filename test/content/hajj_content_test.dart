import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/data/asset_paths.dart';

ContentBundle _bundle() => ContentBundle.parse({
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero])
    name: jsonDecode(File(ContentFiles.path(name)).readAsStringSync()),
});

const List<String> _types = ['tamattu', 'qiran', 'ifrad'];

/// Canonical timeline order (brief §3).
const List<String> _timeline = [
  'prep',
  'miqat',
  'makkah',
  'day8',
  'day9',
  'muzdalifah',
  'day10',
  'day11',
  'day12',
  'day13',
  'farewell',
];

void main() {
  final ContentBundle b = _bundle();
  Guide guide(String type) => b.guides['hajj_$type']!;
  Set<String> keys(String type) => {
    for (final GuideStep s in guide(type).steps)
      s.id.substring(type.length + 1),
  };

  test('three independent guides with their own step counts', () {
    expect(guide('tamattu').steps, hasLength(19));
    expect(guide('qiran').steps, hasLength(17));
    expect(guide('ifrad').steps, hasLength(17));
    for (final String type in _types) {
      final List<GuideStep> steps = guide(type).steps;
      expect(steps.map((s) => s.order), [
        for (int i = 1; i <= steps.length; i++) i,
      ]);
      expect(steps.every((s) => s.id.startsWith('${type}_')), isTrue);
    }
  });

  test('ritual differences between the types', () {
    // Tamattu': Umrah first, leave ihram, new ihram on the 8th, own Sa'i
    // for Hajj.
    expect(
      keys('tamattu'),
      containsAll([
        'ihram_umrah',
        'umrah_tawaf',
        'umrah_sai',
        'umrah_hair',
        'makkah_stay',
        'ihram_hajj',
        'sai_hajj',
        'hady',
      ]),
    );
    expect(keys('tamattu'), isNot(contains('qudum')));
    // Qiran and Ifrad: arrival tawaf, stay in ihram, Sa'i now or later.
    for (final String type in ['qiran', 'ifrad']) {
      expect(
        keys(type),
        containsAll(['ihram', 'qudum', 'sai_early', 'remain_ihram']),
      );
      expect(keys(type), isNot(contains('umrah_tawaf')));
      expect(keys(type), isNot(contains('ihram_hajj')));
    }
    // Hady step for Tamattu' and Qiran; Ifrad has its own sacrifice step.
    expect(keys('qiran'), contains('hady'));
    expect(keys('ifrad'), isNot(contains('hady')));
    expect(keys('ifrad'), contains('sacrifice'));
    // Different intentions and ihram descriptions.
    final Set<String?> intentions = {
      for (final String t in _types) guide(t).intention['en'],
    };
    expect(intentions, hasLength(3));
    final GuideStep qIhram = guide('qiran').steps[1];
    final GuideStep iIhram = guide('ifrad').steps[1];
    expect(qIhram.title['en'], isNot(iIhram.title['en']));
  });

  test('steps follow the Hajj timeline order', () {
    for (final String type in _types) {
      final Guide g = guide(type);
      expect(g.sections.map((s) => s.id), _timeline, reason: '$type sections');
      int last = -1;
      for (final GuideStep s in g.steps) {
        final int i = _timeline.indexOf(s.sectionId!);
        expect(i, greaterThanOrEqualTo(last), reason: s.id);
        last = i;
      }
    }
  });

  test('every step has day, place, icon and texts in three languages', () {
    for (final String type in _types) {
      for (final GuideStep s in guide(type).steps) {
        expect(s.title.missing(ContentLocales.all), isEmpty, reason: s.id);
        expect(s.location.missing(ContentLocales.all), isEmpty, reason: s.id);
        expect(ContentFiles.ritualIcons, contains(s.icon), reason: s.id);
        expect(
          File(AssetPaths.homeIcon(s.icon!)).existsSync(),
          isTrue,
          reason: '${s.icon}.svg',
        );
        for (final LocalizedText t in [...s.instructions, ...s.actions]) {
          expect(t.missing(ContentLocales.all), isEmpty, reason: s.id);
        }
      }
    }
  });

  test('optional and flexible steps are marked, not presented as fixed', () {
    for (final String type in _types) {
      final Map<String, GuideStep> byKey = {
        for (final GuideStep s in guide(type).steps)
          s.id.substring(type.length + 1): s,
      };
      expect(byKey['day13']!.condition.values, isNotEmpty);
      expect(byKey['aqabah']!.orderNote.values, isNotEmpty);
      expect(byKey['muzdalifah']!.orderNote.values, isNotEmpty);
    }
    expect(
      guide('qiran').steps
          .firstWhere((s) => s.id == 'qiran_sai_late')
          .condition
          .values,
      isNotEmpty,
    );
  });

  test('everything is draft; nothing is approved', () {
    for (final String type in _types) {
      final Guide g = guide(type);
      expect(g.review.status, ReviewStatus.draft);
      for (final GuideStep s in g.steps) {
        expect(s.review.status, ReviewStatus.draft, reason: s.id);
        expect(s.review.approvals, isEmpty, reason: s.id);
      }
    }
    for (final StepRuling r in b.rulings.values) {
      expect(r.review.status, ReviewStatus.draft, reason: r.id);
      expect(r.review.approvals, isEmpty, reason: r.id);
    }
    for (final Dua d in b.duas.values) {
      expect(d.review.status, ReviewStatus.draft, reason: d.id);
    }
  });

  test('comparison rows are filled in for every type, in 3 languages', () {
    for (final String type in _types) {
      for (final String row in Guide.comparisonRows) {
        final LocalizedText? t = guide(type).comparison[row];
        expect(t, isNotNull, reason: '$type $row');
        for (final String l in ['so', 'en', 'ar']) {
          expect(t!.has(l), isTrue, reason: '$type $row $l');
        }
      }
    }
    // Ifrad has no obligatory hady; Tamattu and Qiran do.
    expect(guide('ifrad').comparison['hady']!['en'], contains('Not required'));
    expect(guide('qiran').comparison['hady']!['en'], startsWith('Obligatory'));
  });

  test('every ritual step has a ruling that names schools and their works', () {
    const Map<Madhhab, String> works = {
      Madhhab.hanafi: 'src_badai',
      Madhhab.maliki: 'src_sharh_kabir',
      Madhhab.shafii: 'src_majmu',
      Madhhab.hanbali: 'src_mughni',
    };
    for (final String type in _types) {
      for (final GuideStep s in guide(type).steps) {
        if (s.id == '${type}_prep') {
          expect(s.rulingId, isNull);
          continue;
        }
        final StepRuling? r = b.rulings[s.rulingId];
        expect(r, isNotNull, reason: s.id);
        expect(r!.stepId, s.id);
        // All four schools are covered, each exactly once.
        final List<Madhhab> schools = [
          for (final RulingPosition p in r.positions) ...p.schools,
        ];
        expect(schools.toSet(), Madhhab.values.toSet(), reason: s.id);
        expect(schools, hasLength(4), reason: s.id);
        for (final RulingPosition p in r.positions) {
          expect(p.scholarlySourceIds.toSet(), {
            for (final Madhhab m in p.schools) works[m],
          }, reason: s.id);
          for (final String l in ['so', 'en', 'ar']) {
            expect(p.note.has(l), isTrue, reason: '${s.id} $l');
          }
          if (p.category!.needsEvidence) {
            expect(p.evidenceIds, isNotEmpty, reason: s.id);
          }
        }
        expect(s.evidenceIds, isNotEmpty, reason: s.id);
      }
    }
  });

  test('school differences are kept, not presented as agreed', () {
    Map<Madhhab, RulingCategory?> of(String stepId) => {
      for (final RulingPosition p in b.rulings['rul_$stepId']!.positions)
        for (final Madhhab m in p.schools) m: p.category,
    };
    for (final String type in _types) {
      expect(of('${type}_farewell')[Madhhab.maliki], RulingCategory.sunnah);
      expect(of('${type}_farewell')[Madhhab.hanbali], RulingCategory.wajib);
      expect(of('${type}_hair10')[Madhhab.shafii], RulingCategory.rukn);
      expect(of('${type}_hair10')[Madhhab.hanafi], RulingCategory.wajib);
      expect(of('${type}_arafah').values.toSet(), {RulingCategory.rukn});
      expect(b.rulings['rul_${type}_arafah']!.positions, hasLength(4));
    }
    expect(of('qiran_sai_late')[Madhhab.hanafi], RulingCategory.wajib);
    expect(of('qiran_sai_late')[Madhhab.maliki], RulingCategory.rukn);
    expect(of('ifrad_qudum')[Madhhab.maliki], RulingCategory.wajib);
    expect(of('ifrad_qudum')[Madhhab.shafii], RulingCategory.sunnah);
    expect(of('tamattu_ihram_umrah')[Madhhab.hanafi], RulingCategory.shart);
    expect(of('tamattu_hady').values.toSet(), {RulingCategory.wajib});
    expect(of('ifrad_sacrifice').values.toSet(), {RulingCategory.sunnah});
  });

  test('Quran wording comes from the Tanzil import; hadith are references', () {
    for (final Evidence e in b.evidence.values) {
      if (e.type == EvidenceType.quran && e.id != 'q:3:97') {
        expect(e.arabicSourceId, 'src_tanzil', reason: e.id);
        // The rub' al-hizb mark (U+06DE) is not verse text.
        expect(e.arabic, isNot(startsWith('۞')), reason: e.id);
      }
      if (e.type == EvidenceType.hadith) {
        if (e.arabic == null) {
          expect(e.reference['en'], contains('to be verified'), reason: e.id);
        } else {
          // Imported by tooling, never typed.
          expect(e.arabicSourceId, 'src_hadith_api', reason: e.id);
        }
      }
    }
    // Every dua's wording is an exact excerpt of a linked, imported
    // Quran verse or hadith.
    for (final Dua d in b.duas.values) {
      expect(d.arabic, isNotNull, reason: d.id);
      final Iterable<String?> sources = d.evidenceIds.map(
        (id) => b.evidence[id]?.arabic,
      );
      expect(
        sources.any((t) => t != null && t.contains(d.arabic!)),
        isTrue,
        reason: d.id,
      );
      // No dua is tied to a numbered tawaf round.
      expect(d.title['en'], isNot(matches(RegExp(r'round|\d'))), reason: d.id);
    }
    for (final String type in _types) {
      for (final GuideStep s in guide(type).steps) {
        for (final String id in s.duaIds) {
          expect(b.duas.containsKey(id), isTrue, reason: s.id);
        }
      }
    }
  });

  test('production hides the draft Hajj guides; dev shows them', () {
    final ContentSnapshot prod = ContentSnapshot.build(
      b,
      PublicationChannel.prod,
    );
    final ContentSnapshot dev = ContentSnapshot.build(
      b,
      PublicationChannel.dev,
    );
    for (final String type in _types) {
      expect(prod.guide('hajj_$type'), isNull);
      expect(prod.stepsOf('hajj_$type'), isEmpty);
      expect(prod.step('${type}_arafah'), isNull);
      expect(prod.rulingForStep('${type}_arafah'), isNull);
      expect(dev.rulingForStep('${type}_arafah'), isNotNull);
      expect(dev.stepsOf('hajj_$type'), hasLength(guide(type).steps.length));
      expect(dev.step('${type}_arafah')!.$1, 'hajj_$type');
    }
    expect(prod.dua('dua_talbiyah'), isNull);
    expect(dev.dua('dua_talbiyah'), isNotNull);
    expect(prod.evidence('q:2:196'), isNull);
  });
}
