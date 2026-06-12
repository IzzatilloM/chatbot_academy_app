import 'package:dio/dio.dart';

import '../constants/api_constants.dart';
import '../storage/token_storage.dart';

/// Thin wrapper around a configured [Dio] instance.
///
/// Sets base URL, timeouts and JSON headers. An interceptor attaches the
/// bearer token to every request and, on a 401, transparently refreshes the
/// access token once and retries before surfacing the error.
class DioClient {
  DioClient(this._storage, [Dio? dio]) : _dio = dio ?? Dio() {
    _dio.options
      ..baseUrl = ApiConstants.baseUrl
      ..connectTimeout = ApiConstants.connectTimeout
      ..receiveTimeout = ApiConstants.receiveTimeout
      ..headers = {'Content-Type': 'application/json'}
      // Treat any HTTP status as a normal response so callers can inspect
      // error bodies instead of catching for every 4xx.
      ..validateStatus = (status) => status != null && status < 500;
    _dio.interceptors.add(_authInterceptor());
  }

  final Dio _dio;
  final TokenStorage _storage;
  String? _accessToken;

  Dio get dio => _dio;

  /// Cache the access token in memory for fast header injection.
  void setAuthToken(String? token) => _accessToken = token;

  InterceptorsWrapper _authInterceptor() => InterceptorsWrapper(
        onRequest: (options, handler) {
          if (_accessToken != null && _accessToken!.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $_accessToken';
          }
          handler.next(options);
        },
        onResponse: (response, handler) async {
          // 401 from a protected endpoint → try a single silent refresh.
          if (response.statusCode == 401 &&
              !response.requestOptions.path.contains('token/refresh')) {
            final refreshed = await _tryRefresh();
            if (refreshed) {
              final retried = await _retry(response.requestOptions);
              return handler.resolve(retried);
            }
          }
          handler.next(response);
        },
      );

  Future<bool> _tryRefresh() async {
    final refresh = await _storage.refreshToken;
    if (refresh == null || refresh.isEmpty) return false;
    try {
      final res = await Dio(BaseOptions(baseUrl: ApiConstants.baseUrl)).post(
        ApiConstants.refresh,
        data: {'refresh': refresh},
      );
      final access = res.data['access'] as String?;
      if (access == null) return false;
      _accessToken = access;
      await _storage.saveAccess(access);
      // Rotated refresh tokens come back too when ROTATE is on.
      final newRefresh = res.data['refresh'] as String?;
      if (newRefresh != null) {
        await _storage.saveTokens(access: access, refresh: newRefresh);
      }
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<Response<dynamic>> _retry(RequestOptions options) {
    return _dio.request(
      options.path,
      data: options.data,
      queryParameters: options.queryParameters,
      options: Options(method: options.method, headers: options.headers),
    );
  }
}
