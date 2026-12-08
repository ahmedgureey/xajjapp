import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Enforces the offline rule (REQUIREMENTS C-02, C-03, NFR-SEC-01).
void main() {
  const List<String> forbiddenPackages = [
    'http',
    'dio',
    'firebase',
    'supabase',
    'sqflite',
    'drift',
    'isar',
    'hive',
    'google_fonts',
    'analytics',
    'sentry',
    'crashlytics',
    'amplitude',
    'mixpanel',
    'web_socket',
    'cloud_firestore',
    'cloud_functions',
    'graphql',
    'appwrite',
    'google_sign_in',
    'cached_network_image',
  ];

  test('pubspec has no network, backend, database or analytics packages', () {
    final List<String> deps = RegExp(r'^  ([a-z0-9_]+):', multiLine: true)
        .allMatches(File('pubspec.yaml').readAsStringSync())
        .map((m) => m.group(1)!)
        .toList();
    final List<String> bad = deps
        .where(
          (d) => forbiddenPackages.any((f) => d == f || d.startsWith('${f}_')),
        )
        .toList();
    expect(bad, isEmpty);
  });

  test('lib/ contains no network APIs', () {
    final RegExp network = RegExp(
      r'HttpClient|WebSocket|package:http/|dart:html|NetworkImage|Image\.network|'
      r'SvgPicture\.network|AudioSource\.uri\(\s*Uri\.parse\(.https?:|setUrl\(',
    );
    final List<String> hits = [
      for (final FileSystemEntity f in Directory(
        'lib',
      ).listSync(recursive: true))
        if (f is File &&
            f.path.endsWith('.dart') &&
            network.hasMatch(f.readAsStringSync()))
          f.path,
    ];
    expect(hits, isEmpty);
  });

  test('main Android manifest does not request INTERNET', () {
    final String manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(manifest.contains('android.permission.INTERNET'), isFalse);
  });
}
