import '../../core/network/dio_client.dart';
import '../../core/storage/token_storage.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/user_model.dart';

/// Owns the authentication lifecycle: login/register/logout, session
/// restoration, and keeping the [DioClient]'s in-memory token in sync with
/// persistent [TokenStorage].
class AuthRepository {
  AuthRepository(this._remote, this._storage, this._client);

  final AuthRemoteDataSource _remote;
  final TokenStorage _storage;
  final DioClient _client;

  Future<UserModel> login(String email, String password) async {
    final result = await _remote.login(email, password);
    await _storage.saveTokens(access: result.access, refresh: result.refresh);
    _client.setAuthToken(result.access);
    return result.user;
  }

  Future<UserModel> register({
    required String email,
    required String username,
    required String fullName,
    required String password,
    required String passwordConfirm,
  }) async {
    await _remote.register(
      email: email,
      username: username,
      fullName: fullName,
      password: password,
      passwordConfirm: passwordConfirm,
    );
    // Auto-login right after a successful registration.
    return login(email, password);
  }

  /// Restore a previous session from storage. Returns null if there's no valid
  /// token (or it has expired and couldn't be refreshed).
  Future<UserModel?> restoreSession() async {
    final token = await _storage.accessToken;
    if (token == null || token.isEmpty) return null;
    _client.setAuthToken(token);
    try {
      return await _remote.me();
    } catch (_) {
      await logout();
      return null;
    }
  }

  Future<UserModel> updateProfile(Map<String, dynamic> data) =>
      _remote.updateProfile(data);

  Future<UserModel> refreshProfile() => _remote.me();

  Future<void> logout() async {
    await _storage.clear();
    _client.setAuthToken(null);
  }

  Future<bool> get hasOnboarded => _storage.hasOnboarded;
  Future<void> completeOnboarding() => _storage.setOnboarded();
}
