import 'dart:convert';

import '../core/address/address.dart';
import '../core/ids.dart';
import 'db/database.dart';
import 'local_store.dart';
import 'queries.dart';

/// Write-side helpers for routes and stops, shared by the screens.
class StopActions {
  StopActions(this.store, this.queries);
  final LocalStore store;
  final Queries queries;

  Future<String> createRoute(String name, DateTime date) async {
    final id = newId();
    final d = '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    await store.upsert(Entities.route, id, {'name': name, 'routeDate': d});
    return id;
  }

  /// Adds a stop at the end of the route. The stop type's presets fill in order pin, dwell time and window.
  Future<String> addStop({
    required String routeId,
    required Address address,
    double? lat,
    double? lng,
    String locationStatus = 'missing',
    StopTypeRow? type,
    Map<String, Object?> extra = const {},
  }) async {
    final id = newId();
    await store.upsert(Entities.stop, id, {
      'routeId': routeId,
      'sequence': await queries.nextSequence(routeId),
      'address': address.toJson(),
      'lat': lat,
      'lng': lng,
      'locationStatus': lat == null ? 'missing' : locationStatus,
      if (type != null) ...presetsOf(type),
      ...extra,
    });
    return id;
  }

  static Map<String, Object?> presetsOf(StopTypeRow t) => {
        'stopTypeId': t.id,
        if (t.defaultOrderPin != 'none') 'orderPin': t.defaultOrderPin,
        if (t.defaultDwellSeconds != null) 'dwellSeconds': t.defaultDwellSeconds,
        if (t.defaultWindowStart != null && t.defaultWindowEnd != null) 'timeWindows': ['${t.defaultWindowStart}-${t.defaultWindowEnd}'],
      };

  /// Copies a route to a new day. With [unfinishedOnly], only stops not delivered (pending or failed) come along:
  /// the carry-over of yesterday's leftovers. Stop details, package places and notes are kept; status and ETAs reset.
  Future<String> copyRoute(RouteRow route, List<StopRow> stops, {required String name, required DateTime date, bool unfinishedOnly = false}) async {
    final id = await createRoute(name, date);
    final breaks = (jsonDecode(route.breaks) as List)
        .cast<Map<String, dynamic>>()
        .map((b) => Map.of(b)..remove('plannedStart')..remove('afterStopId'))
        .toList();
    await store.upsert(Entities.route, id, {
      'startMode': route.startMode,
      'startLat': route.startLat,
      'startLng': route.startLng,
      'startAddress': route.startAddress,
      'endMode': route.endMode,
      'endLat': route.endLat,
      'endLng': route.endLng,
      'endAddress': route.endAddress,
      'startTime': route.startTime,
      'defaultDwellSeconds': route.defaultDwellSeconds,
      'breaks': breaks,
      'zones': jsonDecode(route.zones),
      'sourceRouteId': route.id,
    });
    var seq = 0;
    for (final s in stops) {
      if (unfinishedOnly && s.status == 'delivered') continue;
      await store.upsert(Entities.stop, newId(), {
        'routeId': id,
        'stopTypeId': s.stopTypeId,
        'sequence': seq++,
        'address': jsonDecode(s.address),
        'lat': s.lat,
        'lng': s.lng,
        'locationStatus': s.locationStatus,
        'recipientName': s.recipientName,
        'phone': s.phone,
        'notes': s.notes,
        'accessCode': s.accessCode,
        'referenceNumber': s.referenceNumber,
        'orderPin': s.orderPin,
        'dwellSeconds': s.dwellSeconds,
        'timeWindows': jsonDecode(s.timeWindows),
        'packageLongitudinal': s.packageLongitudinal,
        'packageSide': s.packageSide,
        'packageLevel': s.packageLevel,
        'packageSize': s.packageSize,
        'packageCount': s.packageCount,
      });
    }
    return id;
  }

  /// Writes the new order of a route's stops (only the ones that moved are uploaded).
  Future<void> reorder(List<StopRow> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      if (ordered[i].sequence != i) await store.upsert(Entities.stop, ordered[i].id, {'sequence': i});
    }
  }
}
