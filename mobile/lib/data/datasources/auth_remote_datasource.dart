import '../../core/constants/api_constants.dart';
import '../../core/network/dio_client.dart';
import '../models/user_model.dart';

/// Raised when an auth request fails, carrying a user-friendly message.
class AuthException implements Exception {
  AuthException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Auth/profile network calls.
class AuthRemoteDataSource {
  AuthRemoteDataSource(this._client);

  final DioClient _client;

  /// POST /auth/login/ → {access, refresh, user}.
  Future<({String access, String refresh, UserModel user})> login(
    String email,
    String password,
  ) async {
    final res = await _client.dio.post(
      ApiConstants.login,
      data: {'email': email, 'password': password},
    );
    if (res.statusCode == 200) {
      return (
        access: res.data['access'] as String,
        refresh: res.data['refresh'] as String,
        user: UserModel.fromJson(res.data['user'] as Map<String, dynamic>),
      );
    }
    throw AuthException(_extractError(res.data, "Email yoki parol noto'g'ri."));
  }

  /// POST /auth/register/ → created user (then the caller logs in).
  Future<void> register({
    required String email,
    required String username,
    required String fullName,
    required String password,
    required String passwordConfirm,
  }) async {
    final res = await _client.dio.post(
      ApiConstants.register,
      data: {
        'email': email,
        'username': username,
        'full_name': fullName,
        'password': password,
        'password_confirm': passwordConfirm,
      },
    );
    if (res.statusCode != 201) {
      throw AuthException(_extractError(res.data, "Ro'yxatdan o'tib bo'lmadi."));
    }
  }

  /// GET /auth/me/ → current profile (used to restore a session).
  Future<UserModel> me() async {
    final res = await _client.dio.get(ApiConstants.me);
    if (res.statusCode == 200) {
      return UserModel.fromJson(res.data as Map<String, dynamic>);
    }
    throw AuthException('Session expired');
  }

  /// PATCH /auth/me/ → update editable profile fields.
  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    final res = await _client.dio.patch(ApiConstants.me, data: data);
    if (res.statusCode == 200) {
      return UserModel.fromJson(res.data as Map<String, dynamic>);
    }
    throw AuthException(_extractError(res.data, 'Profilni yangilab bo\'lmadi.'));
  }

  /// Flatten DRF's {field: [errors]} body into a single readable line.
  String _extractError(dynamic data, String fallback) {
    if (data is Map) {
      for (final value in data.values) {
        if (value is List && value.isNotEmpty) return value.first.toString();
        if (value is String) return value;
      }
      if (data['detail'] != null) return data['detail'].toString();
    }
    return fallback;
  }
}
