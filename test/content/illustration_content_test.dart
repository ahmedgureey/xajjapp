import 'dart:convert';
import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_issue.dart';
import 'package:xajjapp/core/content/content_models.dart';
import 'package:xajjapp/core/content/content_repository.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';
import 'package:xajjapp/shared/widgets/illustration_view.dart';

Map<String, Object?> _files() => {
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero])
    name: jsonDecode(File(ContentFiles.path(name)).readAsStringSync()),
};

void main() {
  final ContentBundle b = ContentBundle.parse(_files());
  final List<Illustration> all = b.illustrations.values.toList();
  final String pubspec = File('pubspec.yaml').readAsStringSync();

  test('63 illustrations, every asset bundled and offline', () {
    // 41 for the guides, 22 for the topic pages (owner's request).
    expect(all, hasLength(63));
    for (final Illustration i in all) {
      final File f = File(i.asset);
      expect(f.existsSync(), isTrue, reason: i.asset);
      final String folder = i.asset.substring(0, i.asset.lastIndexOf('/') + 1);
      expect(pubspec, contains('- $folder'), reason: 'pubspec lists $folder');
      final String svg = f.readAsStringSync();
      expect(svg.trimLeft(), startsWith('<svg'), reason: i.id);
      expect(svg, contains('viewBox="0 0 320 180"'), reason: i.id);
      expect(svg, isNot(contains('href')), reason: '${i.id}: no links');
      expect(svg, isNot(contains('NaN')), reason: i.id);
      expect(f.lengthSync(), lessThan(24 * 1024), reason: '${i.id} size');
    }
  });

  test('no explanatory text inside the drawings (numbers only)', () {
    final RegExp text = RegExp(r'<text[^>]*>([^<]*)</text>');
    for (final Illustration i in all) {
      for (final RegExpMatch m in text.allMatches(
        File(i.asset).readAsStringSync(),
      )) {
        expect(m.group(1), matches(RegExp(r'^\d$')), reason: i.id);
      }
    }
  });

  test('every Umrah and Hajj step has exactly one top illustration', () {
    final Iterable<GuideStep> steps = b.guides.values.expand((g) => g.steps);
    expect(steps, hasLength(61));
    for (final GuideStep s in steps) {
      final List<String> primary = [
        for (final Illustration i in all)
          if (i.primaryFor.contains(s.id)) i.id,
      ];
      expect(primary, hasLength(1), reason: s.id);
    }
  });

  // Owner's request: no topic page without a picture.
  test('every guidance topic has a topic picture', () {
    expect(b.topics, isNotEmpty);
    for (final GuidanceTopic t in b.topics.values) {
      expect(t.illustrationIds, isNotEmpty, reason: t.id);
      for (final String id in t.illustrationIds) {
        expect(b.illustrations[id], isNotNull, reason: '${t.id} $id');
      }
    }
  });

  test('every asset file is used by a record', () {
    final Set<String> used = {for (final Illustration i in all) i.asset};
    for (final String folder in IllustrationCategory.folders.values) {
      for (final FileSystemEntity e in Directory(
        'assets/images/$folder',
      ).listSync()) {
        expect(used, contains(e.path.replaceAll(r'\', '/')), reason: e.path);
      }
    }
  });

  test('text, legends, sources and review are complete', () {
    for (final Illustration i in all) {
      for (final String l in ContentLocales.all) {
        expect(i.title.has(l), isTrue, reason: '${i.id} title $l');
        expect(i.description.has(l), isTrue, reason: '${i.id} description $l');
        for (final IllustrationLegend g in i.legend) {
          expect(g.text.has(l), isTrue, reason: '${i.id} legend $l');
        }
      }
      expect(i.source.kind, 'original_vector');
      expect(i.source.generator, 'tool/generate_illustrations.dart');
      expect(i.source.license, isNotEmpty);
      expect(i.review.status, ReviewStatus.draft, reason: i.id);
      expect(i.review.approvals, isEmpty, reason: '${i.id}: no reviewer');
    }
  });

  test('comparisons have one correct and one incorrect panel', () {
    final List<Illustration> cmp = [
      for (final Illustration i in all)
        if (i.category == IllustrationCategory.commonMistake) i,
    ];
    expect(cmp, hasLength(7));
    for (final Illustration i in cmp) {
      expect(i.isComparison, isTrue, reason: i.id);
      expect(i.legend.map((l) => l.kind), [
        IllustrationLegend.correct,
        IllustrationLegend.incorrect,
      ], reason: i.id);
      final String svg = File(i.asset).readAsStringSync();
      // Tick (green) and cross (red) are drawn as shapes, not only colour.
      expect(svg, contains('fill="#24634F"'), reason: i.id);
      expect(svg, contains('fill="#B0302B"'), reason: i.id);
    }
  });

  test("the sa'i diagram numbers seven passages", () {
    final String svg = File('assets/images/diagrams/sai_passages.svg')
        .readAsStringSync();
    for (int n = 1; n <= 7; n++) {
      expect(svg, contains('>$n</text>'), reason: 'passage $n');
    }
  });

  test('validator: no illustration errors in dev; prod shows none', () {
    final ValidationReport dev = ContentValidator(
      b,
      PublicationChannel.dev,
    ).validate();
    expect(
      dev.issues.where((x) => x.file == ContentFiles.illustrations),
      isEmpty,
    );
    final ValidationReport prod = ContentValidator(
      b,
      PublicationChannel.prod,
    ).validate();
    expect(
      prod.errors
          .where((x) => x.file == ContentFiles.illustrations)
          .map((x) => x.code)
          .toSet(),
      {IssueCode.unapprovedInProduction},
    );
    final ContentSnapshot p = ContentSnapshot.build(b, PublicationChannel.prod);
    final ContentSnapshot d = ContentSnapshot.build(b, PublicationChannel.dev);
    expect(p.illustrationsForStep('umrah_tawaf'), isEmpty);
    expect(
      d.illustrationsForStep('umrah_tawaf').first.id,
      'ill_tawaf_top_view',
    );
  });

  test('validator catches broken references and remote images', () {
    final Map<String, Object?> files = _files();
    final Map<String, dynamic> il =
        files[ContentFiles.illustrations]! as Map<String, dynamic>;
    final Map<String, dynamic> first =
        (il['records'] as List).first as Map<String, dynamic>;
    first['asset'] = 'https://example.com/x.png';
    first['stepIds'] = ['no_such_step'];
    final ValidationReport r = ContentValidator(
      ContentBundle.parse(files),
      PublicationChannel.dev,
    ).validate();
    final Set<String> codes = {
      for (final ContentIssue x in r.errors)
        if (x.file == ContentFiles.illustrations) x.code,
    };
    expect(
      codes,
      containsAll([IssueCode.brokenReference, IssueCode.invalidValue]),
    );
  });

  test('dark mode swaps the themed colours and keeps the Kaaba black', () {
    const DarkIllustrationColors m = DarkIllustrationColors();
    Color sub(int argb) => m.substitute(null, 'path', 'fill', Color(argb));
    expect(sub(0xFF202B27), const Color(0xFFE6E1D6));
    expect(sub(0xFF111111), const Color(0xFF111111));
    expect(sub(0xFFFFFFFF), const Color(0xFFFFFFFF));
  });
}
