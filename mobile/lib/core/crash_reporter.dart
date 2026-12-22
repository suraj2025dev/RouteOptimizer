import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';

import 'config.dart';

/// Sends app crashes and unhandled errors to our own server (never a third party).
///
/// Reports are written to a small file first, so a crash while offline, or one that kills the app, is sent the next
/// time the app runs with a connection. At most [_maxQueued] are kept; the same error is sent once per app run.
class CrashReporter {
  CrashReporter._();
  static final instance = CrashReporter._();

  static const _maxQueued = 20;
  final _seen = <String>{};
  String? Function()? _token;
  String _version = '';
  File? _file;
  bool _sending = false;

  Future<void> init({required String? Function() accessToken}) async {
    _token = accessToken;
    try {
      final info = await PackageInfo.fromPlatform();
      _version = '${info.version}+${info.buildNumber}';
      _file = File('${(await getApplicationSupportDirectory()).path}/crash_queue.json');
    } catch (_) {}

    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      previous?.call(details);
      record(details.exception, details.stack, fatal: false);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      record(error, stack, fatal: true);
      return false; // let Flutter print it too
    };
    unawaited(flush());
  }

  /// Queues one report and tries to send the queue.
  void record(Object error, StackTrace? stack, {bool fatal = false}) {
    if (kDebugMode) return; // a developer sees it in the console
    final message = error.toString();
    if (!_seen.add(message)) return;
    unawaited(_append({
      'appVersion': _version,
      'platform': '${Platform.operatingSystem} ${Platform.operatingSystemVersion}',
      'message': message.length > 2000 ? message.substring(0, 2000) : message,
      'stack': (stack ?? StackTrace.empty).toString(),
      'fatal': fatal,
      'occurredAt': DateTime.now().toUtc().toIso8601String(),
    }).then((_) => flush()));
  }

  Future<List<Map<String, dynamic>>> _read() async {
    final f = _file;
    if (f == null || !await f.exists()) return [];
    try {
      return (jsonDecode(await f.readAsString()) as List).cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> _write(List<Map<String, dynamic>> q) async {
    final f = _file;
    if (f == null) return;
    await f.writeAsString(jsonEncode(q.length > _maxQueued ? q.sublist(q.length - _maxQueued) : q));
  }

  Future<void> _append(Map<String, dynamic> report) async => _write([...await _read(), report]);

  /// Sends queued reports, oldest first. Stops at the first network failure and keeps the rest for later.
  Future<void> flush() async {
    if (_sending || _file == null) return;
    _sending = true;
    try {
      var q = await _read();
      final dio = Dio(BaseOptions(baseUrl: AppConfig.apiBaseUrl, connectTimeout: const Duration(seconds: 10), contentType: 'application/json'));
      while (q.isNotEmpty) {
        final token = _token?.call();
        try {
          await dio.post('/v1/diagnostics/crash', data: q.first, options: Options(headers: {if (token != null) 'authorization': 'Bearer $token'}));
        } on DioException catch (e) {
          final status = e.response?.statusCode;
          // 400: the server will never take it; 401: token expired, send without it next time. Otherwise retry later.
          if (status == 401) {
            await dio.post('/v1/diagnostics/crash', data: q.first).catchError((_) => Response(requestOptions: RequestOptions()));
          } else if (status != 400) {
            break;
          }
        }
        q = q.sublist(1);
        await _write(q);
      }
    } catch (_) {
      // Reporting must never crash the app.
    } finally {
      _sending = false;
    }
  }
}
