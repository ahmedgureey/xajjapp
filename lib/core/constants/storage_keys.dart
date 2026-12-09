/// Versioned keys for local storage (docs/CONTENT_MODEL.md §10).
abstract final class StorageKeys {
  static const String settings = 'settings.v1';
  static const String progress = 'progress.v1';
  static const String guided = 'guided.v1';

  /// Copy of Phase 12 (schema 1) Guided Mode data, kept once before the
  /// Phase 14 migration rewrites it.
  static const String guidedBackup = 'guided.v1.backup';
  static const String counters = 'counters.v1';
  static const String bookmarks = 'bookmarks.v1';

  /// Copy of Phase 11 (schema 1) bookmarks, kept once before the Phase 15
  /// migration rewrites them.
  static const String bookmarksBackup = 'bookmarks.v1.backup';
  static const String search = 'search.v1';
  static const String checklist = 'checklist.v1';
}
