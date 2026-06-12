part of 'auth_cubit.dart';

enum AuthStatus {
  initial,
  checking, // restoring a session on startup
  authenticated,
  unauthenticated,
  submitting, // login/register in flight
}

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.initial,
    this.user,
    this.onboarded = false,
    this.message,
  });

  final AuthStatus status;
  final UserModel? user;
  final bool onboarded;
  final String? message;

  bool get isAuthenticated => status == AuthStatus.authenticated;
  bool get isBusy => status == AuthStatus.submitting;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    bool? onboarded,
    String? message,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      onboarded: onboarded ?? this.onboarded,
      message: message,
    );
  }

  @override
  List<Object?> get props => [status, user, onboarded, message];
}
