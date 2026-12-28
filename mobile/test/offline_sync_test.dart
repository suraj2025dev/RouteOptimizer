// End-to-end test of offline sync against a running API (two phones, one account).
// Run the API first (see backend README), then: API_BASE_URL=http://localhost:5080 flutter test test/offline_sync_test.dart
// Skipped when API_BASE_URL is not set.
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/core/api/api_client.dart';
import 'package:route_optimizer/core/auth/token_store.dart';
import 'package:route_optimizer/core/ids.dart';
import 'package:route_optimizer/data/db/database.dart';
import 'package:route_optimizer/data/local_store.dart';
import 'package:route_optimizer/data/queries.dart';
import 'package:route_optimizer/sync/sync_engine.dart';

class MemoryTokenStore extends TokenStore {
  MemoryTokenStore() : super();
  @override
  Future<void> saveSession(Map<String, dynamic> auth) async {
    accessToken = auth['accessToken'] as String;
    refreshToken = auth['refreshToken'] as String;
    profile = Profile.fromJson(auth['profile'] as Map<String, dynamic>);
  }

  @override
  Future<void> clear() async {
    lastDriverId = profile?.id ?? lastDriverId;
    accessToken = refreshToken = profile = null;
  }
}

/// A phone: its own database, tokens and sync engine. [online] false makes every request fail like no signal.
class Phone {
  Phone(String base)
      : db = AppDatabase(NativeDatabase.memory()),
        tokens = MemoryTokenStore(),
        _dio = Dio(BaseOptions(baseUrl: base, contentType: 'application/json')) {
    _dio.interceptors.add(InterceptorsWrapper(onRequest: (o, h) {
      if (!online) return h.reject(DioException.connectionError(requestOptions: o, reason: 'offline (test)'));
      h.next(o);
    }));
    api = ApiClient(tokens, dio: _dio);
    engine = SyncEngine(db, api);
    store = LocalStore(db);
    queries = Queries(db);
  }

  final AppDatabase db;
  final MemoryTokenStore tokens;
  final Dio _dio;
  late final ApiClient api;
  late final SyncEngine engine;
  late final LocalStore store;
  late final Queries queries;
  bool online = true;

  Future<StopRow?> stop(String id) => queries.getStop(id);
  Future<int> outbox() async => (await db.select(db.outbox).get()).length;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final base = Platform.environment['API_BASE_URL'];
  if (base == null) {
    test('offline sync (skipped: set API_BASE_URL)', () {}, skip: true);
    return;
  }

  late Phone a, b;
  setUp(() async {
    a = Phone(base);
    b = Phone(base);
    final email = 'phone-${newId().substring(24)}@example.com';
    await a.tokens.saveSession(await a.api.post('/v1/auth/register', auth: false, body: {'email': email, 'password': 'password123', 'countryCode': 'NP'}) as Map<String, dynamic>);
    await b.tokens.saveSession(await b.api.post('/v1/auth/login', auth: false, body: {'email': email, 'password': 'password123'}) as Map<String, dynamic>);
    // Routes here go past the free plan's 10 stops: use a Development test purchase.
    await a.api.post('/v1/billing/google', body: {'productId': 'lite_monthly', 'purchaseToken': 'test:lite:${newId()}'});
  });
  tearDown(() async {
    await a.db.close();
    await b.db.close();
  });

  test('a day planned offline reaches the other phone once online', () async {
    a.online = false;
    final route = newId();
    await a.store.upsert(Entities.route, route, {'name': 'Thamel run', 'routeDate': '2026-12-22'});
    final ids = <String>[];
    for (var i = 0; i < 40; i++) {
      final id = newId();
      ids.add(id);
      await a.store.upsert(Entities.stop, id, {
        'routeId': route,
        'sequence': i,
        'address': {'line1': 'House $i', 'locality': 'Thamel', 'countryCode': 'NP'},
        'lat': 27.71 + i / 10000,
        'lng': 85.31,
        'locationStatus': 'exact',
      });
    }
    await a.engine.syncNow();
    expect(a.engine.current.phase, SyncPhase.offline);
    expect(await a.outbox(), 41);

    a.online = true;
    await a.engine.syncNow();
    expect(await a.outbox(), 0);
    await b.engine.syncNow();
    expect((await b.db.select(b.db.stops).get()).length, 40);
    expect((await b.stop(ids[7]))!.addr.line1, 'House 7');
  });

  test('edits to different fields on two offline phones both survive; same field: last upload wins', () async {
    final route = newId(), s = newId();
    await a.store.upsert(Entities.route, route, {'name': 'R', 'routeDate': '2026-12-22'});
    await a.store.upsert(Entities.stop, s, {'routeId': route, 'address': {'line1': 'Durbar Marg', 'countryCode': 'NP'}});
    await a.engine.syncNow();
    await b.engine.syncNow();

    a.online = false;
    b.online = false;
    await a.store.upsert(Entities.stop, s, {'notes': 'Blue gate'});
    await a.store.upsert(Entities.stop, s, {'recipientName': 'Asha'});
    await b.store.upsert(Entities.stop, s, {'phone': '9800000000'});
    await b.store.upsert(Entities.stop, s, {'recipientName': 'Bikash'});

    a.online = true;
    await a.engine.syncNow();
    b.online = true;
    await b.engine.syncNow(); // b uploads last
    await a.engine.syncNow();

    for (final p in [a, b]) {
      final row = (await p.stop(s))!;
      expect(row.notes, 'Blue gate');
      expect(row.phone, '9800000000');
      expect(row.recipientName, 'Bikash');
    }
  });

  test('an unsent local edit is not undone by a download', () async {
    final route = newId(), s = newId();
    await a.store.upsert(Entities.route, route, {'name': 'R', 'routeDate': '2026-12-22'});
    await a.store.upsert(Entities.stop, s, {'routeId': route, 'notes': 'v1'});
    await a.engine.syncNow();
    await b.engine.syncNow();

    await b.store.upsert(Entities.stop, s, {'phone': '111'});
    await b.engine.syncNow();

    // a edits offline, then downloads b's change before its own upload: a's edit must stay on screen.
    a.online = false;
    await a.store.upsert(Entities.stop, s, {'notes': 'v2 (unsent)'});
    a.online = true;
    await a.engine.pullOnly(); // the download lands while the edit is still queued
    var row = (await a.stop(s))!;
    expect(row.notes, 'v2 (unsent)');
    expect(row.phone, '111');
    expect(await a.outbox(), 1);
    await a.engine.syncNow();
    await b.engine.syncNow();
    row = (await b.stop(s))!;
    expect(row.notes, 'v2 (unsent)');
  });

  test('a delete wins over an offline edit made on another phone', () async {
    final route = newId(), s = newId();
    await a.store.upsert(Entities.route, route, {'name': 'R', 'routeDate': '2026-12-22'});
    await a.store.upsert(Entities.stop, s, {'routeId': route});
    await a.engine.syncNow();
    await b.engine.syncNow();

    b.online = false;
    await b.store.upsert(Entities.stop, s, {'notes': 'edited offline'});
    await a.store.remove(Entities.route, route);
    await a.engine.syncNow();

    b.online = true;
    await b.engine.syncNow();
    expect(await b.stop(s), isNull);
    expect(await b.outbox(), 0);
    // The refused edit is listed for the driver, not silently dropped.
    expect((await b.db.select(b.db.rejections).get()).single.error, 'deleted');
  });

  test('a refused change can be discarded and the phone matches the server again', () async {
    final route = newId();
    await a.store.upsert(Entities.route, route, {'name': 'R', 'routeDate': '2026-12-22'});
    await a.engine.syncNow();
    // A stop with a bad window (written directly, bypassing the editor's checks).
    final bad = newId();
    await a.store.upsert(Entities.stop, bad, {'routeId': route, 'timeWindows': ['11:00-09:00']});
    await a.engine.syncNow();
    final rej = await a.db.select(a.db.rejections).get();
    expect(rej, hasLength(1));
    expect(await a.stop(bad), isNotNull); // still shown until the driver decides
    await a.engine.discardRejection(rej.single.mutationId);
    expect(await a.stop(bad), isNull);
    expect(await a.db.select(a.db.rejections).get(), isEmpty);
  });

  test('expired access token is refreshed transparently', () async {
    a.tokens.accessToken = 'expired.or.garbage';
    final me = await a.api.get('/v1/me') as Map<String, dynamic>;
    expect(me['countryCode'], 'NP');
    expect(a.tokens.accessToken, isNot('expired.or.garbage'));
  });

  test('pull pages through large changes', () async {
    final route = newId();
    await a.store.upsert(Entities.route, route, {'name': 'Big', 'routeDate': '2026-12-22'});
    for (var i = 0; i < 1200; i++) {
      await a.store.upsert(Entities.stop, newId(), {'routeId': route, 'sequence': i});
    }
    await a.engine.syncNow();
    expect(await a.outbox(), 0);
    await b.engine.syncNow();
    final n = await b.db.customSelect('SELECT COUNT(*) AS n FROM stops', variables: []).getSingle();
    expect(n.read<int>('n'), 1200);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('a recording made offline uploads later and reaches the other phone with its text', () async {
    final route = newId(), clip = newId();
    a.online = false;
    await a.store.upsert(Entities.route, route, {'name': 'Voice', 'routeDate': '2026-12-24'});
    await a.store.upsert(Entities.voiceClip, clip, {'routeId': route, 'durationMs': 3000});
    await expectLater(a.api.postFile('/v1/voice/$clip/audio', [1, 2, 3], '$clip.m4a', fields: {'routeId': route, 'durationMs': '3000'}),
        throwsA(isA<OfflineException>()));
    a.online = true;
    await a.engine.syncNow(); // the route reaches the server first
    final res = await a.api.postFile('/v1/voice/$clip/audio', [1, 2, 3], '$clip.m4a', fields: {'routeId': route, 'durationMs': '3000'}) as Map;
    expect(res['status'], anyOf('done', 'uploaded'));
    await b.engine.syncNow();
    final onB = await (b.db.select(b.db.voiceClips)..where((t) => t.id.equals(clip))).getSingle();
    expect(onB.durationMs, 3000);
    expect(onB.status, res['status']);
    expect(onB.transcript, res['transcript']);
    expect(onB.localPath, isNull); // phone B plays it from the server
  });
}
