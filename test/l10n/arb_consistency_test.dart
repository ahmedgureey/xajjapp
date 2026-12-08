import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Development guard for missing or broken translations (Phase 04).
/// Runs on every `flutter test`, so a missing key fails CI before release.
Map<String, Object?> _arb(String code) =>
    (jsonDecode(File('lib/l10n/app_$code.arb').readAsStringSync()) as Map)
        .cast<String, Object?>();

const List<String> _locales = ['so', 'en', 'ar'];

void main() {
  final Map<String, Object?> template = _arb('so');
  final Iterable<String> keys = template.keys.where((k) => !k.startsWith('@'));

  test('every template key has a description', () {
    for (final String key in keys) {
      final Object? meta = template['@$key'];
      expect(
        meta is Map && (meta['description'] as String? ?? '').isNotEmpty,
        isTrue,
        reason: '@$key needs a description for translators',
      );
    }
  });

  test('no translation is empty', () {
    for (final String code in _locales) {
      final Map<String, Object?> arb = _arb(code);
      for (final String key in keys) {
        final Object? value = arb[key];
        expect(
          value is String && value.trim().isNotEmpty,
          isTrue,
          reason: 'app_$code.arb: "$key" is missing or empty',
        );
      }
    }
  });

  test('no translation has extra keys the template lacks', () {
    for (final String code in ['en', 'ar']) {
      final Iterable<String> extra = _arb(code).keys
          .where((k) => !k.startsWith('@') && !template.containsKey(k));
      expect(extra, isEmpty, reason: 'app_$code.arb');
    }
  });

  test('every translation uses every placeholder of the template', () {
    for (final String key in keys) {
      final Object? meta = template['@$key'];
      if (meta is! Map || meta['placeholders'] is! Map) continue;
      final Iterable<String> names = (meta['placeholders'] as Map).keys
          .cast<String>();
      for (final String code in _locales) {
        final String value = _arb(code)[key]! as String;
        for (final String name in names) {
          expect(
            value.contains('{$name'),
            isTrue,
            reason: 'app_$code.arb: "$key" lost the {$name} placeholder',
          );
        }
      }
    }
  });

  test('plural and select messages keep an "other" case', () {
    final RegExp icu = RegExp(r'\{\w+,\s*(plural|select),');
    for (final String code in _locales) {
      _arb(code).forEach((key, value) {
        if (value is String && icu.hasMatch(value)) {
          expect(value, contains('other{'), reason: 'app_$code.arb: "$key"');
        }
      });
    }
  });

  test('Arabic plurals cover the two-form (dual)', () {
    final Map<String, Object?> ar = _arb('ar');
    ar.forEach((key, value) {
      if (value is String && value.contains(', plural,')) {
        expect(value, contains('=2{'), reason: 'app_ar.arb: "$key"');
      }
    });
  });

  test('screens contain no hard-coded user-facing text', () {
    // Literal strings passed where the user would read them.
    final RegExp literal = RegExp(
      r'''(title|label|subtitle|tooltip|message|hintText|semanticLabel|description|caption)\s*:\s*(const\s+)?['"][^'"]*[A-Za-z؀-ۿ]|'''
      r'''(Text|PlaceholderLink)\(\s*(const\s+)?['"][^'"]*[A-Za-z؀-ۿ]''',
    );
    final List<String> offenders = [];
    for (final FileSystemEntity f in Directory(
      'lib',
    ).listSync(recursive: true)) {
      final String path = f.path.replaceAll(r'\', '/');
      if (f is! File || !path.endsWith('.dart')) continue;
      // Generated code and the dev-only showcase (not in release builds).
      if (path.contains('/generated/') || path.contains('/features/dev/')) {
        continue;
      }
      final List<String> lines = f.readAsLinesSync();
      for (int i = 0; i < lines.length; i++) {
        final String line = lines[i].trim();
        if (line.startsWith('//')) continue;
        if (literal.hasMatch(line)) offenders.add('$path:${i + 1}: $line');
      }
    }
    expect(offenders, isEmpty, reason: offenders.join('\n'));
  });
}
