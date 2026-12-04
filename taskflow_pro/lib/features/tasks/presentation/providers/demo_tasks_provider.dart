import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/task.dart';

final demoTasksProvider = Provider<List<Task>>((ref) {
  return const [
    Task(
      id: 'demo-1',
      title: 'Complete Flutter UI',
      category: 'Development',
      priority: TaskPriority.high,
      status: TaskStatus.todo,
    ),
    Task(
      id: 'demo-2',
      title: 'Prepare project report',
      category: 'University',
      priority: TaskPriority.medium,
      status: TaskStatus.todo,
    ),
    Task(
      id: 'demo-3',
      title: 'Review Java REST API',
      category: 'Development',
      priority: TaskPriority.high,
      status: TaskStatus.done,
    ),
    Task(
      id: 'demo-4',
      title: 'Study Cloud Computing',
      category: 'Study',
      priority: TaskPriority.low,
      status: TaskStatus.todo,
    ),
  ];
});