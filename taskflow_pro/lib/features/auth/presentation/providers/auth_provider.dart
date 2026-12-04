import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/injection_container.dart';
import '../../domain/entities/auth_user.dart';

final authProvider = AsyncNotifierProvider<AuthNotifier, AuthUser?>(
  AuthNotifier.new,
);

class AuthNotifier extends AsyncNotifier<AuthUser?> {
  StreamSubscription<void>? _unauthorizedSub;

  @override
  Future<AuthUser?> build() async {
    _unauthorizedSub?.cancel();
    _unauthorizedSub =
        InjectionContainer.jwtAuthInterceptor.onUnauthorized.listen((_) {
      state = const AsyncData(null);
    });

    ref.onDispose(() {
      _unauthorizedSub?.cancel();
      _unauthorizedSub = null;
    });

    return InjectionContainer.getCurrentUser();
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final user = await InjectionContainer.loginUser(
      email: email,
      password: password,
    );
    state = AsyncData(user);
  }

  Future<void> register({
    required String username,
    required String email,
    required String password,
  }) async {
    final user = await InjectionContainer.registerUser(
      username: username,
      email: email,
      password: password,
    );
    state = AsyncData(user);
  }

  Future<void> logout() async {
    await InjectionContainer.logoutUser();
    state = const AsyncData(null);
  }
}
