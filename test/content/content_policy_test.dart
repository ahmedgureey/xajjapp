import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_policy.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';

import 'content_fixture.dart';

ContentSnapshot snapshot(
  Map<String, Object?> files, [
  PublicationChannel channel = PublicationChannel.dev,
]) => ContentSnapshot.build(ContentBundle.parse(files), channel);

void main() {
  group('multilingual retrieval', () {
    test('returns the translation of the requested language', () {
      final ContentSnapshot s = snapshot(fixtureFiles());
      final Evidence e = s.evidence('q:2:1')!;
      final ResolvedTranslation so = s.translation(e, 'so')!;
      final ResolvedTranslation en = s.translation(e, 'en')!;
      expect(so.text, 'FIXTURE SO TRANSLATION Q');
      expect(en.text, 'FIXTURE EN TRANSLATION Q');
      expect(en.isFallback || so.isFallback, isFalse);
      expect(en.approved, isTrue);
    });

    test('Arabic UI shows the original only', () {
      final ContentSnapshot s = snapshot(fixtureFiles());
      expect(s.translation(s.evidence('q:2:1')!, 'ar'), isNull);
    });

    test('falls back to Somali, marked as fallback (D-14)', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(quranRecord(f)['translations']).remove('en');
      final ContentSnapshot s = snapshot(f);
      final ResolvedTranslation t = s.translation(s.evidence('q:2:1')!, 'en')!;
      expect(t.text, 'FIXTURE SO TRANSLATION Q');
      expect(t.locale, 'so');
      expect(t.isFallback, isTrue);
    });

    test('prod never shows an unapproved translation', () {
      final Map<String, Object?> f = fixtureFiles();
      final Map<String, dynamic> tr = obj(quranRecord(f)['translations']);
      obj(tr['en'])['review'] = draft();
      obj(tr['so'])['review'] = draft();
      final ContentSnapshot prod = snapshot(f, PublicationChannel.prod);
      expect(prod.translation(prod.evidence('q:2:1')!, 'en'), isNull);
      final ContentSnapshot dev = snapshot(f);
      final ResolvedTranslation t = dev.translation(
        dev.evidence('q:2:1')!,
        'en',
      )!;
      expect(t.approved, isFalse);
    });

    test('a language approval must cover that language', () {
      final Map<String, Object?> f = fixtureFiles();
      final Map<String, dynamic> tr = obj(quranRecord(f)['translations']);
      obj(tr['en'])['review'] = languageApproved('so');
      final ContentSnapshot prod = snapshot(f, PublicationChannel.prod);
      final ResolvedTranslation t = prod.translation(
        prod.evidence('q:2:1')!,
        'en',
      )!;
      expect(t.isFallback, isTrue, reason: 'en not approved → Somali');
    });
  });

  group('approval filtering', () {
    test('prod shows only fully approved records', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['review'] = draft();
      final ContentSnapshot prod = snapshot(f, PublicationChannel.prod);
      expect(prod.evidence('q:2:1'), isNull);
      expect(prod.evidence('h:muslim:1'), isNotNull);
      final ContentSnapshot dev = snapshot(f);
      expect(dev.evidence('q:2:1'), isNotNull);
      expect(dev.needsLabel(dev.evidence('q:2:1')!.review), isTrue);
      expect(dev.needsLabel(dev.evidence('h:muslim:1')!.review), isFalse);
    });

    test('rejected content is hidden in every channel', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(quranRecord(f)['review'])['status'] = 'rejected';
      expect(snapshot(f).evidence('q:2:1'), isNull);
    });

    test('a stale approval (older revision) is not approval', () {
      final Map<String, Object?> f = fixtureFiles();
      final Map<String, dynamic> review = obj(quranRecord(f)['review']);
      review['revision'] = 2;
      list(review['history']).add(history(2));
      final ContentSnapshot s = snapshot(f, PublicationChannel.prod);
      expect(s.evidence('q:2:1'), isNull);
      expect(s.policy.shariaApprovals(s.bundle.evidence['q:2:1']!.review), 0);
    });

    test('one approval is below the quorum', () {
      final Map<String, Object?> f = fixtureFiles();
      list(obj(quranRecord(f)['review'])['approvals']).removeLast();
      expect(snapshot(f, PublicationChannel.prod).evidence('q:2:1'), isNull);
      expect(ContentPolicy.requiredShariaApprovals, 2);
    });

    test('the same reviewer twice counts once', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(quranRecord(f)['review'])['approvals'] = [
        sharia('rev_a'),
        sharia('rev_a'),
      ];
      expect(snapshot(f, PublicationChannel.prod).evidence('q:2:1'), isNull);
    });

    test('prod hides an approved record that has validation errors', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['surah'] = 200;
      expect(snapshot(f, PublicationChannel.prod).evidence('q:2:1'), isNull);
      expect(snapshot(f).evidence('q:2:1'), isNotNull);
    });
  });

  group('evidence linking', () {
    test('step evidenceIds and relatedStepIds both link', () {
      final ContentSnapshot s = snapshot(fixtureFiles());
      expect(s.evidenceForStep('umrah_s1').map((e) => e.id), ['h:muslim:1']);
      expect(s.evidenceForStep('tam_s1').map((e) => e.id), ['q:2:1']);
      expect(s.evidenceForStep('unknown'), isEmpty);
    });

    test('no duplicates when both directions link the same record', () {
      final Map<String, Object?> f = fixtureFiles();
      hadithRecord(f)['relatedStepIds'] = ['umrah_s1'];
      expect(snapshot(f).evidenceForStep('umrah_s1'), hasLength(1));
    });

    test('ritual lists: umrah, and hajj across the three types', () {
      final ContentSnapshot s = snapshot(fixtureFiles());
      expect(s.evidenceForRitual('umrah').map((e) => e.id), ['h:muslim:1']);
      expect(s.evidenceForRitual('hajj').map((e) => e.id), ['q:2:1']);
    });

    test('ruling with scholarly difference for a step', () {
      final ContentSnapshot s = snapshot(fixtureFiles());
      final StepRuling r = s.rulingForStep('umrah_s1')!;
      expect(r.hasDifference, isTrue);
      expect(r.positions.first.schools, [Madhhab.hanafi]);
      expect(s.rulingForStep('tam_s1'), isNull);
    });
  });
}
