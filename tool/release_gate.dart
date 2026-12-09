// Release gate for religious content (Phase 17).
//
//   dart run tool/release_gate.dart                   # check; exit 1 if blocked
//   dart run tool/release_gate.dart --write-register  # refresh register records
//
// --write-register rewrites only the "records" and "summary" sections of
// docs/CONTENT_APPROVAL_REGISTER.json from the content. The "issues"
// section is kept as the editors and reviewers wrote it. Approvals are
// copied from the content files, never invented.
import 'dart:convert';
import 'dart:io';

import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';
import 'package:xajjapp/core/content/release_gate.dart';

const String registerPath = 'docs/CONTENT_APPROVAL_REGISTER.json';

void main(List<String> args) {
  final bool write = args.contains('--write-register');
  if (args.any((a) => a != '--write-register')) {
    stderr.writeln('usage: release_gate [--write-register]');
    exit(64);
  }

  final Map<String, Object?> files = {};
  for (final String name in [...ContentFiles.all, ContentFiles.homeHero]) {
    final File f = File(ContentFiles.path(name));
    if (!f.existsSync()) continue;
    try {
      files[name] = jsonDecode(f.readAsStringSync());
    } on FormatException catch (e) {
      files[name] = ContentLoadFailure('invalid JSON: ${e.message}');
    }
  }
  final ContentBundle bundle = ContentBundle.parse(files);
  final ValidationReport report = ContentValidator(
    bundle,
    PublicationChannel.prod,
  ).validate();

  final File regFile = File(registerPath);
  Map<String, Object?>? register;
  if (regFile.existsSync()) {
    register = jsonDecode(regFile.readAsStringSync()) as Map<String, Object?>;
  }

  if (write) {
    final Map<String, Object?> out = {...?register};
    out['schema'] = 1;
    out['contentVersion'] = bundle.contentVersions.values.toSet().join(', ');
    out['summary'] = {
      'items': report.items.length,
      'byStatus': report.statusCounts,
      'reviewersRecorded': bundle.reviewers.length,
    };
    out['records'] = ReleaseGate.registerRecords(report);
    out['issues'] ??= <Object?>[];
    regFile.writeAsStringSync(
      '${const JsonEncoder.withIndent('  ').convert(out)}\n',
    );
    stdout.writeln('wrote ${report.items.length} records to $registerPath');
    register = out;
  }

  final GateResult result = ReleaseGate.check(report, register);
  stdout.writeln('Religious content release gate');
  for (final GateFinding f in result.findings) {
    stdout.writeln(f);
  }
  stdout.writeln(
    result.releaseReady
        ? 'RELEASE READY (recorded decisions only; not scholarly verification)'
        : 'RELEASE BLOCKED: ${result.blockers.length} blocking finding(s)',
  );
  exit(result.releaseReady ? 0 : 1);
}
