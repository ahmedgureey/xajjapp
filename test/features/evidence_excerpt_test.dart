import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  testWidgets('a long hadith shows the relevant part first, all on tap', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.step('umrah_tawaf'));
    final Finder piece = _key('evidence-arabic-excerpt');
    for (int i = 0; i < 40 && piece.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(piece, findsWidgets);
    final String shown = tester.widget<ArabicText>(piece.first).text;
    // No chain of narrators at the start.
    expect(shown.startsWith('حَدَّثَنَا'), isFalse);
    final Finder toggle = _key('evidence-arabic-toggle').first;
    await tester.ensureVisible(toggle);
    await tester.pumpAndSettle();
    await tester.tap(toggle);
    await tester.pumpAndSettle();
    expect(_key('evidence-arabic-full'), findsWidgets);
  });
}
