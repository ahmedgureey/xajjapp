import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

/// Owner's request: a guide never says the same thing twice in a row. The
/// rules only change what is shown; the content files keep every text.
Finder _key(String k) => find.byKey(ValueKey(k));

Future<void> _open(WidgetTester tester, String stepId) async {
  await pumpApp(tester, initialLocation: AppRoutes.step(stepId));
}

/// Scrolls the whole page so lazily built parts exist, then reports
/// whether [f] was ever found.
Future<bool> _seen(WidgetTester tester, Finder f) async {
  for (int i = 0; i < 40; i++) {
    if (f.evaluate().isNotEmpty) return true;
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
    await tester.pumpAndSettle();
  }
  return f.evaluate().isNotEmpty;
}

void main() {
  const String crowd = 'Ka taxaddar cidhiidhiga; ha riixin dadka kale.';

  testWidgets('the order note of day 10 shows on its first step', (
    tester,
  ) async {
    await _open(tester, 'tamattu_aqabah');
    expect(await _seen(tester, _key('step-order-note')), isTrue);
  });

  testWidgets('the same order note is not repeated on the next step', (
    tester,
  ) async {
    await _open(tester, 'tamattu_hady');
    expect(await _seen(tester, _key('step-order-note')), isFalse);
  });

  testWidgets('a warning shows on the first step of the day', (tester) async {
    await _open(tester, 'tamattu_umrah_tawaf');
    expect(await _seen(tester, find.text(crowd)), isTrue);
  });

  testWidgets('a warning is not repeated on the next step of the day', (
    tester,
  ) async {
    await _open(tester, 'tamattu_umrah_sai');
    expect(await _seen(tester, find.text(crowd)), isFalse);
  });

  testWidgets('a new day shows the warning again', (tester) async {
    await _open(tester, 'tamattu_mina11');
    expect(await _seen(tester, find.text(crowd)), isTrue);
  });

  testWidgets('a section heading that repeats the step title is hidden', (
    tester,
  ) async {
    await _open(tester, 'tamattu_farewell');
    // Only the page title, not a second heading with the same words.
    expect(find.text('Dawaafka Macsalaamaynta'), findsOneWidget);
  });

  testWidgets('a mistake picture shows once, inside its mistake card', (
    tester,
  ) async {
    await _open(tester, 'umrah_tawaf');
    final Finder card = _key('step-mistake-mis_tawaf_direction');
    expect(await _seen(tester, card), isTrue);
    await tester.ensureVisible(card);
    await tester.pumpAndSettle();
    final Finder tile = _key('illustration-tile-ill_cm_tawaf_direction');
    expect(find.descendant(of: card, matching: tile), findsOneWidget);
    expect(tile, findsOneWidget);
  });
}
