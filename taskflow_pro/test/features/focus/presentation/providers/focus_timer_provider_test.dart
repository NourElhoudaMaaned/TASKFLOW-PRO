import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/features/auth/domain/entities/auth_user.dart';
import 'package:taskflow_pro/features/auth/presentation/providers/auth_provider.dart';
import 'package:taskflow_pro/features/focus/presentation/providers/focus_timer_provider.dart';

class _TestAuthNotifier extends AuthNotifier {
  @override
  Future<AuthUser?> build() async => const AuthUser(
        id: 1,
        username: 'tester',
        email: 'tester@example.com',
      );
}

void main() {
  group('FocusTimerNotifier', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer(
        overrides: [
          authProvider.overrideWith(_TestAuthNotifier.new),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    test('initializes with 25-minute idle preset', () {
      final state = container.read(focusTimerProvider);

      expect(state.presetMinutes, 25);
      expect(state.remainingSeconds, 25 * 60);
      expect(state.isRunning, isFalse);
      expect(state.isCompleted, isFalse);
      expect(state.isIdle, isTrue);
      expect(state.selectedTaskId, isNull);
    });

    test('selectPreset switches between 25 and 50 minutes when idle', () {
      final notifier = container.read(focusTimerProvider.notifier);

      notifier.selectPreset(50);
      final state50 = container.read(focusTimerProvider);
      expect(state50.presetMinutes, 50);
      expect(state50.remainingSeconds, 50 * 60);
      expect(state50.formattedTime, '50:00');

      notifier.selectPreset(25);
      final state25 = container.read(focusTimerProvider);
      expect(state25.presetMinutes, 25);
      expect(state25.remainingSeconds, 25 * 60);
    });

    test('start, pause, resume, and reset update timer state safely', () {
      final notifier = container.read(focusTimerProvider.notifier);

      notifier.start();
      var state = container.read(focusTimerProvider);
      expect(state.isRunning, isTrue);
      expect(state.targetEndTime, isNotNull);

      // selectPreset is ignored while running
      notifier.selectPreset(50);
      expect(container.read(focusTimerProvider).presetMinutes, 25);

      notifier.pause();
      state = container.read(focusTimerProvider);
      expect(state.isRunning, isFalse);
      expect(state.targetEndTime, isNull);

      notifier.resume();
      state = container.read(focusTimerProvider);
      expect(state.isRunning, isTrue);
      expect(state.targetEndTime, isNotNull);

      notifier.reset();
      state = container.read(focusTimerProvider);
      expect(state.isRunning, isFalse);
      expect(state.isCompleted, isFalse);
      expect(state.remainingSeconds, 25 * 60);
      expect(state.targetEndTime, isNull);
    });

    test('selectTask selects and clears task ID', () {
      final notifier = container.read(focusTimerProvider.notifier);

      notifier.selectTask('12');
      expect(container.read(focusTimerProvider).selectedTaskId, '12');

      notifier.selectTask(null);
      expect(container.read(focusTimerProvider).selectedTaskId, isNull);
    });
  });
}
