import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'core/audio/audio_controller.dart';
import 'core/audio/audio_engine.dart';
import 'core/content/content_repository.dart';
import 'core/data/asset_json_loader.dart';
import 'core/state/app_scope.dart';
import 'core/state/bookmarks_controller.dart';
import 'core/state/checklist_controller.dart';
import 'core/state/counter_controller.dart';
import 'core/state/guide_session_controller.dart';
import 'core/state/settings_controller.dart';
import 'core/storage/preferences_store.dart';
import 'features/places/location_service.dart';

/// Creates app services before the first frame, so the stored language
/// and theme are applied immediately (no flash of the wrong locale).
/// [audioEngine] replaces the `just_audio` backend (tests); [location]
/// replaces the device GPS (tests).
Future<AppServices> bootstrap({
  PreferencesStore? store,
  AudioEngine Function()? audioEngine,
  LocationService? location,
}) async {
  _registerFontLicenses();
  final PreferencesStore prefs = store ?? await SharedPreferencesStore.create();
  final SettingsController settings = SettingsController(prefs)..load();
  final AssetJsonLoader loader = AssetJsonLoader();
  final AudioController audio = AudioController(
    audioEngine ?? JustAudioEngine.new,
  );
  // Settings hold the default speed, repeat and volume (Phase 16). They
  // are applied only when one of them changes (Phase 19, BUG-014): a
  // theme or language change used to reset the speed chosen in the player.
  (double, bool, double)? applied;
  void applyAudio() {
    final AppSettings s = settings.settings;
    final (double, bool, double) now = (
      s.audioSpeed,
      s.audioRepeat,
      s.audioVolume,
    );
    if (now == applied) return;
    applied = now;
    audio.applyPreferences(
      speed: s.audioSpeed,
      repeat: s.audioRepeat,
      volume: s.audioVolume,
    );
  }

  applyAudio();
  settings.addListener(applyAudio);
  return AppServices(
    settings: settings,
    jsonLoader: loader,
    store: prefs,
    content: ContentRepository(loader),
    bookmarks: BookmarksController(prefs)..load(),
    audio: audio,
    guide: GuideSessionController(prefs)..load(),
    counters: CounterController(prefs)..load(),
    checklist: ChecklistController(prefs)..load(),
    location: LocationController(location ?? const DeviceLocationService()),
  );
}

/// Bundled fonts are SIL OFL 1.1; their licences appear on the Licences page.
void _registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    for (final (String font, String file) in const [
      ('IBM Plex Sans Arabic', 'assets/licenses/OFL-IBMPlexSansArabic.txt'),
      ('Amiri', 'assets/licenses/OFL-Amiri.txt'),
    ]) {
      yield LicenseEntryWithLineBreaks([
        font,
      ], await rootBundle.loadString(file));
    }
  });
}
