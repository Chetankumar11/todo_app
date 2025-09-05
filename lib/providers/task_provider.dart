import 'package:flutter/foundation.dart';
import '../models/task_model.dart';
import '../services/storage_service.dart';

class TaskProvider extends ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  final StorageService _storageService = StorageService();

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  
  List<Task> get completedTasks => _tasks.where((task) => task.isCompleted).toList();
  List<Task> get pendingTasks => _tasks.where((task) => !task.isCompleted).toList();
  
  int get totalTasks => _tasks.length;
  int get completedTasksCount => completedTasks.length;
  double get completionProgress => totalTasks > 0 ? completedTasksCount / totalTasks : 0.0;

  TaskProvider() {
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    _setLoading(true);
    try {
      _tasks = await _storageService.loadTasks();
    } catch (e) {
      debugPrint('Error loading tasks: $e');
    }
    _setLoading(false);
  }

  Future<void> addTask(String title, String description) async {
    if (title.trim().isEmpty) return;

    _setLoading(true);
    
    final task = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title.trim(),
      description: description.trim(),
      createdAt: DateTime.now(),
    );

    _tasks.insert(0, task);
    await _saveTasks();
    _setLoading(false);
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return;

    final task = _tasks[taskIndex];
    final updatedTask = task.copyWith(
      isCompleted: !task.isCompleted,
      completedAt: !task.isCompleted ? DateTime.now() : null,
    );

    _tasks[taskIndex] = updatedTask;
    await _saveTasks();
    notifyListeners();
  }

  Future<void> deleteTask(String taskId) async {
    _tasks.removeWhere((task) => task.id == taskId);
    await _saveTasks();
    notifyListeners();
  }

  Future<void> updateTask(String taskId, String title, String description) async {
    final taskIndex = _tasks.indexWhere((task) => task.id == taskId);
    if (taskIndex == -1) return;

    final updatedTask = _tasks[taskIndex].copyWith(
      title: title.trim(),
      description: description.trim(),
    );

    _tasks[taskIndex] = updatedTask;
    await _saveTasks();
    notifyListeners();
  }

  Future<void> clearCompletedTasks() async {
    _tasks.removeWhere((task) => task.isCompleted);
    await _saveTasks();
    notifyListeners();
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  Future<void> _saveTasks() async {
    try {
      await _storageService.saveTasks(_tasks);
    } catch (e) {
      debugPrint('Error saving tasks: $e');
    }
  }
}