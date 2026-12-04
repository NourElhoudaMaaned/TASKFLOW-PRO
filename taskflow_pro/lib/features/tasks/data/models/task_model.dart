
import '../../domain/entities/task.dart';

class TaskModel extends Task {
  const TaskModel({
    super.id,
    required super.title,
    super.description,
    super.priority,
    super.status,
    super.dueDate,
    super.createdAt,
    super.updatedAt,
    super.category,
  });

  // Convert JSON received from the REST API into a TaskModel.
  factory TaskModel.fromJson(Map<String, dynamic> json) {
    return TaskModel(
      id: json['id']?.toString(),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      priority: _parsePriority(json['priority']),
      status: _parseStatus(json['status']),
      dueDate: _parseDueDate(
        json['dueDate'] ?? json['due_date'],
      ),
      createdAt: _parseDate(
        json['createdAt'] ?? json['created_at'],
      ),
      updatedAt: _parseDate(
        json['updatedAt'] ?? json['updated_at'],
      ),
      category: json['category']?.toString() ?? 'General',
    );
  }

  // Convert TaskModel into JSON to send to the REST API.
  Map<String, dynamic> toJson() {
    return {
      'title': title,
      'description': description,
      'priority': priority.name.toUpperCase(),
      'status': _statusToJson(status),
      'dueDate': dueDate == null
          ? null
          : DateTime.utc(
              dueDate!.year,
              dueDate!.month,
              dueDate!.day,
            ).toIso8601String(),
      'category': category,
    };
  }

  static TaskPriority _parsePriority(dynamic value) {
    switch (value?.toString().toUpperCase()) {
      case 'HIGH':
        return TaskPriority.high;
      case 'LOW':
        return TaskPriority.low;
      case 'MEDIUM':
      default:
        return TaskPriority.medium;
    }
  }

  static TaskStatus _parseStatus(dynamic value) {
    switch (value?.toString().toUpperCase()) {
      case 'IN_PROGRESS':
        return TaskStatus.inProgress;
      case 'DONE':
        return TaskStatus.done;
      case 'TODO':
      default:
        return TaskStatus.todo;
    }
  }

  static String _statusToJson(TaskStatus status) {
    switch (status) {
      case TaskStatus.todo:
        return 'TODO';
      case TaskStatus.inProgress:
        return 'IN_PROGRESS';
      case TaskStatus.done:
        return 'DONE';
    }
  }

  static DateTime? _parseDueDate(dynamic value) {
    final parsed = _parseRawDate(value);
    if (parsed == null) return null;

    return DateTime(parsed.year, parsed.month, parsed.day);
  }

  static DateTime? _parseDate(dynamic value) {
    final parsed = _parseRawDate(value);
    if (parsed == null) return null;

    return parsed.isUtc ? parsed.toLocal() : parsed;
  }

  static DateTime? _parseRawDate(dynamic value) {
    if (value == null) return null;

    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    final normalized = value
        .toString()
        .trim()
        .replaceFirst(RegExp(r'\[.*\]$'), '');

    return DateTime.tryParse(normalized);
  }
}
