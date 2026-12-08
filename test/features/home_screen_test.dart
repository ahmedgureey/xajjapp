import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

const List<String> _tiles = [
  'home-guides',
  'home-umrah',
  'home-hajj',
  'home-duas',
  'home-tools',
  'home-tawaf',
  'home-sai',
  'home-checklist',
  'home-language',
];

void main() {
  testWidgets('header shows the verse from the content file, RTL', (
    tester,
  ) async {
    await pumpApp(tester);
    final Map<String, Object?> data = (jsonDecode(
      File('assets/data/home_hero.json').readAsStringSync(),
    ) as Map).cast<String, Object?>();

    final Finder verse = find.text(data['textAr']! as String);
    expect(verse, findsOneWidget);
    expect(find.text(data['referenceAr']! as String), findsOneWidget);
    expect(directionOf(tester, verse), TextDirection.rtl);
    final Text widget = tester.widget(verse);
    expect(widget.style?.fontFamily, AppFonts.arabicText);
    expect(widget.locale, const Locale('ar'));
    // Removed: tagline, quick-link pills and offline badge.
    expect(find.text('Hagahaaga Xajka iyo Cumrada'), findsNothing);
    expect(find.byKey(const ValueKey('home-chip-umrah')), findsNothing);
  });

  testWidgets('Home shows the header, all 9 entries and the banner', (
    tester,
  ) async {
    await pumpApp(tester);

    expect(find.byKey(const ValueKey('home-header')), findsOneWidget);
    expect(find.text('Hagaha Xajka iyo Cumrada'), findsOneWidget);
    for (final String key in _tiles) {
      await tester.scrollUntilVisible(find.byKey(ValueKey(key)), 200);
      expect(find.byKey(ValueKey(key)), findsOneWidget, reason: key);
    }
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-progress')),
      200,
    );
  });

  testWidgets('tiles and header chips open their screens', (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byKey(const ValueKey('home-hajj')));
    await tester.pumpAndSettle();
    expect(find.textContaining('S07'), findsOneWidget);

    await tester.tap(find.byTooltip('Dib u noqo'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('home-umrah')));
    await tester.pumpAndSettle();
    expect(find.textContaining('S06'), findsOneWidget);
  });

  testWidgets('grid uses 3 columns on a phone, fewer at large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);

    double y(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    // Guides, Umrah, Hajj share the first row.
    expect(y('home-umrah'), y('home-guides'));
    expect(y('home-hajj'), y('home-guides'));
    expect(y('home-duas'), greaterThan(y('home-guides')));

    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-guides')),
      200,
    );
    // One column: tiles switch to a row layout so long words stay whole.
    final FeatureTile tile = tester.widget(
      find.byKey(const ValueKey('home-guides')),
    );
    expect(tile.horizontal, isTrue);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home mirrors in Arabic and labels are translated', (
    tester,
  ) async {
    final AppServices services = await pumpApp(tester);
    await services.settings.setLocale('ar');
    await tester.pumpAndSettle();

    expect(find.text('دليل الحج والعمرة'), findsOneWidget);
    expect(find.text('الأدلة'), findsOneWidget);
    // First tile starts on the right in RTL.
    final double width =
        tester.view.physicalSize.width / tester.view.devicePixelRatio;
    expect(
      tester.getCenter(find.byKey(const ValueKey('home-guides'))).dx,
      greaterThan(width / 2),
    );
    expect(find.byType(FeatureTile), findsWidgets);
  });
}
