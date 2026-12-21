import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../../core/config.dart';
import '../../data/db/database.dart';
import '../../data/local_store.dart';
import '../../data/queries.dart';
import '../../providers.dart';

class OptimizeOutcome {
  OptimizeOutcome(this.warnings, this.estimated, this.unplanned);
  final List<String> warnings;
  final bool estimated;
  final int unplanned;
}

/// Planning actions on a route: optimise, reverse, start time. Results are saved as ordinary edits, so they sync and
/// work offline afterwards.
class Planner {
  Planner(this.ref);
  final Ref ref;

  LocalStore get _store => ref.read(localStoreProvider);

  /// Seconds since midnight the route starts: its planned start time, now (if it is today's route), or 08:00.
  static int startSecondsOf(RouteRow r, {DateTime? now}) {
    if (r.startTime != null) return int.parse(r.startTime!.substring(0, 2)) * 3600 + int.parse(r.startTime!.substring(3, 5)) * 60;
    final n = now ?? DateTime.now();
    final today = '${n.year.toString().padLeft(4, '0')}-${n.month.toString().padLeft(2, '0')}-${n.day.toString().padLeft(2, '0')}';
    if (r.routeDate == today) return n.hour * 3600 + n.minute * 60;
    return 8 * 3600;
  }

  /// Where the route starts: the fixed start address, or the phone's position now.
  Future<({double lat, double lng})?> startPoint(RouteRow r) async {
    if (r.startMode == 'address' && r.startLat != null) return (lat: r.startLat!, lng: r.startLng!);
    try {
      final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: Duration(seconds: 10)));
      return (lat: p.latitude, lng: p.longitude);
    } catch (_) {
      final last = await Geolocator.getLastKnownPosition().catchError((_) => null);
      if (last != null) return (lat: last.latitude, lng: last.longitude);
      return ref.read(positionProvider).value;
    }
  }

  /// With [fromHere], plans the remaining stops from the phone's position now (mid-shift re-optimise), whatever the
  /// route's start setting.
  Future<OptimizeOutcome> optimize(RouteRow route, List<StopRow> stops, {bool fromHere = false}) async {
    final country = ref.read(sessionProvider)?.countryCode ?? 'NP';
    final pending = stops.where((s) => s.status == 'pending').toList();
    final located = pending.where((s) => s.hasLocation).toList();
    if (located.isEmpty) throw StateError('No stops with a location to plan.');
    final start = await startPoint(fromHere ? route.copyWith(startMode: 'gps') : route) ?? (lat: AppConfig.countryCentre[country]!.lat, lng: AppConfig.countryCentre[country]!.lng);
    final body = {
      'countryCode': country,
      'start': {'lat': start.lat, 'lng': start.lng},
      'endMode': route.endMode,
      if (route.endMode == 'address' && route.endLat != null) 'end': {'lat': route.endLat, 'lng': route.endLng},
      'startSeconds': startSecondsOf(route),
      'defaultDwellSeconds': route.defaultDwellSeconds,
      'stops': [
        for (final s in located)
          {'id': s.id, 'lat': s.lat, 'lng': s.lng, 'dwellSeconds': s.dwellSeconds, 'timeWindows': s.windows, 'orderPin': s.orderPin},
      ],
      'breaks': [
        for (final b in (jsonDecode(route.breaks) as List).cast<Map<String, dynamic>>())
          {'id': b['id'], 'durationMinutes': b['durationMinutes'], 'windowStart': b['windowStart'], 'windowEnd': b['windowEnd']},
      ],
      'zones': jsonDecode(route.zones),
    };
    final res = await ref.read(apiProvider).post('/v1/optimize', body: body) as Map<String, dynamic>;

    // Finished stops stay at the top in their order, then the plan, then stops without a location.
    final done = stops.where((s) => s.status != 'pending').toList();
    var seq = 0;
    final db = ref.read(databaseProvider);
    await db.transaction(() async {
      for (final s in done) {
        await _setIfChanged(s, {'sequence': seq++});
      }
      final byId = {for (final s in located) s.id: s};
      for (final p in (res['stops'] as List).cast<Map<String, dynamic>>()) {
        final s = byId[p['id']]!;
        await _setIfChanged(s, {
          'sequence': seq++,
          'legSeconds': p['legSeconds'],
          'legMeters': p['legMeters'],
          'legFrom': p['previousStopId'] ?? 'start',
          'zoneId': p['zoneId'],
        });
      }
      for (final s in pending.where((s) => !s.hasLocation)) {
        await _setIfChanged(s, {'sequence': seq++});
      }
      final planned = {for (final b in (res['breaks'] as List).cast<Map<String, dynamic>>()) b['id']: b};
      final breaks = [
        for (final b in (jsonDecode(route.breaks) as List).cast<Map<String, dynamic>>())
          {
            ...Map.of(b)..remove('plannedStart')..remove('afterStopId'),
            if (planned[b['id']] != null) 'plannedStart': planned[b['id']]!['startSeconds'],
            if (planned[b['id']]?['afterStopId'] != null) 'afterStopId': planned[b['id']]!['afterStopId'],
          }
      ];
      await _store.upsert(Entities.route, route.id, {
        'orderMode': 'optimized',
        'optimizedAt': DateTime.now().toUtc().toIso8601String(),
        'planMeters': res['totalMeters'],
        'planDriveSeconds': res['totalDriveSeconds'],
        'planEstimated': res['estimated'],
        'breaks': breaks,
      });
    });
    ref.read(syncEngineProvider).schedule();
    return OptimizeOutcome((res['warnings'] as List).cast<String>(), res['estimated'] as bool, pending.length - located.length);
  }

  Future<void> _setIfChanged(StopRow s, Map<String, Object?> f) async {
    final cur = {'sequence': s.sequence, 'legSeconds': s.legSeconds, 'legMeters': s.legMeters, 'legFrom': s.legFrom, 'zoneId': s.zoneId};
    final changed = {for (final e in f.entries) if (cur[e.key] != e.value) e.key: e.value};
    if (changed.isNotEmpty) await _store.upsert(Entities.stop, s.id, changed);
  }

  /// One-tap reversal: the pending stops run backwards. Saved legs no longer match, so ETAs become estimates (~)
  /// until the next optimisation.
  Future<void> reverse(RouteRow route, List<StopRow> stops) async {
    final done = stops.where((s) => s.status != 'pending').toList();
    final pending = stops.where((s) => s.status == 'pending').toList().reversed.toList();
    var seq = 0;
    await ref.read(databaseProvider).transaction(() async {
      for (final s in [...done, ...pending]) {
        await _setIfChanged(s, {'sequence': seq++});
      }
      await _store.upsert(Entities.route, route.id, {'orderMode': 'manual'});
    });
    ref.read(syncEngineProvider).schedule();
  }

  Future<void> markManual(RouteRow route) async {
    if (route.orderMode != 'manual') await _store.upsert(Entities.route, route.id, {'orderMode': 'manual'});
  }
}

final plannerProvider = Provider((ref) => Planner(ref));
