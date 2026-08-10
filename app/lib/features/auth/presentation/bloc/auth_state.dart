import '../../data/models/user.dart';

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final User user;

  const AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthError extends AuthState {
  final AuthErrorCode code;

  const AuthError(this.code);
}

enum AuthErrorCode {
  invalidCredentials,
  emailInUse,
  weakPassword,
  network,
  unexpected,
}
