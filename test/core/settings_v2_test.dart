import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/audio/audio_controller.dart';
import 'package:xajjapp/core/config/app_info.dart';
import 'package:xajjapp/core/constants/storage_keys.dart';
import 'package:xajjapp/core/state/counter_controller.dart';
import 'package:xajjapp/core/state/guide_session_controller.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';
import 'package:xajjapp/core/theme/app_colors.dart';
import 'package:xajjapp/core/theme/app_palette.dart';
import 'package:xajjapp/core/theme/app_theme.dart';
import 'package:xajjapp/core/theme/contrast.dart';

import '../helpers/fake_audio_engine.dart';

Map<String, Object?> _stored(InMemoryPreferencesStore store, String key) =>
    jsonDecode(store.rawValue(key)!) as Map<String, Object?>;

void main() {
  group('settings schema 2', () {
    test('defaults: Somali, system theme, normal text, sound-free', () {
      final SettingsController c = SettingsController(
        InMemoryPreferencesStore(),
      )..load();
      final AppSettings s = c.settings;
      expect(s.localeCode, 'so');
      expect(s.themeMode, ThemeMode.system);
      expect(s.textSize, TextSizeOption.normal);
      expect(s.highContrast, isFalse);
      expect(s.reduceMotion, isFalse);
      expect(s.readable, isFalse);
      expect(s.audioSpeed, 1.0);
      expect(s.audioRepeat, isFalse);
      expect(s.audioVolume, 1.0);
    });

    test('schema 1 (Phase 04) is read without loss and saved as 2', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore({
        StorageKeys.settings: jsonEncode({
          'v': 1,
          'locale': 'ar',
          'theme': 'dark',
          'onboarded': true,
        }),
      });
      final SettingsController c = SettingsController(store)..load();
      expect(c.locale, const Locale('ar'));
      expect(c.themeMode, ThemeMode.dark);
      expect(c.onboarded, isTrue);
      expect(c.textSize, TextSizeOption.normal);

      await c.setHighContrast(true);
      final Map<String, Object?> json = _stored(store, StorageKeys.settings);
      expect(json['v'], 2);
      expect(json['locale'], 'ar');
      expect(json['theme'], 'dark');
      expect(json['onboarded'], true);
      expect(json['highContrast'], true);
    });

    test('every preference persists and survives a restart', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final SettingsController a = SettingsController(store)..load();
      await a.setLocale('en');
      await a.setThemeMode(ThemeMode.light);
      await a.setTextSize(TextSizeOption.extraLarge);
      await a.setHighContrast(true);
      await a.setReduceMotion(true);
      await a.setReadable(true);
      await a.setAudioSpeed(1.25);
      await a.setAudioRepeat(true);
      await a.setAudioVolume(0.4);

      final AppSettings b = (SettingsController(store)..load()).settings;
      expect(b, a.settings);
      expect(b.localeCode, 'en');
      expect(b.textSize, TextSizeOption.extraLarge);
      expect(b.audioSpeed, 1.25);
      expect(b.audioVolume, closeTo(0.4, 1e-9));
    });

    test('invalid values fall back field by field', () {
      final AppSettings s = AppSettings.fromJson({
        'v': 2,
        'locale': 'ar',
        'textSize': 'huge',
        'audioSpeed': 3,
        'audioVolume': 2,
        'highContrast': 'yes',
        'reduceMotion': true,
      });
      expect(s.localeCode, 'ar');
      expect(s.textSize, TextSizeOption.normal);
      expect(s.audioSpeed, 1.0);
      expect(s.audioVolume, 1.0);
      expect(s.highContrast, isFalse);
      expect(s.reduceMotion, isTrue);
    });

    test('unsupported speed is refused; volume is clamped', () async {
      final SettingsController c = SettingsController(
        InMemoryPreferencesStore(),
      )..load();
      await c.setAudioSpeed(2.0);
      expect(c.settings.audioSpeed, 1.0);
      await c.setAudioVolume(1.7);
      expect(c.settings.audioVolume, 1.0);
      await c.setAudioVolume(-1);
      expect(c.settings.audioVolume, 0.0);
    });

    test(
      'settings from a newer app version are used, never overwritten',
      () async {
        final String newer = jsonEncode({'v': 3, 'locale': 'en', 'x': 1});
        final InMemoryPreferencesStore store = InMemoryPreferencesStore({
          StorageKeys.settings: newer,
        });
        final SettingsController c = SettingsController(store)..load();
        expect(c.readOnly, isTrue);
        expect(c.locale, const Locale('en'));
        await c.setThemeMode(ThemeMode.dark);
        expect(c.themeMode, ThemeMode.dark); // applies for this run
        expect(store.rawValue(StorageKeys.settings), newer);
      },
    );

    test('restore defaults keeps language and touches no other data', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore({
        StorageKeys.bookmarks: '{"v":2,"items":[]}',
        StorageKeys.guided: '{"v":2}',
      });
      final SettingsController c = SettingsController(store)..load();
      await c.setLocale('ar');
      await c.completeOnboarding();
      await c.setThemeMode(ThemeMode.dark);
      await c.setTextSize(TextSizeOption.large);
      await c.setHighContrast(true);
      await c.setAudioRepeat(true);

      await c.restoreDefaults();
      expect(c.locale, const Locale('ar'));
      expect(c.onboarded, isTrue);
      expect(c.themeMode, ThemeMode.system);
      expect(c.textSize, TextSizeOption.normal);
      expect(c.highContrast, isFalse);
      expect(c.settings.audioRepeat, isFalse);
      expect(store.rawValue(StorageKeys.bookmarks), '{"v":2,"items":[]}');
      expect(store.rawValue(StorageKeys.guided), '{"v":2}');
    });
  });

  group('audio preferences', () {
    test('applied to the player without starting playback', () async {
      final FakeAudioEngine engine = FakeAudioEngine();
      final AudioController audio = AudioController(() => engine);
      await audio.applyPreferences(speed: 1.25, repeat: true, volume: 0.5);
      expect(engine.calls, isEmpty); // nothing loaded yet
      await audio.open('d1', 'a.m4a');
      expect(engine.speed, 1.25);
      expect(engine.looping, isTrue);
      expect(engine.volume, 0.5);
      expect(engine.calls, isNot(contains('play')));

      await audio.applyPreferences(speed: 0.75, repeat: false, volume: 0.5);
      expect(engine.speed, 0.75);
      expect(engine.looping, isFalse);
      expect(engine.calls, isNot(contains('play')));
      expect(audio.isPlaying, isFalse);
    });
  });

  group('data management', () {
    test('ritual reset clears sessions; learning progress stays', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final GuideSessionController g = GuideSessionController(store)..load();
      await g.start('umrah', 'umrah_ihram');
      await g.recordLearning('umrah', 'umrah_tawaf');
      await g.toggleStudied('umrah', 'umrah_tawaf');
      expect(g.sessions, isNotEmpty);

      await g.resetAllSessions();
      expect(g.sessions, isEmpty);
      expect(g.session, isNull);
      expect(g.lessons('umrah').studied, contains('umrah_tawaf'));

      final GuideSessionController again = GuideSessionController(store)
        ..load();
      expect(again.sessions, isEmpty);
      expect(again.lessons('umrah').studied, contains('umrah_tawaf'));
    });

    test('learning reset clears lessons; sessions stay', () async {
      final GuideSessionController g = GuideSessionController(
        InMemoryPreferencesStore(),
      )..load();
      await g.start('umrah', 'umrah_ihram');
      await g.toggleStudied('umrah', 'umrah_tawaf');
      await g.resetAllLessons();
      expect(g.lessons('umrah').studied, isEmpty);
      expect(g.learning, isNull);
      expect(g.sessions, hasLength(1));
    });

    test('counter reset keeps feedback; restore feedback defaults', () async {
      final InMemoryPreferencesStore store = InMemoryPreferencesStore();
      final CounterController c = CounterController(store)..load();
      const CounterRef ref = CounterRef(
        CounterType.tawaf,
        ritual: 'umrah',
        stepId: 'umrah_tawaf',
      );
      await c.increment(ref);
      await c.setVibrate(false);
      await c.setSound(true);

      await c.resetAll();
      expect(c.session(ref).count, 0);
      expect(c.sessions, isEmpty);
      expect(c.vibrate, isFalse);
      expect(c.sound, isTrue);

      await c.restoreFeedbackDefaults();
      final CounterController again = CounterController(store)..load();
      expect(again.vibrate, isTrue);
      expect(again.sound, isFalse); // counter sound is off by default
    });
  });

  group('appearance', () {
    test('high contrast meets WCAG AAA for text in both themes', () {
      for (final AppPalette base in [AppPalette.light, AppPalette.dark]) {
        final AppPalette p = base.highContrast();
        for (final Color bg in [p.background, p.surface]) {
          expect(contrastRatio(p.textPrimary, bg), greaterThanOrEqualTo(7));
          expect(contrastRatio(p.textSecondary, bg), greaterThanOrEqualTo(7));
        }
        expect(
          contrastRatio(p.borderStrong, p.surface),
          greaterThanOrEqualTo(3),
        );
        expect(
          contrastRatio(p.textSecondary, p.background),
          greaterThan(contrastRatio(base.textSecondary, base.background)),
        );
        // Brand colours are kept.
        expect(p.primary, base.primary);
        expect(p.gold, base.gold);
      }
      expect(AppPalette.light.highContrast().textSecondary, AppColors.hcInk700);
    });

    test('theme options: readable spacing and instant transitions', () {
      final ThemeData plain = AppTheme.of(Brightness.light);
      final ThemeData readable = AppTheme.of(Brightness.light, readable: true);
      expect(
        readable.textTheme.bodyLarge!.height!,
        greaterThan(plain.textTheme.bodyLarge!.height!),
      );
      expect(
        readable.textTheme.bodyMedium!.color,
        readable.textTheme.bodyLarge!.color,
      );
      final ThemeData still = AppTheme.of(Brightness.dark, reduceMotion: true);
      expect(still.pageTransitionsTheme, AppTheme.instantTransitions);
      expect(still.brightness, Brightness.dark);
    });

    test('text size options grow in order', () {
      final List<double> f = [
        for (final TextSizeOption o in TextSizeOption.values) o.factor,
      ];
      expect(f, [...f]..sort());
      expect(TextSizeOption.normal.factor, 1.0);
    });
  });

  test('About version equals pubspec.yaml', () {
    final String pubspec = File('pubspec.yaml').readAsStringSync();
    final RegExpMatch m = RegExp(
      r'^version:\s*([^+\s]+)\+(\S+)',
      multiLine: true,
    ).firstMatch(pubspec)!;
    expect(AppInfo.version, m.group(1));
    expect(AppInfo.build, m.group(2));
  });
}
