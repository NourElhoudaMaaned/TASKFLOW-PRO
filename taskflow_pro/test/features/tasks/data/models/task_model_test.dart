import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow_pro/features/tasks/data/models/task_model.dart';
import 'package:taskflow_pro/features/tasks/domain/entities/task.dart';

void main() {
  group('TaskModel', () {
    test('fromJson parses fields, enums, and Java UTC zone-suffix dates', () {
      final model = TaskModel.fromJson({
        'id': 42,
        'title': 'Submit report',
        'description': 'Final PDF upload',
        'category': 'University',
        'priority': 'HIGH',
        'status': 'IN_PROGRESS',
        'dueDate': '2026-12-15T00:00:00Z[UTC]',
        'createdAt': '2026-12-04T10:00:00Z[UTC]',
        'updatedAt': '2026-12-04T12:30:00Z[UTC]',
      });

      expect(model.id, '42');
      expect(model.title, 'Submit report');
      expect(model.description, 'Final PDF upload');
      expect(model.category, 'University');
      expect(model.priority, TaskPriority.high);
      expect(model.status, TaskStatus.inProgress);
      expect(model.dueDate, DateTime(2026, 12, 15));
      expect(model.createdAt, isNotNull);
      expect(model.updatedAt, isNotNull);
    });

    test('fromJson supports snake_case date keys and defaults', () {
      final model = TaskModel.fromJson({
        'title': 'Minimal task',
        'due_date': '2026-12-20',
      });

      expect(model.id, isNull);
      expect(model.description, '');
      expect(model.category, 'General');
      expect(model.priority, TaskPriority.medium);
      expect(model.status, TaskStatus.todo);
      expect(model.dueDate, DateTime(2026, 12, 20));
    });

    test('toJson serializes enums, category, and UTC dueDate', () {
      final model = TaskModel(
        id: '7',
        title: 'Prepare slides',
        description: 'Demo deck',
        category: 'Work',
        priority: TaskPriority.low,
        status: TaskStatus.done,
        dueDate: DateTime(2026, 12, 31),
      );

      final json = model.toJson();

      expect(json['title'], 'Prepare slides');
      expect(json['description'], 'Demo deck');
      expect(json['category'], 'Work');
      expect(json['priority'], 'LOW');
      expect(json['status'], 'DONE');
      expect(json['dueDate'], '2026-12-31T00:00:00.000Z');
      expect(json.containsKey('id'), isFalse);
    });

    test('toJson preserves null dueDate', () {
      const model = TaskModel(title: 'No deadline');
      final json = model.toJson();

      expect(json['dueDate'], isNull);
      expect(json['status'], 'TODO');
      expect(json['priority'], 'MEDIUM');
    });
  });
}
