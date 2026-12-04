import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/domain/entities/auth_user.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

class FocusTimerState {
  static const List<int> presets = [25, 50];

  final int presetMinutes;
  final int remainingSeconds;
  final bool isRunning;
  final bool isCompleted;
  final String? selectedTaskId;
  final DateTime? targetEndTime;

  const FocusTimerState({
    this.presetMinutes = 25,
    this.remainingSeconds = 25 * 60,
    this.isRunning = false,
    this.isCompleted = false,
    this.selectedTaskId,
    this.targetEndTime,
  });

  int get totalSeconds => presetMinutes * 60;

  double get progress {
    if (totalSeconds <= 0) return 0.0;
    return ((totalSeconds - remainingSeconds) / totalSeconds).clamp(0.0, 1.0);
  }

  String get formattedTime {
    final minutes = (remainingSeconds ~/ 60).toString().padLeft(2, '0');
    final seconds = (remainingSeconds % 60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  bool get isIdle =>
      !isRunning && !isCompleted && remainingSeconds == totalSeconds;

  bool get isPaused =>
      !isRunning && !isCompleted && remainingSeconds < totalSeconds;

  FocusTimerState copyWith({
    int? presetMinutes,
    int? remainingSeconds,
    bool? isRunning,
    bool? isCompleted,
    String? selectedTaskId,
    bool clearSelectedTaskId = false,
    DateTime? targetEndTime,
    bool clearTargetEndTime = false,
  }) {
    return FocusTimerState(
      presetMinutes: presetMinutes ?? this.presetMinutes,
      remainingSeconds: remainingSeconds ?? this.remainingSeconds,
      isRunning: isRunning ?? this.isRunning,
      isCompleted: isCompleted ?? this.isCompleted,
      selectedTaskId:
          clearSelectedTaskId ? null : (selectedTaskId ?? this.selectedTaskId),
      targetEndTime:
          clearTargetEndTime ? null : (targetEndTime ?? this.targetEndTime),
    );
  }
}

final focusTimerProvider =
    NotifierProvider<FocusTimerNotifier, FocusTimerState>(
  FocusTimerNotifier.new,
);

class FocusTimerNotifier extends Notifier<FocusTimerState> {
  Timer? _timer;

  @override
  FocusTimerState build() {
    ref.onDispose(_cancelTimer);

    ref.listen<AsyncValue<AuthUser?>>(authProvider, (previous, next) {
      if (next.isLoading) return;
      final prevId = previous?.value?.id;
      final nextId = next.value?.id;
      if (nextId == null || prevId != nextId) {
        resetSession();
      }
    });

    return const FocusTimerState();
  }

  void _cancelTimer() {
    _timer?.cancel();
    _timer = null;
  }

  void selectPreset(int minutes) {
    if (state.isRunning) return;
    _cancelTimer();
    state = state.copyWith(
      presetMinutes: minutes,
      remainingSeconds: minutes * 60,
      isRunning: false,
      isCompleted: false,
      clearTargetEndTime: true,
    );
  }

  void selectTask(String? taskId) {
    if (taskId == null) {
      state = state.copyWith(clearSelectedTaskId: true);
    } else {
      state = state.copyWith(selectedTaskId: taskId);
    }
  }

  void start() {
    if (state.isRunning) return;

    final secondsToRun = state.remainingSeconds <= 0
        ? state.totalSeconds
        : state.remainingSeconds;

    _cancelTimer();

    final target = DateTime.now().add(Duration(seconds: secondsToRun));
    state = state.copyWith(
      remainingSeconds: secondsToRun,
      isRunning: true,
      isCompleted: false,
      targetEndTime: target,
    );

    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _onTick());
  }

  void resume() {
    if (state.isRunning || state.remainingSeconds <= 0) return;
    start();
  }

  void pause() {
    if (!state.isRunning) return;

    final target = state.targetEndTime;
    final remaining = target == null
        ? state.remainingSeconds
        : target.difference(DateTime.now()).inSeconds.clamp(
              0,
              state.totalSeconds,
            );

    _cancelTimer();
    state = state.copyWith(
      remainingSeconds: remaining,
      isRunning: false,
      clearTargetEndTime: true,
    );
  }

  void reset() {
    _cancelTimer();
    state = state.copyWith(
      remainingSeconds: state.totalSeconds,
      isRunning: false,
      isCompleted: false,
      clearTargetEndTime: true,
    );
  }

  void startAnotherSession() {
    reset();
    start();
  }

  void resetSession() {
    _cancelTimer();
    state = const FocusTimerState();
  }

  void _onTick() {
    final target = state.targetEndTime;
    if (target == null) {
      _cancelTimer();
      return;
    }

    final remaining = target.difference(DateTime.now()).inSeconds;
    if (remaining <= 0) {
      _cancelTimer();
      state = state.copyWith(
        remainingSeconds: 0,
        isRunning: false,
        isCompleted: true,
        clearTargetEndTime: true,
      );
      return;
    }

    if (remaining != state.remainingSeconds) {
      state = state.copyWith(remainingSeconds: remaining);
    }
  }
}
