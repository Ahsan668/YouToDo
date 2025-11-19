import '../data/app_database.dart';
import '../data/task_model.dart';

class TaskRepository {
  final AppDatabase _db;

  TaskRepository({AppDatabase? db}) : _db = db ?? AppDatabase.instance;

  Future<List<Task>> loadTasks() => _db.getAllTasks();

  Future<Task> addTask(Task task) async {
    final id = await _db.insertTask(task);
    return task.copyWith(id: id);
  }

  Future<Task> updateTask(Task task) async {
    await _db.updateTask(task);
    return task;
  }

  Future<void> deleteTask(int id) => _db.deleteTask(id);

  Future<void> clearAll() => _db.clearAll();
}
