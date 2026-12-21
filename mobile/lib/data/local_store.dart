import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/ids.dart';
import 'db/database.dart';

/// Entity names on the wire.
abstract class Entities {
  static const stopType = 'stop_type';
  static const route = 'route';
  static const stop = 'stop';
  static const importTemplate = 'import_template';
  static const voiceClip = 'voice_clip';
}

/// The fields of each synced entity (wire names). Writes with any other field are a programming error.
const syncedFields = <String, List<String>>{
  Entities.stopType: ['name', 'kind', 'builtIn', 'color', 'defaultOrderPin', 'defaultDwellSeconds', 'defaultWindowStart', 'defaultWindowEnd', 'sortOrder'],
  Entities.route: [
    'name', 'routeDate', 'status', 'notes', 'startMode', 'startLat', 'startLng', 'startAddress', 'endMode', 'endLat', 'endLng', 'endAddress', 'startTime',
    'breaks', 'zones', 'orderMode', 'optimizedAt', 'defaultDwellSeconds', 'planMeters', 'planDriveSeconds', 'planEstimated', 'sourceRouteId',
  ],
  Entities.stop: [
    'routeId', 'stopTypeId', 'sequence', 'address', 'lat', 'lng', 'locationStatus', 'recipientName', 'phone', 'notes', 'accessCode',
    'referenceNumber', 'orderPin', 'dwellSeconds', 'timeWindows', 'packageLongitudinal', 'packageSide', 'packageLevel', 'packageSize',
    'packageCount', 'status', 'legSeconds', 'legMeters', 'legFrom', 'zoneId', 'voiceClipId',
    'completedAt', 'completedLat', 'completedLng', 'failureReason', 'podNotes', 'podSignedBy', 'podPhotos', 'podSignature',
  ],
  Entities.importTemplate: ['name', 'signature', 'mapping', 'headerRow'],
  Entities.voiceClip: ['routeId', 'durationMs', 'status', 'transcript', 'stopsCreated'],
};

/// Fields the phone may not send (the server owns them).
const _serverOnly = {'kind', 'builtIn'};

String _column(String field) => field.replaceAllMapped(RegExp('[A-Z]'), (m) => '_${m[0]!.toLowerCase()}');

/// Every change the driver makes goes through here: it is written to the local database at once (so the app works
/// with no signal) and queued in the outbox for the sync engine to upload.
class LocalStore {
  LocalStore(this.db);
  final AppDatabase db;

  TableInfo _table(String entity) => switch (entity) {
        Entities.stopType => db.stopTypes,
        Entities.route => db.routes,
        Entities.stop => db.stops,
        Entities.importTemplate => db.importTemplates,
        Entities.voiceClip => db.voiceClips,
        _ => throw ArgumentError('Unknown entity $entity'),
      };

  /// Creates or patches a row and queues the change. [fields] use wire names and wire values
  /// (address as a map, timeWindows as a list).
  Future<void> upsert(String entity, String id, Map<String, Object?> fields) async {
    final allowed = syncedFields[entity]!;
    for (final k in fields.keys) {
      if (!allowed.contains(k) || _serverOnly.contains(k)) throw ArgumentError('Field $k cannot be written on $entity');
    }
    await db.transaction(() async {
      await applyFields(entity, id, fields, DateTime.now().toUtc());
      await db.into(db.outbox).insert(OutboxCompanion.insert(
            mutationId: newId(),
            entity: entity,
            op: 'upsert',
            entityId: id,
            fields: Value(jsonEncode(fields)),
            createdAt: DateTime.now().toUtc(),
          ));
    });
  }

  /// Deletes a row locally and queues the delete. Deleting a route deletes its stops too (the server does the same).
  Future<void> remove(String entity, String id) async {
    await db.transaction(() async {
      await deleteLocal(entity, id);
      await db.into(db.outbox).insert(OutboxCompanion.insert(
            mutationId: newId(),
            entity: entity,
            op: 'delete',
            entityId: id,
            createdAt: DateTime.now().toUtc(),
          ));
    });
  }

  Future<void> deleteLocal(String entity, String id) async {
    if (entity == Entities.route) {
      await db.customUpdate('DELETE FROM stops WHERE route_id = ?', variables: [Variable(id)], updates: {db.stops});
      await db.customUpdate('DELETE FROM voice_clips WHERE route_id = ?', variables: [Variable(id)], updates: {db.voiceClips});
    }
    if (entity == Entities.stopType) {
      await db.customUpdate('UPDATE stops SET stop_type_id = NULL WHERE stop_type_id = ?', variables: [Variable(id)], updates: {db.stops});
    }
    final t = _table(entity);
    await db.customUpdate('DELETE FROM ${t.actualTableName} WHERE id = ?', variables: [Variable(id)], updates: {t});
  }

  /// Writes wire-format [fields] into the local row, inserting it when missing.
  Future<void> applyFields(String entity, String id, Map<String, Object?> fields, DateTime now, {int? version}) async {
    final t = _table(entity);
    final cols = <String>[];
    final vars = <Variable>[];
    for (final e in fields.entries) {
      if (!syncedFields[entity]!.contains(e.key)) continue;
      cols.add(_column(e.key));
      vars.add(_toSql(e.key, e.value));
    }
    final exists = (await db.customSelect('SELECT 1 FROM ${t.actualTableName} WHERE id = ?', variables: [Variable(id)]).get()).isNotEmpty;
    if (exists) {
      final sets = [...cols.map((c) => '$c = ?'), 'updated_at = ?', if (version != null) 'version = ?'];
      await db.customUpdate(
        'UPDATE ${t.actualTableName} SET ${sets.join(', ')} WHERE id = ?',
        variables: [...vars, Variable(now), if (version != null) Variable(version), Variable(id)],
        updates: {t},
      );
    } else {
      final all = ['id', 'version', 'created_at', 'updated_at', ...cols];
      await db.customInsert(
        'INSERT INTO ${t.actualTableName} (${all.join(', ')}) VALUES (${List.filled(all.length, '?').join(', ')})',
        variables: [Variable(id), Variable(version ?? 0), Variable(now), Variable(now), ...vars],
        updates: {t},
      );
    }
  }

  static Variable _toSql(String field, Object? v) {
    if (v == null) return const Variable(null);
    if (v is Map || v is List) return Variable(jsonEncode(v));
    if (v is bool) return Variable(v);
    if (v is int) return Variable(v);
    if (v is double) return Variable(v);
    if (v is num) return Variable(v.toDouble());
    return Variable(v.toString());
  }
}
