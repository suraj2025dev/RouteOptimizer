// The server can end a sign-in (phone limit, password reset). Work that was not uploaded yet must survive that.
import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/core/api/api_client.dart';
import 'package:route_optimizer/core/auth/token_store.dart';
import 'package:route_optimizer/data/db/database.dart';
import 'package:route_optimizer/data/local_store.dart';
import 'package:route_optimizer/providers.dart';

Map<String, dynamic> session(String driver, String token) => {
      'accessToken': token,
      'refreshToken': token,
      'profile': {'id': driver, 'email': '$driver@example.com'},
    };

/// Refuses the token "old", signs in the driver named in the e-mail, and is too busy to take uploads.
class FakeServer implements HttpClientAdapter {
  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    ResponseBody answer(int status, Object json) =>
        ResponseBody.fromString(jsonEncode(json), status, headers: {'content-type': ['application/json']});
    if (o.path == '/v1/auth/login') return answer(200, session(((o.data as Map)['email'] as String).split('@').first, 'new'));
    if (o.headers['authorization'] == 'Bearer new') return answer(503, {'error': 'busy', 'message': 'Busy.'});
    return answer(401, {'error': 'invalid_refresh', 'message': 'Please sign in again.'});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late AppDatabase db;
  late ProviderContainer app;

  /// Starts the app with what is in the phone's secure storage.
  Future<void> start() async {
    final tokens = TokenStore();
    await tokens.load();
    app = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      tokenStoreProvider.overrideWithValue(tokens),
      apiProvider.overrideWith((ref) => ApiClient(tokens, dio: Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = FakeServer())
        ..onSignedOut = () => ref.read(sessionProvider.notifier).signedOutByServer()),
    ]);
  }

  Future<int> unsent() async => (await db.select(db.outbox).get()).length;
  Future<int> stops() async => (await db.select(db.stops).get()).length;

  setUp(() async {
    FlutterSecureStorage.setMockInitialValues({});
    db = AppDatabase(NativeDatabase.memory());
    await TokenStore().saveSession(session('sita', 'old'));
    await start();
    await app.read(localStoreProvider).upsert(Entities.stop, 's1', {'routeId': 'r1', 'status': 'delivered'});
    expect(app.read(sessionProvider)!.id, 'sita');
    await app.read(syncEngineProvider).syncNow();
    expect(app.read(sessionProvider), isNull, reason: 'the server ended the sign-in');
  });

  tearDown(() async {
    app.dispose();
    await db.close();
  });

  test('the same driver keeps unsent deliveries', () async {
    await app.read(sessionProvider.notifier).login('sita@example.com', 'password123');
    expect((await unsent(), await stops()), (1, 1));
  });

  test('the same driver keeps them after the app was restarted', () async {
    app.dispose();
    await start();
    await app.read(sessionProvider.notifier).login('sita@example.com', 'password123');
    expect((await unsent(), await stops()), (1, 1));
  });

  test('another driver does not see them', () async {
    await app.read(sessionProvider.notifier).login('hari@example.com', 'password123');
    expect((await unsent(), await stops()), (0, 0));
  });

  test('signing out on the phone still clears everything', () async {
    await app.read(sessionProvider.notifier).login('sita@example.com', 'password123');
    await app.read(sessionProvider.notifier).logout();
    expect((await unsent(), await stops()), (0, 0));
  });
}
