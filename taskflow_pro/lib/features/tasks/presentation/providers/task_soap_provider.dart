import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/injection_container.dart';
import '../../data/datasources/task_soap_data_source.dart';
import '../../domain/entities/task.dart';
import '../../domain/entities/task_urgency_info.dart';

class TaskUrgencyQuery {
  final String dueDate;
  final TaskPriority priority;

  const TaskUrgencyQuery({
    required this.dueDate,
    required this.priority,
  });

  factory TaskUrgencyQuery.fromTask(Task task) {
    if (task.dueDate == null) {
      throw ArgumentError('Task dueDate is required for SOAP urgency lookup.');
    }

    return TaskUrgencyQuery(
      dueDate: TaskSoapDataSource.formatDueDate(task.dueDate!),
      priority: task.priority,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TaskUrgencyQuery &&
        other.dueDate == dueDate &&
        other.priority == priority;
  }

  @override
  int get hashCode => Object.hash(dueDate, priority);
}

final taskUrgencyProvider =
    FutureProvider.family<TaskUrgencyInfo, TaskUrgencyQuery>(
  (ref, query) async {
    final parts = query.dueDate.split('-');
    final parsedDate = DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );

    return InjectionContainer.taskSoapDataSource.getTaskUrgencyInfo(
      parsedDate,
      query.priority,
    );
  },
);
