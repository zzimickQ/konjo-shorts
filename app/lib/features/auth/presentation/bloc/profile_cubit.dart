import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/repositories/auth_repository.dart';
import 'auth_bloc.dart';
import 'auth_event.dart';

enum ProfileAction { updateName, changePassword }

sealed class ProfileState {
  const ProfileState();
}

class ProfileIdle extends ProfileState {
  const ProfileIdle();
}

class ProfileBusy extends ProfileState {
  const ProfileBusy(this.action);

  final ProfileAction action;
}

/// Handles in-session profile operations without touching the global auth
/// lifecycle (so the router never redirects away while a form is submitted).
class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repository, this._authBloc)
      : super(const ProfileIdle());

  final AuthRepository _repository;
  final AuthBloc _authBloc;

  /// Updates the display name. Returns null on success, or a user-facing
  /// error message.
  Future<String?> updateName(String name) async {
    emit(const ProfileBusy(ProfileAction.updateName));
    try {
      final user = await _repository.updateProfile(name: name);
      _authBloc.add(AuthSessionUpdated(user));
      return null;
    } on DioException catch (error) {
      return _errorMessageFor(error);
    } catch (_) {
      return 'Could not update your profile.';
    } finally {
      emit(const ProfileIdle());
    }
  }

  /// Changes the password. Returns null on success, or a user-facing error
  /// message.
  Future<String?> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    emit(const ProfileBusy(ProfileAction.changePassword));
    try {
      await _repository.changePassword(
        currentPassword: currentPassword,
        newPassword: newPassword,
      );
      return null;
    } on DioException catch (error) {
      return _errorMessageFor(error);
    } catch (_) {
      return 'Could not change your password.';
    } finally {
      emit(const ProfileIdle());
    }
  }

  String _errorMessageFor(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Could not reach the server. Check your connection.';
      case DioExceptionType.badResponse:
        final statusCode = error.response?.statusCode;
        final body = error.response?.data;
        final message =
            body is Map<String, dynamic> ? body['message'] : null;
        if (statusCode == 400 || statusCode == 422) {
          final text = message?.toString() ?? '';
          if (text.toLowerCase().contains('password')) {
            return 'Current password is incorrect.';
          }
        }
        return 'Something went wrong. Please try again.';
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.unknown:
        return 'Something went wrong. Please try again.';
    }
  }
}
