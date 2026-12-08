import 'core/data/asset_json_loader.dart';
import 'core/state/app_scope.dart';
import 'core/state/settings_controller.dart';
import 'core/storage/preferences_store.dart';

/// Creates app services before the first frame, so the stored language
/// and theme are applied immediately (no flash of the wrong locale).
Future<AppServices> bootstrap({PreferencesStore? store}) async {
  final PreferencesStore prefs = store ?? await SharedPreferencesStore.create();
  final SettingsController settings = SettingsController(prefs)..load();
  return AppServices(settings: settings, jsonLoader: AssetJsonLoader());
}
