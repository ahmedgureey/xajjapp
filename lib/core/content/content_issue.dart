/// A problem found while reading or validating content.
///
/// Automated checks find structural problems only. A clean report is not
/// scholarly verification (docs/CONTENT_VERIFICATION_GUIDELINES.md).
library;

enum IssueSeverity { error, warning }

/// Stable issue codes, documented in docs/CONTENT_VALIDATION_REPORT.md.
abstract final class IssueCode {
  static const String invalidJson = 'C01_invalid_structure';
  static const String duplicateId = 'C02_duplicate_id';
  static const String brokenReference = 'C03_broken_reference';
  static const String missingTranslation = 'C04_missing_translation';
  static const String invalidValue = 'C05_invalid_value';
  static const String approvalIncomplete = 'C06_approval_incomplete';
  static const String translationApproval = 'C07_translation_approval';
  static const String unapprovedInProduction = 'C08_unapproved_in_production';
  static const String hadithRules = 'C09_hadith_rules';
  static const String quranRules = 'C10_quran_rules';
  static const String reviewerInvalid = 'C11_reviewer_invalid';
  static const String duplicatedText = 'C12_duplicated_text_mismatch';
  static const String rulingEvidence = 'C13_ruling_without_evidence';
  static const String revisionHistory = 'C14_revision_history';
  static const String languageApproval = 'C15_language_approval_missing';
}

class ContentIssue {
  const ContentIssue({
    required this.code,
    required this.severity,
    required this.file,
    required this.message,
    this.itemId,
  });

  final String code;
  final IssueSeverity severity;
  final String file;
  final String? itemId;
  final String message;

  bool get isError => severity == IssueSeverity.error;

  @override
  String toString() =>
      '${isError ? 'ERROR' : 'warn '} $code $file'
      '${itemId == null ? '' : ' [$itemId]'}: $message';
}
