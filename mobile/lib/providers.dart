import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:path_provider/path_provider.dart';

import 'core/api/api_client.dart';
import 'core/auth/token_store.dart';
import 'core/config.dart';
import 'data/db/database.dart';
import 'data/local_store.dart';
import 'data/queries.dart';
import 'sync/sync_engine.dart';
import 'core/location.dart';

/// Overridden in main() with the opened instances.
final databaseProvider = Provider<AppDatabase>((ref) => throw UnimplementedError());
final tokenStoreProvider = Provider<TokenStore>((ref) => throw UnimplementedError());

/// The app's private folder, which holds proof photos ("pod") and recordings ("voice").
final documentsDirProvider = Provider<Future<Directory> Function()>((_) => getApplicationDocumentsDirectory);

final apiProvider = Provider<ApiClient>((ref) {
  final api = ApiClient(ref.watch(tokenStoreProvider));
  api.onReachability = (ok) => ref.read(connectionProvider.notifier).report(ok);
  api.onSignedOut = () => ref.read(sessionProvider.notifier).signedOutByServer();
  return api;
});

final localStoreProvider = Provider<LocalStore>((ref) => LocalStore(ref.watch(databaseProvider)));
final queriesProvider = Provider<Queries>((ref) => Queries(ref.watch(databaseProvider)));

final syncEngineProvider = Provider<SyncEngine>((ref) {
  final engine = SyncEngine(ref.watch(databaseProvider), ref.watch(apiProvider));
  ref.onDispose(engine.dispose);
  return engine;
});

final syncStatusProvider = StreamProvider<SyncStatus>((ref) {
  final e = ref.watch(syncEngineProvider);
  return e.status;
});

final pendingCountProvider = StreamProvider<int>((ref) => ref.watch(queriesProvider).watchPendingCount());

// ---------------------------------------------------------------- session

class SessionNotifier extends Notifier<Profile?> {
  @override
  Profile? build() => ref.read(tokenStoreProvider).profile;

  ApiClient get _api => ref.read(apiProvider);
  TokenStore get _tokens => ref.read(tokenStoreProvider);

  Future<void> register({required String email, required String password, required String name, required String country}) async {
    final res = await _api.post('/v1/auth/register',
        auth: false, body: {'email': email, 'password': password, 'displayName': name, 'countryCode': country, 'deviceName': 'Android'});
    await _started(res as Map<String, dynamic>);
  }

  Future<void> login(String email, String password) async {
    final res = await _api.post('/v1/auth/login', auth: false, body: {'email': email, 'password': password, 'deviceName': 'Android'});
    await _started(res as Map<String, dynamic>);
  }

  Future<void> _started(Map<String, dynamic> res) async {
    // A different account must never see the previous driver's data. The same driver keeps it: after the server ended
    // the sign-in, it can include deliveries that were never uploaded.
    final previous = _tokens.profile?.id ?? _tokens.lastDriverId;
    final next = (res['profile'] as Map<String, dynamic>)['id'] as String;
    if (previous != next) await _wipePhone();
    await _tokens.saveSession(res);
    state = _tokens.profile;
    unawaited(ref.read(syncEngineProvider).syncNow().catchError((_) {}));
  }

  Future<void> updateProfile({String? displayName, String? countryCode, String? themeMode}) async {
    final res = await _api.patch('/v1/me', body: {
      'displayName': ?displayName,
      'countryCode': ?countryCode,
      'themeMode': ?themeMode,
    });
    final p = Profile.fromJson(res as Map<String, dynamic>);
    await _tokens.saveProfile(p);
    state = p;
  }

  Future<void> refreshProfile() async {
    final p = Profile.fromJson(await _api.get('/v1/me') as Map<String, dynamic>);
    await _tokens.saveProfile(p);
    state = p;
  }

  Future<void> confirmEmail(String code) async {
    final p = Profile.fromJson(await _api.post('/v1/me/confirm-email', body: {'code': code}) as Map<String, dynamic>);
    await _tokens.saveProfile(p);
    state = p;
  }

  Future<void> resendConfirmation() => _api.post('/v1/me/resend-confirmation');

  /// Signs out. Unsent changes would be lost, so the caller warns first when there are any.
  Future<void> logout() async {
    final rt = _tokens.refreshToken;
    if (rt != null) {
      try {
        await _api.post('/v1/auth/logout', auth: false, body: {'refreshToken': rt});
      } catch (_) {
        // Offline: the token still expires on the server by itself.
      }
    }
    await _tokens.clear();
    await _wipePhone();
    state = null;
  }

  /// Deletes the account and everything in it on the server, then clears this phone.
  Future<void> deleteAccount(String password) async {
    await _api.post('/v1/me/delete', body: {'password': password});
    await _tokens.clear();
    await _wipePhone();
    state = null;
  }

  void signedOutByServer() => state = null;

  /// Removes everything of the driver from this phone: the database, proof photos, signatures and recordings.
  Future<void> _wipePhone() async {
    await ref.read(databaseProvider).wipe();
    for (final name in ['pod', 'voice']) {
      try {
        final dir = Directory('${(await ref.read(documentsDirProvider)()).path}/$name');
        if (dir.existsSync()) await dir.delete(recursive: true);
      } catch (_) {
        // A file that cannot be deleted must not keep the driver from signing out.
      }
    }
  }
}

final sessionProvider = NotifierProvider<SessionNotifier, Profile?>(SessionNotifier.new);

// ---------------------------------------------------------------- connection

/// Whether the server is reachable. Combines the phone's network state with the outcome of real requests, and plays a
/// sound and vibrates when the signal drops or returns (drivers are often not looking at the screen).
class ConnectionNotifier extends Notifier<bool> {
  StreamSubscription<List<ConnectivityResult>>? _sub;

  @override
  bool build() {
    _sub = Connectivity().onConnectivityChanged.listen((r) {
      final none = r.isEmpty || r.every((x) => x == ConnectivityResult.none);
      if (none) {
        report(false);
      } else {
        // The network is back; a sync proves the server is reachable and uploads waiting changes.
        ref.read(syncEngineProvider).schedule(const Duration(milliseconds: 500));
      }
    });
    ref.onDispose(() => _sub?.cancel());
    return true;
  }

  void report(bool reachable) {
    if (reachable == state) return;
    state = reachable;
    SystemSound.play(SystemSoundType.alert);
    HapticFeedback.heavyImpact();
  }
}

final connectionProvider = NotifierProvider<ConnectionNotifier, bool>(ConnectionNotifier.new);

// ---------------------------------------------------------------- position

/// The phone's last known position, used to bias address search, centre the map and work out sunrise/sunset.
final positionProvider = FutureProvider<({double lat, double lng})>((ref) async {
  final country = ref.watch(sessionProvider)?.countryCode ?? 'NP';
  final fallback = AppConfig.countryCentre[country]!;
  try {
    var perm = await Geolocator.checkPermission();
    if (perm == LocationPermission.denied) perm = await Geolocator.requestPermission();
    if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) return (lat: fallback.lat, lng: fallback.lng);
    final last = await Locator.lastKnown();
    if (last != null) return (lat: last.latitude, lng: last.longitude);
    final p = await Locator.current(timeLimit: const Duration(seconds: 8));
    return (lat: p.latitude, lng: p.longitude);
  } catch (_) {
    return (lat: fallback.lat, lng: fallback.lng);
  }
});
