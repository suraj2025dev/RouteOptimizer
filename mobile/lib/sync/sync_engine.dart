import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:meta/meta.dart';

import '../core/api/api_client.dart';
import '../data/db/database.dart';
import '../core/ids.dart';
import '../data/local_store.dart';

enum SyncPhase { idle, syncing, offline, error }

class SyncStatus {
  const SyncStatus(this.phase, {this.message, this.lastSynced});
  final SyncPhase phase;
  final String? message;
  final DateTime? lastSynced;
}

/// Uploads the outbox, then downloads everything changed on the server since the last cursor.
///
/// Conflict rules (the server enforces the same): changes are field patches, so edits to different fields from two
/// phones both survive; for one field the last upload wins; a delete wins over any later edit. While this phone still
/// has unsent changes to a row, a downloaded copy of that row is applied first and the unsent changes are laid back
/// on top, so the driver never sees their own edit jump back.
class SyncEngine {
  SyncEngine(this.db, this.api) : store = LocalStore(db);

  final AppDatabase db;
  final ApiClient api;
  final LocalStore store;

  static const pushBatch = 200;
  static const pullPage = 500;
  static const _cursorKey = 'sync_cursor';

  final _status = StreamController<SyncStatus>.broadcast();
  SyncStatus _current = const SyncStatus(SyncPhase.idle);
  Future<void>? _running;
  bool _again = false;
  Timer? _debounce;

  Stream<SyncStatus> get status => _status.stream;
  SyncStatus get current => _current;

  /// Asks for a sync soon; several calls within [delay] become one.
  void schedule([Duration delay = const Duration(seconds: 2)]) {
    _debounce?.cancel();
    _debounce = Timer(delay, () => unawaited(syncNow().catchError((_) {})));
  }

  /// Runs a sync now, or once more after the one already running.
  Future<void> syncNow({bool full = false}) {
    if (full) _fullRequested = true;
    if (_running != null) {
      _again = true;
      return _running!;
    }
    _running = _loop().whenComplete(() => _running = null);
    return _running!;
  }

  bool _fullRequested = false;

  Future<void> _loop() async {
    do {
      _again = false;
      _emit(SyncStatus(SyncPhase.syncing, lastSynced: _current.lastSynced));
      try {
        await _push();
        final full = _fullRequested;
        _fullRequested = false;
        await _pull(full: full);
        _emit(SyncStatus(SyncPhase.idle, lastSynced: DateTime.now()));
      } on OfflineException {
        _emit(SyncStatus(SyncPhase.offline, lastSynced: _current.lastSynced));
        return;
      } on ApiException catch (e) {
        _emit(SyncStatus(SyncPhase.error, message: e.message, lastSynced: _current.lastSynced));
        return;
      }
    } while (_again);
  }

  void _emit(SyncStatus s) {
    _current = s;
    _status.add(s);
  }

  Future<void> _push() async {
    while (true) {
      final batch = await (db.select(db.outbox)
            ..orderBy([(t) => OrderingTerm.asc(t.seq)])
            ..limit(pushBatch))
          .get();
      if (batch.isEmpty) return;
      final res = await api.post('/v1/sync/push', body: {
        'mutations': [
          for (final m in batch)
            {
              'id': m.mutationId,
              'entity': m.entity,
              'op': m.op,
              'entityId': m.entityId,
              if (m.op == 'upsert') 'fields': jsonDecode(m.fields),
            }
        ],
      }) as Map<String, dynamic>;
      final results = {for (final r in (res['results'] as List)) (r as Map<String, dynamic>)['id'] as String: r};
      await db.transaction(() async {
        for (final m in batch) {
          final r = results[m.mutationId];
          if (r == null) continue; // not answered: stays queued
          if (r['status'] == 'rejected') {
            await db.into(db.rejections).insertOnConflictUpdate(RejectionsCompanion.insert(
                  mutationId: m.mutationId,
                  entity: m.entity,
                  op: m.op,
                  entityId: m.entityId,
                  fields: m.fields,
                  error: (r['error'] ?? 'rejected') as String,
                  message: (r['message'] ?? 'The server refused this change.') as String,
                  rejectedAt: DateTime.now().toUtc(),
                ));
          }
          await (db.delete(db.outbox)..where((t) => t.seq.equals(m.seq))).go();
        }
      });
      if (batch.length < pushBatch) return;
    }
  }

  Future<void> _pull({required bool full}) async {
    var cursor = full ? 0 : int.tryParse(await db.getKv(_cursorKey) ?? '') ?? 0;
    final seen = <String, Set<String>>{
      Entities.stopType: {},
      Entities.route: {},
      Entities.stop: {},
      Entities.importTemplate: {},
      Entities.voiceClip: {},
    };
    while (true) {
      final page = await api.get('/v1/sync/pull', query: {'since': cursor, 'limit': pullPage}) as Map<String, dynamic>;
      final next = page['cursor'] as int;
      await db.transaction(() async {
        // Parents before children, so a stop never points at a route this phone has not stored yet.
        for (final row in (page['stopTypes'] as List)) {
          await _applyServerRow(Entities.stopType, row as Map<String, dynamic>, seen);
        }
        for (final row in (page['routes'] as List)) {
          await _applyServerRow(Entities.route, row as Map<String, dynamic>, seen);
        }
        for (final row in (page['stops'] as List)) {
          await _applyServerRow(Entities.stop, row as Map<String, dynamic>, seen);
        }
        for (final row in ((page['importTemplates'] ?? const []) as List)) {
          await _applyServerRow(Entities.importTemplate, row as Map<String, dynamic>, seen);
        }
        for (final row in ((page['voiceClips'] ?? const []) as List)) {
          await _applyServerRow(Entities.voiceClip, row as Map<String, dynamic>, seen);
        }
        await db.setKv(_cursorKey, '$next');
      });
      cursor = next;
      if (page['hasMore'] != true) break;
    }
    if (full) await _dropRowsTheServerDoesNotHave(seen);
  }

  Future<void> _applyServerRow(String entity, Map<String, dynamic> row, Map<String, Set<String>> seen) async {
    final id = row['id'] as String;
    final pending = await (db.select(db.outbox)
          ..where((t) => t.entityId.equals(id))
          ..orderBy([(t) => OrderingTerm.asc(t.seq)]))
        .get();
    if (row['deleted'] == true) {
      await store.deleteLocal(entity, id);
      await (db.delete(db.outbox)..where((t) => t.entityId.equals(id))).go();
      return;
    }
    seen[entity]!.add(id);
    final fields = Map<String, Object?>.from(row)..removeWhere((k, _) => !syncedFields[entity]!.contains(k));
    await store.applyFields(entity, id, fields, DateTime.parse(row['updatedAt'] as String).toUtc(), version: row['version'] as int);
    for (final p in pending) {
      if (p.op == 'delete') {
        await store.deleteLocal(entity, id);
      } else {
        final f = (jsonDecode(p.fields) as Map<String, dynamic>).cast<String, Object?>();
        await store.applyFields(entity, id, f, p.createdAt);
      }
    }
  }

  /// After a full download: rows the server no longer has (and that have no unsent change) are removed.
  Future<void> _dropRowsTheServerDoesNotHave(Map<String, Set<String>> seen) async {
    final pendingIds = (await db.select(db.outbox).get()).map((o) => o.entityId).toSet();
    await db.transaction(() async {
      for (final (entity, table) in [
        (Entities.stop, 'stops'),
        (Entities.voiceClip, 'voice_clips'),
        (Entities.route, 'routes'),
        (Entities.stopType, 'stop_types'),
        (Entities.importTemplate, 'import_templates'),
      ]) {
        final rows = await db.customSelect('SELECT id FROM $table').get();
        for (final r in rows) {
          final id = r.read<String>('id');
          if (!seen[entity]!.contains(id) && !pendingIds.contains(id)) await store.deleteLocal(entity, id);
        }
      }
    });
  }

  /// Puts a refused change back in the queue (for example after the route it needed was restored).
  Future<void> retryRejection(String mutationId) async {
    final r = await (db.select(db.rejections)..where((t) => t.mutationId.equals(mutationId))).getSingleOrNull();
    if (r == null) return;
    await db.transaction(() async {
      await db.into(db.outbox).insert(OutboxCompanion.insert(
            mutationId: newId(),
            entity: r.entity,
            op: r.op,
            entityId: r.entityId,
            fields: Value(r.fields),
            createdAt: DateTime.now().toUtc(),
          ));
      await (db.delete(db.rejections)..where((t) => t.mutationId.equals(mutationId))).go();
    });
    schedule(Duration.zero);
  }

  /// Throws a refused change away and downloads everything again, so the phone shows the server's version.
  Future<void> discardRejection(String mutationId) async {
    await (db.delete(db.rejections)..where((t) => t.mutationId.equals(mutationId))).go();
    await syncNow(full: true);
  }

  /// Downloads without uploading first, to test that unsent edits are laid back on top of downloaded rows.
  @visibleForTesting
  Future<void> pullOnly() => _pull(full: false);

  void dispose() {
    _debounce?.cancel();
    _status.close();
  }
}
