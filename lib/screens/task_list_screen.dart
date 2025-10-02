import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import '../providers/task_provider.dart';
import '../models/task.dart';
import '../widgets/common_widgets.dart';
import 'task_form_screen.dart';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Task> _filteredTasks = [];
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<TaskProvider>().loadTasks();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() {
      if (query.isEmpty) {
        _isSearching = false;
        _filteredTasks.clear();
      } else {
        _isSearching = true;
        _filteredTasks = context.read<TaskProvider>().searchTasks(query);
      }
    });
  }

  void _showFilterBottomSheet() {
    showModalBottomSheet(
      context: context,
      builder: (context) => const FilterBottomSheet(),
    );
  }

  void _showDeleteAllDialog() {
    ConfirmationDialog.show(
      context: context,
      title: 'Delete All Tasks',
      content:
          'Are you sure you want to delete all tasks? This action cannot be undone.',
      confirmText: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        final success = await context.read<TaskProvider>().deleteAllTasks();
        if (mounted && success) {
          CustomSnackBar.showSuccess(
            context: context,
            message: 'All tasks deleted',
          );
        }
      },
    );
  }

  void _showDeleteCompletedDialog() {
    ConfirmationDialog.show(
      context: context,
      title: 'Delete Completed Tasks',
      content: 'Are you sure you want to delete all completed tasks?',
      confirmText: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        final success = await context
            .read<TaskProvider>()
            .deleteCompletedTasks();
        if (mounted && success) {
          CustomSnackBar.showSuccess(
            context: context,
            message: 'Completed tasks deleted',
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Tareas'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterBottomSheet,
          ),
          PopupMenuButton<String>(
            onSelected: (value) {
              switch (value) {
                case 'delete_completed':
                  _showDeleteCompletedDialog();
                  break;
                case 'delete_all':
                  _showDeleteAllDialog();
                  break;
              }
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'delete_completed',
                child: Text('Delete Completed'),
              ),
              const PopupMenuItem(
                value: 'delete_all',
                child: Text('Delete All'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: _searchController,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(
                hintText: 'Buscar tareas...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                filled: true,
                fillColor: Theme.of(context).cardColor,
              ),
            ),
          ),

          // Task Statistics
          const TaskStatistics(),

          // Task List
          Expanded(
            child: Consumer<TaskProvider>(
              builder: (context, taskProvider, child) {
                if (taskProvider.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (taskProvider.error != null) {
                  return CustomErrorWidget(
                    message: taskProvider.error!,
                    onRetry: () => taskProvider.refresh(),
                  );
                }

                final tasksToShow = _isSearching
                    ? _filteredTasks
                    : taskProvider.tasks;

                if (tasksToShow.isEmpty) {
                  return EmptyStateWidget(
                    title: _isSearching ? 'No tasks found' : 'No tasks yet',
                    message: _isSearching
                        ? 'Try a different search term'
                        : 'Tap the + button to add your first task',
                    icon: _isSearching ? Icons.search_off : Icons.task_alt,
                  );
                }

                return RefreshIndicator(
                  onRefresh: taskProvider.refresh,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: tasksToShow.length,
                    itemBuilder: (context, index) {
                      final task = tasksToShow[index];
                      return TaskListItem(key: ValueKey(task.id), task: task);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const TaskFormScreen()),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
    );
  }
}

class TaskListItem extends StatelessWidget {
  final Task task;

  const TaskListItem({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Slidable(
        key: ValueKey(task.id),
        endActionPane: ActionPane(
          motion: const ScrollMotion(),
          children: [
            SlidableAction(
              onPressed: (context) => _editTask(context),
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              icon: Icons.edit,
              label: 'Edit',
            ),
            SlidableAction(
              onPressed: (context) => _deleteTask(context),
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              icon: Icons.delete,
              label: 'Delete',
            ),
          ],
        ),
        child: ListTile(
          leading: Checkbox(
            value: task.isCompleted,
            onChanged: (value) {
              context.read<TaskProvider>().toggleTaskCompletion(task.id!);
            },
          ),
          title: Text(
            task.title,
            style: TextStyle(
              decoration: task.isCompleted ? TextDecoration.lineThrough : null,
              color: task.isCompleted
                  ? Theme.of(context).colorScheme.onSurface.withOpacity(0.6)
                  : null,
            ),
          ),
          subtitle: Text(
            'Created ${_formatDate(task.createdAt)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
          trailing: task.isCompleted
              ? Icon(
                  Icons.check_circle,
                  color: Theme.of(context).colorScheme.primary,
                )
              : null,
          onTap: () => _editTask(context),
        ),
      ),
    );
  }

  void _editTask(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TaskFormScreen(taskToEdit: task)),
    );
  }

  void _deleteTask(BuildContext context) {
    ConfirmationDialog.show(
      context: context,
      title: 'Delete Task',
      content: 'Are you sure you want to delete "${task.title}"?',
      confirmText: 'Delete',
      isDestructive: true,
      onConfirm: () async {
        final success = await context.read<TaskProvider>().deleteTask(task.id!);
        if (context.mounted && success) {
          CustomSnackBar.showSuccess(context: context, message: 'Task deleted');
        }
      },
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}

class TaskStatistics extends StatelessWidget {
  const TaskStatistics({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _StatItem(
                icon: Icons.list,
                label: 'Total',
                value: taskProvider.totalTasks.toString(),
                color: Theme.of(context).colorScheme.primary,
              ),
              _StatItem(
                icon: Icons.pending,
                label: 'Pendientes',
                value: taskProvider.pendingCount.toString(),
                color: Colors.orange,
              ),
              _StatItem(
                icon: Icons.check_circle,
                label: 'Completedas',
                value: taskProvider.completedCount.toString(),
                color: Colors.green,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(label, style: Theme.of(context).textTheme.bodySmall),
      ],
    );
  }
}

class FilterBottomSheet extends StatelessWidget {
  const FilterBottomSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<TaskProvider>(
      builder: (context, taskProvider, child) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Filtrar tareas',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              ...TaskFilter.values.map((filter) {
                return ListTile(
                  leading: Radio<TaskFilter>(
                    value: filter,
                    groupValue: taskProvider.currentFilter,
                    onChanged: (value) {
                      if (value != null) {
                        taskProvider.setFilter(value);
                        Navigator.pop(context);
                      }
                    },
                  ),
                  title: Text(filter.displayName),
                  onTap: () {
                    taskProvider.setFilter(filter);
                    Navigator.pop(context);
                  },
                );
              }),
              const SizedBox(height: 16),
            ],
          ),
        );
      },
    );
  }
}
