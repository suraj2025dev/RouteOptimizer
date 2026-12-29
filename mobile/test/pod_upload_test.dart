// Proof photos: which are sent to the server, and how often.
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:route_optimizer/core/api/api_client.dart';
import 'package:route_optimizer/core/auth/token_store.dart';
import 'package:route_optimizer/data/db/database.dart';
import 'package:route_optimizer/features/drive/pod.dart';
import 'package:route_optimizer/providers.dart';

/// Answers every photo with [status] and counts them.
class FakeServer implements HttpClientAdapter {
  int status = 204;
  int photos = 0;

  @override
  void close({bool force = false}) {}

  @override
  Future<ResponseBody> fetch(RequestOptions o, Stream<Uint8List>? body, Future<void>? cancel) async {
    await body?.drain<void>();
    if (!o.path.startsWith('/v1/pod/')) return ResponseBody.fromString('', 503);
    photos++;
    return ResponseBody.fromString(jsonEncode({'error': 'x', 'message': 'x'}), status, headers: {'content-type': ['application/json']});
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late Directory dir;
  late FakeServer server;
  late ProviderContainer app;
  late PodService pod;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    dir = await Directory.systemTemp.createTemp('pod_test');
    server = FakeServer();
    app = ProviderContainer(overrides: [
      databaseProvider.overrideWithValue(db),
      documentsDirProvider.overrideWithValue(() async => dir),
      apiProvider.overrideWithValue(ApiClient(TokenStore()..accessToken = 't', dio: Dio(BaseOptions(baseUrl: 'http://test'))..httpClientAdapter = server)),
    ]);
    pod = app.read(podServiceProvider);
    await pod.saveSignature('s1', Uint8List.fromList([1, 2, 3]));
  });

  tearDown(() async {
    app.dispose();
    await db.close();
    await dir.delete(recursive: true);
  });

  test('a file is sent once', () async {
    await pod.uploadPending();
    await pod.uploadPending();
    expect(server.photos, 1);
  });

  test('a file the server refuses is not sent again every minute, but is kept', () async {
    server.status = 404;
    await pod.uploadPending();
    await pod.uploadPending();
    expect(server.photos, 1);
    expect((await db.select(db.podFiles).getSingle()).uploaded, isFalse);
  });

  test('a file is sent again soon when the server had trouble', () async {
    server.status = 500;
    await pod.uploadPending();
    server.status = 204;
    await pod.uploadPending();
    expect(server.photos, 2);
    expect((await db.select(db.podFiles).getSingle()).uploaded, isTrue);
  });
}
