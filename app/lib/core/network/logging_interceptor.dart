import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Logs every API request, response, and error to the console.
class LoggingInterceptor extends Interceptor {
  static const String _tag = 'API';

  @override
  void onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) {
    _log(
      '--> ${options.method.toUpperCase()} ${options.uri}\n'
      'Headers: ${_redactHeaders(options.headers)}\n'
      'Body: ${options.data}',
    );
    handler.next(options);
  }

  @override
  void onResponse(
    Response<dynamic> response,
    ResponseInterceptorHandler handler,
  ) {
    _log(
      '<-- ${response.requestOptions.method.toUpperCase()} '
      '${response.requestOptions.uri} [${response.statusCode}]'
      '\nResponse body: ${response.data}',
    );
    handler.next(response);
  }

  @override
  void onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) {
    _log(
      '<-- ${err.requestOptions.method.toUpperCase()} '
      '${err.requestOptions.uri} [${err.response?.statusCode}]'
      '\nError: ${err.type} - ${err.message}'
      '\nResponse body: ${err.response?.data}',
      isError: true,
    );
    handler.next(err);
  }

  void _log(String message, {bool isError = false}) {
    if (!kDebugMode) {
      return;
    }
    if (isError) {
      debugPrint('$_tag ERROR: $message');
    } else {
      debugPrint('$_tag: $message');
    }
  }

  /// Masks the Authorization header so tokens are not logged.
  Map<String, dynamic> _redactHeaders(Map<String, dynamic> headers) {
    return headers.map(
      (key, value) => key.toLowerCase() == 'authorization'
          ? MapEntry(key, 'Bearer ***')
          : MapEntry(key, value),
    );
  }
}
