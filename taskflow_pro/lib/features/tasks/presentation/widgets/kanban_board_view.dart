import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/task_remote_data_source.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_urgency_info.dart';
import '../providers/task_provider.dart';
import '../providers/task_soap_provider.dart';
import 'task_form_sheet.dart';

class KanbanBoardView extends ConsumerStatefulWidget {
  final List<Task> tasks;

  const KanbanBoardView({
    super.key,
    required this.tasks,
  });

  @override
  ConsumerState<KanbanBoardView> createState() => _KanbanBoardViewState();
}

class _KanbanBoardViewState extends ConsumerState<KanbanBoardView> {
  String? _updatingTaskId;

  Future<void> _moveTask(Task task, TaskStatus targetStatus) async {
    if (task.id == null || task.status == targetStatus || _updatingTaskId != null) {
      return;
    }

    setState(() => _updatingTaskId = task.id);

    try {
      await ref.read(taskProvider.notifier).updateTask(
            task.copyWith(status: targetStatus),
          );
    } on TaskException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not update task status.'),
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _updatingTaskId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final todoTasks =
        widget.tasks.where((t) => t.status == TaskStatus.todo).toList();
    final inProgressTasks =
        widget.tasks.where((t) => t.status == TaskStatus.inProgress).toList();
    final doneTasks =
        widget.tasks.where((t) => t.status == TaskStatus.done).toList();

    return LayoutBuilder(
      builder: (context, constraints) {
        final columnHeight = constraints.maxHeight;

        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _KanbanColumn(
                title: 'To Do',
                targetStatus: TaskStatus.todo,
                accentColor: Theme.of(context).colorScheme.primary,
                tasks: todoTasks,
                height: columnHeight,
                updatingTaskId: _updatingTaskId,
                onMoveTask: _moveTask,
              ),
              const SizedBox(width: 12),
              _KanbanColumn(
                title: 'In Progress',
                targetStatus: TaskStatus.inProgress,
                accentColor: const Color(0xFFF59E0B),
                tasks: inProgressTasks,
                height: columnHeight,
                updatingTaskId: _updatingTaskId,
                onMoveTask: _moveTask,
              ),
              const SizedBox(width: 12),
              _KanbanColumn(
                title: 'Done',
                targetStatus: TaskStatus.done,
                accentColor: const Color(0xFF10B981),
                tasks: doneTasks,
                height: columnHeight,
                updatingTaskId: _updatingTaskId,
                onMoveTask: _moveTask,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KanbanColumn extends StatelessWidget {
  final String title;
  final TaskStatus targetStatus;
  final Color accentColor;
  final List<Task> tasks;
  final double height;
  final String? updatingTaskId;
  final Future<void> Function(Task task, TaskStatus status) onMoveTask;

  const _KanbanColumn({
    required this.title,
    required this.targetStatus,
    required this.accentColor,
    required this.tasks,
    required this.height,
    required this.updatingTaskId,
    required this.onMoveTask,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return DragTarget<Task>(
      onWillAcceptWithDetails: (details) =>
          details.data.status != targetStatus && updatingTaskId == null,
      onAcceptWithDetails: (details) => onMoveTask(details.data, targetStatus),
      builder: (context, candidateData, _) {
        final isHovered = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          width: 288,
          height: height > 120 ? height - 16 : 420,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isHovered
                ? accentColor.withValues(alpha: 0.08)
                : colorScheme.surfaceContainer,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: isHovered ? accentColor : colorScheme.outlineVariant,
              width: isHovered ? 1.5 : 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: accentColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: colorScheme.outlineVariant),
                    ),
                    child: Text(
                      '${tasks.length}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: tasks.isEmpty
                    ? Center(
                        child: Text(
                          'No tasks',
                          style: TextStyle(
                            color: colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      )
                    : ListView.separated(
                        itemCount: tasks.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final task = tasks[index];
                          final isUpdating = updatingTaskId == task.id;
                          return _KanbanTaskCard(
                            task: task,
                            isUpdating: isUpdating,
                            onMoveTask: onMoveTask,
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _KanbanTaskCard extends ConsumerWidget {
  final Task task;
  final bool isUpdating;
  final Future<void> Function(Task task, TaskStatus status) onMoveTask;

  const _KanbanTaskCard({
    required this.task,
    required this.isUpdating,
    required this.onMoveTask,
  });

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'Move to To Do';
      case TaskStatus.inProgress:
        return 'Move to In Progress';
      case TaskStatus.done:
        return 'Move to Done';
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final isDone = task.isCompleted;

    final TaskUrgencyInfo? urgencyInfo = (!isDone && task.dueDate != null)
        ? ref
            .watch(taskUrgencyProvider(TaskUrgencyQuery.fromTask(task)))
            .value
        : null;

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

    final cardContent = InkWell(
      onTap: isUpdating ? null : () => TaskFormSheet.show(context, task: task),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    task.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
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
                ),
                if (isUpdating)
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  PopupMenuButton<TaskStatus>(
                    padding: EdgeInsets.zero,
                    tooltip: 'Change status',
                    icon: Icon(
                      Icons.more_vert_rounded,
                      size: 18,
                      color: colorScheme.onSurfaceVariant,
                    ),
                    onSelected: (status) => onMoveTask(task, status),
                    itemBuilder: (_) => TaskStatus.values
                        .where((s) => s != task.status)
                        .map(
                          (status) => PopupMenuItem<TaskStatus>(
                            value: status,
                            child: Text(_statusLabel(status)),
                          ),
                        )
                        .toList(),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              task.dueDate != null
                  ? urgencyInfo != null
                      ? '${task.category} • ${_formatDate(task.dueDate!)} • ${urgencyInfo.daysLabel}'
                      : '${task.category} • ${_formatDate(task.dueDate!)}'
                  : task.category,
              style: TextStyle(
                fontSize: 12,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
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
                if (urgencyInfo != null)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colorScheme.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      urgencyInfo.urgency,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: colorScheme.primary,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );

    if (isUpdating) return cardContent;

    return LongPressDraggable<Task>(
      data: task,
      feedback: Material(
        color: Colors.transparent,
        child: SizedBox(
          width: 264,
          child: Opacity(opacity: 0.92, child: cardContent),
        ),
      ),
      childWhenDragging: Opacity(opacity: 0.35, child: cardContent),
      child: cardContent,
    );
  }
}
