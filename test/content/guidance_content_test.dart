import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';

// Phase 10: men, women, ihram prohibitions, special circumstances, fidya
// and common mistakes. These checks are structural; they do not verify
// the rulings, which only the review board can do.

Map<String, Object?> _files() => {
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero])
    name: jsonDecode(File(ContentFiles.path(name)).readAsStringSync()),
};

void main() {
  final ContentBundle b = ContentBundle.parse(_files());
  List<GuidanceTopic> of(GuidanceSection s) =>
      b.topics.values.where((t) => t.section == s).toList();

  test('the five guidance files are listed in the manifest', () {
    final Map<String, Object?> manifest = jsonDecode(
      File('assets/data/manifest.json').readAsStringSync(),
    ) as Map<String, Object?>;
    for (final GuidanceSection s in GuidanceSection.values) {
      expect(manifest['files'], contains(s.file));
      expect(ContentFiles.all, contains(s.file));
    }
  });

  test('every topic the brief asks for exists', () {
    expect(of(GuidanceSection.men).map((t) => t.id), [
      'men_ihram_clothing',
      'men_entering_ihram',
      'men_preparation',
      'men_head_covering',
      'men_clothing_footwear',
      'men_perfume',
      'men_talbiyah',
      'men_idtiba_ramal',
      'men_green_markers',
      'men_hair',
      'men_mistakes',
    ]);
    expect(of(GuidanceSection.women), hasLength(12));
    for (final String id in [
      'women_menstruation',
      'women_postpartum',
      'women_purification',
      'women_delayed_rituals',
      'women_mahram',
      'women_face_gloves',
    ]) {
      expect(b.topics, contains(id));
    }
    expect(of(GuidanceSection.prohibitions), hasLength(9));
    expect(of(GuidanceSection.special), hasLength(17));
    expect(of(GuidanceSection.fidya).map((t) => t.id), [
      'fid_fidya',
      'fid_dam',
      'fid_hady',
      'fid_hunting',
      'fid_intimacy',
    ]);
  });

  test('topics are complete in all three languages', () {
    for (final GuidanceTopic t in b.topics.values) {
      for (final String l in ContentLocales.all) {
        expect(t.title.has(l), isTrue, reason: '${t.id} title $l');
        expect(t.summary.has(l), isTrue, reason: '${t.id} summary $l');
        for (final LocalizedText x in [...t.points, ...t.warnings]) {
          expect(x.has(l), isTrue, reason: '${t.id} $l');
        }
        for (final GuidanceDetail d in t.details) {
          expect(d.text.has(l), isTrue, reason: '${t.id} ${d.kind} $l');
        }
      }
      expect(t.evidenceIds, isNotEmpty, reason: t.id);
    }
  });

  test('each prohibition covers who, exceptions, consequence, the four '
      'cases and differences', () {
    for (final GuidanceTopic t in of(GuidanceSection.prohibitions)) {
      final Set<String> kinds = {for (final d in t.details) d.kind};
      expect(
        kinds,
        containsAll([
          'applies_to',
          'exceptions',
          'consequence',
          'deliberate',
          'forgetful',
          'ignorance',
          'necessity',
          'differences',
        ]),
        reason: t.id,
      );
      expect(t.positions, isNotEmpty, reason: t.id);
    }
  });

  test('positions name their schools and cite the matching works', () {
    const Map<Madhhab, String> works = {
      Madhhab.hanafi: 'src_badai',
      Madhhab.maliki: 'src_sharh_kabir',
      Madhhab.shafii: 'src_majmu',
      Madhhab.hanbali: 'src_mughni',
    };
    for (final GuidanceTopic t in b.topics.values) {
      for (final RulingPosition p in t.positions) {
        expect(p.schools, isNotEmpty, reason: t.id);
        for (final Madhhab m in p.schools) {
          expect(p.scholarlySourceIds, contains(works[m]), reason: t.id);
        }
      }
    }
  });

  test('special circumstances say when individual advice is needed', () {
    final List<GuidanceTopic> sc = of(GuidanceSection.special);
    expect(sc.where((t) => t.askScholar), isNotEmpty);
    expect(sc.where((t) => !t.askScholar), isNotEmpty);
    for (final String id in [
      'sc_ihsar',
      'sc_missed_arafah',
      'sc_miqat_without_ihram',
    ]) {
      expect(b.topics[id]!.askScholar, isTrue, reason: id);
    }
  });

  test('mistakes cover the ten categories with every field', () {
    final Set<String> categories = {
      for (final Mistake m in b.mistakes.values) ?m.category,
    };
    expect(categories, MistakeCategory.all.toSet());
    for (final Mistake m in b.mistakes.values) {
      expect(m.category, isNotNull, reason: m.id);
      expect(m.rites, isNotEmpty, reason: m.id);
      for (final String l in ContentLocales.all) {
        expect(m.mistake.has(l), isTrue, reason: '${m.id} $l');
        expect(m.correct.has(l), isTrue, reason: '${m.id} $l');
        expect(m.explanation.has(l), isTrue, reason: '${m.id} $l');
      }
    }
  });

  test('nothing is approved; every record is a draft with no reviewer', () {
    for (final GuidanceTopic t in b.topics.values) {
      expect(t.review.status, ReviewStatus.draft, reason: t.id);
      expect(t.review.approvals, isEmpty, reason: t.id);
    }
    for (final Mistake m in b.mistakes.values) {
      expect(m.review.status, ReviewStatus.draft, reason: m.id);
    }
  });

  test('production shows no guidance topic and no mistake', () {
    final ContentSnapshot prod = ContentSnapshot.build(
      b,
      PublicationChannel.prod,
    );
    for (final GuidanceSection s in GuidanceSection.values) {
      expect(prod.topicsOf(s), isEmpty, reason: s.name);
    }
    expect(prod.mistakes(), isEmpty);
    expect(prod.topic('men_perfume'), isNull);
  });
}
