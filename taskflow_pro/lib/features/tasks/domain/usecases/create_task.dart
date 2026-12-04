
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class CreateTask {
  final TaskRepository repository;

  const CreateTask(this.repository);

  Future<Task> call(Task task) {
    return repository.createTask(task);
  }
}
