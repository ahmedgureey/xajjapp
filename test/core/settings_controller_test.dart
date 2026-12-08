import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xajjapp/core/constants/storage_keys.dart';
import 'package:xajjapp/core/state/settings_controller.dart';
import 'package:xajjapp/core/storage/preferences_store.dart';

void main() {
  test('defaults to Somali and the system theme', () {
    final SettingsController controller = SettingsController(
      InMemoryPreferencesStore(),
    )..load();

    expect(controller.locale, const Locale('so'));
    expect(controller.themeMode, ThemeMode.system);
  });

  test('persists changes and reloads them', () async {
    final InMemoryPreferencesStore store = InMemoryPreferencesStore();
    final SettingsController first = SettingsController(store)..load();
    await first.setLocale('ar');
    await first.setThemeMode(ThemeMode.dark);

    final SettingsController second = SettingsController(store)..load();
    expect(second.locale, const Locale('ar'));
    expect(second.themeMode, ThemeMode.dark);
    expect(store.rawValue(StorageKeys.settings), contains('"v":1'));
  });

  test('damaged stored data falls back to defaults', () {
    final SettingsController controller = SettingsController(
      InMemoryPreferencesStore({StorageKeys.settings: '{not json'}),
    )..load();

    expect(controller.settings.localeCode, 'so');
  });

  test('invalid values fall back field by field', () {
    final AppSettings settings = AppSettings.fromJson({
      'locale': 'fr',
      'theme': 'dark',
    });

    expect(settings.localeCode, 'so');
    expect(settings.themeMode, ThemeMode.dark);
  });

  test('unsupported locale is ignored', () async {
    final SettingsController controller = SettingsController(
      InMemoryPreferencesStore(),
    )..load();
    await controller.setLocale('fr');

    expect(controller.locale, const Locale('so'));
  });
}
