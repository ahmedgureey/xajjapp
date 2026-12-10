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

/// Kind of a place (a place may have several), shown in the information
/// card and used for the marker icon.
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

/// A titled part of the details page: paragraphs, then bullet points.
@immutable
class PlaceSection {
  const PlaceSection({
    required this.title,
    this.paragraphs = const [],
    this.bullets = const [],
  });

  final LocalizedText title;
  final List<LocalizedText> paragraphs;
  final List<LocalizedText> bullets;

  static PlaceSection? fromJson(Object? raw) {
    if (raw is! Map<String, Object?>) return null;
    final LocalizedText title = localizedOf(raw['title']);
    if (title.values.isEmpty) return null;
    List<LocalizedText> list(Object? v) => [
      for (final Object? x in (v as List?) ?? const []) localizedOf(x),
    ];
    return PlaceSection(
      title: title,
      paragraphs: list(raw['paragraphs']),
      bullets: list(raw['bullets']),
    );
  }
}

/// A place to visit (assets/data/places.json).
@immutable
class Place {
  const Place({
    required this.id,
    required this.city,
    required this.categories,
    required this.names,
    required this.point,
    required this.review,
    this.area,
    this.image,
    this.summary = LocalizedText.empty,
    this.sections = const [],
    this.osm,
    this.wikidata,
    this.lastVerified,
  });

  final String id;
  final PlaceCity city;
  final String? area;
  final List<PlaceCategory> categories;

  /// so / en / ar names. Names and coordinates are geography, not
  /// religious text, so they are shown in every channel.
  final LocalizedText names;
  final GeoPoint point;
  final PlaceImage? image;

  /// Summary and sections: shown only when [review] passes the
  /// publication policy (production: approved only).
  final LocalizedText summary;
  final List<PlaceSection> sections;
  final Review review;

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
      sections: [
        for (final Object? s in (m['sections'] as List?) ?? const [])
          ?PlaceSection.fromJson(s),
      ],
      review: Review.read(r, m['review'], id),
      osm: m['osm'] as String?,
      wikidata: m['wikidata'] as String?,
      lastVerified: m['lastVerified'] as String?,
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
