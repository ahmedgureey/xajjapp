import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';

import 'places_models.dart';

/// Where the device location stands.
enum LocationStatus {
  /// Not checked yet.
  unknown,

  /// Location services (GPS) are switched off on the device.
  serviceOff,

  /// The user has not allowed location (can be asked again).
  denied,

  /// Denied permanently: only the phone settings can change it.
  deniedForever,

  /// Allowed; waiting for or holding a fix.
  allowed,

  /// This platform cannot give a location.
  unsupported,
}

/// One position reading from the device. [accuracyM] is the reported
/// horizontal accuracy radius in metres.
@immutable
class LocationFix {
  const LocationFix(this.point, this.accuracyM, this.time);

  final GeoPoint point;
  final double accuracyM;
  final DateTime time;
}

/// Device location, read on the device only (GPS works without internet).
/// Nothing is sent anywhere. Abstract so tests can use a fake.
abstract class LocationService {
  /// Current status without asking the user.
  Future<LocationStatus> check();

  /// Asks for permission when it can still be asked.
  Future<LocationStatus> request();

  /// Position updates while listened to.
  Stream<LocationFix> watch();

  Future<bool> openAppSettings();
  Future<bool> openLocationSettings();
}

/// [LocationService] backed by the geolocator plugin.
class DeviceLocationService implements LocationService {
  const DeviceLocationService();

  static LocationStatus _map(LocationPermission p) => switch (p) {
    LocationPermission.denied => LocationStatus.denied,
    LocationPermission.deniedForever => LocationStatus.deniedForever,
    LocationPermission.unableToDetermine => LocationStatus.unknown,
    LocationPermission.whileInUse ||
    LocationPermission.always => LocationStatus.allowed,
  };

  @override
  Future<LocationStatus> check() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationStatus.serviceOff;
      }
      return _map(await Geolocator.checkPermission());
    } on Object {
      return LocationStatus.unsupported;
    }
  }

  @override
  Future<LocationStatus> request() async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        return LocationStatus.serviceOff;
      }
      LocationPermission p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) {
        p = await Geolocator.requestPermission();
      }
      return _map(p);
    } on Object {
      return LocationStatus.unsupported;
    }
  }

  @override
  Stream<LocationFix> watch() =>
      Geolocator.getPositionStream(
        // 10 m filter: enough for walking, kind to the battery.
        locationSettings: const LocationSettings(distanceFilter: 10),
      ).map(
        (Position p) => LocationFix(
          GeoPoint(p.latitude, p.longitude),
          p.accuracy,
          p.timestamp,
        ),
      );

  @override
  Future<bool> openAppSettings() => Geolocator.openAppSettings();

  @override
  Future<bool> openLocationSettings() => Geolocator.openLocationSettings();
}

/// Shares one location stream between screens. It listens only while at
/// least one screen holds it ([acquire] / [release]), so GPS is off when
/// no place screen is open.
class LocationController extends ChangeNotifier {
  LocationController(this._service);

  final LocationService _service;
  LocationStatus _status = LocationStatus.unknown;
  LocationFix? _fix;
  StreamSubscription<LocationFix>? _sub;
  int _holders = 0;
  bool _disposed = false;

  LocationStatus get status => _status;

  /// Last fix, or null. Kept in memory only, never stored.
  LocationFix? get fix => _fix;

  /// A fix older than this is shown as stale.
  static const Duration staleAfter = Duration(minutes: 2);

  bool get hasFreshFix =>
      _fix != null && DateTime.now().difference(_fix!.time) < staleAfter;

  void _set(LocationStatus s) {
    if (_disposed) return;
    _status = s;
    notifyListeners();
  }

  /// A screen that shows distances starts listening (no permission
  /// prompt: [askPermission] does that on a user tap).
  Future<void> acquire() async {
    _holders++;
    if (_holders == 1) await refresh();
  }

  void release() {
    if (_holders > 0) _holders--;
    if (_holders == 0) {
      _sub?.cancel();
      _sub = null;
    }
  }

  Future<void> refresh() async {
    _set(await _service.check());
    _listen();
  }

  /// Asks for permission (on a user tap).
  Future<void> askPermission() async {
    _set(await _service.request());
    _listen();
  }

  Future<void> openAppSettings() => _service.openAppSettings();
  Future<void> openLocationSettings() => _service.openLocationSettings();

  void _listen() {
    if (_status != LocationStatus.allowed || _sub != null || _holders == 0) {
      return;
    }
    _sub = _service.watch().listen(
      (LocationFix f) {
        if (_disposed) return;
        _fix = f;
        notifyListeners();
      },
      onError: (Object _) async {
        unawaited(_sub?.cancel());
        _sub = null;
        _set(await _service.check());
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _sub?.cancel();
    super.dispose();
  }
}
