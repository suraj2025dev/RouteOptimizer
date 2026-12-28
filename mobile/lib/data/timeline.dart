import 'dart:convert';
import 'dart:math' as math;

import 'db/database.dart';
import 'queries.dart';

/// ETA status of a stop, shown as a chip.
enum EtaStatus { noWindow, onTime, early, atRisk, late }

class TimelineEntry {
  TimelineEntry({
    required this.stop,
    required this.arrival,
    required this.departure,
    required this.legSeconds,
    required this.legMeters,
    required this.estimated,
    required this.waitSeconds,
    required this.status,
  });

  final StopRow stop;

  /// Seconds since local midnight of the route's day.
  final int arrival;
  final int departure;
  final int legSeconds;
  final int legMeters;

  /// The leg is a straight-line estimate (the order changed since the last optimisation, or road times were missing).
  final bool estimated;
  final int waitSeconds;
  final EtaStatus status;
}

class TimelineBreak {
  TimelineBreak(this.id, this.start, this.durationSeconds, this.afterStopId);
  final String id;
  final int start;
  final int durationSeconds;
  final String? afterStopId;
}

class Timeline {
  Timeline(this.entries, this.breaks, this.finish, this.totalMeters, this.driveSeconds, this.anyEstimated, this.unplanned);
  final List<TimelineEntry> entries;
  final List<TimelineBreak> breaks;
  final int finish;
  final int totalMeters;
  final int driveSeconds;
  final bool anyEstimated;

  /// Stops without a location, which have no ETA.
  final int unplanned;

  int get lateCount => entries.where((e) => e.status == EtaStatus.late).length;
}

/// Works out arrival times on the phone, offline, from the saved road legs. A leg whose "from" stop
/// changed (a stop was added, deleted or finished) is estimated from the straight-line distance (and marked ~). Runs the same rules as the server:
/// wait for a window to open, late after it closes, breaks after the stop the optimiser chose (or as soon as their window
/// opens).
class TimelineCalculator {
  static const atRiskSeconds = 10 * 60;

  static Timeline compute({
    required RouteRow route,
    required List<StopRow> stops,
    required int startSeconds,
    double? startLat,
    double? startLng,
    String countryCode = 'NP',
  }) {
    final breaks = (jsonDecode(route.breaks) as List).cast<Map<String, dynamic>>();
    final pendingBreaks = [
      for (final b in breaks)
        (
          id: b['id'] as String,
          duration: (b['durationMinutes'] as int) * 60,
          windowStart: _hm(b['windowStart'] as String),
          windowEnd: _hm(b['windowEnd'] as String),
          afterStopId: b['afterStopId'] as String?,
        )
    ];
    final taken = <TimelineBreak>[];
    final entries = <TimelineEntry>[];
    var t = startSeconds;
    var totalM = 0, drive = 0;
    var anyEst = false;
    String prevId = 'start';
    double? prevLat = startLat, prevLng = startLng;

    void takeDueBreaks(String? afterId) {
      for (final b in [...pendingBreaks]) {
        final due = (b.afterStopId != null && b.afterStopId == afterId) || (b.afterStopId == null && t >= b.windowStart) || t >= b.windowEnd;
        if (!due) continue;
        final start = math.max(t, b.windowStart > t && b.afterStopId != null ? b.windowStart : t);
        taken.add(TimelineBreak(b.id, start, b.duration, afterId));
        t = start + b.duration;
        pendingBreaks.remove(b);
      }
    }

    final located = stops.where((s) => s.hasLocation).toList();
    for (final s in located) {
      int leg, legM;
      bool est;
      if (s.legSeconds != null && s.legFrom == prevId) {
        leg = s.legSeconds!;
        legM = s.legMeters ?? 0;
        est = route.planEstimated;
      } else if (prevLat == null || prevLng == null) {
        leg = 0;
        legM = 0;
        est = true;
      } else {
        legM = (_haversine(prevLat, prevLng, s.lat!, s.lng!) * 1.35).round();
        leg = (legM / ((countryCode == 'AU' ? 40 : 22) * 1000 / 3600)).round();
        est = true;
      }
      anyEst |= est;
      t += leg;
      totalM += legM;
      drive += leg;
      final windows = s.windows.map((w) => (start: _hm(w.substring(0, 5)), end: w.substring(6) == '24:00' ? 86400 : _hm(w.substring(6)))).toList();
      var wait = 0;
      EtaStatus status = EtaStatus.noWindow;
      if (windows.isNotEmpty) {
        final open = windows.where((w) => w.end >= t).toList();
        if (open.isEmpty) {
          status = EtaStatus.late;
        } else {
          final w = open.first;
          if (t < w.start) {
            wait = w.start - t;
            t = w.start;
            status = EtaStatus.early;
          } else {
            status = w.end - t <= atRiskSeconds ? EtaStatus.atRisk : EtaStatus.onTime;
          }
        }
      }
      final dwell = s.dwellSeconds ?? route.defaultDwellSeconds;
      entries.add(TimelineEntry(
        stop: s,
        arrival: t,
        departure: t + dwell,
        legSeconds: leg,
        legMeters: legM,
        estimated: est,
        waitSeconds: wait,
        status: status,
      ));
      t += dwell;
      prevId = s.id;
      prevLat = s.lat;
      prevLng = s.lng;
      takeDueBreaks(s.id);
    }
    // Breaks still pending at the end of the day are taken after the last stop.
    for (final b in pendingBreaks) {
      taken.add(TimelineBreak(b.id, math.max(t, b.windowStart), b.duration, located.isEmpty ? null : located.last.id));
    }
    return Timeline(entries, taken, t, totalM, drive, anyEst, stops.length - located.length);
  }

  static int _hm(String s) => int.parse(s.substring(0, 2)) * 3600 + int.parse(s.substring(3, 5)) * 60;

  static double _haversine(double lat1, double lng1, double lat2, double lng2) {
    const r = 6371000.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(lat2 - lat1), dLng = rad(lng2 - lng1);
    final a = math.pow(math.sin(dLat / 2), 2) + math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.pow(math.sin(dLng / 2), 2);
    return 2 * r * math.asin(math.min(1, math.sqrt(a)));
  }

  static String clock(int seconds) {
    final s = seconds % 86400;
    final h = s ~/ 3600, m = (s % 3600) ~/ 60;
    final day = seconds >= 86400 ? ' +${seconds ~/ 86400}d' : '';
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}$day';
  }

  static String duration(int seconds) {
    final h = seconds ~/ 3600, m = (seconds % 3600 + 59) ~/ 60;
    return h > 0 ? '${h}h ${m.toString().padLeft(2, '0')}m' : '${m}m';
  }
}
