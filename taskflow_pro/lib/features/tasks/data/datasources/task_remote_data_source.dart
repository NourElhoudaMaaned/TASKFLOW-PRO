
import 'package:dio/dio.dart';

import '../models/task_model.dart';
import '../../../../core/constants/api_constants.dart';

class TaskException implements Exception {
  final String message;
  final int? statusCode;

  const TaskException(this.message, {this.statusCode});

  @override
  String toString() => message;
}

class TaskRemoteDataSource {
  final Dio dio;

  TaskRemoteDataSource({
    required this.dio,
  });

  // GET /tasks
  Future<List<TaskModel>> getAllTasks() async {
    try {
      final response = await dio.get(
        ApiConstants.tasksEndpoint,
      );

      final dynamic responseData = response.data;

      List<dynamic> items;

      if (responseData is List) {
        items = responseData;
      } else if (responseData is Map<String, dynamic>) {
        final dynamic data =
            responseData['tasks'] ?? responseData['data'];

        if (data is List) {
          items = data;
        } else {
          throw const FormatException(
            'Invalid tasks response format.',
          );
        }
      } else {
        throw const FormatException(
          'Unexpected tasks response.',
        );
      }

      return items
          .map(
            (item) => TaskModel.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          )
          .toList();
    } on DioException catch (e) {
      throw TaskException(
        _extractErrorMessage(e, 'Could not load tasks.'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  // GET /tasks/{id}
  Future<TaskModel> getTaskById(String id) async {
    try {
      final response = await dio.get(
        '${ApiConstants.tasksEndpoint}/$id',
      );

      if (response.data is! Map) {
        throw const FormatException(
          'Invalid task response format.',
        );
      }

      return TaskModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        rethrow;
      }
      throw TaskException(
        _extractErrorMessage(e, 'Could not retrieve task.'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  // POST /tasks
  Future<TaskModel> createTask(TaskModel task) async {
    try {
      final response = await dio.post(
        ApiConstants.tasksEndpoint,
        data: task.toJson(),
      );

      if (response.data is! Map) {
        throw const FormatException(
          'Invalid created task response.',
        );
      }

      return TaskModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      throw TaskException(
        _extractErrorMessage(e, 'Could not create task.'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  // PUT /tasks/{id}
  Future<TaskModel> updateTask(
    String id,
    TaskModel task,
  ) async {
    try {
      final response = await dio.put(
        '${ApiConstants.tasksEndpoint}/$id',
        data: task.toJson(),
      );

      if (response.data is! Map) {
        throw const FormatException(
          'Invalid updated task response.',
        );
      }

      return TaskModel.fromJson(
        Map<String, dynamic>.from(response.data as Map),
      );
    } on DioException catch (e) {
      throw TaskException(
        _extractErrorMessage(e, 'Could not update task.'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  // DELETE /tasks/{id}
  Future<void> deleteTask(String id) async {
    try {
      await dio.delete(
        '${ApiConstants.tasksEndpoint}/$id',
      );
    } on DioException catch (e) {
      throw TaskException(
        _extractErrorMessage(e, 'Could not delete task.'),
        statusCode: e.response?.statusCode,
      );
    }
  }

  String _extractErrorMessage(DioException e, String fallback) {
    if (e.response?.statusCode == 401) {
      return 'Session expired. Please login again.';
    }

    final data = e.response?.data;
    if (data is Map) {
      final message = data['message'] ?? data['error'];
      if (message != null && message.toString().trim().isNotEmpty) {
        return message.toString();
      }
    }

    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError) {
      return 'Network error. Check your connection to the server.';
    }

    return fallback;
  }
}
