import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/app.dart';
import 'package:xajjapp/bootstrap.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

/// Pumps the real app with an in-memory store.
Future<AppServices> pumpApp(
  WidgetTester tester, {
  InMemoryPreferencesStore? store,
  String? initialLocation,
}) async {
  final AppServices services = await bootstrap(
    store: store ?? InMemoryPreferencesStore(),
  );
  await preloadContent(tester, services);
  await tester.pumpWidget(
    HagahaApp(services: services, initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();
  return services;
}

TextDirection directionOf(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder));

/// Loads the bundled content with real I/O (asset reads do not finish
/// under the test's fake clock), so screens show the actual content.
Future<void> preloadContent(WidgetTester tester, AppServices services) =>
    tester.runAsync(() => services.content.load());
