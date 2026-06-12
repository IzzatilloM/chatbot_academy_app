import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/constants/api_constants.dart';
import '../../../data/datasources/auth_remote_datasource.dart';
import '../../../data/models/user_model.dart';
import '../../../data/repositories/auth_repository.dart';

part 'auth_state.dart';

/// Connection-failure text shown when the API host is unreachable. Includes
/// the actual configured host so a wrong build-time URL is visible at a glance.
String _connectionError() {
  final host = Uri.tryParse(ApiConstants.baseUrl)?.host ?? ApiConstants.baseUrl;
  return "Serverga ulanib bo'lmadi ($host). "
      "Internet aloqangizni tekshirib, qayta urinib ko'ring.";
}

/// Holds the global authentication state. Created once (singleton) so the whole
/// app reacts to login/logout from a single source of truth.
class AuthCubit extends Cubit<AuthState> {
  AuthCubit(this._repository) : super(const AuthState());

  final AuthRepository _repository;

  /// Called on startup (splash) to decide where to route the user.
  Future<void> bootstrap() async {
    emit(state.copyWith(status: AuthStatus.checking));
    final onboarded = await _repository.hasOnboarded;
    final user = await _repository.restoreSession();
    if (user != null) {
      emit(state.copyWith(
        status: AuthStatus.authenticated,
        user: user,
        onboarded: true,
      ));
    } else {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        onboarded: onboarded,
      ));
    }
  }

  Future<void> login(String email, String password) async {
    emit(state.copyWith(status: AuthStatus.submitting, message: null));
    try {
      final user = await _repository.login(email.trim(), password);
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, message: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        message: _connectionError(),
      ));
    }
  }

  Future<void> register({
    required String email,
    required String username,
    required String fullName,
    required String password,
    required String passwordConfirm,
  }) async {
    emit(state.copyWith(status: AuthStatus.submitting, message: null));
    try {
      final user = await _repository.register(
        email: email.trim(),
        username: username.trim(),
        fullName: fullName.trim(),
        password: password,
        passwordConfirm: passwordConfirm,
      );
      emit(state.copyWith(status: AuthStatus.authenticated, user: user));
    } on AuthException catch (e) {
      emit(state.copyWith(status: AuthStatus.unauthenticated, message: e.message));
    } catch (_) {
      emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        message: _connectionError(),
      ));
    }
  }

  Future<void> completeOnboarding() async {
    await _repository.completeOnboarding();
    emit(state.copyWith(onboarded: true));
  }

  /// Re-fetch the profile (e.g. after finishing a course / earning a cert).
  Future<void> refreshUser() async {
    try {
      final user = await _repository.refreshProfile();
      emit(state.copyWith(user: user));
    } catch (_) {/* keep current user on transient failure */}
  }

  void updateUser(UserModel user) => emit(state.copyWith(user: user));

  /// Persist editable profile fields (full name, username, bio).
  Future<bool> updateProfile(Map<String, dynamic> data) async {
    try {
      final user = await _repository.updateProfile(data);
      emit(state.copyWith(user: user));
      return true;
    } on AuthException catch (e) {
      emit(state.copyWith(message: e.message));
      return false;
    } catch (_) {
      emit(state.copyWith(message: 'Profilni yangilab bo\'lmadi.'));
      return false;
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    emit(const AuthState(status: AuthStatus.unauthenticated, onboarded: true));
  }
}
