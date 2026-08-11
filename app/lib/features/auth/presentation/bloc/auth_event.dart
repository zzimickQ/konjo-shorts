import '../../data/models/user.dart';

sealed class AuthEvent {
  const AuthEvent();
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

/// Replaces the signed-in user (e.g. after the profile is updated on a
/// settings screen) without touching the session lifecycle.
class AuthSessionUpdated extends AuthEvent {
  final User user;

  const AuthSessionUpdated(this.user);
}

class SignInRequested extends AuthEvent {
  final String email;
  final String password;

  const SignInRequested({required this.email, required this.password});
}

class SignUpRequested extends AuthEvent {
  final String name;
  final String email;
  final String password;

  const SignUpRequested({
    required this.name,
    required this.email,
    required this.password,
  });
}

class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
