import 'package:flutter/foundation.dart';

import '../storage/preferences_store.dart';

/// Writes [value] under [key] without letting a storage failure crash the
/// app (Phase 14). The value is encoded first, so a value that cannot be
/// stored never replaces good data. Returns false when the write failed;
/// the caller keeps its in-memory state and the next change tries again.
Future<bool> safeWrite(
  PreferencesStore store,
  String key,
  Map<String, Object?> value,
) async {
  try {
    await store.writeJson(key, value);
    return true;
  } on Object catch (e) {
    // Debug builds only: release builds write nothing to the device log.
    if (kDebugMode) debugPrint('Could not save $key: $e');
    return false;
  }
}
