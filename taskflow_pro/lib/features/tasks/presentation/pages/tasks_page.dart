import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../dashboard/presentation/widgets/task_filter_chip.dart';
import '../../data/datasources/task_remote_data_source.dart';
import '../../domain/entities/task.dart';
import '../providers/task_filter_provider.dart';
import '../providers/task_provider.dart';
import '../providers/task_soap_provider.dart';
import '../widgets/kanban_board_view.dart';
import '../widgets/task_card.dart';
import '../widgets/task_form_sheet.dart';

enum _TasksViewMode { list, kanban }

class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  _TasksViewMode _viewMode = _TasksViewMode.list;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refresh() {
    ref.invalidate(taskUrgencyProvider);
    return ref.read(taskProvider.notifier).loadTasks();
  }

  Future<void> _toggleTask(Task task, bool isCompleted) async {
    try {
      await ref.read(taskProvider.notifier).toggleTaskStatus(task, isCompleted);
    } on TaskException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.message)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update task status.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final taskState = ref.watch(taskProvider);
    final tasks = ref.watch(filteredTasksProvider);
    final selectedFilter = ref.watch(taskFilterProvider);
    final selectedPriority = ref.watch(taskPriorityFilterProvider);
    final searchQuery = ref.watch(taskSearchQueryProvider);

    if (_searchController.text != searchQuery) {
      _searchController.value = TextEditingValue(
        text: searchQuery,
        selection: TextSelection.collapsed(offset: searchQuery.length),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tasks',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _refresh,
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SegmentedButton<_TasksViewMode>(
                    segments: const [
                      ButtonSegment<_TasksViewMode>(
                        value: _TasksViewMode.list,
                        icon: Icon(Icons.view_list_rounded),
                        label: Text('List'),
                      ),
                      ButtonSegment<_TasksViewMode>(
                        value: _TasksViewMode.kanban,
                        icon: Icon(Icons.view_kanban_rounded),
                        label: Text('Kanban'),
                      ),
                    ],
                    selected: {_viewMode},
                    onSelectionChanged: (selection) {
                      if (selection.isNotEmpty) {
                        setState(() => _viewMode = selection.first);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _searchController,
                    onChanged: (value) {
                      ref
                          .read(taskSearchQueryProvider.notifier)
                          .setQuery(value);
                    },
                    decoration: InputDecoration(
                      hintText: 'Search tasks...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      suffixIcon: searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close_rounded),
                              onPressed: () {
                                ref
                                    .read(taskSearchQueryProvider.notifier)
                                    .clear();
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (_viewMode == _TasksViewMode.list)
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          TaskFilterChip(
                            label: 'All',
                            selected: selectedFilter == TaskFilter.all,
                            onSelected: () => ref
                                .read(taskFilterProvider.notifier)
                                .setFilter(TaskFilter.all),
                          ),
                          const SizedBox(width: 8),
                          TaskFilterChip(
                            label: 'Pending',
                            selected: selectedFilter == TaskFilter.todo,
                            onSelected: () => ref
                                .read(taskFilterProvider.notifier)
                                .setFilter(TaskFilter.todo),
                          ),
                          const SizedBox(width: 8),
                          TaskFilterChip(
                            label: 'In Progress',
                            selected: selectedFilter == TaskFilter.inProgress,
                            onSelected: () => ref
                                .read(taskFilterProvider.notifier)
                                .setFilter(TaskFilter.inProgress),
                          ),
                          const SizedBox(width: 8),
                          TaskFilterChip(
                            label: 'Completed',
                            selected: selectedFilter == TaskFilter.done,
                            onSelected: () => ref
                                .read(taskFilterProvider.notifier)
                                .setFilter(TaskFilter.done),
                          ),
                        ],
                      ),
                    ),
                  if (_viewMode == _TasksViewMode.list)
                    const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _priorityChip(
                          label: 'All Priorities',
                          priority: null,
                          selectedPriority: selectedPriority,
                        ),
                        const SizedBox(width: 8),
                        _priorityChip(
                          label: 'HIGH',
                          priority: TaskPriority.high,
                          selectedPriority: selectedPriority,
                        ),
                        const SizedBox(width: 8),
                        _priorityChip(
                          label: 'MEDIUM',
                          priority: TaskPriority.medium,
                          selectedPriority: selectedPriority,
                        ),
                        const SizedBox(width: 8),
                        _priorityChip(
                          label: 'LOW',
                          priority: TaskPriority.low,
                          selectedPriority: selectedPriority,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _buildBody(context, taskState, tasks, selectedPriority),
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => TaskFormSheet.show(context),
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        tooltip: 'New Task',
        child: const Icon(Icons.add_rounded),
      ),
    );
  }

  Widget _priorityChip({
    required String label,
    required TaskPriority? priority,
    required TaskPriority? selectedPriority,
  }) {
    return TaskFilterChip(
      label: label,
      selected: selectedPriority == priority,
      onSelected: () {
        ref.read(taskPriorityFilterProvider.notifier).setPriority(priority);
      },
    );
  }

  Widget _buildBody(
    BuildContext context,
    AsyncValue<List<Task>> taskState,
    List<Task> filteredListTasks,
    TaskPriority? selectedPriority,
  ) {
    final colorScheme = Theme.of(context).colorScheme;

    if (taskState.isLoading && !taskState.hasValue) {
      return const Center(child: CircularProgressIndicator());
    }

    if (taskState.hasError && !taskState.hasValue) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                taskState.error.toString(),
                textAlign: TextAlign.center,
                style: TextStyle(color: colorScheme.error),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _refresh,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (_viewMode == _TasksViewMode.kanban) {
      final allTasks = taskState.value ?? const [];
      final query = ref.read(taskSearchQueryProvider).trim().toLowerCase();
      final kanbanTasks = allTasks.where((task) {
        final matchesPriority =
            selectedPriority == null || task.priority == selectedPriority;
        final matchesSearch =
            task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query) ||
            task.category.toLowerCase().contains(query);
        return matchesPriority && matchesSearch;
      }).toList();

      return KanbanBoardView(
        key: const ValueKey('kanban'),
        tasks: kanbanTasks,
      );
    }

    if (filteredListTasks.isEmpty) {
      return RefreshIndicator(
        key: const ValueKey('empty'),
        onRefresh: _refresh,
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 64, horizontal: 24),
              child: Center(
                child: Text(
                  'No tasks found.',
                  style: TextStyle(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      key: const ValueKey('list'),
      onRefresh: _refresh,
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(
          parent: BouncingScrollPhysics(),
        ),
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
        itemCount: filteredListTasks.length,
        itemBuilder: (context, index) {
          final task = filteredListTasks[index];
          return TaskCard(
            task: task,
            onTap: () => TaskFormSheet.show(context, task: task),
            onChanged: (value) {
              if (value == null || task.id == null) return;
              _toggleTask(task, value);
            },
          );
        },
      ),
    );
  }
}
