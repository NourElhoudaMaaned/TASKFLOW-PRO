import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/injection_container.dart';
import '../../../auth/presentation/providers/auth_provider.dart';
import '../../domain/entities/task.dart';

final taskProvider =
    AsyncNotifierProvider<TaskNotifier, List<Task>>(
  TaskNotifier.new,
);

class TaskNotifier extends AsyncNotifier<List<Task>> {
  @override
  Future<List<Task>> build() async {
    final authUser = ref.watch(authProvider).value;
    if (authUser == null) {
      return [];
    }

    return InjectionContainer.getAllTasks();
  }

  Future<void> loadTasks() async {
    final authUser = ref.read(authProvider).value;
    if (authUser == null) {
      state = const AsyncData([]);
      return;
    }

    state = const AsyncLoading();

    state = await AsyncValue.guard(
      () => InjectionContainer.getAllTasks(),
    );
  }

  Future<void> addTask(Task task) async {
    final newTask =
        await InjectionContainer.createTask(task);

    final currentTasks = state.value ?? [];

    state = AsyncData([
      newTask,
      ...currentTasks,
    ]);
  }

  Future<void> updateTask(Task task) async {
    if (task.id == null) {
      throw ArgumentError('Task ID is required.');
    }

    final updatedTask =
        await InjectionContainer.updateTask(
      task.id!,
      task,
    );

    final currentTasks = state.value ?? [];

    state = AsyncData(
      currentTasks.map((item) {
        return item.id == updatedTask.id
            ? updatedTask
            : item;
      }).toList(),
    );
  }

  Future<void> toggleTaskStatus(Task task, bool isCompleted) async {
    final updated = task.copyWith(
      status: isCompleted ? TaskStatus.done : TaskStatus.todo,
    );

    await updateTask(updated);
  }

  Future<void> deleteTask(String id) async {
    await InjectionContainer.deleteTask(id);

    final currentTasks = state.value ?? [];

    state = AsyncData(
      currentTasks
          .where((task) => task.id != id)
          .toList(),
    );
  }
}