import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/core/network/token_storage.dart';

String _buildTestJwt(Map<String, dynamic> payload) {
  final header = base64Url.encode(utf8.encode(jsonEncode({'alg': 'HS256'})));
  final body = base64Url.encode(utf8.encode(jsonEncode(payload)));
  return '$header.$body.test-signature';
}

void main() {
  group('TokenStorage.isTokenExpired', () {
    final storage = TokenStorage();

    test('returns false for a token expiring in the future', () {
      final futureSeconds =
          DateTime.now().add(const Duration(hours: 1)).millisecondsSinceEpoch ~/
              1000;
      final token = _buildTestJwt({'sub': '1', 'exp': futureSeconds});

      expect(storage.isTokenExpired(token), isFalse);
    });

    test('returns true for an already expired token', () {
      final pastSeconds = DateTime.now()
              .subtract(const Duration(minutes: 5))
              .millisecondsSinceEpoch ~/
          1000;
      final token = _buildTestJwt({'sub': '1', 'exp': pastSeconds});

      expect(storage.isTokenExpired(token), isTrue);
    });

    test('returns true for malformed tokens or missing exp claim', () {
      expect(storage.isTokenExpired('not-a-jwt'), isTrue);
      expect(storage.isTokenExpired('a.b'), isTrue);
      expect(storage.isTokenExpired(_buildTestJwt({'sub': '1'})), isTrue);
      expect(
        storage.isTokenExpired(_buildTestJwt({'sub': '1', 'exp': 'invalid'})),
        isTrue,
      );
    });
  });
}
