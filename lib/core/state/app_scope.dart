import 'package:flutter/widgets.dart';

import '../../features/places/location_service.dart';
import '../../features/places/places_controller.dart';
import '../../features/places/places_repository.dart';
import '../audio/audio_controller.dart';
import '../content/content_repository.dart';
import '../data/asset_json_loader.dart';
import '../storage/preferences_store.dart';
import 'bookmarks_controller.dart';
import 'checklist_controller.dart';
import 'counter_controller.dart';
import 'guide_session_controller.dart';
import 'search_history_controller.dart';
import 'settings_controller.dart';

/// App-wide services created once in `bootstrap()`.
/// More controllers (progress, bookmarks, counters …) join in Phase 07.
class AppServices {
  AppServices({
    required this.settings,
    required this.jsonLoader,
    required this.store,
    required this.content,
    required this.bookmarks,
    required this.audio,
    required this.guide,
    required this.counters,
    ChecklistController? checklist,
    SearchHistoryController? searchHistory,
    PlacesRepository? placesData,
    PlacesController? places,
    LocationController? location,
  }) : checklist = checklist ?? (ChecklistController(store)..load()),
       searchHistory =
           searchHistory ?? (SearchHistoryController(store)..load()),
       placesData = placesData ?? PlacesRepository(jsonLoader),
       places = places ?? (PlacesController(store)..load()),
       location = location ?? LocationController(const DeviceLocationService());

  final SettingsController settings;
  final AssetJsonLoader jsonLoader;

  /// Local key-value storage (settings, progress, bookmarks …).
  final PreferencesStore store;

  /// Bundled religious content (Phase 06).
  final ContentRepository content;

  /// Saved duas, topics … (Phase 11).
  final BookmarksController bookmarks;

  /// The single player for bundled recordings (Phase 11).
  final AudioController audio;

  /// Learning / Guided Mode session (Phase 12).
  final GuideSessionController guide;

  /// Tawaf and Sa'i counter sessions (Phase 13).
  final CounterController counters;

  /// Travel checklist (Phase 14).
  final ChecklistController checklist;

  /// Recent search queries (Phase 15).
  final SearchHistoryController searchHistory;

  /// Bundled places, service points and offline maps.
  final PlacesRepository placesData;

  /// Saved, planned and visited places and the saved hotel (local only).
  final PlacesController places;

  /// Device location, shared by the place screens (never stored).
  final LocationController location;
}

/// Exposes [AppServices] to the widget tree without a third-party package
/// (decision D-04). Widgets listen to individual controllers with
/// `ListenableBuilder`.
class AppScope extends InheritedWidget {
  const AppScope({super.key, required this.services, required super.child});

  final AppServices services;

  static AppServices of(BuildContext context) {
    final AppScope? scope = context
        .dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in the widget tree');
    return scope!.services;
  }

  /// The services, or null outside the app (isolated widget tests).
  static AppServices? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()?.services;

  @override
  bool updateShouldNotify(AppScope oldWidget) => services != oldWidget.services;
}
