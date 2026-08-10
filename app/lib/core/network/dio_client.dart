import 'package:dio/dio.dart';

import '../config/app_config.dart';
import 'logging_interceptor.dart';
import 'token_storage.dart';

/// Attaches the stored bearer token to every request and persists the
/// `set-auth-token` header returned by Better Auth (bearer plugin).
class AuthInterceptor extends QueuedInterceptor {
  final TokenStorage _tokenStorage;

  AuthInterceptor(this._tokenStorage);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await _tokenStorage.read();
    if (token != null && token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) async {
    final token = response.headers.value('set-auth-token');
    if (token != null && token.isNotEmpty) {
      await _tokenStorage.write(token);
    }
    handler.next(response);
  }
}

Dio buildDio(TokenStorage tokenStorage) {
  final dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {'Content-Type': 'application/json'},
    ),
  );
  dio.interceptors.add(AuthInterceptor(tokenStorage));
  dio.interceptors.add(LoggingInterceptor());
  return dio;
}
