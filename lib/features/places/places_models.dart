import 'package:flutter/foundation.dart';

import '../../core/content/content_models.dart';
import '../../core/content/content_types.dart';

/// City of a place. Mina, Arafat and Muzdalifah belong to Makkah.
enum PlaceCity {
  makkah('makkah'),
  madinah('madinah');

  const PlaceCity(this.wire);
  final String wire;

  static PlaceCity? parse(String? v) =>
      values.where((c) => c.wire == v).firstOrNull;
}

/// Browse categories of a place (a place may have several).
enum PlaceCategory {
  mosque('mosque'),
  historical('historical'),
  ritual('ritual'),
  miqat('miqat'),
  cemetery('cemetery');

  const PlaceCategory(this.wire);
  final String wire;

  static PlaceCategory? parse(String? v) =>
      values.where((c) => c.wire == v).firstOrNull;
}

/// What a visit means religiously (section 8 of the feature brief).
enum VisitClass {
  /// A place where a rite of Hajj or Umrah is performed (or a miqat).
  hajjRitual('hajj_ritual'),

  /// A visit established in the Sunnah (the two mosques, Quba, graves).
  sunnahVisit('sunnah_visit'),

  /// A historical place without a prescribed act of worship.
  historical('historical'),

  /// A practical service location.
  service('service');

  const VisitClass(this.wire);
  final String wire;

  static VisitClass parse(String? v) =>
      values.where((c) => c.wire == v).firstOrNull ?? VisitClass.historical;
}

/// Kinds of guidance lines on the details screen.
enum GuidanceKind {
  sunnah('sunnah'),
  etiquette('etiquette'),
  mistake('mistake'),
  safety('safety');

  const GuidanceKind(this.wire);
  final String wire;

  static GuidanceKind parse(String? v) =>
      values.where((c) => c.wire == v).firstOrNull ?? GuidanceKind.etiquette;
}

@immutable
class GeoPoint {
  const GeoPoint(this.lat, this.lng);

  final double lat;
  final double lng;

  @override
  bool operator ==(Object other) =>
      other is GeoPoint && other.lat == lat && other.lng == lng;

  @override
  int get hashCode => Object.hash(lat, lng);

  @override
  String toString() => '${lat.toStringAsFixed(5)}, ${lng.toStringAsFixed(5)}';
}

@immutable
class PlaceGuidance {
  const PlaceGuidance(this.kind, this.text);

  final GuidanceKind kind;
  final LocalizedText text;
}

/// A citation. Quran and hadith are references only (no wording is
/// stored); a history entry names a book.
@immutable
class PlaceReference {
  const PlaceReference.quran(this.surah, this.ayah, this.ayahEnd)
    : type = 'quran',
      collection = null,
      number = null,
      book = null;

  const PlaceReference.hadith(this.collection, this.number)
    : type = 'hadith',
      surah = null,
      ayah = null,
      ayahEnd = null,
      book = null;

  const PlaceReference.history(this.book)
    : type = 'history',
      surah = null,
      ayah = null,
      ayahEnd = null,
      collection = null,
      number = null;

  final String type;
  final int? surah;
  final int? ayah;
  final int? ayahEnd;
  final String? collection;
  final String? number;
  final String? book;

  static PlaceReference? fromJson(Map<String, Object?> m) {
    switch (m['type']) {
      case 'quran':
        final int? s = (m['surah'] as num?)?.toInt();
        final int? a = (m['ayah'] as num?)?.toInt();
        if (s == null || a == null) return null;
        return PlaceReference.quran(s, a, (m['ayahEnd'] as num?)?.toInt() ?? a);
      case 'hadith':
        final String? c = m['collection'] as String?;
        final String? n = m['number'] as String?;
        if (c == null || n == null) return null;
        return PlaceReference.hadith(c, n);
      case 'history':
        final String? b = m['book'] as String?;
        return b == null ? null : PlaceReference.history(b);
    }
    return null;
  }
}

@immutable
class PlaceImage {
  const PlaceImage({
    required this.file,
    required this.author,
    required this.license,
    required this.source,
    this.licenseUrl,
  });

  final String file;
  final String author;
  final String license;
  final String? licenseUrl;
  final String source;
}

/// A place to visit (assets/data/places.json).
@immutable
class Place {
  const Place({
    required this.id,
    required this.city,
    required this.categories,
    required this.visitClass,
    required this.names,
    required this.point,
    required this.review,
    this.area,
    this.image,
    this.summary = LocalizedText.empty,
    this.history = LocalizedText.empty,
    this.significance = LocalizedText.empty,
    this.accessibility = LocalizedText.empty,
    this.guidance = const [],
    this.references = const [],
    this.noSpecialWorship = false,
    this.osm,
    this.wikidata,
    this.lastVerified,
  });

  final String id;
  final PlaceCity city;
  final String? area;
  final List<PlaceCategory> categories;
  final VisitClass visitClass;

  /// so / en / ar names. Names and coordinates are geography, not
  /// religious text, so they are shown in every channel.
  final LocalizedText names;
  final GeoPoint point;
  final PlaceImage? image;

  /// Religious and historical text: shown only when [review] passes the
  /// publication policy (production: approved only).
  final LocalizedText summary;
  final LocalizedText history;
  final LocalizedText significance;
  final List<PlaceGuidance> guidance;
  final List<PlaceReference> references;
  final bool noSpecialWorship;
  final Review review;

  final LocalizedText accessibility;
  final String? osm;
  final String? wikidata;
  final String? lastVerified;

  String name(String locale) => names.pick(locale) ?? id;
  String get arabicName => names[ContentLocales.ar] ?? id;

  static Place? fromJson(Map<String, Object?> m, JsonReader r) {
    final String? id = m['id'] as String?;
    final PlaceCity? city = PlaceCity.parse(m['city'] as String?);
    final double? lat = (m['lat'] as num?)?.toDouble();
    final double? lng = (m['lng'] as num?)?.toDouble();
    if (id == null || city == null || lat == null || lng == null) {
      r.problem('place without id, city or coordinates', id: id);
      return null;
    }
    final Map<String, Object?>? img = m['image'] as Map<String, Object?>?;
    return Place(
      id: id,
      city: city,
      area: m['area'] as String?,
      categories: [
        for (final Object? c in (m['categories'] as List?) ?? const [])
          ?PlaceCategory.parse(c as String?),
      ],
      visitClass: VisitClass.parse(m['classification'] as String?),
      names: localizedOf(m['names']),
      point: GeoPoint(lat, lng),
      image: img == null
          ? null
          : PlaceImage(
              file: img['file']! as String,
              author: (img['author'] as String?) ?? '',
              license: (img['license'] as String?) ?? '',
              licenseUrl: img['licenseUrl'] as String?,
              source: (img['source'] as String?) ?? '',
            ),
      summary: localizedOf(m['summary']),
      history: localizedOf(m['history']),
      significance: localizedOf(m['significance']),
      accessibility: localizedOf(m['accessibility']),
      guidance: [
        for (final Object? g in (m['guidance'] as List?) ?? const [])
          if (g is Map<String, Object?>)
            PlaceGuidance(
              GuidanceKind.parse(g['kind'] as String?),
              localizedOf(g['text']),
            ),
      ],
      references: [
        for (final Object? x in (m['references'] as List?) ?? const [])
          if (x is Map<String, Object?>) ?PlaceReference.fromJson(x),
      ],
      noSpecialWorship: m['noSpecialWorship'] == true,
      review: Review.read(r, m['review'], id),
      osm: m['osm'] as String?,
      wikidata: m['wikidata'] as String?,
      lastVerified: m['lastVerified'] as String?,
    );
  }
}

/// Types of essential service points (assets/data/services.json).
enum ServiceType {
  hospital('hospital'),
  clinic('clinic'),
  pharmacy('pharmacy'),
  wudu('wudu'),
  restroom('restroom'),
  zamzam('zamzam'),
  bus('bus'),
  transport('transport'),
  emergency('emergency');

  const ServiceType(this.wire);
  final String wire;

  static ServiceType? parse(String? v) =>
      values.where((c) => c.wire == v).firstOrNull;
}

/// An essential service point imported from OpenStreetMap. Not field
/// verified; opening hours and current access are never claimed.
@immutable
class ServicePoint {
  const ServicePoint({
    required this.id,
    required this.type,
    required this.city,
    required this.point,
    this.area,
    this.names = LocalizedText.empty,
    this.gender,
    this.osm,
  });

  final String id;
  final ServiceType type;
  final PlaceCity city;
  final String? area;
  final GeoPoint point;
  final LocalizedText names;

  /// `men` or `women` when the source says so (wudu areas, toilets).
  final String? gender;
  final String? osm;

  static ServicePoint? fromJson(Map<String, Object?> m) {
    final ServiceType? type = ServiceType.parse(m['type'] as String?);
    final PlaceCity? city = PlaceCity.parse(m['city'] as String?);
    final double? lat = (m['lat'] as num?)?.toDouble();
    final double? lng = (m['lng'] as num?)?.toDouble();
    final String? id = m['id'] as String?;
    if (type == null || city == null || lat == null || lng == null) {
      return null;
    }
    if (id == null) return null;
    return ServicePoint(
      id: id,
      type: type,
      city: city,
      area: m['area'] as String?,
      point: GeoPoint(lat, lng),
      names: localizedOf(m['name']),
      gender: m['gender'] as String?,
      osm: m['osm'] as String?,
    );
  }
}

/// so/en/ar map to [LocalizedText]; anything else is empty.
LocalizedText localizedOf(Object? raw) {
  if (raw is! Map) return LocalizedText.empty;
  return LocalizedText({
    for (final MapEntry<Object?, Object?> e in raw.entries)
      if (e.key is String &&
          e.value is String &&
          (e.value as String).isNotEmpty)
        e.key! as String: e.value! as String,
  });
}

/// One line or area of an offline map (assets/maps/*.geojson).
@immutable
class MapFeature {
  const MapFeature({
    required this.kind,
    required this.points,
    required this.closed,
    this.names = LocalizedText.empty,
  });

  /// major, medium, minor, path, mosque, cemetery or park.
  final String kind;
  final List<GeoPoint> points;
  final bool closed;
  final LocalizedText names;
}

/// A bundled offline map area: roads, street names and outlines.
@immutable
class MapArea {
  const MapArea({
    required this.id,
    required this.names,
    required this.south,
    required this.west,
    required this.north,
    required this.east,
    required this.features,
    required this.dataDate,
  });

  final String id;
  final LocalizedText names;
  final double south;
  final double west;
  final double north;
  final double east;
  final List<MapFeature> features;

  /// OpenStreetMap data date of the extract.
  final String dataDate;

  GeoPoint get center => GeoPoint((south + north) / 2, (west + east) / 2);

  bool contains(GeoPoint p) =>
      p.lat >= south && p.lat <= north && p.lng >= west && p.lng <= east;

  static MapArea fromGeoJson(Map<String, Object?> m) {
    final List<Object?> bbox = m['bbox']! as List<Object?>;
    final List<MapFeature> features = [];
    for (final Object? f in (m['features'] as List?) ?? const []) {
      if (f is! Map<String, Object?>) continue;
      final Map<String, Object?> props =
          (f['properties'] as Map<String, Object?>?) ?? const {};
      final Map<String, Object?> geom = f['geometry']! as Map<String, Object?>;
      final bool polygon = geom['type'] == 'Polygon';
      final List<Object?> coords = polygon
          ? (geom['coordinates']! as List<Object?>).first! as List<Object?>
          : geom['coordinates']! as List<Object?>;
      features.add(
        MapFeature(
          kind: props['kind'] as String? ?? 'minor',
          closed: polygon,
          names: LocalizedText({
            if (props['ar'] is String) 'ar': props['ar']! as String,
            if (props['en'] is String) 'en': props['en']! as String,
          }),
          points: [
            for (final Object? c in coords)
              if (c is List<Object?> && c.length >= 2)
                GeoPoint((c[1]! as num).toDouble(), (c[0]! as num).toDouble()),
          ],
        ),
      );
    }
    return MapArea(
      id: m['area']! as String,
      names: localizedOf(m['name']),
      west: (bbox[0]! as num).toDouble(),
      south: (bbox[1]! as num).toDouble(),
      east: (bbox[2]! as num).toDouble(),
      north: (bbox[3]! as num).toDouble(),
      features: features,
      dataDate: ((m['osmBase'] as String?) ?? '').split('T').first,
    );
  }
}
