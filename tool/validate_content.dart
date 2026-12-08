// Validates the bundled religious content (rules C01–C14).
//
//   dart run tool/validate_content.dart              # dev channel
//   dart run tool/validate_content.dart --channel=prod
//
// Exit code 1 when there are errors. A clean run is NOT scholarly
// verification (docs/CONTENT_VERIFICATION_GUIDELINES.md).
import 'dart:convert';
import 'dart:io';

import 'package:xajjapp/core/content/content_bundle.dart';
import 'package:xajjapp/core/content/content_issue.dart';
import 'package:xajjapp/core/content/content_types.dart';
import 'package:xajjapp/core/content/content_validator.dart';

void main(List<String> args) {
  PublicationChannel channel = PublicationChannel.dev;
  for (final String a in args) {
    if (a == '--channel=prod') {
      channel = PublicationChannel.prod;
    } else if (a == '--channel=dev') {
      channel = PublicationChannel.dev;
    } else {
      stderr.writeln('usage: validate_content [--channel=dev|prod]');
      exit(64);
    }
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
  final ValidationReport report = ContentValidator(bundle, channel).validate();

  stdout.writeln('Religious content validation — channel: ${channel.name}');
  stdout.writeln('contentVersion: ${bundle.contentVersions.values.toSet()}');
  stdout.writeln(
    'records: ${bundle.evidence.length} evidence, '
    '${bundle.steps.length} steps, ${bundle.sources.length} sources, '
    '${bundle.reviewers.length} reviewers, ${bundle.rulings.length} rulings, '
    '${bundle.duas.length} duas',
  );
  stdout.writeln('review status: ${report.statusCounts}');
  stdout.writeln('');
  for (final ContentIssue i in report.issues) {
    stdout.writeln(i);
  }
  stdout.writeln('');
  stdout.writeln(
    '${report.errors.length} error(s), ${report.warnings.length} warning(s).',
  );
  stdout.writeln(
    'Automated checks are not scholarly verification. Only the review '
    'board can verify content.',
  );
  exit(report.hasErrors ? 1 : 0);
}
