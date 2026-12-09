import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/storage_keys.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/core/theme/app_colors.dart';
import 'package:xajjapp/core/theme/app_palette.dart';
import 'package:xajjapp/core/theme/app_theme.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

const String _arabicSample = 'هَذَا نَصٌّ عَرَبِيٌّ لِلتَّجْرِبَةِ';

Future<void> _reveal(WidgetTester tester, Finder f) async {
  final Finder list = find.byType(Scrollable).first;
  if (f.evaluate().isEmpty) {
    try {
      await tester.scrollUntilVisible(f, 250, scrollable: list, maxScrolls: 80);
    } on StateError {
      await tester.scrollUntilVisible(
        f,
        -250,
        scrollable: list,
        maxScrolls: 80,
      );
    }
  }
  await Scrollable.ensureVisible(tester.element(f), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(_key(key));
  await tester.pumpAndSettle();
}

Future<void> _tapSwitch(WidgetTester tester, String key) async {
  await _reveal(tester, _key(key));
  await tester.tap(
    find.descendant(of: _key(key), matching: find.byType(Switch)),
  );
  await tester.pumpAndSettle();
}

Map<String, Object?> _stored(InMemoryPreferencesStore s, String key) =>
    jsonDecode(s.rawValue(key)!) as Map<String, Object?>;

AppPalette _palette(WidgetTester tester) =>
    tester.element(_screen('S28')).palette;

double _scale(WidgetTester tester) =>
    MediaQuery.of(tester.element(_screen('S28'))).textScaler.scale(100) / 100;

void main() {
  group('settings screen', () {
    testWidgets('has every section with its controls', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      for (final String k in [
        'locale-so',
        'theme-light',
        'theme-dark',
        'theme-system',
        'text-size-small',
        'text-size-normal',
        'text-size-large',
        'text-size-extraLarge',
        'text-size-preview',
        'audio-speed',
        'audio-repeat',
        'audio-volume',
        'counter-sound-setting',
        'counter-vibrate-setting',
        'settings-about',
        'settings-privacy',
        'settings-licenses',
      ]) {
        await _reveal(tester, _key(k));
        expect(_key(k), findsOneWidget, reason: k);
      }
      for (final String title in [
        'Luqadda',
        'Muuqaalka',
        'Codka',
        'Ku saabsan',
      ]) {
        final Finder h = find.widgetWithText(SectionHeader, title);
        await _reveal(tester, h);
        expect(h, findsOneWidget, reason: title);
      }
      // Removed at the owner's request (after Phase 20).
      for (final String k in [
        'a11y-large-text',
        'a11y-high-contrast',
        'a11y-reduce-motion',
        'a11y-readable',
        'data-search',
        'data-bookmarks',
        'data-checklist',
        'data-learning',
        'data-ritual',
        'data-preferences',
        'settings-sources',
        'settings-verification',
        'settings-acknowledgments',
      ]) {
        expect(_key(k), findsNothing, reason: k);
      }
      for (final String title in ['Gaarsiinta', 'Maaraynta xogta']) {
        expect(find.widgetWithText(SectionHeader, title), findsNothing);
      }
      expect(
        find.text(
          'Cod marna si toos ah uma bilaabmo. Riix “Dhageyso” si aad u dhageysato.',
        ),
        findsNothing,
      );
    });

    testWidgets('language switches at once, persists, keeps the guide', (
      tester,
    ) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final AppServices app = await pumpApp(
        tester,
        store: store,
        initialLocation: AppRoutes.settings,
      );
      await app.guide.start('umrah', 'umrah_ihram');
      final String id = app.guide.session!.id;

      await _tap(tester, 'locale-ar');
      expect(find.text('الإعدادات'), findsWidgets);
      expect(directionOf(tester, _screen('S28')), TextDirection.rtl);
      expect(_stored(store, StorageKeys.settings)['locale'], 'ar');
      expect(app.guide.session?.id, id);
      expect(app.guide.hasOpenGuide, isTrue);

      await _tap(tester, 'locale-so');
      expect(find.text('Dejinta'), findsWidgets);
      expect(directionOf(tester, _screen('S28')), TextDirection.ltr);
    });

    testWidgets('theme: light, dark and the phone setting', (tester) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      await pumpApp(tester, store: store, initialLocation: AppRoutes.settings);
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpAndSettle();
      // Default is "System": follows the phone.
      expect(_palette(tester).isDark, isTrue);

      await _tap(tester, 'theme-light');
      expect(_palette(tester).isDark, isFalse);
      expect(_stored(store, StorageKeys.settings)['theme'], 'light');

      await _tap(tester, 'theme-dark');
      expect(_palette(tester).isDark, isTrue);

      tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
      await _tap(tester, 'theme-system');
      expect(_palette(tester).isDark, isFalse);
    });

    testWidgets('text size multiplies the phone setting, with a preview', (
      tester,
    ) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      await pumpApp(tester, store: store, initialLocation: AppRoutes.settings);
      expect(_scale(tester), 1.0);

      await _tap(tester, 'text-size-extraLarge');
      expect(_scale(tester), closeTo(1.3, 1e-9));
      expect(_stored(store, StorageKeys.settings)['textSize'], 'extraLarge');
      await _reveal(tester, _key('text-size-preview'));
      // The Arabic sample keeps its diacritics.
      expect(find.text(_arabicSample), findsOneWidget);

      await _tap(tester, 'text-size-small');
      expect(_scale(tester), closeTo(0.9, 1e-9));

      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(_scale(tester), closeTo(1.35, 1e-9));
      await _tap(tester, 'text-size-extraLarge');
      expect(_scale(tester), closeTo(1.95, 1e-9));
      tester.platformDispatcher.textScaleFactorTestValue = 1.8;
      await tester.pumpAndSettle();
      expect(_scale(tester), 2.0); // capped
    });

    testWidgets('stored accessibility settings apply and persist', (
      tester,
    ) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final AppServices app = await pumpApp(
        tester,
        store: store,
        initialLocation: AppRoutes.settings,
      );
      await app.settings.setThemeMode(ThemeMode.light);
      await tester.pumpAndSettle();

      // The switches were removed from Settings (after Phase 20); a value
      // that is already stored still applies.
      await app.settings.setTextSize(TextSizeOption.large);
      await tester.pumpAndSettle();
      expect(app.settings.textSize, TextSizeOption.large);
      expect(_scale(tester), closeTo(1.15, 1e-9));

      await app.settings.setHighContrast(true);
      await tester.pumpAndSettle();
      expect(_palette(tester).textSecondary, AppColors.hcInk700);

      await app.settings.setReduceMotion(true);
      await tester.pumpAndSettle();
      final BuildContext c = tester.element(_screen('S28'));
      expect(MediaQuery.of(c).disableAnimations, isTrue);
      expect(Theme.of(c).pageTransitionsTheme, AppTheme.instantTransitions);

      await app.settings.setReadable(true);
      await tester.pumpAndSettle();
      final Map<String, Object?> json = _stored(store, StorageKeys.settings);
      expect(json['textSize'], 'large');
      expect(json['highContrast'], true);
      expect(json['reduceMotion'], true);
      expect(json['readable'], true);
    });

    testWidgets('phone high contrast and reduced motion are respected', (
      tester,
    ) async {
      final AppServices app = await pumpApp(
        tester,
        initialLocation: AppRoutes.settings,
      );
      await app.settings.setThemeMode(ThemeMode.light);
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(
            highContrast: true,
            disableAnimations: true,
          );
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpAndSettle();
      final BuildContext c = tester.element(_screen('S28'));
      expect(c.palette.textSecondary, AppColors.hcInk700);
      expect(MediaQuery.of(c).disableAnimations, isTrue);
      expect(Theme.of(c).pageTransitionsTheme, AppTheme.instantTransitions);
      expect(app.settings.highContrast, isFalse); // the setting is untouched
    });

    testWidgets('audio defaults reach the player; counter feedback', (
      tester,
    ) async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final AppServices app = await pumpApp(
        tester,
        store: store,
        initialLocation: AppRoutes.settings,
      );
      expect(app.counters.sound, isFalse); // off by default

      await _reveal(tester, _key('audio-speed'));
      await tester.tap(
        find.descendant(of: _key('audio-speed'), matching: find.text('1.25×')),
      );
      await tester.pumpAndSettle();
      expect(app.settings.settings.audioSpeed, 1.25);
      expect(app.audio.speed, 1.25);

      await _tapSwitch(tester, 'audio-repeat');
      expect(app.audio.repeat, isTrue);

      await _reveal(tester, _key('audio-volume'));
      await tester.tap(find.byKey(const ValueKey('audio-volume')));
      await tester.pumpAndSettle();
      expect(app.settings.settings.audioVolume, closeTo(0.5, 0.11));
      expect(app.audio.volume, app.settings.settings.audioVolume);
      expect(app.audio.isPlaying, isFalse); // never autoplays

      await _tapSwitch(tester, 'counter-sound-setting');
      await _tapSwitch(tester, 'counter-vibrate-setting');
      expect(app.counters.sound, isTrue);
      expect(app.counters.vibrate, isFalse);
      final Map<String, Object?> fb =
          _stored(store, StorageKeys.counters)['feedback']!
              as Map<String, Object?>;
      expect(fb, {'vibrate': false, 'sound': true});
      expect(_stored(store, StorageKeys.settings)['audioRepeat'], true);
    });
  });

  // Data management was removed from Settings at the owner's request
  // (after Phase 20).
  testWidgets('settings has no data management section', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.settings);
    expect(_key('data-search'), findsNothing);
    expect(find.text('Tirtir taariikhda raadinta'), findsNothing);
  });

  group('about pages', () {
    testWidgets('About shows name, version and the real review state', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.about);
      expect(_screen('S30'), findsOneWidget);
      expect(find.text('Nooca app-ka: 0.1.0+1'), findsOneWidget);
      expect(find.textContaining('weli waa qabyo'), findsOneWidget);
    });

    testWidgets('verification counts come from the data', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.reviewers);
      expect(_screen('S31'), findsOneWidget);
      // Development content: nothing is approved and no reviewer is recorded.
      expect(find.textContaining('La ansixiyay: 0 ka mid ah'), findsOneWidget);
      expect(
        find.text('Dib-u-eegayaasha la diiwaangeliyay: 0'),
        findsOneWidget,
      );
    });

    testWidgets('sources list the recorded sources with draft labels', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.sources);
      expect(_screen('S30b'), findsOneWidget);
      expect(_key('source-src_quran'), findsOneWidget);
      expect(
        find.descendant(
          of: _key('source-src_quran'),
          matching: find.byType(ReviewStatusLabel),
        ),
        findsOneWidget,
      );
    });

    testWidgets('acknowledgments read the data; no audio is claimed', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.licences);
      expect(_screen('S30c'), findsOneWidget);
      expect(find.text('41 sawir'), findsOneWidget);
      expect(find.textContaining('Weli cod duco ah kuma jiro'), findsOneWidget);
      expect(find.textContaining('SIL Open Font License 1.1'), findsOneWidget);
    });

    testWidgets('privacy policy lists the facts; licences page opens', (
      tester,
    ) async {
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      await _tap(tester, 'settings-privacy');
      for (final String k in [
        'offline',
        'account',
        'tracking',
        'ads',
        'location',
        'stored',
        'delete',
        'changes',
      ]) {
        await _reveal(tester, _key('privacy-$k'));
        expect(_key('privacy-$k'), findsOneWidget, reason: k);
      }
      Navigator.of(tester.element(_screen('S30d'))).pop();
      await tester.pumpAndSettle();
      await _tap(tester, 'settings-licenses');
      expect(find.byType(LicensePage), findsOneWidget);
    });
  });

  group('accessibility', () {
    for (final (String name, bool dark, bool contrast) in [
      ('light', false, false),
      ('dark', true, false),
      ('light high contrast', false, true),
      ('dark high contrast', true, true),
    ]) {
      testWidgets('settings meets tap-target, label and contrast guidelines '
          '($name)', (tester) async {
        final SemanticsHandle h = tester.ensureSemantics();
        final AppServices app = await pumpApp(
          tester,
          initialLocation: AppRoutes.settings,
        );
        await app.settings.setThemeMode(
          dark ? ThemeMode.dark : ThemeMode.light,
        );
        await app.settings.setHighContrast(contrast);
        await tester.pumpAndSettle();
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        h.dispose();
      });
    }

    testWidgets('Arabic, extra large text, small phone: no overflow', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 1.6;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final InMemoryPreferencesStore store = InMemoryPreferencesStore({
        StorageKeys.settings: jsonEncode({
          'v': 2,
          'locale': 'ar',
          'theme': 'dark',
          'onboarded': true,
          'textSize': 'extraLarge',
          'highContrast': true,
          'readable': true,
        }),
      });
      for (final String route in [
        AppRoutes.settings,
        AppRoutes.about,
        AppRoutes.reviewers,
        AppRoutes.sources,
        AppRoutes.licences,
        AppRoutes.privacy,
        AppRoutes.home,
      ]) {
        await pumpApp(tester, store: store, initialLocation: route);
        expect(tester.takeException(), isNull, reason: route);
        expect(
          MediaQuery.of(tester.element(find.byType(Scaffold).first)).textScaler
              .scale(100),
          200, // 1.6 × 1.3 capped at 2.0
        );
      }
    });
  });
}
