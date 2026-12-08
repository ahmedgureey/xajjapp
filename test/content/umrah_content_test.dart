import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';
import 'package:xajjapp/navigation/app_routes.dart';

Map<String, Object?> _files() => {
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero])
    name: jsonDecode(File(ContentFiles.path(name)).readAsStringSync()),
};

void main() {
  final ContentBundle b = ContentBundle.parse(_files());
  final Guide umrah = b.guides['umrah']!;

  test('eight steps in the brief order with stable IDs', () {
    expect(umrah.steps.map((s) => s.id), AppRoutes.umrahSteps);
    expect(umrah.steps.map((s) => s.order), [for (int i = 1; i <= 8; i++) i]);
    for (final GuideStep s in umrah.steps) {
      expect(b.ritualOfStep(s.id), 'umrah', reason: s.id);
      expect(s.sectionId, isNotNull, reason: s.id);
      expect(umrah.sections.map((x) => x.id), contains(s.sectionId));
    }
  });

  test('every step has text in all three languages', () {
    for (final GuideStep s in umrah.steps) {
      for (final String l in ['so', 'en', 'ar']) {
        expect(s.title.pick(l), isNotNull, reason: '${s.id} title $l');
        // Preparation happens before travel and has no place of its own.
        if (s.id != 'umrah_prep') {
          expect(s.location.pick(l), isNotNull, reason: '${s.id} location $l');
        }
        expect(s.instructions, isNotEmpty, reason: s.id);
        for (final LocalizedText i in s.instructions) {
          expect(i.pick(l), isNotNull, reason: '${s.id} instruction $l');
        }
      }
    }
  });

  test('each step links a ruling for all four schools, with sources', () {
    for (final GuideStep s in umrah.steps) {
      final StepRuling? r = b.rulings[s.rulingId];
      expect(r, isNotNull, reason: s.id);
      expect(r!.stepId, s.id);
      expect(
        r.positions.expand((p) => p.schools).toSet(),
        Madhhab.values.toSet(),
      );
      for (final RulingPosition p in r.positions) {
        expect(p.scholarlySourceIds, isNotEmpty, reason: r.id);
      }
      expect(r.review.status, ReviewStatus.draft, reason: r.id);
    }
  });

  test('evidence and duas resolve; wording is imported, never typed', () {
    for (final GuideStep s in umrah.steps) {
      for (final String id in s.evidenceIds) {
        final Evidence? e = b.evidence[id];
        expect(e, isNotNull, reason: '${s.id} → $id');
        if (e!.arabic != null) {
          expect(e.arabicSourceId, isNotNull, reason: id);
        }
      }
      for (final String id in s.duaIds) {
        expect(b.duas.containsKey(id), isTrue, reason: '${s.id} → $id');
      }
    }
    // No dua is assigned to a tawaf or sa'i round.
    expect(b.duas.keys.where((k) => k.contains('round')), isEmpty);
    expect(b.duas['dua_masjid_entry']!.arabic, isNotNull);
  });

  test('mistakes point at Umrah steps and existing evidence', () {
    final List<Mistake> ms = [
      for (final Mistake m in b.mistakes.values)
        if (m.id.startsWith('mis_umrah_')) m,
    ];
    expect(ms, hasLength(11));
    for (final Mistake m in ms) {
      expect(m.stepIds, isNotEmpty, reason: m.id);
      for (final String id in m.stepIds) {
        expect(AppRoutes.umrahSteps, contains(id), reason: m.id);
      }
      for (final String id in m.evidenceIds) {
        expect(b.evidence.containsKey(id), isTrue, reason: '${m.id} → $id');
      }
      expect(m.review.status, isNot(ReviewStatus.approved), reason: m.id);
    }
  });

  test('nothing in the Umrah guide is approved or has a reviewer', () {
    for (final GuideStep s in umrah.steps) {
      expect(s.review.status, isNot(ReviewStatus.approved), reason: s.id);
    }
  });

  test('the validator reports no errors for the dev channel', () {
    final ValidationReport report = ContentValidator(
      b,
      PublicationChannel.dev,
    ).validate();
    expect(report.errors, isEmpty, reason: report.errors.join('\n'));
  });

  test('production hides the draft Umrah guide; dev shows it', () {
    final ContentSnapshot prod = ContentSnapshot.build(
      b,
      PublicationChannel.prod,
    );
    final ContentSnapshot dev = ContentSnapshot.build(
      b,
      PublicationChannel.dev,
    );
    expect(prod.guide('umrah'), isNull);
    expect(prod.stepsOf('umrah'), isEmpty);
    expect(prod.step('umrah_tawaf'), isNull);
    expect(prod.rulingForStep('umrah_tawaf'), isNull);
    expect(prod.mistakesForStep('umrah_tawaf'), isEmpty);
    expect(prod.dua('dua_masjid_entry'), isNull);
    expect(dev.stepsOf('umrah'), hasLength(8));
    expect(dev.step('umrah_sai')!.$1, 'umrah');
    expect(dev.mistakesForStep('umrah_tawaf'), isNotEmpty);
  });
}
