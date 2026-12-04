import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../models/auth_user_model.dart';

class AuthException implements Exception {
  final String message;

  const AuthException(this.message);

  @override
  String toString() => message;
}

class AuthLoginResponse {
  final String token;
  final AuthUserModel user;

  const AuthLoginResponse({
    required this.token,
    required this.user,
  });
}

class AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSource({required this.dio});

  Future<AuthLoginResponse> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.loginEndpoint,
        data: {
          'email': email,
          'password': password,
        },
      );

      final data = _asMap(response.data);
      final token = data['token']?.toString();
      final userMap = _asMap(data['user']);

      if (token == null || token.isEmpty) {
        throw const AuthException('Authentication token is missing.');
      }

      return AuthLoginResponse(
        token: token,
        user: AuthUserModel.fromJson(userMap),
      );
    } on DioException catch (e) {
      throw AuthException(_extractErrorMessage(e, 'Unable to login.'));
    }
  }

  Future<AuthUserModel> register({
    required String username,
    required String email,
    required String password,
  }) async {
    try {
      final response = await dio.post(
        ApiConstants.registerEndpoint,
        data: {
          'username': username,
          'email': email,
          'password': password,
        },
      );

      final data = _asMap(response.data);
      final userMap = _asMap(data['user']);
      return AuthUserModel.fromJson(userMap);
    } on DioException catch (e) {
      throw AuthException(
        _extractErrorMessage(e, 'Unable to create account.'),
      );
    }
  }

  Map<String, dynamic> _asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    throw const FormatException('Unexpected authentication response format.');
  }

  String _extractErrorMessage(DioException e, String fallback) {
    final data = e.response?.data;
    if (data is Map) {
      final message = data['error'] ?? data['message'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Network error. Check your connection to the server.';
    }

    return fallback;
  }
}
