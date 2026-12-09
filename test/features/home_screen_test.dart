import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/core/theme/design_tokens.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

/// Every Home entry and the screen it opens.
const Map<String, String> _entries = {
  'home-hajj': 'screen-S07',
  'home-umrah': 'screen-S06',
  'home-mode-learning': 'screen-S05',
  'home-mode-guided': 'screen-S13a',
  'home-duas': 'screen-S15',
  'home-tawaf': 'screen-S19c',
  'home-sai': 'screen-S20c',
  'home-checklist': 'screen-S21',
  'home-progress': 'screen-S22',
  'home-tools': 'screen-S18',
};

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
  });

  testWidgets('every Home entry opens its screen and Back returns', (
    tester,
  ) async {
    await pumpApp(tester);
    for (final MapEntry<String, String> e in _entries.entries) {
      final Finder entry = find.byKey(ValueKey(e.key));
      await tester.scrollUntilVisible(entry, 200);
      await tester.ensureVisible(entry);
      await tester.pumpAndSettle();
      await tester.tap(entry);
      await tester.pumpAndSettle();
      expect(find.byKey(ValueKey(e.value)), findsOneWidget, reason: e.key);

      await tester.tap(find.byTooltip('Dib u noqo'));
      await tester.pumpAndSettle();
      expect(find.byKey(const ValueKey('screen-S04')), findsOneWidget);
    }
  });

  testWidgets('Continue learning is hidden without progress', (tester) async {
    await pumpApp(tester);
    expect(find.byKey(const ValueKey('home-continue')), findsNothing);
  });

  testWidgets('Continue learning shows saved progress and opens the guide', (
    tester,
  ) async {
    await pumpApp(
      tester,
      store: InMemoryPreferencesStore({
        'progress.v1':
            '{"v":1,"rituals":{"hajj_qiran":{"a":"done","b":"done"}}}',
      }),
    );
    final Finder card = find.byKey(const ValueKey('home-continue'));
    await tester.scrollUntilVisible(card, 200);
    await Scrollable.ensureVisible(tester.element(card), alignment: 0.5);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: card, matching: find.text('Xajka Qiraan')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text('2 tallaabo ayaa la dhammeeyay'),
      ),
      findsOneWidget,
    );
    await tester.tap(card);
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('screen-S08')), findsOneWidget);
  });

  testWidgets('quick access grid uses 3 columns on a phone', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpApp(tester);
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-tools')),
      200,
    );

    double y(String key) => tester.getTopLeft(find.byKey(ValueKey(key))).dy;
    expect(y('home-tawaf'), y('home-duas'));
    expect(y('home-sai'), y('home-duas'));
    expect(y('home-checklist'), greaterThan(y('home-duas')));
  });

  testWidgets('Home mirrors in Arabic and labels are translated', (
    tester,
  ) async {
    final AppServices services = await pumpApp(tester);
    await services.settings.setLocale('ar');
    await tester.pumpAndSettle();

    expect(find.text('دليل الحج والعمرة'), findsOneWidget);
    // Xaj card comes first, so in RTL it sits on the right.
    final double hajj = tester
        .getCenter(find.byKey(const ValueKey('home-hajj')))
        .dx;
    final double umrah = tester
        .getCenter(find.byKey(const ValueKey('home-umrah')))
        .dx;
    expect(hajj, greaterThan(umrah));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey('home-tools')),
      200,
    );
    expect(find.byType(FeatureTile), findsWidgets);
  });
}
