import 'package:flutter/foundation.dart';
import '../models/task.dart';
import 'database_helper.dart';
import 'shared_preferences_helper.dart';

abstract class StorageService {
  Future<List<Task>> getAllTasks();
  Future<int> insertTask(Task task);
  Future<int> updateTask(Task task);
  Future<int> deleteTask(int id);
  Future<int> deleteAllTasks();
  Future<int> deleteCompletedTasks();
  Future<Task?> getTaskById(int id);
  Future<List<Task>> getTasksByStatus(bool isCompleted);
  Future<int> toggleTaskCompletion(int id);
  Future<Map<String, int>> getTaskStatistics();
  Future<void> close();
  Future<void> deleteDatabase();
}

class StorageServiceImpl implements StorageService {
  late final dynamic _storage;

  StorageServiceImpl() {
    if (kIsWeb) {
      _storage = SharedPreferencesHelper();
    } else {
      _storage = DatabaseHelper();
    }
  }

  @override
  Future<List<Task>> getAllTasks() async {
    return await _storage.getAllTasks();
  }

  @override
  Future<int> insertTask(Task task) async {
    return await _storage.insertTask(task);
  }

  @override
  Future<int> updateTask(Task task) async {
    return await _storage.updateTask(task);
  }

  @override
  Future<int> deleteTask(int id) async {
    return await _storage.deleteTask(id);
  }

  @override
  Future<int> deleteAllTasks() async {
    return await _storage.deleteAllTasks();
  }

  @override
  Future<int> deleteCompletedTasks() async {
    return await _storage.deleteCompletedTasks();
  }

  @override
  Future<Task?> getTaskById(int id) async {
    return await _storage.getTaskById(id);
  }

  @override
  Future<List<Task>> getTasksByStatus(bool isCompleted) async {
    return await _storage.getTasksByStatus(isCompleted);
  }

  @override
  Future<int> toggleTaskCompletion(int id) async {
    return await _storage.toggleTaskCompletion(id);
  }

  @override
  Future<Map<String, int>> getTaskStatistics() async {
    return await _storage.getTaskStatistics();
  }

  @override
  Future<void> close() async {
    return await _storage.close();
  }

  @override
  Future<void> deleteDatabase() async {
    return await _storage.deleteDatabase();
  }
}
