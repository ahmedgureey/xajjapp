import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/storage_keys.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/navigation/app_routes.dart';

import '../helpers/test_app.dart';

/// Phase 16 accessibility audit (automated part): the main screens in
/// light, dark and high contrast must meet Flutter's tap-target (48 dp
/// Android, 44 pt iOS), labelled-tap-target and text-contrast
/// guidelines. These checks run on the widget tree; they are not a
/// TalkBack or VoiceOver test on a device.
void main() {
  const List<String> routes = [
    AppRoutes.home,
    // Places to Visit (P01–P15).
    '/places',
    '/places/city/makkah',
    '/places/city/madinah',
    '/places/browse',
    '/places/browse?mode=search',
    '/places/browse?mode=nearby',
    '/place/masjid_al_haram',
    '/place/rawdah',
    '/places/map?area=makkah&focus=kaaba',
    '/places/services',
    '/places/directions/kaaba',
    '/places/hotel',
    '/places/hotel/edit',
    '/places/saved',
    '/places/visited',
    '/places/location',
    AppRoutes.search,
    AppRoutes.bookmarks,
    AppRoutes.settings,
    AppRoutes.about,
    AppRoutes.privacy,
    AppRoutes.guides,
    AppRoutes.umrah,
    AppRoutes.hajj,
    '/guides/hajj/tamattu',
    AppRoutes.hajjCompare,
    '/step/umrah_tawaf',
    '/step/tamattu_arafah',
    AppRoutes.duas,
    '/dua/dua_talbiyah',
    AppRoutes.tools,
    AppRoutes.tawafCounter,
    AppRoutes.saiCounter,
    AppRoutes.checklist,
    AppRoutes.progress,
    AppRoutes.guidedMode,
    '/guided/umrah',
    '/mistake/mis_tawaf_direction',
    '/ref/h:bukhari:1549',
  ];

  for (final (String name, String theme, bool contrast) in [
    ('light', 'light', false),
    ('dark', 'dark', false),
    ('light high contrast', 'light', true),
    ('dark high contrast', 'dark', true),
  ]) {
    testWidgets('main screens meet the guidelines ($name)', (tester) async {
      final SemanticsHandle h = tester.ensureSemantics();
      final List<String> failures = [];
      for (final String route in routes) {
        final InMemoryPreferencesStore store = InMemoryPreferencesStore({
          StorageKeys.settings: jsonEncode({
            'v': 2,
            'locale': 'so',
            'theme': theme,
            'onboarded': true,
            'highContrast': contrast,
          }),
        });
        await pumpApp(tester, store: store, initialLocation: route);
        for (final (String g, AccessibilityGuideline guideline) in [
          ('android-tap', androidTapTargetGuideline),
          ('ios-tap', iOSTapTargetGuideline),
          ('label', labeledTapTargetGuideline),
          ('contrast', textContrastGuideline),
        ]) {
          final Evaluation e = await guideline.evaluate(tester);
          if (!e.passed) failures.add('$route [$g]: ${e.reason}');
        }
      }
      h.dispose();
      expect(failures, isEmpty, reason: failures.join('\n'));
    });
  }
}
