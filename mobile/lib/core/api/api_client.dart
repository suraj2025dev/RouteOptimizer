import 'dart:async';

import 'package:dio/dio.dart';

import '../auth/token_store.dart';
import '../config.dart';

/// An error the server explained (it has a stable [code] the app can switch on).
class ApiException implements Exception {
  ApiException(this.status, this.code, this.message);
  final int status;
  final String code;
  final String message;
  @override
  String toString() => message;
}

/// The phone could not reach the server (no signal, server down, timeout).
class OfflineException implements Exception {
  @override
  String toString() => 'No connection to the server.';
}

/// HTTP client for the API. Adds the access token, refreshes it once when it expires, and turns errors into
/// [ApiException] or [OfflineException]. Reports every reachable/unreachable outcome to [onReachability].
class ApiClient {
  ApiClient(this._tokens, {Dio? dio, String? baseUrl})
      : _dio = dio ??
            Dio(BaseOptions(
              baseUrl: baseUrl ?? AppConfig.apiBaseUrl,
              connectTimeout: const Duration(seconds: 10),
              receiveTimeout: const Duration(seconds: 30),
              contentType: 'application/json',
            ));

  final Dio _dio;
  final TokenStore _tokens;
  Completer<bool>? _refreshing;

  /// Called with true after any answer from the server and false after a network failure.
  void Function(bool reachable)? onReachability;

  /// Called when the sign-in is no longer valid (refresh refused). The app returns to the sign-in screen.
  void Function()? onSignedOut;

  Future<dynamic> get(String path, {Map<String, dynamic>? query, bool auth = true}) =>
      _send(() => _dio.get(path, queryParameters: query, options: _opts(auth)), auth);

  Future<dynamic> post(String path, {Object? body, bool auth = true}) =>
      _send(() => _dio.post(path, data: body, options: _opts(auth)), auth);

  Future<dynamic> patch(String path, {Object? body, bool auth = true}) =>
      _send(() => _dio.patch(path, data: body, options: _opts(auth)), auth);

  /// Uploads one file as multipart field "file". Longer timeout: manifests can be several megabytes.
  Future<dynamic> postFile(String path, List<int> bytes, String fileName, {Map<String, String> fields = const {}}) => _send(
      () => _dio.post(path,
          data: FormData.fromMap({...fields, 'file': MultipartFile.fromBytes(bytes, filename: fileName)}),
          options: _opts(true).copyWith(contentType: 'multipart/form-data', sendTimeout: const Duration(minutes: 2), receiveTimeout: const Duration(minutes: 2))),
      true);

  /// Points the client at another server (test builds; see AppConfig.allowServerChange).
  void setBaseUrl(String url) => _dio.options.baseUrl = url;

  Options _opts(bool auth) => Options(headers: {
        if (auth && _tokens.accessToken != null) 'authorization': 'Bearer ${_tokens.accessToken}',
      });

  Future<dynamic> _send(Future<Response<dynamic>> Function() request, bool auth, {bool retried = false}) async {
    try {
      if (auth && _tokens.accessToken == null && _tokens.refreshToken != null && !retried) {
        await _refresh();
      }
      final res = await request();
      onReachability?.call(true);
      return res.data;
    } on DioException catch (e) {
      final res = e.response;
      if (res == null) {
        onReachability?.call(false);
        throw OfflineException();
      }
      onReachability?.call(true);
      if (res.statusCode == 401 && auth && !retried && _tokens.refreshToken != null) {
        if (await _refresh()) return _send(request, auth, retried: true);
      }
      final data = res.data;
      if (data is Map && data['error'] is String) {
        throw ApiException(res.statusCode ?? 0, data['error'] as String, (data['message'] ?? 'Request failed.') as String);
      }
      if (res.statusCode == 429) throw ApiException(429, 'rate_limited', 'Too many tries. Wait a minute and try again.');
      throw ApiException(res.statusCode ?? 0, 'http_${res.statusCode}', 'The server answered with an error (${res.statusCode}).');
    }
  }

  /// Exchanges the refresh token for new tokens. Concurrent callers share one exchange.
  Future<bool> _refresh() async {
    if (_refreshing != null) return _refreshing!.future;
    final c = _refreshing = Completer<bool>();
    try {
      final res = await _dio.post('/v1/auth/refresh', data: {'refreshToken': _tokens.refreshToken});
      await _tokens.saveSession(res.data as Map<String, dynamic>);
      onReachability?.call(true);
      c.complete(true);
    } on DioException catch (e) {
      if (e.response == null) {
        onReachability?.call(false);
        c.complete(false);
        _refreshing = null;
        throw OfflineException();
      }
      if (e.response!.statusCode == 401) {
        await _tokens.clear();
        onSignedOut?.call();
      }
      c.complete(false);
    } finally {
      _refreshing = null;
    }
    return c.future;
  }
}
