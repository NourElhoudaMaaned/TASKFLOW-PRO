
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_provider.dart';
import '../../../focus/presentation/pages/focus_page.dart';
import '../../../focus/presentation/providers/focus_timer_provider.dart';
import '../../../tasks/data/datasources/task_remote_data_source.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/providers/task_soap_provider.dart';
import '../../../tasks/presentation/widgets/task_card.dart';
import '../../../tasks/presentation/widgets/task_form_sheet.dart';
import '../providers/task_statistics_provider.dart';
import '../widgets/stat_card.dart';

class DashboardPage extends ConsumerWidget {
  final VoidCallback? onOpenTasks;

  const DashboardPage({
    super.key,
    this.onOpenTasks,
  });

  Future<void> _logout(WidgetRef ref) async {
    await ref.read(authProvider.notifier).logout();
  }

  Future<void> _toggleTask(
    BuildContext context,
    WidgetRef ref,
    Task task,
    bool isCompleted,
  ) async {
    try {
      await ref
          .read(taskProvider.notifier)
          .toggleTaskStatus(task, isCompleted);
    } on TaskException catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update task status.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final authUser = ref.watch(authProvider).value;
    final taskState = ref.watch(taskProvider);
    final statistics = ref.watch(taskStatisticsProvider);

    final allTasks = taskState.value ?? const <Task>[];
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final deadlineTasks = allTasks
        .where((task) => !task.isCompleted && task.dueDate != null)
        .toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));

    final todayDeadlines = deadlineTasks
        .where((task) => !task.dueDate!.isAfter(today))
        .take(3)
        .toList();

    final upcomingDeadlines = deadlineTasks
        .where((task) => task.dueDate!.isAfter(today))
        .take(3)
        .toList();

    final priorityHighlights = allTasks
        .where(
          (task) =>
              !task.isCompleted &&
              (task.priority == TaskPriority.high ||
                  (task.dueDate != null && !task.dueDate!.isAfter(today))),
        )
        .take(3)
        .toList();

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        title: Row(
          children: [
            Icon(
              Icons.task_alt_rounded,
              color: colorScheme.primary,
              size: 30,
            ),
            const SizedBox(width: 9),
            Text(
              'TASKFLOW PRO',
              style: TextStyle(
                color: colorScheme.onSurface,
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Logout',
            icon: Icon(
              Icons.logout_rounded,
              color: colorScheme.onSurfaceVariant,
            ),
            onPressed: () => _logout(ref),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () {
            ref.invalidate(taskUrgencyProvider);
            return ref.read(taskProvider.notifier).loadTasks();
          },
          child: ListView(
            primary: true,
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20),
            children: [
              Text(
                'Hello, ${authUser?.username.isNotEmpty == true ? authUser!.username : 'welcome back'}!',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                authUser?.email ?? 'User',
                style: TextStyle(
                  color: colorScheme.onSurfaceVariant,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 20),

              _buildProgressCard(context, statistics),

              const SizedBox(height: 24),

              Text(
                'Overview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'Total Tasks',
                      value: '${statistics.total}',
                      icon: Icons.list_alt_rounded,
                      color: colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'To Do',
                      value: '${statistics.todo}',
                      icon: Icons.radio_button_unchecked_rounded,
                      color: const Color(0xFFF59E0B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: StatCard(
                      title: 'In Progress',
                      value: '${statistics.inProgress}',
                      icon: Icons.timelapse_rounded,
                      color: colorScheme.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: StatCard(
                      title: 'Completed',
                      value: '${statistics.completed}',
                      icon: Icons.check_circle_outline_rounded,
                      color: const Color(0xFF10B981),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              Text(
                'Quick Actions',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface,
                ),
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.add_task_rounded,
                      label: 'New Task',
                      color: colorScheme.primary,
                      onTap: () => TaskFormSheet.show(context),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _QuickActionButton(
                      icon: Icons.view_kanban_outlined,
                      label: 'Open Tasks',
                      color: colorScheme.secondary,
                      onTap: onOpenTasks,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Consumer(
                      builder: (context, ref, _) {
                        final focusState = ref.watch(focusTimerProvider);
                        return _QuickActionButton(
                          icon: Icons.timer_outlined,
                          label: focusState.isRunning
                              ? 'Focus ${focusState.formattedTime}'
                              : 'Focus Mode',
                          color: const Color(0xFF10B981),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const FocusPage(),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              if (taskState.isLoading && !taskState.hasValue)
                const Padding(
                  padding: EdgeInsets.all(28),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (taskState.hasError && !taskState.hasValue)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Text(
                        taskState.error.toString(),
                        textAlign: TextAlign.center,
                        style: TextStyle(color: colorScheme.error),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: () {
                          ref.read(taskProvider.notifier).loadTasks();
                        },
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else ...[
                _buildSectionHeader(
                  context,
                  title: 'Today & Overdue',
                  count: todayDeadlines.length,
                ),
                const SizedBox(height: 10),
                if (todayDeadlines.isEmpty)
                  _EmptySectionCard(
                    message: 'Nothing due today or overdue.',
                    icon: Icons.event_available_rounded,
                  )
                else
                  ...todayDeadlines.map(
                    (task) => TaskCard(
                      task: task,
                      onTap: () => TaskFormSheet.show(context, task: task),
                      onChanged: (value) {
                        if (value == null || task.id == null) return;
                        _toggleTask(context, ref, task, value);
                      },
                    ),
                  ),

                const SizedBox(height: 20),

                _buildSectionHeader(
                  context,
                  title: 'Upcoming Deadlines',
                  count: upcomingDeadlines.length,
                ),
                const SizedBox(height: 10),
                if (upcomingDeadlines.isEmpty)
                  _EmptySectionCard(
                    message: 'No upcoming deadlines scheduled.',
                    icon: Icons.calendar_today_outlined,
                  )
                else
                  ...upcomingDeadlines.map(
                    (task) => TaskCard(
                      task: task,
                      onTap: () => TaskFormSheet.show(context, task: task),
                      onChanged: (value) {
                        if (value == null || task.id == null) return;
                        _toggleTask(context, ref, task, value);
                      },
                    ),
                  ),

                const SizedBox(height: 20),

                _buildSectionHeader(
                  context,
                  title: 'Priority & Urgency Highlights',
                  count: priorityHighlights.length,
                ),
                const SizedBox(height: 10),
                if (priorityHighlights.isEmpty)
                  _EmptySectionCard(
                    message: 'No high-priority or urgent tasks pending.',
                    icon: Icons.verified_outlined,
                  )
                else
                  ...priorityHighlights.map(
                    (task) => TaskCard(
                      task: task,
                      onTap: () => TaskFormSheet.show(context, task: task),
                      onChanged: (value) {
                        if (value == null || task.id == null) return;
                        _toggleTask(context, ref, task, value);
                      },
                    ),
                  ),
              ],

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => TaskFormSheet.show(context),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        tooltip: 'New Task',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context, {
    required String title,
    required int count,
  }) {
    final colorScheme = Theme.of(context).colorScheme;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
        Text(
          '$count',
          style: TextStyle(
            color: colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressCard(
    BuildContext context,
    TaskStatistics statistics,
  ) {
    final colorScheme = Theme.of(context).colorScheme;
    final progress = statistics.completionRate;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primary,
            colorScheme.secondary,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Your productivity',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${statistics.completed} of ${statistics.total} tasks completed',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: progress),
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeOutCubic,
            builder: (_, animatedProgress, _) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: LinearProgressIndicator(
                      value: animatedProgress,
                      minHeight: 10,
                      backgroundColor: Colors.white30,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '${(animatedProgress * 100).round()}% completed',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptySectionCard extends StatelessWidget {
  final String message;
  final IconData icon;

  const _EmptySectionCard({
    required this.message,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20, color: colorScheme.onSurfaceVariant),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
