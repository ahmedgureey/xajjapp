import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));

/// The glossary file is read with real I/O (asset reads do not finish
/// under the test's fake clock).
Future<void> _settleAssets(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 300)),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('Glossary (S26)', () {
    testWidgets('lists short explanations and searches them', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.glossary);
      await _settleAssets(tester);
      expect(find.text('Macnaha ereyada'), findsWidgets);
      expect(_key('glossary-term_ixraam'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'ixsaar');
      await tester.pumpAndSettle();
      expect(_key('glossary-term_ihsar'), findsOneWidget);
      expect(_key('glossary-term_ixraam'), findsNothing);
      await tester.enterText(find.byType(TextField), 'zzzz');
      await tester.pumpAndSettle();
      expect(_key('glossary-empty'), findsOneWidget);
    });

    testWidgets('the Hajj screen links to it', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.hajj);
      // The links sit below the fold; scroll until they are built.
      for (int i = 0; i < 20 && _key('link-glossary').evaluate().isEmpty; i++) {
        await tester.drag(find.byType(Scrollable).first, const Offset(0, -300));
        await tester.pumpAndSettle();
      }
      await tester.ensureVisible(_key('link-glossary'));
      await tester.pumpAndSettle();
      await tester.tap(_key('link-glossary'));
      await tester.pumpAndSettle();
      await _settleAssets(tester);
      expect(_key('glossary-search'), findsOneWidget);
    });
  });
}
