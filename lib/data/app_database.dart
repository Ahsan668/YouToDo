import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import 'task_model.dart';

class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static const _dbName = 'youdo.db';
  static const _dbVersion = 1;

  Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE tasks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        description TEXT,
        dueAt INTEGER,
        priority INTEGER NOT NULL,
        isCompleted INTEGER NOT NULL,
        hasReminder INTEGER NOT NULL,
        repeatRule INTEGER NOT NULL,
        createdAt INTEGER NOT NULL
      );
    ''');
  }

  Future<int> insertTask(Task task) async {
    final db = await database;
    return db.insert('tasks', task.toMap());
  }

  Future<int> updateTask(Task task) async {
    final db = await database;
    return db.update(
      'tasks',
      task.toMap(),
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<int> deleteTask(int id) async {
    final db = await database;
    return db.delete(
      'tasks',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Task>> getAllTasks() async {
    final db = await database;
    final maps = await db.query(
      'tasks',
      orderBy: 'isCompleted ASC, dueAt IS NULL, dueAt ASC, createdAt DESC',
    );
    return maps.map((e) => Task.fromMap(e)).toList();
  }

  Future<void> clearAll() async {
    final db = await database;
    await db.delete('tasks');
  }
}
