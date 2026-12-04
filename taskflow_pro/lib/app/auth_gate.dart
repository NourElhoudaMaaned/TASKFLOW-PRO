
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../features/auth/presentation/pages/auth_page.dart';
import '../features/auth/presentation/providers/auth_provider.dart';
import 'main_shell.dart';

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authProvider);

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 260),
      child: authState.when(
        loading: () => const Scaffold(
          key: ValueKey('auth_loading'),
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
        error: (_, _) => const AuthPage(
          key: ValueKey('auth_unauthenticated'),
        ),
        data: (user) {
          if (user != null) {
            return const MainShell(
              key: ValueKey('auth_authenticated'),
            );
          }

          return const AuthPage(
            key: ValueKey('auth_unauthenticated'),
          );
        },
      ),
    );
  }
}
