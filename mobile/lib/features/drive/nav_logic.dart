import 'dart:math' as math;

/// One turn from the server's directions. Shape indexes point into [Directions.shape].
class Maneuver {
  const Maneuver({required this.type, required this.instruction, this.verbalPre, this.verbalPost, required this.lengthMeters, required this.beginIndex, required this.endIndex, this.streets = const []});
  final int type;
  final String instruction;
  final String? verbalPre;
  final String? verbalPost;
  final double lengthMeters;
  final int beginIndex;
  final int endIndex;
  final List<String> streets;

  /// Valhalla maneuver types 4, 5, 6: arrive at destination (straight, right, left).
  bool get isArrival => type >= 4 && type <= 6;

  factory Maneuver.fromJson(Map<String, dynamic> j) => Maneuver(
        type: j['type'] as int,
        instruction: j['instruction'] as String,
        verbalPre: j['verbalPre'] as String?,
        verbalPost: j['verbalPost'] as String?,
        lengthMeters: (j['lengthMeters'] as num).toDouble(),
        beginIndex: j['beginShapeIndex'] as int,
        endIndex: j['endShapeIndex'] as int,
        streets: ((j['streetNames'] as List?) ?? const []).cast<String>(),
      );
}

class Directions {
  Directions({required this.shape, required this.distanceMeters, required this.durationSeconds, required this.maneuvers}) {
    // Distance from the start to each shape point, for fast "how far along" sums.
    _cum = List.filled(shape.length, 0.0);
    for (var i = 1; i < shape.length; i++) {
      _cum[i] = _cum[i - 1] + NavMath.meters(shape[i - 1].$1, shape[i - 1].$2, shape[i].$1, shape[i].$2);
    }
  }
  final List<(double, double)> shape;
  final double distanceMeters;
  final double durationSeconds;
  final List<Maneuver> maneuvers;
  late final List<double> _cum;

  double get shapeLength => _cum.isEmpty ? 0 : _cum.last;
  double alongAt(int index, double fraction) =>
      index + 1 < _cum.length ? _cum[index] + (_cum[index + 1] - _cum[index]) * fraction : (_cum.isEmpty ? 0 : _cum.last);

  factory Directions.fromJson(Map<String, dynamic> j) => Directions(
        shape: [for (final p in j['shape'] as List) ((p[0] as num).toDouble(), (p[1] as num).toDouble())],
        distanceMeters: (j['distanceMeters'] as num).toDouble(),
        durationSeconds: (j['durationSeconds'] as num).toDouble(),
        maneuvers: [for (final m in j['maneuvers'] as List) Maneuver.fromJson(m as Map<String, dynamic>)],
      );
}

/// Where the driver is on the planned line.
class NavState {
  const NavState({
    required this.segment,
    required this.offRouteMeters,
    required this.next,
    required this.toNextMeters,
    required this.remainingMeters,
    required this.remainingSeconds,
    required this.arrived,
  });
  final int segment;
  final double offRouteMeters;
  /// The next maneuver to do (null once only arrival is left and reached).
  final Maneuver? next;
  final double toNextMeters;
  final double remainingMeters;
  final double remainingSeconds;
  final bool arrived;
}

class NavMath {
  static double meters(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    final dLat = (lat2 - lat1) * math.pi / 180, dLng = (lng2 - lng1) * math.pi / 180;
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(lat1 * math.pi / 180) * math.cos(lat2 * math.pi / 180) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.sqrt(a));
  }

  /// Closest point on segment a→b to p, as (distance in metres, fraction along the segment). Flat-earth (fine below 1 km).
  static (double, double) toSegment(double lat, double lng, (double, double) a, (double, double) b) {
    final k = math.cos(lat * math.pi / 180);
    final ax = a.$2 * k, ay = a.$1, bx = b.$2 * k, by = b.$1, px = lng * k, py = lat;
    final dx = bx - ax, dy = by - ay;
    final len2 = dx * dx + dy * dy;
    final t = len2 == 0 ? 0.0 : (((px - ax) * dx + (py - ay) * dy) / len2).clamp(0.0, 1.0);
    final cx = ax + t * dx, cy = ay + t * dy;
    return (math.sqrt((px - cx) * (px - cx) + (py - cy) * (py - cy)) * 111320, t);
  }

  /// Snaps the driver onto the line, searching from [fromSegment] forward (drivers rarely go back), then the whole
  /// line if that window is far off.
  static NavState locate(Directions d, double lat, double lng, {int fromSegment = 0, double arriveWithin = 35}) {
    if (d.shape.length < 2) {
      return NavState(segment: 0, offRouteMeters: 0, next: null, toNextMeters: 0, remainingMeters: 0, remainingSeconds: 0, arrived: true);
    }
    (int, double, double) search(int from, int to) {
      var best = (from, double.infinity, 0.0);
      for (var i = from; i < to && i < d.shape.length - 1; i++) {
        final (dist, t) = toSegment(lat, lng, d.shape[i], d.shape[i + 1]);
        if (dist < best.$2) best = (i, dist, t);
      }
      return best;
    }

    var best = search(fromSegment, fromSegment + 60);
    if (best.$2 > 40) {
      final all = search(0, d.shape.length);
      if (all.$2 < best.$2) best = all;
    }
    final (seg, off, frac) = best;
    final along = d.alongAt(seg, frac);
    final remaining = math.max(0.0, d.shapeLength - along);
    final end = d.shape.last;
    final arrived = remaining < arriveWithin || meters(lat, lng, end.$1, end.$2) < arriveWithin;

    Maneuver? next;
    for (final m in d.maneuvers) {
      if (m.beginIndex > seg || (m.isArrival && m.beginIndex >= seg)) {
        next = m;
        break;
      }
    }
    final toNext = next == null ? remaining : math.max(0.0, d.alongAt(next.beginIndex, 0) - along);
    final share = d.shapeLength == 0 ? 0.0 : remaining / d.shapeLength;
    return NavState(
      segment: seg,
      offRouteMeters: off,
      next: arrived ? null : next,
      toNextMeters: toNext,
      remainingMeters: remaining,
      remainingSeconds: d.durationSeconds * share,
      arrived: arrived,
    );
  }

  /// What to say before a turn, by distance. Returns the threshold crossed (to say each one once), or null.
  /// Far notice at 1 km on fast roads (over 60 km/h), 400 m otherwise; a final one at 60 m.
  static int? announceThreshold(double toNextMeters, double speedMps, Set<int> alreadySaid) {
    final far = speedMps > 16.7 ? 1000 : 400;
    for (final t in [60, far]) {
      if (toNextMeters <= t && toNextMeters > (t == 60 ? 0 : 120) && !alreadySaid.contains(t)) return t;
    }
    return null;
  }

  static String distanceText(double m) {
    if (m >= 1000) return '${(m / 1000).toStringAsFixed(m >= 10000 ? 0 : 1)} km';
    if (m >= 100) return '${(m / 50).round() * 50} m';
    return '${(m / 10).round() * 10} m';
  }
}
