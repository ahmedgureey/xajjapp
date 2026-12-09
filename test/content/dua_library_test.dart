import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_issue.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import 'content_fixture.dart';

// Phase 11: the dua and adhkar library, its evidence rules and the audio
// manifest, on the real files and on the validator fixture.

Map<String, Object?> _files() => {
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero])
    name: jsonDecode(File(ContentFiles.path(name)).readAsStringSync()),
};

Map<String, dynamic> _manifest() =>
    jsonDecode(File('assets/data/audio_manifest.json').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  final ContentBundle b = ContentBundle.parse(_files());
  final ContentSnapshot dev = ContentSnapshot.build(b, PublicationChannel.dev);
  final List<Dua> all = b.duas.values.toList();

  group('library', () {
    test('the 12 categories, each with at least one dua', () {
      expect(b.duaCategories.map((c) => c.id), AppRoutes.duaCategories);
      for (final String c in AppRoutes.duaCategories) {
        expect(dev.duasIn(c), isNotEmpty, reason: c);
        for (final String l in ['so', 'en', 'ar']) {
          expect(dev.duaCategory(c)!.label.pick(l), isNotNull, reason: c);
        }
      }
    });

    test('adhkar come from adhkar.json, duas from duas.json', () {
      for (final Dua d in all) {
        expect(
          d.file,
          d.categoryId == 'morning_evening'
              ? ContentFiles.adhkar
              : ContentFiles.duas,
          reason: d.id,
        );
      }
    });

    test('every Arabic text is an exact excerpt of its linked record', () {
      for (final Dua d in all) {
        expect(d.arabic, isNotNull, reason: d.id);
        expect(d.evidenceIds, contains(d.arabicEvidenceId), reason: d.id);
        final String source = b.evidence[d.arabicEvidenceId]!.arabic!;
        expect(source.contains(d.arabic!), isTrue, reason: d.id);
        // Diacritics come from the source edition, never stripped.
        expect(RegExp('[ً-ْ]').hasMatch(d.arabic!), isTrue);
      }
    });

    test('titles in three languages; Somali and English drafts', () {
      for (final Dua d in all) {
        expect(DuaKind.values, contains(d.kind), reason: d.id);
        for (final String l in ['so', 'en', 'ar']) {
          expect(d.title.pick(l), isNotNull, reason: '${d.id} $l');
          expect(d.context.pick(l), isNotNull, reason: '${d.id} context $l');
        }
        expect(d.translations.keys, containsAll(['so', 'en']), reason: d.id);
      }
    });

    test('general duas are not attached to a rite', () {
      for (final Dua d in all.where((d) => !d.isRitual)) {
        for (final String s in d.relatedStepIds) {
          // Only the mosque duas are linked, to the arrival step.
          expect(d.categoryId, 'mosque', reason: '${d.id} $s');
        }
      }
    });

    test('step links agree in both directions', () {
      for (final Dua d in all) {
        for (final String s in d.relatedStepIds) {
          expect(b.steps[s]!.duaIds, contains(d.id), reason: '${d.id} $s');
        }
      }
      for (final GuideStep s in b.steps.values) {
        for (final String id in s.duaIds) {
          expect(b.duas[id]!.relatedStepIds, contains(s.id), reason: id);
        }
      }
    });

    test('no dua is tied to a numbered tawaf or sa\'i round', () {
      for (final Dua d in all) {
        expect(d.id, isNot(contains('round')));
        expect(d.title.pick('en'), isNot(matches(RegExp(r'round|\d'))));
      }
      final String tawaf = dev.duaCategory('tawaf')!.note.pick('en')!;
      expect(tawaf, contains('No supplication is fixed for each round'));
    });

    test('nothing is approved, so production shows no dua', () {
      final ContentSnapshot prod = ContentSnapshot.build(
        b,
        PublicationChannel.prod,
      );
      for (final Dua d in all) {
        expect(d.review.status, isNot(ReviewStatus.approved), reason: d.id);
        expect(prod.dua(d.id), isNull, reason: d.id);
      }
    });
  });

  group('audio manifest', () {
    test('no recording is bundled and no dua claims one', () {
      expect(b.audio, isEmpty);
      for (final Dua d in all) {
        expect(d.audioId, isNull, reason: d.id);
        expect(dev.audioFor(d), isNull, reason: d.id);
      }
    });

    test('the planned list names each dua once, in an allowed folder', () {
      final List<Map<String, dynamic>> planned = [
        for (final Object? p in _manifest()['planned'] as List<dynamic>)
          p! as Map<String, dynamic>,
      ];
      final List<String> ids = [
        for (final Map<String, dynamic> p in planned) p['duaId'] as String,
      ];
      expect(ids.toSet(), b.duas.keys.toSet());
      expect(ids.length, ids.toSet().length);
      final Set<String> paths = {};
      for (final Map<String, dynamic> p in planned) {
        final String path = p['path'] as String;
        expect(AudioManifest.folders.any(path.startsWith), isTrue);
        expect(AudioManifest.extensions.any(path.endsWith), isTrue);
        expect(paths.add(path), isTrue, reason: 'duplicate $path');
        // Planned only: the file does not exist yet.
        expect(File(path).existsSync(), isFalse, reason: path);
      }
    });

    test('the five folders exist and are bundled', () {
      final String pubspec = File('pubspec.yaml').readAsStringSync();
      for (final String f in AudioManifest.folders) {
        expect(Directory(f).existsSync(), isTrue, reason: f);
        expect(pubspec, contains('- $f'), reason: f);
      }
    });
  });

  group('validator rules', () {
    Map<String, Object?> withDua(
      Map<String, Object?> f,
      Map<String, Object?> extra,
    ) {
      final Map<String, dynamic> duas = obj(f[ContentFiles.duas]);
      list(duas['records']).add({
        'id': 'dua_x',
        'categoryId': 'cat1',
        'kind': 'general',
        'title': tri('X'),
        'arabic': {'text': 'ARABIC Q', 'evidenceId': 'q:2:1'},
        'translations': translations('X'),
        'evidenceIds': ['q:2:1'],
        'relatedStepIds': <Object?>[],
        'audioId': null,
        'review': draft(),
        ...extra,
      });
      return f;
    }

    Map<String, Object?> audio(Map<String, Object?> f, Map<String, Object?> r) {
      list(obj(f[ContentFiles.audioManifest])['records']).add({
        'id': 'aud_x',
        'duaId': 'dua_x',
        'path': 'assets/audio/duas/dua_x.m4a',
        'reciter': tri('R'),
        'durationMs': 10000,
        'license': {'type': 'permission', 'holder': 'H', 'permission': 'P-1'},
        'segments': <Object?>[],
        'review': draft(),
        ...r,
      });
      return f;
    }

    test('an excerpt of the cited record is accepted', () {
      final ValidationReport r = validate(withDua(fixtureFiles(), {}));
      expect(codes(r), isEmpty);
    });

    test('wording that is not in the cited record is an error', () {
      final Map<String, Object?> f = withDua(fixtureFiles(), {
        'arabic': {'text': 'TYPED WORDING', 'evidenceId': 'q:2:1'},
      });
      expect(codes(validate(f)), contains(IssueCode.duplicatedText));
    });

    test('an unknown kind and a broken step link are reported', () {
      final Map<String, Object?> f = withDua(fixtureFiles(), {
        'kind': 'mandatory',
        'relatedStepIds': ['nope'],
      });
      expect(
        codes(validate(f), warnings: true),
        contains(IssueCode.invalidValue),
      );
      expect(codes(validate(f)), contains(IssueCode.brokenReference));
    });

    test('a valid recording linked both ways passes', () {
      final Map<String, Object?> f = audio(
        withDua(fixtureFiles(), {'audioId': 'aud_x'}),
        {},
      );
      expect(codes(validate(f)), isEmpty);
    });

    test('a recording must be named by its dua', () {
      final Map<String, Object?> f = audio(withDua(fixtureFiles(), {}), {});
      expect(codes(validate(f)), contains(IssueCode.brokenReference));
    });

    test('path outside the folders or with another extension fails', () {
      for (final String p in [
        'assets/audio/dua_x.m4a',
        'assets/audio/duas/dua_x.wav',
      ]) {
        final Map<String, Object?> f = audio(
          withDua(fixtureFiles(), {'audioId': 'aud_x'}),
          {'path': p},
        );
        expect(codes(validate(f)), contains(IssueCode.invalidValue), reason: p);
      }
    });

    test('a missing licence blocks approval and production', () {
      final Map<String, Object?> f = audio(
        withDua(fixtureFiles(), {'audioId': 'aud_x'}),
        {'license': <String, Object?>{}},
      );
      final ValidationReport devReport = validate(f);
      expect(codes(devReport), isNot(contains(IssueCode.approvalIncomplete)));
      expect(
        codes(devReport, warnings: true),
        contains(IssueCode.approvalIncomplete),
      );
      expect(
        codes(validate(f, PublicationChannel.prod)),
        contains(IssueCode.approvalIncomplete),
      );
    });

    test('segments must stay inside the recording and the text', () {
      final Map<String, Object?> f = audio(
        withDua(fixtureFiles(), {'audioId': 'aud_x'}),
        {
          'segments': [
            {'startMs': 0, 'endMs': 4000, 'start': 0, 'end': 5},
            {'startMs': 3000, 'endMs': 20000, 'start': 5, 'end': 99},
          ],
        },
      );
      final List<ContentIssue> bad = [
        for (final ContentIssue i in validate(f).issues)
          if (i.code == IssueCode.invalidValue && i.itemId == 'aud_x') i,
      ];
      expect(bad, hasLength(1));
    });
  });
}
