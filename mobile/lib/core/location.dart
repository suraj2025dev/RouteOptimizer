import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// Location that still works when the driver declines Google's "Location Accuracy" prompt.
///
/// Geolocator uses Google Play services' fused provider by default. If the driver says no to improving accuracy,
/// that provider reports an error even though GPS is allowed and on, so we fall back to the phone's own GPS
/// (Android's LocationManager), which does not need that setting.
class Locator {
  Locator._();

  /// Set once the fused provider has failed, so later requests go straight to GPS.
  static bool _gpsOnly = false;

  static LocationSettings _settings({Duration? timeLimit, LocationAccuracy accuracy = LocationAccuracy.high, int distanceFilter = 0, Duration? interval}) =>
      AndroidSettings(
        accuracy: accuracy,
        distanceFilter: distanceFilter,
        intervalDuration: interval,
        timeLimit: timeLimit,
        forceLocationManager: _gpsOnly,
      );

  /// A fresh fix. Throws TimeoutException when there is no fix in time.
  static Future<Position> current({Duration timeLimit = const Duration(seconds: 10)}) async {
    try {
      return await Geolocator.getCurrentPosition(locationSettings: _settings(timeLimit: timeLimit));
    } on Exception catch (e) {
      if (_gpsOnly || e is PermissionDeniedException || e is TimeoutException) rethrow;
      _gpsOnly = true;
      return Geolocator.getCurrentPosition(locationSettings: _settings(timeLimit: timeLimit));
    }
  }

  /// Continuous fixes for navigation. Switches to GPS-only and resubscribes if the fused provider fails.
  static Stream<Position> stream({required LocationAccuracy accuracy, required int distanceFilter, required Duration interval}) async* {
    while (true) {
      final wasGpsOnly = _gpsOnly;
      try {
        yield* Geolocator.getPositionStream(locationSettings: _settings(accuracy: accuracy, distanceFilter: distanceFilter, interval: interval));
        return;
      } on Exception {
        if (wasGpsOnly) rethrow;
        _gpsOnly = true;
      }
    }
  }

  static Future<Position?> lastKnown() => Geolocator.getLastKnownPosition(forceAndroidLocationManager: _gpsOnly).catchError((_) => null);
}
