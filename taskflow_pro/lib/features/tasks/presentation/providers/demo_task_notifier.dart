
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';
import 'demo_tasks_provider.dart';

final demoTaskNotifierProvider =
    NotifierProvider<DemoTaskNotifier, List<Task>>(
  DemoTaskNotifier.new,
);

class DemoTaskNotifier extends Notifier<List<Task>> {
  @override
  List<Task> build() {
    return ref.watch(demoTasksProvider);
  }

  void toggleTask(String id, bool isCompleted) {
    state = state.map((task) {
      if (task.id != id) return task;

      return task.copyWith(
        status: isCompleted
            ? TaskStatus.done
            : TaskStatus.todo,
      );
    }).toList();
  }

  void updateTaskStatus(String id, TaskStatus status) {
    state = state.map((task) {
      if (task.id != id) return task;

      return task.copyWith(status: status);
    }).toList();
  }
}
