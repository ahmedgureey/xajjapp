// Release gate for religious content (Phase 17).
//
// A release may go ahead only when every check here passes. The gate
// compares the bundled content with the content approval register
// (docs/CONTENT_APPROVAL_REGISTER.json) and the issues it lists. Passing
// the gate is NOT scholarly verification; it only proves that the
// recorded decisions of the review board are complete and consistent.
import 'content_models.dart';
import 'content_types.dart';
import 'content_validator.dart';

/// One reason the release is blocked (or a warning that does not block).
class GateFinding {
  const GateFinding(this.code, this.message, {this.blocking = true});

  /// `G01`…`G08`.
  final String code;
  final String message;
  final bool blocking;

  @override
  String toString() => '${blocking ? 'BLOCK' : 'WARN '} $code $message';
}

class GateResult {
  const GateResult(this.findings);

  final List<GateFinding> findings;

  bool get releaseReady => !findings.any((f) => f.blocking);
  List<GateFinding> get blockers => [
    for (final GateFinding f in findings)
      if (f.blocking) f,
  ];
}

/// Severity of an issue in the register.
enum IssueSeverity {
  critical,
  high,
  medium,
  low;

  static IssueSeverity? parse(Object? v) => switch (v) {
    'CRITICAL' => critical,
    'HIGH' => high,
    'MEDIUM' => medium,
    'LOW' => low,
    _ => null,
  };

  /// CRITICAL and HIGH issues block a release while they are open.
  bool get blocksRelease => this == critical || this == high;
}

class ReleaseGate {
  ReleaseGate._();

  /// Statuses an issue may have. Only `resolved` and `wont_fix` close it;
  /// `wont_fix` needs a reviewer decision recorded in the issue.
  static const Set<String> issueStatuses = {
    'open',
    'proposed',
    'resolved',
    'wont_fix',
  };

  /// Key that identifies a reviewed item across the bundle and register.
  static String keyOf(String file, String kind, String id) => '$file|$kind|$id';

  static String keyOfItem(ReviewedItem i) => keyOf(i.file, i.kind, i.id);

  /// Builds the `records` section of the register from a validation
  /// report. Reviewer fields are copied from the content; nothing is
  /// invented.
  static List<Map<String, Object?>> registerRecords(ValidationReport report) {
    final List<Map<String, Object?>> out = [
      for (final ReviewedItem i in report.items)
        {
          'file': i.file,
          'kind': i.kind,
          'id': i.id,
          if (i.locale != null) 'locale': i.locale,
          'status': i.review.status?.wire ?? i.review.rawStatus,
          'revision': i.review.revision,
          'approvals': [
            for (final Approval a in i.review.approvals)
              {
                'reviewerId': a.reviewerId,
                'role': a.role?.wire,
                'revision': a.revision,
                'date': a.date,
              },
          ],
        },
    ];
    out.sort(
      (a, b) =>
          keyOf(
            a['file']! as String,
            a['kind']! as String,
            a['id']! as String,
          ).compareTo(
            keyOf(
              b['file']! as String,
              b['kind']! as String,
              b['id']! as String,
            ),
          ),
    );
    return out;
  }

  /// Runs the gate. [prodReport] must come from the production channel.
  static GateResult check(
    ValidationReport prodReport,
    Map<String, Object?>? register,
  ) {
    final List<GateFinding> f = [];

    // G01: the production validator must report no errors.
    if (prodReport.channel != PublicationChannel.prod) {
      f.add(const GateFinding('G01', 'gate must run on the prod channel'));
    }
    final int errors = prodReport.errors.length;
    if (errors > 0) {
      f.add(
        GateFinding('G01', 'production validator reports $errors error(s)'),
      );
    }

    if (register == null) {
      f.add(const GateFinding('G02', 'content approval register is missing'));
      return GateResult(f);
    }

    // G02: every reviewed item is in the register, with the same status
    // and revision; no stale entries.
    final Map<String, ReviewedItem> items = {
      for (final ReviewedItem i in prodReport.items) keyOfItem(i): i,
    };
    final Object? rawRecords = register['records'];
    final Map<String, Map<String, Object?>> records = {};
    if (rawRecords is List) {
      for (final Object? r in rawRecords) {
        if (r is Map<String, Object?> &&
            r['file'] is String &&
            r['kind'] is String &&
            r['id'] is String) {
          final String k = keyOf(
            r['file']! as String,
            r['kind']! as String,
            r['id']! as String,
          );
          if (records.containsKey(k)) {
            f.add(GateFinding('G02', 'duplicate register record $k'));
          }
          records[k] = r;
        } else {
          f.add(const GateFinding('G02', 'malformed register record'));
        }
      }
    } else {
      f.add(const GateFinding('G02', 'register has no "records" list'));
    }
    final List<String> missing = [
      for (final String k in items.keys)
        if (!records.containsKey(k)) k,
    ];
    final List<String> stale = [
      for (final String k in records.keys)
        if (!items.containsKey(k)) k,
    ];
    if (missing.isNotEmpty) {
      f.add(
        GateFinding(
          'G02',
          '${missing.length} item(s) missing from the register, '
              'e.g. ${missing.first}',
        ),
      );
    }
    if (stale.isNotEmpty) {
      f.add(
        GateFinding(
          'G02',
          '${stale.length} register record(s) no longer in the content, '
              'e.g. ${stale.first}',
        ),
      );
    }

    // G03: the register status and revision match the content.
    int mismatched = 0;
    String? firstMismatch;
    for (final MapEntry<String, ReviewedItem> e in items.entries) {
      final Map<String, Object?>? r = records[e.key];
      if (r == null) continue;
      final Review rv = e.value.review;
      if (r['status'] != (rv.status?.wire ?? rv.rawStatus) ||
          r['revision'] != rv.revision) {
        mismatched++;
        firstMismatch ??= e.key;
      }
    }
    if (mismatched > 0) {
      f.add(
        GateFinding(
          'G03',
          '$mismatched register record(s) disagree with the content status '
              'or revision, e.g. $firstMismatch',
        ),
      );
    }

    // G04: every item is approved.
    final int unapproved = prodReport.items
        .where((i) => i.review.status != ReviewStatus.approved)
        .length;
    if (unapproved > 0) {
      f.add(
        GateFinding(
          'G04',
          '$unapproved of ${prodReport.items.length} item(s) are not approved',
        ),
      );
    }

    // G05–G08: the issues register.
    final Object? rawIssues = register['issues'];
    if (rawIssues is! List) {
      f.add(const GateFinding('G05', 'register has no "issues" list'));
      return GateResult(f);
    }
    final Set<String> issueIds = {};
    final Set<String> knownIds = {
      for (final ReviewedItem i in prodReport.items) i.id,
    };
    int openBlocking = 0;
    String? firstOpen;
    for (final Object? raw in rawIssues) {
      if (raw is! Map<String, Object?> || raw['id'] is! String) {
        f.add(const GateFinding('G05', 'malformed issue'));
        continue;
      }
      final String id = raw['id']! as String;
      if (!issueIds.add(id)) {
        f.add(GateFinding('G05', 'duplicate issue id $id'));
      }
      final IssueSeverity? sev = IssueSeverity.parse(raw['severity']);
      if (sev == null) {
        f.add(GateFinding('G05', '$id has an invalid severity'));
        continue;
      }
      final Object? status = raw['status'];
      if (status is! String || !issueStatuses.contains(status)) {
        f.add(GateFinding('G05', '$id has an invalid status'));
        continue;
      }
      final bool closed = status == 'resolved' || status == 'wont_fix';
      // G06: open CRITICAL and HIGH issues block the release.
      if (!closed && sev.blocksRelease) {
        openBlocking++;
        firstOpen ??= id;
      }
      // G07: a closed issue needs a recorded reviewer decision.
      if (closed) {
        final Object? d = raw['decision'];
        if (d is! Map<String, Object?> ||
            d['reviewerId'] is! String ||
            d['date'] is! String) {
          f.add(
            GateFinding(
              'G07',
              '$id is closed without a recorded reviewer decision',
            ),
          );
        }
      }
      // G08: issues should point at existing content (warning only).
      final Object? ids = raw['itemIds'];
      if (ids is List) {
        for (final Object? x in ids) {
          if (x is String && x != '*' && !knownIds.contains(x)) {
            f.add(
              GateFinding(
                'G08',
                '$id refers to unknown item $x',
                blocking: false,
              ),
            );
          }
        }
      }
    }
    if (openBlocking > 0) {
      f.add(
        GateFinding(
          'G06',
          '$openBlocking open CRITICAL/HIGH issue(s), e.g. $firstOpen',
        ),
      );
    }
    return GateResult(f);
  }
}
