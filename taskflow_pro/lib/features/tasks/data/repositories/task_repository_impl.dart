import 'package:dio/dio.dart';

import '../../domain/entities/task.dart';
import '../../domain/repositories/task_repository.dart';
import '../datasources/task_remote_data_source.dart';
import '../models/task_model.dart';

class TaskRepositoryImpl implements TaskRepository {
  final TaskRemoteDataSource remoteDataSource;

  TaskRepositoryImpl({
    required this.remoteDataSource,
  });

  @override
  Future<List<Task>> getAllTasks() async {
    return await remoteDataSource.getAllTasks();
  }

  @override
  Future<Task?> getTaskById(String id) async {
    try {
      return await remoteDataSource.getTaskById(id);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        return null;
      }
      rethrow;
    }
  }

  @override
  Future<Task> createTask(Task task) async {
    return await remoteDataSource.createTask(_toModel(task));
  }

  @override
  Future<Task> updateTask(String id, Task task) async {
    return await remoteDataSource.updateTask(id, _toModel(task));
  }

  @override
  Future<void> deleteTask(String id) async {
    await remoteDataSource.deleteTask(id);
  }

  TaskModel _toModel(Task task) {
    return TaskModel(
      id: task.id,
      title: task.title,
      description: task.description,
      category: task.category,
      priority: task.priority,
      status: task.status,
      dueDate: task.dueDate,
      createdAt: task.createdAt,
      updatedAt: task.updatedAt,
    );
  }
}