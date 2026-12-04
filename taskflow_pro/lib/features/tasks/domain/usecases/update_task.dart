
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class UpdateTask {
  final TaskRepository repository;

  const UpdateTask(this.repository);

  Future<Task> call(String id, Task task) {
    return repository.updateTask(id, task);
  }
}
