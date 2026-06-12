import 'package:shared_preferences/shared_preferences.dart';

/// Persists the JWT access/refresh tokens.
///
/// Uses [SharedPreferences] (works reliably on web, Android and iOS). The
/// values are read once into memory on startup by the auth layer and written
/// back on login/refresh/logout.
class TokenStorage {
  static const _kAccess = 'cba_access_token';
  static const _kRefresh = 'cba_refresh_token';
  static const _kOnboarded = 'cba_onboarded';

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  Future<void> saveTokens({
    required String access,
    required String refresh,
  }) async {
    final prefs = await _prefs;
    await prefs.setString(_kAccess, access);
    await prefs.setString(_kRefresh, refresh);
  }

  Future<void> saveAccess(String access) async {
    final prefs = await _prefs;
    await prefs.setString(_kAccess, access);
  }

  Future<String?> get accessToken async => (await _prefs).getString(_kAccess);

  Future<String?> get refreshToken async => (await _prefs).getString(_kRefresh);

  Future<bool> get hasTokens async {
    final t = await accessToken;
    return t != null && t.isNotEmpty;
  }

  Future<void> clear() async {
    final prefs = await _prefs;
    await prefs.remove(_kAccess);
    await prefs.remove(_kRefresh);
  }

  // ── Onboarding flag ──────────────────────────────────────
  Future<bool> get hasOnboarded async =>
      (await _prefs).getBool(_kOnboarded) ?? false;

  Future<void> setOnboarded() async =>
      (await _prefs).setBool(_kOnboarded, true);
}
