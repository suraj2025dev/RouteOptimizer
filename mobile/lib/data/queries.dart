import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/address/address.dart';
import 'db/database.dart';

extension StopRowX on StopRow {
  Address get addr => Address.decode(address);
  List<String> get windows => (jsonDecode(timeWindows) as List).cast<String>();
  bool get hasLocation => lat != null && lng != null;
  bool get needsConfirm => locationStatus == 'approximate';

  /// "Rear · Left · Shelf · Large ×2" for the Package Finder chip; empty when nothing is recorded.
  String get packageLabel {
    String cap(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
    final parts = [packageLongitudinal, packageSide, packageLevel, packageSize].where((s) => s.isNotEmpty).map(cap).toList();
    if (packageCount > 1) parts.add('×$packageCount');
    return parts.join(' · ');
  }
}

class RouteSummary {
  RouteSummary(this.route, this.stopCount, this.doneCount);
  final RouteRow route;
  final int stopCount;
  final int doneCount;
}

/// Read side of the local database. Everything is a stream, so screens update by themselves after a local change
/// or a sync.
class Queries {
  Queries(this.db);
  final AppDatabase db;

  Stream<List<RouteSummary>> watchRoutes() {
    final q = db.customSelect(
      'SELECT r.*, '
      '(SELECT COUNT(*) FROM stops s WHERE s.route_id = r.id) AS stop_count, '
      "(SELECT COUNT(*) FROM stops s WHERE s.route_id = r.id AND s.status <> 'pending') AS done_count "
      'FROM routes r ORDER BY r.route_date DESC, r.created_at DESC',
      readsFrom: {db.routes, db.stops},
    );
    return q.watch().map((rows) => rows
        .map((r) => RouteSummary(db.routes.map(r.data), r.read<int>('stop_count'), r.read<int>('done_count')))
        .toList());
  }

  Stream<RouteRow?> watchRoute(String id) => (db.select(db.routes)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Stream<List<StopRow>> watchStops(String routeId) => (db.select(db.stops)
        ..where((t) => t.routeId.equals(routeId))
        ..orderBy([(t) => OrderingTerm.asc(t.sequence), (t) => OrderingTerm.asc(t.createdAt)]))
      .watch();

  Stream<StopRow?> watchStop(String id) => (db.select(db.stops)..where((t) => t.id.equals(id))).watchSingleOrNull();

  Future<StopRow?> getStop(String id) => (db.select(db.stops)..where((t) => t.id.equals(id))).getSingleOrNull();

  Future<int> nextSequence(String routeId) async {
    final r = await db.customSelect('SELECT COALESCE(MAX(sequence), -1) + 1 AS n FROM stops WHERE route_id = ?',
        variables: [Variable(routeId)]).getSingle();
    return r.read<int>('n');
  }

  Stream<List<StopTypeRow>> watchStopTypes() =>
      (db.select(db.stopTypes)..orderBy([(t) => OrderingTerm.asc(t.sortOrder), (t) => OrderingTerm.asc(t.name)])).watch();

  /// Package Finder: stops in a route whose reference number, name or phone contains [text].
  Stream<List<StopRow>> searchStops(String routeId, String text) {
    final like = '%${text.trim().toLowerCase()}%';
    return (db.select(db.stops)
          ..where((t) =>
              t.routeId.equals(routeId) &
              (t.referenceNumber.lower().like(like) | t.recipientName.lower().like(like) | t.phone.like(like) | t.address.lower().like(like)))
          ..orderBy([(t) => OrderingTerm.asc(t.sequence)]))
        .watch();
  }

  Stream<int> watchPendingCount() =>
      db.customSelect('SELECT COUNT(*) AS n FROM outbox', readsFrom: {db.outbox}).watchSingle().map((r) => r.read<int>('n'));

  Stream<List<RejectionRow>> watchRejections() =>
      (db.select(db.rejections)..orderBy([(t) => OrderingTerm.desc(t.rejectedAt)])).watch();
}
