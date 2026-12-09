import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_issue.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';
import 'package:xajjapp/core/data/asset_json_loader.dart';

/// The real files in assets/data/.
Map<String, Object?> _realFiles() => {
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero])
    name: jsonDecode(File(ContentFiles.path(name)).readAsStringSync()),
};

void main() {
  test('every content file is valid JSON with the shared envelope', () {
    final Map<String, Object?> files = _realFiles();
    for (final String name in ContentFiles.all) {
      final Map<String, Object?> m = files[name]! as Map<String, Object?>;
      expect(m['schemaVersion'], ContentFiles.schemaVersion, reason: name);
      expect(m['contentVersion'], isA<String>(), reason: name);
    }
    final Map<String, Object?> manifest = jsonDecode(
      File('assets/data/manifest.json').readAsStringSync(),
    ) as Map<String, Object?>;
    expect(
      (manifest['files']! as List).toSet(),
      ContentFiles.all.toSet(),
      reason: 'manifest lists exactly the content files',
    );
  });

  test('dev validation of the real content has no errors', () {
    final ValidationReport r = ContentValidator(
      ContentBundle.parse(_realFiles()),
      PublicationChannel.dev,
    ).validate();
    expect(r.errors, isEmpty, reason: r.errors.join('\n'));
  });

  test('prod validation reports the unapproved content (nothing approved)', () {
    final ValidationReport r = ContentValidator(
      ContentBundle.parse(_realFiles()),
      PublicationChannel.prod,
    ).validate();
    // Drafts are blocked (C08); hadith references without verified wording
    // and grading are errors in production (C09).
    expect(r.errors.map((i) => i.code).toSet(), {
      IssueCode.unapprovedInProduction,
      IssueCode.hadithRules,
    });
    expect(r.statusCounts.containsKey('approved'), isFalse);
  });

  test('no religious text is marked approved and no reviewer is invented', () {
    final ContentBundle b = ContentBundle.parse(_realFiles());
    expect(b.reviewers, isEmpty);
    expect(b.evidence['q:3:97']!.review.status, ReviewStatus.pendingReview);
    expect(b.evidence['q:3:97']!.review.approvals, isEmpty);
    for (final Evidence e in b.evidence.values) {
      expect(e.translations, isEmpty, reason: e.id);
      expect(e.review.approvals, isEmpty, reason: e.id);
      if (e.type == EvidenceType.quran && e.id != 'q:3:97') {
        // Quran wording only from the Tanzil import, never typed.
        expect(e.arabicSourceId, 'src_tanzil', reason: e.id);
        expect(e.review.status, ReviewStatus.pendingReview, reason: e.id);
      }
      if (e.type == EvidenceType.hadith) {
        // Wording only when imported by tooling from the hadith dataset.
        if (e.arabic != null) {
          expect(e.arabicSourceId, 'src_hadith_api', reason: e.id);
        }
        expect(e.review.status, ReviewStatus.draft, reason: e.id);
      }
    }
    expect(b.duas, isNotEmpty);
    expect(b.rulings, isNotEmpty);
    for (final StepRuling r in b.rulings.values) {
      expect(r.review.status, ReviewStatus.draft, reason: r.id);
    }
    for (final Mistake m in b.mistakes.values) {
      expect(m.review.status, ReviewStatus.draft, reason: m.id);
    }
    for (final GuidanceTopic t in b.topics.values) {
      expect(t.review.status, ReviewStatus.draft, reason: t.id);
      expect(t.review.approvals, isEmpty, reason: t.id);
    }
    for (final ReviewedItem i in reviewedItems(b)) {
      expect(i.review.status, isNot(ReviewStatus.approved), reason: i.id);
    }
  });

  test('the Home verse and quran.json carry the same text (C12)', () {
    final Map<String, Object?> f = _realFiles();
    final Map<String, Object?> hero =
        f[ContentFiles.homeHero]! as Map<String, Object?>;
    final ContentBundle b = ContentBundle.parse(f);
    expect(b.evidence['q:3:97']!.arabic, hero['textAr']);
  });

  testWidgets('repository loads the bundled assets offline', (tester) async {
    final ContentSnapshot dev = (await tester.runAsync(
      () => ContentRepository(
        AssetJsonLoader(bundle: rootBundle),
        channel: PublicationChannel.dev,
      ).load(),
    ))!;
    expect(dev.report.errors, isEmpty, reason: dev.report.errors.join('\n'));
    expect(dev.evidence('q:3:97'), isNotNull);
    expect(dev.needsLabel(dev.evidence('q:3:97')!.review), isTrue);
    expect(dev.contentVersion, '0.2.0-dev');
    // Phase 08: the draft Umrah steps link their evidence (dev only).
    expect(dev.evidenceForRitual('umrah'), isNotEmpty);

    final ContentSnapshot prod = (await tester.runAsync(
      () => ContentRepository(
        AssetJsonLoader(bundle: rootBundle),
        channel: PublicationChannel.prod,
      ).load(),
    ))!;
    expect(prod.evidence('q:3:97'), isNull);
  });

  testWidgets('a missing asset becomes a reported issue', (tester) async {
    final ContentSnapshot s = (await tester.runAsync(
      () => ContentRepository(
        AssetJsonLoader(bundle: _MissingFileBundle(ContentFiles.hadith)),
        channel: PublicationChannel.dev,
      ).load(),
    ))!;
    expect(
      s.report.errors.where((i) => i.file == ContentFiles.hadith),
      isNotEmpty,
    );
  });
}

class _MissingFileBundle extends CachingAssetBundle {
  _MissingFileBundle(this.missing);

  final String missing;

  @override
  Future<ByteData> load(String key) {
    if (key.endsWith(missing)) throw FlutterError('not found: $key');
    return rootBundle.load(key);
  }
}
