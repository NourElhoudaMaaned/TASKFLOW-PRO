
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';
import 'task_provider.dart';

enum TaskFilter {
  all,
  todo,
  inProgress,
  done,
}

final taskFilterProvider =
    NotifierProvider<TaskFilterNotifier, TaskFilter>(
  TaskFilterNotifier.new,
);

class TaskFilterNotifier extends Notifier<TaskFilter> {
  @override
  TaskFilter build() => TaskFilter.all;

  void setFilter(TaskFilter filter) {
    state = filter;
  }
}

final taskSearchQueryProvider =
    NotifierProvider<TaskSearchNotifier, String>(
  TaskSearchNotifier.new,
);

class TaskSearchNotifier extends Notifier<String> {
  @override
  String build() => '';

  void setQuery(String query) {
    state = query;
  }

  void clear() {
    state = '';
  }
}

final taskPriorityFilterProvider =
    NotifierProvider<TaskPriorityFilterNotifier, TaskPriority?>(
  TaskPriorityFilterNotifier.new,
);

class TaskPriorityFilterNotifier extends Notifier<TaskPriority?> {
  @override
  TaskPriority? build() => null;

  void setPriority(TaskPriority? priority) {
    state = priority;
  }
}

final filteredTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskProvider).value ?? const [];
  final filter = ref.watch(taskFilterProvider);
  final priorityFilter = ref.watch(taskPriorityFilterProvider);
  final query = ref.watch(taskSearchQueryProvider).trim().toLowerCase();

  return tasks.where((task) {
    final matchesFilter = switch (filter) {
      TaskFilter.all => true,
      TaskFilter.todo => task.status == TaskStatus.todo,
      TaskFilter.inProgress => task.status == TaskStatus.inProgress,
      TaskFilter.done => task.status == TaskStatus.done,
    };

    final matchesPriority =
        priorityFilter == null || task.priority == priorityFilter;

    final matchesSearch =
        task.title.toLowerCase().contains(query) ||
        task.description.toLowerCase().contains(query) ||
        task.category.toLowerCase().contains(query);

    return matchesFilter && matchesPriority && matchesSearch;
  }).toList();
});
