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
  await tester.pumpWidget(
    HagahaApp(services: services, initialLocation: initialLocation),
  );
  await tester.pumpAndSettle();
  return services;
}

TextDirection directionOf(WidgetTester tester, Finder finder) =>
    Directionality.of(tester.element(finder));
