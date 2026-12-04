
import '../entities/task.dart';

abstract class TaskRepository {
  /// Retrieve all tasks belonging to the authenticated user.
  Future<List<Task>> getAllTasks();

  /// Retrieve one task using its ID.
  Future<Task?> getTaskById(String id);

  /// Create a new task.
  Future<Task> createTask(Task task);

  /// Update an existing task.
  Future<Task> updateTask(String id, Task task);

  /// Delete a task using its ID.
  Future<void> deleteTask(String id);
}
