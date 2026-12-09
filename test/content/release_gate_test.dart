import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';
import 'package:xajjapp/core/content/release_gate.dart';

import 'content_fixture.dart';

Map<String, Object?> registerFor(ValidationReport r, {List<Object?>? issues}) =>
    jsonDecode(
      jsonEncode({
        'records': ReleaseGate.registerRecords(r),
        'issues': issues ?? <Object?>[],
      }),
    ) as Map<String, Object?>;

Set<String> gateCodes(GateResult g) => {
  for (final GateFinding f in g.blockers) f.code,
};

void main() {
  group('fixture', () {
    test('approved content with a matching register is release ready', () {
      final ValidationReport r = validate(
        fixtureFiles(),
        PublicationChannel.prod,
      );
      final GateResult g = ReleaseGate.check(r, registerFor(r));
      expect(g.findings, isEmpty, reason: g.findings.join('\n'));
      expect(g.releaseReady, isTrue);
    });

    test('dev channel report is refused', () {
      final ValidationReport r = validate(fixtureFiles());
      expect(gateCodes(ReleaseGate.check(r, registerFor(r))), contains('G01'));
    });

    test('missing register blocks', () {
      final ValidationReport r = validate(
        fixtureFiles(),
        PublicationChannel.prod,
      );
      expect(gateCodes(ReleaseGate.check(r, null)), {'G02'});
    });

    test('missing, stale and mismatched records block', () {
      final ValidationReport r = validate(
        fixtureFiles(),
        PublicationChannel.prod,
      );
      final Map<String, Object?> reg = registerFor(r);
      final List<dynamic> recs = reg['records']! as List<dynamic>;
      recs.removeAt(0);
      (recs.first as Map<String, dynamic>)['status'] = 'draft';
      recs.add({'file': 'x.json', 'kind': 'dua', 'id': 'gone'});
      final GateResult g = ReleaseGate.check(r, reg);
      expect(gateCodes(g), containsAll(['G02', 'G03']));
      expect(
        g.blockers.where((f) => f.code == 'G02').map((f) => f.message),
        containsAll([contains('missing'), contains('no longer')]),
      );
    });

    test('unapproved content blocks', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['review'] = draft();
      final ValidationReport r = validate(f, PublicationChannel.prod);
      expect(
        gateCodes(ReleaseGate.check(r, registerFor(r))),
        containsAll(['G01', 'G04']),
      );
    });
  });

  group('issues', () {
    ValidationReport report() =>
        validate(fixtureFiles(), PublicationChannel.prod);

    Map<String, Object?> issue(
      String id,
      String severity,
      String status, {
      Object? decision,
      List<String> itemIds = const ['q:2:1'],
    }) => {
      'id': id,
      'severity': severity,
      'status': status,
      'itemIds': itemIds,
      'decision': ?decision,
    };

    test('open CRITICAL and HIGH issues block; MEDIUM and LOW do not', () {
      final ValidationReport r = report();
      for (final (String sev, bool blocks) in [
        ('CRITICAL', true),
        ('HIGH', true),
        ('MEDIUM', false),
        ('LOW', false),
      ]) {
        for (final String status in ['open', 'proposed']) {
          final GateResult g = ReleaseGate.check(
            r,
            registerFor(r, issues: [issue('I1', sev, status)]),
          );
          expect(g.releaseReady, !blocks, reason: '$sev $status');
        }
      }
    });

    test('a closed issue needs a reviewer decision', () {
      final ValidationReport r = report();
      final GateResult noDecision = ReleaseGate.check(
        r,
        registerFor(r, issues: [issue('I1', 'HIGH', 'resolved')]),
      );
      expect(gateCodes(noDecision), {'G07'});
      final GateResult ok = ReleaseGate.check(
        r,
        registerFor(
          r,
          issues: [
            issue(
              'I1',
              'HIGH',
              'resolved',
              decision: {'reviewerId': 'rev_a', 'date': '2027-01-01'},
            ),
          ],
        ),
      );
      expect(ok.releaseReady, isTrue);
    });

    test('invalid, duplicate and dangling issues are reported', () {
      final ValidationReport r = report();
      final GateResult g = ReleaseGate.check(
        r,
        registerFor(
          r,
          issues: [
            issue('I1', 'SEVERE', 'open'),
            issue('I2', 'LOW', 'closed'),
            issue('I3', 'LOW', 'open', itemIds: ['nope']),
            issue('I3', 'LOW', 'open'),
          ],
        ),
      );
      expect(gateCodes(g), {'G05'});
      expect(g.blockers, hasLength(3));
      expect(g.findings.where((f) => !f.blocking).single.code, 'G08');
    });
  });

  group('bundled content (Phase 17)', () {
    late ValidationReport prod;
    late Map<String, Object?> register;

    setUpAll(() {
      final Map<String, Object?> files = {
        for (final String n in [...ContentFiles.all, ContentFiles.homeHero])
          n: jsonDecode(File(ContentFiles.path(n)).readAsStringSync()),
      };
      prod = ContentValidator(
        ContentBundle.parse(files),
        PublicationChannel.prod,
      ).validate();
      register = jsonDecode(
        File('docs/CONTENT_APPROVAL_REGISTER.json').readAsStringSync(),
      ) as Map<String, Object?>;
    });

    test('register covers every reviewed item with its current status', () {
      final Set<String> codes = gateCodes(ReleaseGate.check(prod, register));
      expect(codes, isNot(contains('G02')));
      expect(codes, isNot(contains('G03')));
      expect(codes, isNot(contains('G05')));
      expect(codes, isNot(contains('G07')));
    });

    test('release is blocked while content is unapproved', () {
      final GateResult g = ReleaseGate.check(prod, register);
      expect(g.releaseReady, isFalse);
      expect(gateCodes(g), containsAll(['G04', 'G06']));
    });

    test('register records no invented approvals', () {
      final List<dynamic> recs = register['records']! as List<dynamic>;
      for (final dynamic rec in recs) {
        expect((rec as Map<String, dynamic>)['approvals'], isEmpty);
        expect(rec['status'], isNot('approved'));
      }
      for (final dynamic i in register['issues']! as List<dynamic>) {
        expect((i as Map<String, dynamic>)['decision'], isNull);
      }
    });
  });
}
