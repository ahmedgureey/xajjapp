import 'places_models.dart';

/// Lower-cases and strips Arabic diacritics and transliteration marks,
/// so "Qubaa", "quba" and "قُباء" all match.
String normalizeForSearch(String s) => s
    .toLowerCase()
    .replaceAll(RegExp('[ً-ٰٟـ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ة', 'ه')
    .replaceAll('ى', 'ي')
    .replaceAll(RegExp(r"['’ʿʾ\-]"), '')
    .replaceAll(RegExp('[āáà]'), 'a')
    .replaceAll(RegExp('[īí]'), 'i')
    .replaceAll(RegExp('[ūú]'), 'u');

/// True when [query] matches a name of [place] in any language.
bool placeMatches(Place place, String query) {
  final String q = normalizeForSearch(query.trim());
  if (q.isEmpty) return true;
  return place.names.values.values.any(
    (n) => normalizeForSearch(n).contains(q),
  );
}
