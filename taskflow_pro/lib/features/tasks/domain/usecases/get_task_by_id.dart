
import '../entities/task.dart';
import '../repositories/task_repository.dart';

class GetTaskById {
  final TaskRepository repository;

  const GetTaskById(this.repository);

  Future<Task?> call(String id) {
    return repository.getTaskById(id);
  }
}
