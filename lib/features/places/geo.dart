import 'dart:math' as math;

import 'places_models.dart';

/// Straight-line ("as the crow flies") geometry on the WGS84 sphere.
/// Nothing here is a walking route.
abstract final class Geo {
  static const double earthRadiusM = 6371008.8;

  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;

  /// Great-circle (haversine) distance in metres.
  static double distanceM(GeoPoint a, GeoPoint b) {
    final double dLat = _rad(b.lat - a.lat);
    final double dLng = _rad(b.lng - a.lng);
    final double h =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(_rad(a.lat)) *
            math.cos(_rad(b.lat)) *
            math.pow(math.sin(dLng / 2), 2);
    return 2 * earthRadiusM * math.asin(math.min(1, math.sqrt(h)));
  }

  /// Initial bearing from [a] to [b], degrees clockwise from true north
  /// (0–360).
  static double bearingDeg(GeoPoint a, GeoPoint b) {
    final double phi1 = _rad(a.lat);
    final double phi2 = _rad(b.lat);
    final double dLng = _rad(b.lng - a.lng);
    final double y = math.sin(dLng) * math.cos(phi2);
    final double x =
        math.cos(phi1) * math.sin(phi2) -
        math.sin(phi1) * math.cos(phi2) * math.cos(dLng);
    return (_deg(math.atan2(y, x)) + 360) % 360;
  }

  /// One of 8 compass points for a bearing: n, ne, e, se, s, sw, w, nw.
  static String compassPoint(double bearing) {
    const List<String> points = ['n', 'ne', 'e', 'se', 's', 'sw', 'w', 'nw'];
    return points[((bearing % 360) / 45).round() % 8];
  }

  /// Rounds a distance for display: under 1 km to 10 m, then 0.1 km.
  /// Returns (value, isKm).
  static (num, bool) rounded(double metres) {
    final int tens = (metres / 10).round() * 10;
    if (tens < 1000) return (tens, false);
    return ((metres / 100).round() / 10, true);
  }
}
