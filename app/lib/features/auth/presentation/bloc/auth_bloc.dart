import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/auth_repository.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<AuthStarted>(_onStarted);
    on<SignInRequested>(_onSignIn);
    on<SignUpRequested>(_onSignUp);
    on<SignOutRequested>(_onSignOut);
    on<AuthSessionUpdated>(_onSessionUpdated);
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.getSession();
      if (user != null) {
        emit(AuthAuthenticated(user));
      } else {
        emit(const AuthUnauthenticated());
      }
    } catch (_) {
      // A failure to restore the session simply means the user signs in again.
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignIn(SignInRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signIn(
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(user));
    } on DioException catch (error) {
      emit(AuthError(_errorCodeFor(error)));
    } catch (_) {
      emit(const AuthError(AuthErrorCode.unexpected));
    }
  }

  Future<void> _onSignUp(SignUpRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      final user = await _repository.signUp(
        name: event.name,
        email: event.email,
        password: event.password,
      );
      emit(AuthAuthenticated(user));
    } on DioException catch (error) {
      emit(AuthError(_errorCodeFor(error)));
    } catch (_) {
      emit(const AuthError(AuthErrorCode.unexpected));
    }
  }

  Future<void> _onSignOut(SignOutRequested event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _repository.signOut();
      emit(const AuthUnauthenticated());
    } catch (_) {
      // Signing out should still clear the local session.
      emit(const AuthUnauthenticated());
    }
  }

  void _onSessionUpdated(AuthSessionUpdated event, Emitter<AuthState> emit) {
    if (state is AuthAuthenticated) {
      emit(AuthAuthenticated(event.user));
    }
  }

  AuthErrorCode _errorCodeFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return AuthErrorCode.network;
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final body = error.response?.data;
        final code = body is Map<String, dynamic> ? body['code'] : null;
        if (statusCode == 401) {
          return AuthErrorCode.invalidCredentials;
        }
        if (code == 'USER_ALREADY_EXISTS') {
          return AuthErrorCode.emailInUse;
        }
        if (code == 'INVALID_PASSWORD') {
          return AuthErrorCode.weakPassword;
        }
        return AuthErrorCode.unexpected;
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return AuthErrorCode.unexpected;
    }
  }
}
