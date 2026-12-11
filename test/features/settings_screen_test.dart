import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/storage_keys.dart';
import 'package:xajjapp/core/state/app_scope.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/core/theme/app_colors.dart';
import 'package:xajjapp/core/theme/app_palette.dart';
import 'package:xajjapp/core/theme/app_theme.dart';
import 'package:xajjapp/navigation/app_routes.dart';
import 'package:xajjapp/shared/widgets/widgets.dart';

import '../helpers/test_app.dart';

Finder _key(String k) => find.byKey(ValueKey(k));
Finder _screen(String id) => find.byKey(ValueKey('screen-$id'));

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
        'theme-sepia',
        'settings-about',
        'contact-whatsapp',
        'contact-email',
      ]) {
        await _reveal(tester, _key(k));
        expect(_key(k), findsOneWidget, reason: k);
      }
      for (final String title in [
        'Luqadda',
        'Muuqaalka',
        'Midabka shaashadda',
        'Xiriirka',
        '0612341376',
        'ahmedgureey2018@gmail.com',
      ]) {
        final Finder h = find.text(title);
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
        // Privacy and open-source licences (owner's request).
        'settings-privacy',
        'settings-licenses',
        'settings-verification',
        'settings-acknowledgments',
        // Text size, audio and counter feedback (owner's request).
        'text-size-small',
        'text-size-extraLarge',
        'text-size-preview',
        'audio-speed',
        'audio-repeat',
        'audio-volume',
        'counter-sound-setting',
        'counter-vibrate-setting',
      ]) {
        expect(_key(k), findsNothing, reason: k);
      }
      for (final String title in ['Gaarsiinta', 'Maaraynta xogta', 'Codka']) {
        expect(find.widgetWithText(SectionHeader, title), findsNothing);
      }
      expect(
        find.text(
          'Cod marna si toos ah uma bilaabmo. Riix “Dhageyso” si aad u dhageysato.',
        ),
        findsNothing,
      );
    });

    testWidgets('contact rows open WhatsApp and the mail app', (tester) async {
      const MethodChannel launcher = MethodChannel(
        'plugins.flutter.io/url_launcher',
      );
      final List<String> opened = [];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(launcher, (
        call,
      ) async {
        if (call.method == 'launch') {
          opened.add((call.arguments as Map)['url'] as String);
          return true;
        }
        return true;
      });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          launcher,
          null,
        ),
      );
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      await _tap(tester, 'contact-whatsapp');
      await _tap(tester, 'contact-email');
      expect(opened, [
        'https://wa.me/252612341376',
        'mailto:ahmedgureey2018@gmail.com',
      ]);
      expect(find.text('Waa la koobiyay'), findsNothing);
    });

    testWidgets('with no app to open it, a contact row copies its value', (
      tester,
    ) async {
      const MethodChannel launcher = MethodChannel(
        'plugins.flutter.io/url_launcher',
      );
      String? copied;
      tester.binding.defaultBinaryMessenger
        ..setMockMethodCallHandler(launcher, (call) async => false)
        ..setMockMethodCallHandler(SystemChannels.platform, (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        });
      addTearDown(
        () => tester.binding.defaultBinaryMessenger
          ..setMockMethodCallHandler(launcher, null)
          ..setMockMethodCallHandler(SystemChannels.platform, null),
      );
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      await _tap(tester, 'contact-whatsapp');
      expect(copied, '0612341376');
      expect(find.text('Waa la koobiyay'), findsOneWidget);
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
      expect(find.text('الْإِعْدَادَاتُ'), findsWidgets);
      expect(directionOf(tester, _screen('S28')), TextDirection.rtl);
      expect(_stored(store, StorageKeys.settings)['locale'], 'ar');
      expect(app.guide.session?.id, id);
      expect(app.guide.hasOpenGuide, isTrue);

      await _tap(tester, 'locale-so');
      expect(find.text('Dejinta'), findsWidgets);
      expect(directionOf(tester, _screen('S28')), TextDirection.ltr);
    });

    testWidgets('theme: light, dark and sepia (Bunni)', (tester) async {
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

      await _tap(tester, 'theme-sepia');
      expect(_palette(tester).isDark, isFalse);
      expect(_palette(tester).background, AppPalette.sepia.background);
      expect(_stored(store, StorageKeys.settings)['sepia'], isTrue);
      expect(find.text('Bunni'), findsOneWidget);
      expect(find.text('Sida taleefanka'), findsNothing);

      await _tap(tester, 'theme-light');
      expect(_palette(tester).background, AppPalette.light.background);
      expect(_stored(store, StorageKeys.settings)['sepia'], isFalse);
    });

    testWidgets('text follows the phone setting, capped at 2x', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.settings);
      expect(_scale(tester), 1.0);
      tester.platformDispatcher.textScaleFactorTestValue = 1.5;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(_scale(tester), closeTo(1.5, 1e-9));
      tester.platformDispatcher.textScaleFactorTestValue = 2.6;
      await tester.pumpAndSettle();
      expect(_scale(tester), 2.0);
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
  });

  // Data management was removed from Settings at the owner's request
  // (after Phase 20).
  testWidgets('settings has no data management section', (tester) async {
    await pumpApp(tester, initialLocation: AppRoutes.settings);
    expect(_key('data-search'), findsNothing);
    expect(find.text('Tirtir taariikhda raadinta'), findsNothing);
  });

  group('about pages', () {
    testWidgets('About shows icon, name and version only', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.about);
      expect(_screen('S30'), findsOneWidget);
      expect(find.text('HAGAHA XAJKA'), findsWidgets);
      expect(find.text('Nooca app-ka: 0.1.5+3000'), findsOneWidget);
      expect(find.byType(Image), findsOneWidget);
      // Removed at the owner's request; their screens stay.
      expect(_key('about-content-version'), findsNothing);
      expect(_key('about-verification'), findsNothing);
      expect(find.text('Asturnaanta'), findsNothing);
      expect(find.text('Codadka, sawirrada iyo farta'), findsNothing);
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

    testWidgets('acknowledgments read the data; no audio card', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.licences);
      expect(_screen('S30c'), findsOneWidget);
      expect(find.text('63 sawir'), findsOneWidget);
      expect(find.byKey(const ValueKey('ack-audio')), findsNothing);
      expect(find.textContaining('SIL Open Font License 1.1'), findsOneWidget);
    });

    testWidgets('privacy policy lists the facts', (tester) async {
      await pumpApp(tester, initialLocation: AppRoutes.privacy);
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
      tester.platformDispatcher.textScaleFactorTestValue = 2.4;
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
          200, // the phone setting, capped at 2.0
        );
      }
    });
  });
}
