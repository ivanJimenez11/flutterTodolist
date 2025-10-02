import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/task.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    String path = join(await getDatabasesPath(), 'tasks.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await _createTables(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Handle database upgrades here if needed
        if (oldVersion < newVersion) {
          await _createTables(db);
        }
      },
    );
  }

  Future<void> _createTables(Database db) async {
    await db.execute('''
      CREATE TABLE tasks(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        isCompleted INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER
      )
    ''');
  }

  // Create - Insert a new task
  Future<int> insertTask(Task task) async {
    try {
      final db = await database;
      task.createdAt = DateTime.now();
      final id = await db.insert(
        'tasks',
        task.toMap(),
        conflictAlgorithm: ConflictAlgorithm.replace,
      );
      return id;
    } catch (e) {
      throw DatabaseException('Failed to insert task: $e');
    }
  }

  // Read - Get all tasks
  Future<List<Task>> getAllTasks() async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'tasks',
        orderBy: 'createdAt DESC',
      );

      return List.generate(maps.length, (i) {
        return Task.fromMap(maps[i]);
      });
    } catch (e) {
      throw DatabaseException('Failed to retrieve tasks: $e');
    }
  }

  // Read - Get a specific task by id
  Future<Task?> getTaskById(int id) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'tasks',
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (maps.isNotEmpty) {
        return Task.fromMap(maps.first);
      }
      return null;
    } catch (e) {
      throw DatabaseException('Failed to retrieve task: $e');
    }
  }

  // Read - Get tasks by completion status
  Future<List<Task>> getTasksByStatus(bool isCompleted) async {
    try {
      final db = await database;
      final List<Map<String, dynamic>> maps = await db.query(
        'tasks',
        where: 'isCompleted = ?',
        whereArgs: [isCompleted ? 1 : 0],
        orderBy: 'createdAt DESC',
      );

      return List.generate(maps.length, (i) {
        return Task.fromMap(maps[i]);
      });
    } catch (e) {
      throw DatabaseException('Failed to retrieve tasks by status: $e');
    }
  }

  // Update - Update an existing task
  Future<int> updateTask(Task task) async {
    try {
      final db = await database;
      task.updatedAt = DateTime.now();

      final count = await db.update(
        'tasks',
        task.toMap(),
        where: 'id = ?',
        whereArgs: [task.id],
      );

      if (count == 0) {
        throw DatabaseException('Task not found for update');
      }

      return count;
    } catch (e) {
      throw DatabaseException('Failed to update task: $e');
    }
  }

  // Update - Toggle task completion status
  Future<int> toggleTaskCompletion(int id) async {
    try {
      final task = await getTaskById(id);

      if (task == null) {
        throw DatabaseException('Task not found');
      }

      final updatedTask = task.copyWith(
        isCompleted: !task.isCompleted,
        updatedAt: DateTime.now(),
      );

      return await updateTask(updatedTask);
    } catch (e) {
      throw DatabaseException('Failed to toggle task completion: $e');
    }
  }

  // Delete - Delete a task
  Future<int> deleteTask(int id) async {
    try {
      final db = await database;
      final count = await db.delete('tasks', where: 'id = ?', whereArgs: [id]);

      if (count == 0) {
        throw DatabaseException('Task not found for deletion');
      }

      return count;
    } catch (e) {
      throw DatabaseException('Failed to delete task: $e');
    }
  }

  // Delete - Delete all completed tasks
  Future<int> deleteCompletedTasks() async {
    try {
      final db = await database;
      return await db.delete('tasks', where: 'isCompleted = ?', whereArgs: [1]);
    } catch (e) {
      throw DatabaseException('Failed to delete completed tasks: $e');
    }
  }

  // Delete - Delete all tasks (for testing or reset purposes)
  Future<int> deleteAllTasks() async {
    try {
      final db = await database;
      return await db.delete('tasks');
    } catch (e) {
      throw DatabaseException('Failed to delete all tasks: $e');
    }
  }

  // Get statistics
  Future<Map<String, int>> getTaskStatistics() async {
    try {
      final db = await database;

      final totalResult = await db.rawQuery(
        'SELECT COUNT(*) as total FROM tasks',
      );
      final completedResult = await db.rawQuery(
        'SELECT COUNT(*) as completed FROM tasks WHERE isCompleted = 1',
      );

      final total = totalResult.first['total'] as int;
      final completed = completedResult.first['completed'] as int;

      return {
        'total': total,
        'completed': completed,
        'pending': total - completed,
      };
    } catch (e) {
      throw DatabaseException('Failed to get task statistics: $e');
    }
  }

  // Close database connection
  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }

  // Delete database (for testing purposes)
  Future<void> deleteDatabase() async {
    try {
      String path = join(await getDatabasesPath(), 'tasks.db');
      await databaseFactory.deleteDatabase(path);
      _database = null;
    } catch (e) {
      throw DatabaseException('Failed to delete database: $e');
    }
  }
}

// Custom exception class for database operations
class DatabaseException implements Exception {
  final String message;
  DatabaseException(this.message);

  @override
  String toString() => 'DatabaseException: $message';
}
