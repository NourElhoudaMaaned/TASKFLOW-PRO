import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tasks/data/datasources/task_remote_data_source.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../providers/focus_timer_provider.dart';

class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  bool _isCompletingTask = false;

  Task? _resolveSelectedTask(List<Task> tasks, String? selectedTaskId) {
    if (selectedTaskId == null) return null;
    for (final task in tasks) {
      if (task.id == selectedTaskId && !task.isCompleted) {
        return task;
      }
    }
    return null;
  }

  Future<void> _markTaskCompleted(Task task) async {
    if (_isCompletingTask || task.id == null) return;

    final latestTasks = ref.read(taskProvider).value ?? const <Task>[];
    final latestTask = _resolveSelectedTask(latestTasks, task.id);
    if (latestTask == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Task is no longer pending or unavailable.'),
          ),
        );
      }
      return;
    }

    setState(() => _isCompletingTask = true);

    try {
      await ref
          .read(taskProvider.notifier)
          .toggleTaskStatus(latestTask, true);

      ref.read(focusTimerProvider.notifier).selectTask(null);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Completed "${latestTask.title}".'),
          ),
        );
      }
    } on TaskException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not complete task.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isCompletingTask = false);
      }
    }
  }

  Future<void> _openTaskPicker(List<Task> pendingTasks) async {
    final timerState = ref.read(focusTimerProvider);
    final selectedId = await showModalBottomSheet<String?>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Theme.of(context).colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) {
        final colorScheme = Theme.of(sheetContext).colorScheme;
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Select Focus Task',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: Icon(
                    Icons.self_improvement_rounded,
                    color: colorScheme.primary,
                  ),
                  title: const Text('Free Focus (No specific task)'),
                  trailing: timerState.selectedTaskId == null
                      ? Icon(Icons.check_rounded, color: colorScheme.primary)
                      : null,
                  onTap: () => Navigator.of(sheetContext).pop(''),
                ),
                if (pendingTasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Text(
                      'No pending tasks available.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: colorScheme.onSurfaceVariant),
                    ),
                  )
                else
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 320),
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: pendingTasks.length,
                      itemBuilder: (_, index) {
                        final task = pendingTasks[index];
                        final isSelected = task.id == timerState.selectedTaskId;
                        return ListTile(
                          leading: Icon(
                            Icons.radio_button_unchecked_rounded,
                            color: colorScheme.onSurfaceVariant,
                          ),
                          title: Text(
                            task.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          subtitle: Text(
                            '${task.category} • ${task.priority.name.toUpperCase()}',
                          ),
                          trailing: isSelected
                              ? Icon(
                                  Icons.check_rounded,
                                  color: colorScheme.primary,
                                )
                              : null,
                          onTap: () => Navigator.of(sheetContext).pop(task.id),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (!mounted || selectedId == null) return;

    ref.read(focusTimerProvider.notifier).selectTask(
          selectedId.isEmpty ? null : selectedId,
        );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final timerState = ref.watch(focusTimerProvider);
    final timerNotifier = ref.read(focusTimerProvider.notifier);

    final allTasks = ref.watch(taskProvider).value ?? const <Task>[];
    final pendingTasks = allTasks.where((t) => !t.isCompleted).toList();
    final selectedTask = _resolveSelectedTask(
      allTasks,
      timerState.selectedTaskId,
    );

    final String statusLabel = timerState.isCompleted
        ? 'Session Complete'
        : timerState.isRunning
            ? 'Focusing'
            : timerState.isPaused
                ? 'Paused'
                : 'Ready';

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Focus Mode',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            if (timerState.isCompleted) ...[
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: const Color(0xFF10B981).withValues(alpha: 0.4),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.celebration_rounded,
                          color: Color(0xFF10B981),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Focus session complete!',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: colorScheme.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Great work finishing your ${timerState.presetMinutes}-minute session.',
                      style: TextStyle(
                        fontSize: 13,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: timerNotifier.startAnotherSession,
                            icon: const Icon(Icons.replay_rounded),
                            label: const Text('Start Another'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        OutlinedButton(
                          onPressed: timerNotifier.reset,
                          child: const Text('Reset'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
            SegmentedButton<int>(
              segments: FocusTimerState.presets
                  .map(
                    (minutes) => ButtonSegment<int>(
                      value: minutes,
                      label: Text('$minutes min'),
                      icon: const Icon(Icons.timer_outlined),
                    ),
                  )
                  .toList(),
              selected: {timerState.presetMinutes},
              onSelectionChanged: timerState.isRunning
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        timerNotifier.selectPreset(selection.first);
                      }
                    },
            ),
            const SizedBox(height: 28),
            Center(
              child: SizedBox(
                width: 240,
                height: 240,
                child: CustomPaint(
                  painter: _CountdownRingPainter(
                    progress: timerState.progress,
                    trackColor: colorScheme.surfaceContainer,
                    progressColor: timerState.isCompleted
                        ? const Color(0xFF10B981)
                        : colorScheme.primary,
                  ),
                  child: Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timerState.formattedTime,
                          style: TextStyle(
                            fontSize: 44,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                            color: colorScheme.onSurface,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          statusLabel,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: timerState.isCompleted
                                ? const Color(0xFF10B981)
                                : colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (timerState.isRunning)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: timerNotifier.pause,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.pause_rounded),
                      label: const Text('Pause'),
                    ),
                  )
                else if (timerState.isPaused)
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: timerNotifier.resume,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Resume'),
                    ),
                  )
                else
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: timerNotifier.start,
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                      ),
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: Text(
                        timerState.isCompleted ? 'Start Again' : 'Start Focus',
                      ),
                    ),
                  ),
                const SizedBox(width: 12),
                OutlinedButton.icon(
                  onPressed: timerState.isIdle ? null : timerNotifier.reset,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      vertical: 15,
                      horizontal: 18,
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('Reset'),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Focus Task',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _openTaskPicker(pendingTasks),
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: Text(selectedTask == null ? 'Choose Task' : 'Change'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (selectedTask == null)
              InkWell(
                onTap: () => _openTaskPicker(pendingTasks),
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: colorScheme.surface,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.self_improvement_rounded,
                        color: colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Free Focus',
                              style: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              pendingTasks.isEmpty
                                  ? 'No pending tasks available.'
                                  : 'Tap to link a pending task.',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(
                        Icons.chevron_right_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              )
            else
              _SelectedFocusTaskCard(
                task: selectedTask,
                isDark: isDark,
                isCompleting: _isCompletingTask,
                onComplete: () => _markTaskCompleted(selectedTask),
              ),
          ],
        ),
      ),
    );
  }
}

class _SelectedFocusTaskCard extends StatelessWidget {
  final Task task;
  final bool isDark;
  final bool isCompleting;
  final VoidCallback onComplete;

  const _SelectedFocusTaskCard({
    required this.task,
    required this.isDark,
    required this.isCompleting,
    required this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    final (priorityBg, priorityFg) = switch (task.priority) {
      TaskPriority.high => isDark
          ? (
              const Color(0xFFEF4444).withValues(alpha: 0.18),
              const Color(0xFFFCA5A5),
            )
          : (const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
      TaskPriority.medium => isDark
          ? (
              const Color(0xFFF59E0B).withValues(alpha: 0.18),
              const Color(0xFFFCD34D),
            )
          : (const Color(0xFFFEF3C7), const Color(0xFFB45309)),
      TaskPriority.low => isDark
          ? (
              const Color(0xFF10B981).withValues(alpha: 0.18),
              const Color(0xFF6EE7B7),
            )
          : (const Color(0xFFDCFCE7), const Color(0xFF15803D)),
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: priorityBg,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  task.priority.name.toUpperCase(),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: priorityFg,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            task.category,
            style: TextStyle(
              fontSize: 13,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.tonalIcon(
            onPressed: isCompleting ? null : onComplete,
            icon: isCompleting
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.check_circle_outline_rounded),
            label: const Text('Mark Task Completed'),
          ),
        ],
      ),
    );
  }
}

class _CountdownRingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _CountdownRingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _CountdownRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
