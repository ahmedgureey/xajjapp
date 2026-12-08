import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

/// Run on a device or emulator (ideally in airplane mode):
///   flutter test integration_test
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app starts offline and every tab opens', (tester) async {
    final services = await bootstrap(store: InMemoryPreferencesStore());
    await tester.pumpWidget(HagahaApp(services: services));
    await tester.pumpAndSettle();

    for (final String tab in [
      'Hagaha',
      'Ducooyinka',
      'Qalabka',
      'Wax kale',
      'Hoyga',
    ]) {
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text(tab),
        ),
      );
      await tester.pumpAndSettle();
    }
    expect(find.textContaining('S04'), findsOneWidget);
  });
}
