import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task.dart';

class SharedPreferencesHelper {
  static const String _tasksKey = 'tasks';
  static const String _idCounterKey = 'id_counter';

  Future<List<Task>> getAllTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final tasksJson = prefs.getStringList(_tasksKey) ?? [];

      return tasksJson.map((json) => Task.fromJson(jsonDecode(json))).toList()
        ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    } catch (e) {
      throw Exception('Failed to retrieve tasks: $e');
    }
  }

  Future<int> insertTask(Task task) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get next ID
      int nextId = prefs.getInt(_idCounterKey) ?? 1;
      task = task.copyWith(id: nextId);

      // Get existing tasks
      final tasks = await getAllTasks();
      tasks.insert(0, task);

      // Save tasks and update ID counter
      await _saveTasks(tasks);
      await prefs.setInt(_idCounterKey, nextId + 1);

      return nextId;
    } catch (e) {
      throw Exception('Failed to insert task: $e');
    }
  }

  Future<int> updateTask(Task task) async {
    try {
      final tasks = await getAllTasks();
      final index = tasks.indexWhere((t) => t.id == task.id);

      if (index == -1) {
        throw Exception('Task not found for update');
      }

      tasks[index] = task.copyWith(updatedAt: DateTime.now());
      await _saveTasks(tasks);

      return 1;
    } catch (e) {
      throw Exception('Failed to update task: $e');
    }
  }

  Future<int> deleteTask(int id) async {
    try {
      final tasks = await getAllTasks();
      final initialLength = tasks.length;

      tasks.removeWhere((task) => task.id == id);

      if (tasks.length == initialLength) {
        throw Exception('Task not found for deletion');
      }

      await _saveTasks(tasks);
      return 1;
    } catch (e) {
      throw Exception('Failed to delete task: $e');
    }
  }

  Future<int> deleteAllTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tasksKey);
      return 1;
    } catch (e) {
      throw Exception('Failed to delete all tasks: $e');
    }
  }

  Future<int> deleteCompletedTasks() async {
    try {
      final tasks = await getAllTasks();
      final pendingTasks = tasks.where((task) => !task.isCompleted).toList();
      await _saveTasks(pendingTasks);
      return 1;
    } catch (e) {
      throw Exception('Failed to delete completed tasks: $e');
    }
  }

  Future<Task?> getTaskById(int id) async {
    try {
      final tasks = await getAllTasks();
      return tasks.firstWhere((task) => task.id == id);
    } catch (e) {
      return null;
    }
  }

  Future<List<Task>> getTasksByStatus(bool isCompleted) async {
    try {
      final tasks = await getAllTasks();
      return tasks.where((task) => task.isCompleted == isCompleted).toList();
    } catch (e) {
      throw Exception('Failed to retrieve tasks by status: $e');
    }
  }

  Future<int> toggleTaskCompletion(int id) async {
    try {
      final task = await getTaskById(id);
      if (task == null) {
        throw Exception('Task not found');
      }

      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
        updatedAt: DateTime.now(),
      );

      return await updateTask(updatedTask);
    } catch (e) {
      throw Exception('Failed to toggle task completion: $e');
    }
  }

  Future<Map<String, int>> getTaskStatistics() async {
    try {
      final tasks = await getAllTasks();
      final total = tasks.length;
      final completed = tasks.where((task) => task.isCompleted).length;

      return {
        'total': total,
        'completed': completed,
        'pending': total - completed,
      };
    } catch (e) {
      throw Exception('Failed to get task statistics: $e');
    }
  }

  Future<void> _saveTasks(List<Task> tasks) async {
    final prefs = await SharedPreferences.getInstance();
    final tasksJson = tasks.map((task) => jsonEncode(task.toJson())).toList();
    await prefs.setStringList(_tasksKey, tasksJson);
  }

  Future<void> close() async {
    // No cleanup needed for SharedPreferences
  }

  Future<void> deleteDatabase() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_tasksKey);
      await prefs.remove(_idCounterKey);
    } catch (e) {
      throw Exception('Failed to delete database: $e');
    }
  }
}
