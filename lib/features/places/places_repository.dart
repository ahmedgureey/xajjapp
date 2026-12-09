import '../../core/content/content_issue.dart';
import '../../core/content/content_models.dart';
import '../../core/content/content_policy.dart';
import '../../core/data/asset_json_loader.dart';
import 'places_models.dart';

/// Bundled places, service points and offline map areas. Everything is
/// read from local assets; nothing is fetched from the network.
class PlacesRepository {
  PlacesRepository(this._loader);

  static const String placesPath = 'assets/data/places.json';
  static const String servicesPath = 'assets/data/services.json';
  static String mapPath(String area) => 'assets/maps/$area.geojson';

  /// The bundled offline map areas, in display order.
  static const List<String> mapAreas = [
    'makkah',
    'mina',
    'muzdalifah',
    'arafat',
    'madinah',
  ];

  final AssetJsonLoader _loader;
  Future<PlacesData>? _data;
  final Map<String, Future<MapArea>> _maps = {};

  /// Loaded data, once [load] has finished.
  PlacesData? loaded;

  Future<PlacesData> load() => _data ??= _load().then(
    (PlacesData d) => loaded = d,
    onError: (Object e, StackTrace st) {
      _data = null;
      Error.throwWithStackTrace(e, st);
    },
  );

  Future<PlacesData> _load() async {
    final List<Map<String, Object?>> files = await Future.wait([
      _loader.loadObject(placesPath),
      _loader.loadObject(servicesPath),
    ]);
    final List<ContentIssue> issues = [];
    final JsonReader r = JsonReader('places', issues);
    final List<Place> places = [
      for (final Object? p in (files[0]['records'] as List?) ?? const [])
        if (p is Map<String, Object?>) ?Place.fromJson(p, r),
    ];
    final List<ServicePoint> services = [
      for (final Object? s in (files[1]['records'] as List?) ?? const [])
        if (s is Map<String, Object?>) ?ServicePoint.fromJson(s),
    ];
    return PlacesData(
      places: places,
      services: services,
      servicesDate: files[1]['lastVerified'] as String?,
      issues: issues,
    );
  }

  /// One offline map area (parsed once; large files decode off the UI
  /// thread in [AssetJsonLoader]).
  Future<MapArea> map(String area) => _maps[area] ??= _loader
      .loadObject(mapPath(area))
      .then(MapArea.fromGeoJson);
}

class PlacesData {
  const PlacesData({
    required this.places,
    required this.services,
    required this.issues,
    this.servicesDate,
  });

  final List<Place> places;
  final List<ServicePoint> services;
  final List<ContentIssue> issues;

  /// OpenStreetMap data date of the service points ("last verified").
  final String? servicesDate;

  Place? place(String id) => places.where((p) => p.id == id).firstOrNull;

  ServicePoint? service(String id) =>
      services.where((s) => s.id == id).firstOrNull;
}

/// May the religious and historical text of [place] be shown? Production
/// builds show approved text only; development builds show drafts.
bool placeTextVisible(Place place, ContentPolicy policy) =>
    policy.isVisible(place.review);
