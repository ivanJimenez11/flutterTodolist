import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/storage_service.dart';

class TaskProvider with ChangeNotifier {
  final StorageService _storageService = StorageServiceImpl();

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _error;
  TaskFilter _currentFilter = TaskFilter.all;

  // Getters
  List<Task> get tasks {
    switch (_currentFilter) {
      case TaskFilter.all:
        return _tasks;
      case TaskFilter.completed:
        return _tasks.where((task) => task.isCompleted).toList();
      case TaskFilter.pending:
        return _tasks.where((task) => !task.isCompleted).toList();
    }
  }

  List<Task> get allTasks => _tasks;
  List<Task> get completedTasks =>
      _tasks.where((task) => task.isCompleted).toList();
  List<Task> get pendingTasks =>
      _tasks.where((task) => !task.isCompleted).toList();

  bool get isLoading => _isLoading;
  String? get error => _error;
  TaskFilter get currentFilter => _currentFilter;

  int get totalTasks => _tasks.length;
  int get completedCount => completedTasks.length;
  int get pendingCount => pendingTasks.length;

  double get completionPercentage {
    if (_tasks.isEmpty) return 0.0;
    return completedCount / totalTasks;
  }

  // Private methods
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void _clearError() {
    _error = null;
  }

  // Public methods
  Future<void> loadTasks() async {
    try {
      _setLoading(true);
      _clearError();

      _tasks = await _storageService.getAllTasks();
    } catch (e) {
      _setError('Failed to load tasks: ${e.toString()}');
      debugPrint('Error loading tasks: $e');
    } finally {
      _setLoading(false);
    }
  }

  Future<bool> addTask(String title) async {
    if (title.trim().isEmpty) {
      _setError('Task title cannot be empty');
      return false;
    }

    try {
      _clearError();

      final task = Task(title: title.trim());
      final id = await _storageService.insertTask(task);

      // Add the task with the generated ID to the local list
      final newTask = task.copyWith(id: id);
      _tasks.insert(0, newTask); // Insert at the beginning for newest first

      notifyListeners();
      return true;
    } catch (e) {
      _setError('Failed to add task: ${e.toString()}');
      debugPrint('Error adding task: $e');
      return false;
    }
  }

  Future<bool> updateTask(Task task) async {
    if (task.title.trim().isEmpty) {
      _setError('Task title cannot be empty');
      return false;
    }

    try {
      _clearError();

      final updatedTask = task.copyWith(
        title: task.title.trim(),
        updatedAt: DateTime.now(),
      );

      await _storageService.updateTask(updatedTask);

      // Update the task in the local list
      final index = _tasks.indexWhere((t) => t.id == task.id);
      if (index != -1) {
        _tasks[index] = updatedTask;
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to update task: ${e.toString()}');
      debugPrint('Error updating task: $e');
      return false;
    }
  }

  Future<bool> toggleTaskCompletion(int taskId) async {
    try {
      _clearError();

      await _storageService.toggleTaskCompletion(taskId);

      // Update the task in the local list
      final index = _tasks.indexWhere((task) => task.id == taskId);
      if (index != -1) {
        final task = _tasks[index];
        _tasks[index] = task.copyWith(
          isCompleted: !task.isCompleted,
          updatedAt: DateTime.now(),
        );
        notifyListeners();
      }

      return true;
    } catch (e) {
      _setError('Failed to toggle task: ${e.toString()}');
      debugPrint('Error toggling task: $e');
      return false;
    }
  }

  Future<bool> deleteTask(int taskId) async {
    try {
      _clearError();

      await _storageService.deleteTask(taskId);

      // Remove the task from the local list
      _tasks.removeWhere((task) => task.id == taskId);
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to delete task: ${e.toString()}');
      debugPrint('Error deleting task: $e');
      return false;
    }
  }

  Future<bool> deleteCompletedTasks() async {
    try {
      _clearError();

      await _storageService.deleteCompletedTasks();

      // Remove completed tasks from the local list
      _tasks.removeWhere((task) => task.isCompleted);
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to delete completed tasks: ${e.toString()}');
      debugPrint('Error deleting completed tasks: $e');
      return false;
    }
  }

  Future<bool> deleteAllTasks() async {
    try {
      _clearError();

      await _storageService.deleteAllTasks();

      // Clear the local list
      _tasks.clear();
      notifyListeners();

      return true;
    } catch (e) {
      _setError('Failed to delete all tasks: ${e.toString()}');
      debugPrint('Error deleting all tasks: $e');
      return false;
    }
  }

  void setFilter(TaskFilter filter) {
    _currentFilter = filter;
    notifyListeners();
  }

  void clearError() {
    _clearError();
    notifyListeners();
  }

  // Search functionality
  List<Task> searchTasks(String query) {
    if (query.trim().isEmpty) return tasks;

    final lowercaseQuery = query.toLowerCase();
    return _tasks.where((task) {
      return task.title.toLowerCase().contains(lowercaseQuery);
    }).toList();
  }

  // Get task by ID
  Task? getTaskById(int id) {
    try {
      return _tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  // Refresh data from database
  Future<void> refresh() async {
    await loadTasks();
  }

  @override
  void dispose() {
    _storageService.close();
    super.dispose();
  }
}

enum TaskFilter { all, completed, pending }

extension TaskFilterExtension on TaskFilter {
  String get displayName {
    switch (this) {
      case TaskFilter.all:
        return 'Todas las tareas';
      case TaskFilter.completed:
        return 'Completadas';
      case TaskFilter.pending:
        return 'Pendientes';
    }
  }

  String get displayCount {
    switch (this) {
      case TaskFilter.all:
        return 'All';
      case TaskFilter.completed:
        return 'Done';
      case TaskFilter.pending:
        return 'To Do';
    }
  }
}
