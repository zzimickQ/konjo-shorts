import 'package:dio/dio.dart';

import '../../../../core/network/token_storage.dart';
import '../models/auth_response.dart';
import '../models/login_request.dart';
import '../models/session_response.dart';
import '../models/sign_up_request.dart';
import '../models/user.dart';

class AuthRepository {
  final Dio _dio;
  final TokenStorage _tokenStorage;

  AuthRepository(this._dio, this._tokenStorage);

  Future<User> signIn({required String email, required String password}) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/sign-in/email',
      data: LoginRequest(email: email, password: password).toJson(),
    );
    final authResponse =
        AuthResponse.fromJson(response.data as Map<String, dynamic>);
    await _tokenStorage.write(authResponse.token);
    return authResponse.user;
  }

  Future<User> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/api/auth/sign-up/email',
      data: SignUpRequest(name: name, email: email, password: password).toJson(),
    );
    final authResponse =
        AuthResponse.fromJson(response.data as Map<String, dynamic>);
    await _tokenStorage.write(authResponse.token);
    return authResponse.user;
  }

  Future<User?> getSession() async {
    final token = await _tokenStorage.read();
    if (token == null || token.isEmpty) {
      return null;
    }
    final response = await _dio.get<Map<String, dynamic>>(
      '/api/auth/get-session',
    );
    final data = response.data;
    if (data == null) {
      return null;
    }
    return SessionResponse.fromJson(data).user;
  }

  Future<User> updateProfile({required String name}) async {
    await _dio.post<void>('/api/auth/update-user', data: {'name': name});
    final session = await getSession();
    if (session == null) {
      throw DioException(
        requestOptions: RequestOptions(path: '/api/auth/get-session'),
        message: 'Session lost after profile update',
      );
    }
    return session;
  }

  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
  }) async {
    await _dio.post<void>('/api/auth/change-password', data: {
      'currentPassword': currentPassword,
      'newPassword': newPassword,
      'revokeOtherSessions': true,
    });
  }

  Future<void> signOut() async {
    await _dio.post<void>('/api/auth/sign-out');
    await _tokenStorage.clear();
  }
}
