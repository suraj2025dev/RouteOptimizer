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
    });
    return id;
  }

  static Map<String, Object?> presetsOf(StopTypeRow t) => {
        'stopTypeId': t.id,
        if (t.defaultOrderPin != 'none') 'orderPin': t.defaultOrderPin,
        if (t.defaultDwellSeconds != null) 'dwellSeconds': t.defaultDwellSeconds,
        if (t.defaultWindowStart != null && t.defaultWindowEnd != null) 'timeWindows': ['${t.defaultWindowStart}-${t.defaultWindowEnd}'],
      };

  /// Writes the new order of a route's stops (only the ones that moved are uploaded).
  Future<void> reorder(List<StopRow> ordered) async {
    for (var i = 0; i < ordered.length; i++) {
      if (ordered[i].sequence != i) await store.upsert(Entities.stop, ordered[i].id, {'sequence': i});
    }
  }
}
