import 'package:flutter/foundation.dart';

import '../data/task_model.dart';
import 'task_repository.dart';

enum TaskFilterTab { today, upcoming, all, completed }

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repo;

  TaskProvider({TaskRepository? repo}) : _repo = repo ?? TaskRepository();

  final List<Task> _tasks = [];
  bool _isLoading = false;
  TaskFilterTab _currentTab = TaskFilterTab.today;

  List<Task> get tasks => List.unmodifiable(_tasks);
  bool get isLoading => _isLoading;
  TaskFilterTab get currentTab => _currentTab;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();
    try {
      final loaded = await _repo.loadTasks();
      _tasks
        ..clear()
        ..addAll(loaded);
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setTab(TaskFilterTab tab) {
    if (_currentTab == tab) return;
    _currentTab = tab;
    notifyListeners();
  }

  List<Task> get filteredTasks {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final todayEnd = todayStart.add(const Duration(days: 1));

    switch (_currentTab) {
      case TaskFilterTab.today:
        return _tasks.where((t) {
          if (t.dueAt == null) return false;
          return t.dueAt!.isAfter(todayStart) && t.dueAt!.isBefore(todayEnd);
        }).toList();
      case TaskFilterTab.upcoming:
        return _tasks.where((t) {
          if (t.dueAt == null) return false;
          return t.dueAt!.isAfter(todayEnd) && !t.isCompleted;
        }).toList();
      case TaskFilterTab.all:
        return List.from(_tasks);
      case TaskFilterTab.completed:
        return _tasks.where((t) => t.isCompleted).toList();
    }
  }

  int get todayCount => filteredTasks.length;
  int get completedCount => _tasks.where((t) => t.isCompleted).length;
  int get overdueCount {
    final now = DateTime.now();
    return _tasks
        .where((t) => !t.isCompleted && t.dueAt != null && t.dueAt!.isBefore(now))
        .length;
  }

  Future<void> addTask(Task task) async {
    final created = await _repo.addTask(task);
    _tasks.insert(0, created);
    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _repo.updateTask(task);
    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
      notifyListeners();
    }
  }

  Future<void> toggleComplete(Task task) async {
    await updateTask(task.copyWith(isCompleted: !task.isCompleted));
  }

  Future<void> deleteTask(Task task) async {
    if (task.id == null) return;
    await _repo.deleteTask(task.id!);
    _tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
  }

  Future<void> clearAll() async {
    await _repo.clearAll();
    _tasks.clear();
    notifyListeners();
  }
}
