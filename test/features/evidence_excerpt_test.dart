import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

void main() {
  testWidgets(
    'a long hadith shows the relevant part first, no show-all button',
    (tester) async {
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
      expect(find.text('Akhri xadiiska oo dhan'), findsNothing);
    },
  );

  Future<void> reveal(WidgetTester tester, Finder f) async {
    for (int i = 0; i < 40 && f.evaluate().isEmpty; i++) {
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(f, findsWidgets);
  }

  testWidgets('the same hadith from two collections is shown once', (
    tester,
  ) async {
    await pumpApp(tester, initialLocation: AppRoutes.step('tamattu_hady'));
    await reveal(tester, find.textContaining('Sidoo kale:'));
    // Bukhari 1691 and Muslim 1227: one card, the other as a reference.
    final bool bukhariShown = _key('evidence-also-h:muslim:1227')
        .evaluate()
        .isNotEmpty;
    expect(
      bukhariShown ||
          _key('evidence-also-h:bukhari:1691').evaluate().isNotEmpty,
      isTrue,
    );
  });

  testWidgets('a ruling said twice in a row is shown once', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.topic('proh_hair'));
    await reveal(tester, _key('topic-detail-forgetful_ignorance'));
    expect(find.text('Haddii illow ama jahli lagu sameeyo'), findsOneWidget);
    expect(_key('topic-detail-forgetful'), findsNothing);
    expect(_key('topic-detail-ignorance'), findsNothing);
  });
}
