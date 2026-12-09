import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_issue.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';

import 'content_fixture.dart';

void main() {
  group('valid fixture', () {
    test('has no errors or warnings in dev and prod', () {
      for (final PublicationChannel c in PublicationChannel.values) {
        final ValidationReport r = validate(fixtureFiles(), c);
        expect(r.issues, isEmpty, reason: '$c: ${r.issues.join('\n')}');
      }
    });

    test('parses every file into typed records', () {
      final ContentBundle b = ContentBundle.parse(fixtureFiles());
      expect(b.evidence.keys, containsAll(['q:2:1', 'h:muslim:1']));
      expect(b.guides.keys, hasLength(4));
      expect(b.steps.keys, containsAll(['umrah_s1', 'tam_s1']));
      expect(b.rulings['rul_s1']!.hasDifference, isTrue);
      expect(b.classifications, hasLength(RulingCategory.values.length));
      expect(b.schools, hasLength(4));
      expect(b.contentVersions.values.toSet(), {'9.9.9-test'});
      expect(b.ritualOfStep('tam_s1'), 'hajj_tamattu');
    });
  });

  group('C01 structure', () {
    test('missing file, invalid JSON and wrong schemaVersion', () {
      final Map<String, Object?> f = fixtureFiles()
        ..remove(ContentFiles.mistakes)
        ..[ContentFiles.duas] = const ContentLoadFailure('invalid JSON: x');
      obj(f[ContentFiles.hadith])['schemaVersion'] = 2;
      final ValidationReport r = validate(f);
      final List<String> files = [
        for (final ContentIssue i in r.errors)
          if (i.code == IssueCode.invalidJson) i.file,
      ];
      expect(
        files,
        containsAll([
          ContentFiles.mistakes,
          ContentFiles.duas,
          ContentFiles.hadith,
        ]),
      );
    });

    test('wrong field types are reported, not thrown', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['surah'] = 'two';
      quranRecord(f)['reference'] = 'not an object';
      expect(codes(validate(f)), contains(IssueCode.invalidJson));
    });
  });

  test('C02 duplicate IDs across files', () {
    final Map<String, Object?> f = fixtureFiles();
    hadithRecord(f)['id'] = 'umrah_s1';
    final ValidationReport r = validate(f);
    expect(
      r.errors.where((i) => i.code == IssueCode.duplicateId).single.itemId,
      'umrah_s1',
    );
  });

  test('C03 broken references', () {
    final Map<String, Object?> f = fixtureFiles();
    umrahStep(f)['evidenceIds'] = ['h:missing'];
    quranRecord(f)['relatedStepIds'] = ['no_such_step'];
    hadithRecord(f)['sourceId'] = 'src_muslim';
    obj(hadithRecord(f)['arabic'])['sourceId'] = 'src_nowhere';
    ruling(f)['stepId'] = 'tam_s1';
    final List<String> messages = [
      for (final ContentIssue i in validate(f).errors)
        if (i.code == IssueCode.brokenReference) i.message,
    ];
    expect(messages, contains('evidenceIds "h:missing" does not exist'));
    expect(messages, contains('relatedStepIds "no_such_step" does not exist'));
    expect(messages, contains('arabic.sourceId "src_nowhere" does not exist'));
    expect(
      messages,
      contains('step "tam_s1" does not point back to this ruling'),
    );
  });

  group('C04 missing translations', () {
    test('error when the record is approved', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(quranRecord(f)['translations']).remove('en');
      expect(codes(validate(f)), contains(IssueCode.missingTranslation));
    });

    test('warning only while drafting', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['review'] = draft();
      obj(quranRecord(f)['translations']).remove('en');
      final ValidationReport r = validate(f);
      expect(codes(r), isNot(contains(IssueCode.missingTranslation)));
      expect(codes(r, warnings: true), contains(IssueCode.missingTranslation));
    });

    test('a step title missing a language', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(umrahStep(f)['title']).remove('ar');
      expect(codes(validate(f)), contains(IssueCode.missingTranslation));
    });

    test('Arabic is never a translation', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(quranRecord(f)['translations'])['ar'] = {
        'text': 'FIXTURE',
        'review': draft(),
      };
      expect(codes(validate(f)), contains(IssueCode.invalidValue));
    });
  });

  test('C05 invalid status and enum values', () {
    final Map<String, Object?> f = fixtureFiles();
    obj(quranRecord(f)['review'])['status'] = 'published';
    obj(hadithRecord(f)['grading'])['grade'] = 'strong';
    final ValidationReport r = validate(f);
    expect(
      r.errors.where((i) => i.code == IssueCode.invalidValue),
      hasLength(2),
    );
  });

  group('C06 approval completeness', () {
    test('approved with only one sharia approval', () {
      final Map<String, Object?> f = fixtureFiles();
      list(obj(quranRecord(f)['review'])['approvals']).removeLast();
      expect(codes(validate(f)), contains(IssueCode.approvalIncomplete));
    });

    test('approvals of an older revision do not count', () {
      final Map<String, Object?> f = fixtureFiles();
      final Map<String, dynamic> review = obj(quranRecord(f)['review']);
      review['revision'] = 2;
      list(review['history']).add(history(2));
      final ValidationReport r = validate(f);
      expect(codes(r), contains(IssueCode.approvalIncomplete));
      expect(r.idsWithErrors, contains('q:2:1'));
    });

    test('approval for a future revision', () {
      final Map<String, Object?> f = fixtureFiles();
      list(obj(quranRecord(f)['review'])['approvals']).add(sharia('rev_a', 5));
      expect(codes(validate(f)), contains(IssueCode.approvalIncomplete));
    });

    test('verified needs at least one sharia signature', () {
      final Map<String, Object?> f = fixtureFiles();
      final Map<String, dynamic> review = obj(quranRecord(f)['review']);
      review['status'] = 'verified';
      review['approvals'] = <Object?>[];
      expect(codes(validate(f)), contains(IssueCode.approvalIncomplete));
    });

    test('approval without a date or reviewer is a structure error', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(list(obj(quranRecord(f)['review'])['approvals']).first)
        ..remove('date')
        ..remove('reviewerId');
      final ValidationReport r = validate(f);
      expect(codes(r), containsAll([IssueCode.invalidJson]));
      expect(codes(r), contains(IssueCode.approvalIncomplete));
    });
  });

  test('C07 translation approved without a language approval', () {
    final Map<String, Object?> f = fixtureFiles();
    obj(obj(quranRecord(f)['translations'])['en'])['review'] = approved();
    expect(codes(validate(f)), contains(IssueCode.translationApproval));
  });

  test('C08 unapproved content in production', () {
    final Map<String, Object?> f = fixtureFiles();
    umrahStep(f)['review'] = draft();
    expect(
      codes(validate(f, PublicationChannel.prod)),
      contains(IssueCode.unapprovedInProduction),
    );
    expect(
      codes(validate(f), warnings: true),
      isNot(contains(IssueCode.unapprovedInProduction)),
    );
  });

  group('C09 hadith rules', () {
    test('numbering scheme is required and must be listed', () {
      final Map<String, Object?> f = fixtureFiles();
      hadithRecord(f).remove('numberingScheme');
      expect(codes(validate(f)), contains(IssueCode.hadithRules));
      final Map<String, Object?> g = fixtureFiles();
      hadithRecord(g)['numberingScheme'] = 'unknown_edition';
      expect(codes(validate(g)), contains(IssueCode.hadithRules));
    });

    test('a weak narration cannot be approved as evidence', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(hadithRecord(f)['grading'])['grade'] = 'daif';
      expect(codes(validate(f)), contains(IssueCode.hadithRules));
    });

    test('outside Bukhari and Muslim the grading scholar is required', () {
      final Map<String, Object?> f = fixtureFiles();
      hadithRecord(f)
        ..['collection'] = 'sunan_abi_dawud'
        ..['sourceId'] = 'src_abu_dawud';
      expect(codes(validate(f)), contains(IssueCode.hadithRules));
      obj(hadithRecord(f)['grading'])
        ..['gradedBy'] = 'FIXTURE Scholar'
        ..['sourceId'] = 'src_fiqh';
      expect(codes(validate(f)), isNot(contains(IssueCode.hadithRules)));
    });

    test('sourceId must match the collection', () {
      final Map<String, Object?> f = fixtureFiles();
      hadithRecord(f)['sourceId'] = 'src_abu_dawud';
      expect(codes(validate(f)), contains(IssueCode.hadithRules));
    });
  });

  test('C10 Quran rules', () {
    final Map<String, Object?> f = fixtureFiles();
    quranRecord(f)
      ..['surah'] = 115
      ..['ayahEnd'] = 0;
    expect(codes(validate(f)), contains(IssueCode.quranRules));
  });

  group('C11 reviewers', () {
    test('approval by an unregistered reviewer', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(
        list(obj(quranRecord(f)['review'])['approvals']).first,
      )['reviewerId'] = 'rev_ghost';
      final ValidationReport r = validate(f);
      expect(codes(r), contains(IssueCode.reviewerInvalid));
      expect(codes(r), contains(IssueCode.approvalIncomplete));
    });

    test('inactive reviewer does not count', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(
        list(obj(quranRecord(f)['review'])['approvals']).first,
      )['reviewerId'] = 'rev_old';
      final ValidationReport r = validate(f);
      expect(codes(r), contains(IssueCode.reviewerInvalid));
      expect(codes(r), contains(IssueCode.approvalIncomplete));
    });

    test('reviewer without the role', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(
        list(obj(quranRecord(f)['review'])['approvals']).first,
      )['reviewerId'] = 'rev_l';
      expect(codes(validate(f)), contains(IssueCode.reviewerInvalid));
    });

    test('reviewer with no role', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(reviewers(f).first)['roles'] = <Object?>[];
      expect(codes(validate(f)), contains(IssueCode.reviewerInvalid));
    });
  });

  test('C12 Home verse must equal its Quran record', () {
    final Map<String, Object?> f = fixtureFiles();
    obj(f[ContentFiles.homeHero])['textAr'] = 'FIXTURE CHANGED';
    expect(codes(validate(f)), contains(IssueCode.duplicatedText));
  });

  group('C13 rulings', () {
    test('a rukn position without evidence', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(list(ruling(f)['positions']).last)['evidenceIds'] = <Object?>[];
      expect(codes(validate(f)), contains(IssueCode.rulingEvidence));
    });

    test('a position without the scholarly work documenting it', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(list(ruling(f)['positions']).first)['scholarlySourceIds'] =
          <Object?>[];
      expect(codes(validate(f)), contains(IssueCode.rulingEvidence));
    });

    test('several positions must each name their schools', () {
      final Map<String, Object?> f = fixtureFiles();
      obj(list(ruling(f)['positions']).first)['schools'] = <Object?>[];
      expect(codes(validate(f)), contains(IssueCode.rulingEvidence));
    });
  });

  test('C14 history must contain the current revision', () {
    final Map<String, Object?> f = fixtureFiles();
    obj(quranRecord(f)['review'])['history'] = <Object?>[];
    expect(codes(validate(f)), contains(IssueCode.revisionHistory));
  });

  test('Quran IDs are stable and match surah/ayah', () {
    final Map<String, Object?> f = fixtureFiles();
    quranRecord(f)['id'] = 'quran-2-1';
    expect(codes(validate(f)), contains(IssueCode.invalidValue));
  });

  group('C15 language approval (Phase 19, BUG-004)', () {
    test('an approved step without language approvals is an error', () {
      final Map<String, Object?> f = fixtureFiles();
      umrahStep(f)['review'] = approved();
      expect(codes(validate(f)), contains(IssueCode.languageApproval));
    });

    test('one missing language is enough to block', () {
      final Map<String, Object?> f = fixtureFiles();
      final Map<String, Object?> review = approvedLocalized();
      final List<Object?> approvals = list(review['approvals']);
      obj(approvals.last)['locales'] = ['so', 'en'];
      umrahStep(f)['review'] = review;
      expect(codes(validate(f)), contains(IssueCode.languageApproval));
    });

    test('drafts are not checked', () {
      final Map<String, Object?> f = fixtureFiles();
      umrahStep(f)['review'] = draft();
      expect(codes(validate(f)), isNot(contains(IssueCode.languageApproval)));
    });
  });

  group('Home verse in production (Phase 19, BUG-015)', () {
    bool flagged(ValidationReport r) => r.errors.any(
      (i) =>
          i.code == IssueCode.unapprovedInProduction &&
          i.file == ContentFiles.homeHero,
    );

    test('blocked while its Quran record is not approved', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['review'] = draft();
      expect(flagged(validate(f, PublicationChannel.prod)), isTrue);
    });

    test('allowed once the record is approved', () {
      expect(
        flagged(validate(fixtureFiles(), PublicationChannel.prod)),
        isFalse,
      );
    });

    test('not reported in the dev channel', () {
      final Map<String, Object?> f = fixtureFiles();
      quranRecord(f)['review'] = draft();
      expect(flagged(validate(f)), isFalse);
    });
  });
}
