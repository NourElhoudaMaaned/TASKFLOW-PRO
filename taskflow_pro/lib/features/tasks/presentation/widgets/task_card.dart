
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';
import '../../domain/entities/task_urgency_info.dart';
import '../providers/task_soap_provider.dart';

class TaskCard extends ConsumerWidget {
  final Task task;
  final ValueChanged<bool?> onChanged;
  final VoidCallback? onTap;

  const TaskCard({
    super.key,
    required this.task,
    required this.onChanged,
    this.onTap,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  (Color bg, Color fg) _priorityColors(
    TaskPriority priority,
    bool isDark,
  ) {
    if (isDark) {
      return switch (priority) {
        TaskPriority.high => (
            const Color(0xFFEF4444).withValues(alpha: 0.18),
            const Color(0xFFFCA5A5),
          ),
        TaskPriority.medium => (
            const Color(0xFFF59E0B).withValues(alpha: 0.18),
            const Color(0xFFFCD34D),
          ),
        TaskPriority.low => (
            const Color(0xFF10B981).withValues(alpha: 0.18),
            const Color(0xFF6EE7B7),
          ),
      };
    }

    return switch (priority) {
      TaskPriority.high => (const Color(0xFFFEE2E2), const Color(0xFFB91C1C)),
      TaskPriority.medium => (const Color(0xFFFEF3C7), const Color(0xFFB45309)),
      TaskPriority.low => (const Color(0xFFDCFCE7), const Color(0xFF15803D)),
    };
  }

  (Color bg, Color fg) _urgencyColors(String urgency, bool isDark) {
    if (isDark) {
      switch (urgency.toUpperCase()) {
        case 'OVERDUE':
          return (
            const Color(0xFFEF4444).withValues(alpha: 0.2),
            const Color(0xFFFCA5A5),
          );
        case 'CRITICAL':
          return (
            const Color(0xFFF97316).withValues(alpha: 0.2),
            const Color(0xFFFDBA74),
          );
        case 'URGENT':
          return (
            const Color(0xFFF59E0B).withValues(alpha: 0.2),
            const Color(0xFFFCD34D),
          );
        case 'HIGH':
          return (
            const Color(0xFF6366F1).withValues(alpha: 0.22),
            const Color(0xFFA5B4FC),
          );
        case 'MEDIUM':
          return (
            const Color(0xFF0EA5E9).withValues(alpha: 0.2),
            const Color(0xFF7DD3FC),
          );
        case 'LOW':
        default:
          return (
            const Color(0xFF94A3B8).withValues(alpha: 0.18),
            const Color(0xFFCBD5E1),
          );
      }
    }

    switch (urgency.toUpperCase()) {
      case 'OVERDUE':
        return (const Color(0xFFFEE2E2), const Color(0xFFB91C1C));
      case 'CRITICAL':
        return (const Color(0xFFFFEDD5), const Color(0xFFC2410C));
      case 'URGENT':
        return (const Color(0xFFFEF3C7), const Color(0xFFB45309));
      case 'HIGH':
        return (const Color(0xFFE0E7FF), const Color(0xFF4338CA));
      case 'MEDIUM':
        return (const Color(0xFFE0F2FE), const Color(0xFF0369A1));
      case 'LOW':
      default:
        return (const Color(0xFFF1F5F9), const Color(0xFF475569));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    final bool isDone = task.isCompleted;
    final TaskUrgencyInfo? urgencyInfo =
        (!isDone && task.dueDate != null)
            ? ref
                .watch(
                  taskUrgencyProvider(TaskUrgencyQuery.fromTask(task)),
                )
                .value
            : null;

    final String priority = task.priority.name.toUpperCase();
    final (priorityBackground, priorityForeground) =
        _priorityColors(task.priority, isDark);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: colorScheme.outlineVariant,
          ),
        ),
        child: Row(
          children: [
            Checkbox(
              value: isDone,
              activeColor: colorScheme.primary,
              onChanged: onChanged,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                      decoration: isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      color: isDone
                          ? colorScheme.onSurfaceVariant
                          : colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    task.dueDate != null
                        ? urgencyInfo != null
                            ? '${task.category} • ${_formatDate(task.dueDate!)} • ${urgencyInfo.daysLabel}'
                            : '${task.category} • ${_formatDate(task.dueDate!)}'
                        : task.category,
                    style: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: priorityBackground,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    priority,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: priorityForeground,
                    ),
                  ),
                ),
                if (urgencyInfo != null) ...[
                  const SizedBox(height: 6),
                  Builder(
                    builder: (_) {
                      final (bg, fg) =
                          _urgencyColors(urgencyInfo.urgency, isDark);
                      return Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          urgencyInfo.urgency,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: fg,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
