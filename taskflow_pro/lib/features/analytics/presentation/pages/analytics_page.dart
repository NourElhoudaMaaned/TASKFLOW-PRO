import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/presentation/providers/task_statistics_provider.dart';
import '../../../dashboard/presentation/widgets/stat_card.dart';
import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_provider.dart';
import '../../../tasks/presentation/providers/task_soap_provider.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  double _ratio(int count, int total) {
    if (total <= 0) return 0.0;
    return count / total;
  }

  DateTime _normalizeDate(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  Future<void> _refresh(WidgetRef ref) {
    ref.invalidate(taskUrgencyProvider);
    return ref.read(taskProvider.notifier).loadTasks();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final taskState = ref.watch(taskProvider);
    final statistics = ref.watch(taskStatisticsProvider);
    final tasks = taskState.value ?? const <Task>[];

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final nextWeek = today.add(const Duration(days: 7));

    final highCount =
        tasks.where((t) => t.priority == TaskPriority.high).length;
    final mediumCount =
        tasks.where((t) => t.priority == TaskPriority.medium).length;
    final lowCount =
        tasks.where((t) => t.priority == TaskPriority.low).length;

    int overdueCount = 0;
    int dueTodayCount = 0;
    int upcomingWeekCount = 0;
    int noDueDateCount = 0;

    final categoryCounts = <String, int>{};

    for (final task in tasks) {
      final category =
          task.category.trim().isEmpty ? 'General' : task.category.trim();
      categoryCounts[category] = (categoryCounts[category] ?? 0) + 1;

      if (!task.isCompleted) {
        if (task.dueDate == null) {
          noDueDateCount++;
        } else {
          final due = _normalizeDate(task.dueDate!);
          if (due.isBefore(today)) {
            overdueCount++;
          } else if (due == today) {
            dueTodayCount++;
          } else if (!due.isAfter(nextWeek)) {
            upcomingWeekCount++;
          }
        }
      }
    }

    final sortedCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Analytics',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => _refresh(ref),
          ),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(
              parent: BouncingScrollPhysics(),
            ),
            padding: const EdgeInsets.all(20),
            children: [
              if (taskState.isLoading && !taskState.hasValue)
                const Padding(
                  padding: EdgeInsets.all(36),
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
                        onPressed: () => _refresh(ref),
                        icon: const Icon(Icons.refresh_rounded),
                        label: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              else ...[
                _CompletionRingCard(statistics: statistics),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: StatCard(
                        title: 'Total',
                        value: '${statistics.total}',
                        icon: Icons.list_alt_rounded,
                        color: colorScheme.primary,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: StatCard(
                        title: 'Pending',
                        value: '${statistics.todo + statistics.inProgress}',
                        icon: Icons.pending_actions_rounded,
                        color: const Color(0xFFF59E0B),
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
                const SizedBox(height: 20),
                _SectionCard(
                  title: 'Status Distribution',
                  child: Column(
                    children: [
                      _DistributionBarRow(
                        label: 'To Do',
                        count: statistics.todo,
                        ratio: _ratio(statistics.todo, statistics.total),
                        color: const Color(0xFFF59E0B),
                      ),
                      const SizedBox(height: 12),
                      _DistributionBarRow(
                        label: 'In Progress',
                        count: statistics.inProgress,
                        ratio: _ratio(statistics.inProgress, statistics.total),
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(height: 12),
                      _DistributionBarRow(
                        label: 'Done',
                        count: statistics.completed,
                        ratio: _ratio(statistics.completed, statistics.total),
                        color: const Color(0xFF10B981),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Priority Distribution',
                  child: Column(
                    children: [
                      _DistributionBarRow(
                        label: 'High',
                        count: highCount,
                        ratio: _ratio(highCount, statistics.total),
                        color: const Color(0xFFEF4444),
                      ),
                      const SizedBox(height: 12),
                      _DistributionBarRow(
                        label: 'Medium',
                        count: mediumCount,
                        ratio: _ratio(mediumCount, statistics.total),
                        color: const Color(0xFFF59E0B),
                      ),
                      const SizedBox(height: 12),
                      _DistributionBarRow(
                        label: 'Low',
                        count: lowCount,
                        ratio: _ratio(lowCount, statistics.total),
                        color: const Color(0xFF10B981),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                _SectionCard(
                  title: 'Schedule & Deadline Insights',
                  child: Column(
                    children: [
                      _InsightRow(
                        icon: Icons.warning_amber_rounded,
                        label: 'Overdue (pending)',
                        value: '$overdueCount',
                        color: const Color(0xFFEF4444),
                      ),
                      const Divider(height: 20),
                      _InsightRow(
                        icon: Icons.today_rounded,
                        label: 'Due Today',
                        value: '$dueTodayCount',
                        color: const Color(0xFFF59E0B),
                      ),
                      const Divider(height: 20),
                      _InsightRow(
                        icon: Icons.date_range_rounded,
                        label: 'Upcoming (next 7 days)',
                        value: '$upcomingWeekCount',
                        color: colorScheme.primary,
                      ),
                      const Divider(height: 20),
                      _InsightRow(
                        icon: Icons.event_busy_outlined,
                        label: 'Without Due Date',
                        value: '$noDueDateCount',
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
                if (sortedCategories.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _SectionCard(
                    title: 'Categories',
                    child: Column(
                      children: sortedCategories
                          .take(5)
                          .map(
                            (entry) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _DistributionBarRow(
                                label: entry.key,
                                count: entry.value,
                                ratio: _ratio(entry.value, statistics.total),
                                color: colorScheme.primary,
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],
                if (tasks.isEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Center(
                      child: Text(
                        'Create tasks to see detailed analytics.',
                        style: TextStyle(color: colorScheme.onSurfaceVariant),
                      ),
                    ),
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _CompletionRingCard extends StatelessWidget {
  final TaskStatistics statistics;

  const _CompletionRingCard({required this.statistics});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final rate = statistics.completionRate;
    final remaining = statistics.total - statistics.completed;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: rate),
            duration: const Duration(milliseconds: 550),
            curve: Curves.easeOutCubic,
            builder: (_, value, _) {
              return SizedBox(
                width: 92,
                height: 92,
                child: CustomPaint(
                  painter: _RingPainter(
                    progress: value,
                    trackColor: colorScheme.surfaceContainer,
                    progressColor: colorScheme.primary,
                  ),
                  child: Center(
                    child: Text(
                      '${(value * 100).round()}%',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Completion Rate',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${statistics.completed} completed • $remaining remaining',
                  style: TextStyle(
                    fontSize: 13,
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  final Color trackColor;
  final Color progressColor;

  const _RingPainter({
    required this.progress,
    required this.trackColor,
    required this.progressColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 10.0;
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
  bool shouldRepaint(covariant _RingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final Widget child;

  const _SectionCard({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }
}

class _DistributionBarRow extends StatelessWidget {
  final String label;
  final int count;
  final double ratio;
  final Color color;

  const _DistributionBarRow({
    required this.label,
    required this.count,
    required this.ratio,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final percentage = (ratio * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
            Text(
              '$count ($percentage%)',
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 8,
            backgroundColor: colorScheme.surfaceContainer,
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}

class _InsightRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _InsightRow({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: colorScheme.onSurface,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.bold,
            color: colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}
