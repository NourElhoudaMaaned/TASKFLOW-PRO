import 'dart:async';

import 'package:dio/dio.dart';

import 'token_storage.dart';

class JwtAuthInterceptor extends Interceptor {
  final TokenStorage tokenStorage;
  final StreamController<void> _unauthorizedController =
      StreamController<void>.broadcast();

  JwtAuthInterceptor({required this.tokenStorage});

  Stream<void> get onUnauthorized => _unauthorizedController.stream;

  bool _isPublicAuthPath(String path) {
    return path.contains('/auth/login') || path.contains('/auth/register');
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicAuthPath(options.path)) {
      final token = await tokenStorage.getToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }

    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 &&
        !_isPublicAuthPath(err.requestOptions.path)) {
      await tokenStorage.clearSession();
      if (!_unauthorizedController.isClosed) {
        _unauthorizedController.add(null);
      }
    }

    handler.next(err);
  }

  void dispose() {
    _unauthorizedController.close();
  }
}
