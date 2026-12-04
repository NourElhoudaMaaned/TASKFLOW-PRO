import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../features/auth/data/models/auth_user_model.dart';

class TokenStorage {
  static const String _tokenKey = 'jwt_token';
  static const String _userKey = 'auth_user';

  final FlutterSecureStorage _storage;

  TokenStorage({FlutterSecureStorage? storage})
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(
                encryptedSharedPreferences: true,
              ),
            );

  Future<void> saveSession({
    required String token,
    required AuthUserModel user,
  }) async {
    await _storage.write(key: _tokenKey, value: token);
    await _storage.write(
      key: _userKey,
      value: jsonEncode(user.toJson()),
    );
  }

  Future<String?> getToken() async {
    return _storage.read(key: _tokenKey);
  }

  Future<AuthUserModel?> getUser() async {
    final raw = await _storage.read(key: _userKey);
    if (raw == null || raw.isEmpty) return null;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AuthUserModel.fromJson(decoded);
      }
      if (decoded is Map) {
        return AuthUserModel.fromJson(
          Map<String, dynamic>.from(decoded),
        );
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  Future<AuthUserModel?> getValidSessionUser() async {
    final token = await getToken();
    final user = await getUser();

    if (token == null ||
        token.isEmpty ||
        user == null ||
        isTokenExpired(token)) {
      await clearSession();
      return null;
    }

    return user;
  }

  bool isTokenExpired(String token) {
    try {
      final parts = token.split('.');
      if (parts.length != 3) return true;

      final normalized = base64Url.normalize(parts[1]);
      final payloadJson = utf8.decode(base64Url.decode(normalized));
      final payload = jsonDecode(payloadJson);

      if (payload is! Map) return true;

      final exp = payload['exp'];
      if (exp is! num) return true;

      final expiryMs = exp.toInt() * 1000;
      return DateTime.now().millisecondsSinceEpoch >= expiryMs;
    } catch (_) {
      return true;
    }
  }

  Future<void> clearSession() async {
    await _storage.delete(key: _tokenKey);
    await _storage.delete(key: _userKey);
  }
}
