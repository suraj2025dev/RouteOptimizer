import 'dart:math' as math;

/// Sunrise and sunset for a place and day (NOAA algorithm, accurate to about a minute outside the polar circles).
/// Returns UTC times, or null for a day with no sunrise or no sunset.
class SolarTimes {
  const SolarTimes(this.sunrise, this.sunset);
  final DateTime? sunrise;
  final DateTime? sunset;

  static SolarTimes forDay(DateTime dayUtc, double lat, double lng) {
    final d = DateTime.utc(dayUtc.year, dayUtc.month, dayUtc.day);
    final rise = _event(d, lat, lng, true);
    final set = _event(d, lat, lng, false);
    return SolarTimes(rise, set);
  }

  /// Is it daytime at [nowUtc] at this place? Polar day counts as day, polar night as night.
  static bool isDay(DateTime nowUtc, double lat, double lng) {
    final now = nowUtc.toUtc();
    // The local solar day can straddle UTC midnight, so check yesterday, today and tomorrow.
    for (final offset in [-1, 0, 1]) {
      final t = forDay(now.add(Duration(days: offset)), lat, lng);
      if (t.sunrise != null && t.sunset != null) {
        var set = t.sunset!;
        if (set.isBefore(t.sunrise!)) set = set.add(const Duration(days: 1));
        if (!now.isBefore(t.sunrise!) && now.isBefore(set)) return true;
      }
    }
    final today = forDay(now, lat, lng);
    if (today.sunrise == null && today.sunset == null) {
      // Polar: day if the sun is above the horizon at noon.
      return _noonElevation(now, lat, lng) > 0;
    }
    return false;
  }

  static double _rad(double d) => d * math.pi / 180;
  static double _deg(double r) => r * 180 / math.pi;

  static DateTime? _event(DateTime dayUtc, double lat, double lng, bool rising) {
    final jd = _julianDay(dayUtc);
    // Iterate twice: first guess at noon, then refine with the event's own time.
    var minutes = 720.0;
    for (var i = 0; i < 2; i++) {
      final t = _julianCentury(jd + minutes / 1440.0);
      final eqTime = _equationOfTime(t);
      final decl = _sunDeclination(t);
      final cosHa = (math.cos(_rad(90.833)) / (math.cos(_rad(lat)) * math.cos(decl))) - math.tan(_rad(lat)) * math.tan(decl);
      if (cosHa > 1 || cosHa < -1) return null;
      final ha = _deg(math.acos(cosHa)) * (rising ? 1 : -1);
      minutes = 720 - 4 * (lng + ha) - eqTime;
    }
    return dayUtc.add(Duration(seconds: (minutes * 60).round()));
  }

  static double _noonElevation(DateTime dayUtc, double lat, double lng) {
    final jd = _julianDay(DateTime.utc(dayUtc.year, dayUtc.month, dayUtc.day));
    final t = _julianCentury(jd + (720 - 4 * lng) / 1440.0);
    final decl = _sunDeclination(t);
    return 90 - (lat - _deg(decl)).abs();
  }

  static double _julianDay(DateTime d) => d.millisecondsSinceEpoch / 86400000.0 + 2440587.5;
  static double _julianCentury(double jd) => (jd - 2451545.0) / 36525.0;

  static double _geomMeanLongSun(double t) => (280.46646 + t * (36000.76983 + t * 0.0003032)) % 360;
  static double _geomMeanAnomalySun(double t) => 357.52911 + t * (35999.05029 - 0.0001537 * t);
  static double _eccentricity(double t) => 0.016708634 - t * (0.000042037 + 0.0000001267 * t);

  static double _sunEqOfCenter(double t) {
    final m = _rad(_geomMeanAnomalySun(t));
    return math.sin(m) * (1.914602 - t * (0.004817 + 0.000014 * t)) + math.sin(2 * m) * (0.019993 - 0.000101 * t) + math.sin(3 * m) * 0.000289;
  }

  static double _sunApparentLong(double t) {
    final trueLong = _geomMeanLongSun(t) + _sunEqOfCenter(t);
    final omega = 125.04 - 1934.136 * t;
    return trueLong - 0.00569 - 0.00478 * math.sin(_rad(omega));
  }

  static double _obliquity(double t) {
    final seconds = 21.448 - t * (46.815 + t * (0.00059 - t * 0.001813));
    final e0 = 23 + (26 + seconds / 60) / 60;
    final omega = 125.04 - 1934.136 * t;
    return e0 + 0.00256 * math.cos(_rad(omega));
  }

  static double _sunDeclination(double t) => math.asin(math.sin(_rad(_obliquity(t))) * math.sin(_rad(_sunApparentLong(t))));

  static double _equationOfTime(double t) {
    final eps = _rad(_obliquity(t));
    final l0 = _rad(_geomMeanLongSun(t));
    final e = _eccentricity(t);
    final m = _rad(_geomMeanAnomalySun(t));
    var y = math.tan(eps / 2);
    y *= y;
    final eq = y * math.sin(2 * l0) - 2 * e * math.sin(m) + 4 * e * y * math.sin(m) * math.cos(2 * l0) - 0.5 * y * y * math.sin(4 * l0) - 1.25 * e * e * math.sin(2 * m);
    return _deg(eq) * 4;
  }
}
