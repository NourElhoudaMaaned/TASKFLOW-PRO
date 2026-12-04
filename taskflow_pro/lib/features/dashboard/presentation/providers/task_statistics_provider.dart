
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../tasks/domain/entities/task.dart';
import '../../../tasks/presentation/providers/task_provider.dart';

class TaskStatistics {
  final int total;
  final int todo;
  final int inProgress;
  final int completed;

  const TaskStatistics({
    required this.total,
    required this.todo,
    required this.inProgress,
    required this.completed,
  });

  double get completionRate {
    if (total == 0) return 0;
    return completed / total;
  }
}

final taskStatisticsProvider = Provider<TaskStatistics>((ref) {
  final tasks = ref.watch(taskProvider).value ?? const [];

  return TaskStatistics(
    total: tasks.length,
    todo: tasks.where((task) => task.status == TaskStatus.todo).length,
    inProgress: tasks
        .where((task) => task.status == TaskStatus.inProgress)
        .length,
    completed:
        tasks.where((task) => task.status == TaskStatus.done).length,
  );
});
