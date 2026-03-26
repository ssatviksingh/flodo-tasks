import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/providers/isar_provider.dart';
import '../models/task_model.dart';

class TaskRepository {
  final SharedPreferences _prefs;

  TaskRepository(this._prefs);

  List<TaskModel> _loadTasks() {
    final jsonString = _prefs.getString('flodo_tasks');
    if (jsonString == null) return [];
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList
        .map((json) => TaskModel.fromJson(json as Map<String, dynamic>))
        .toList();
  }

  Future<void> _saveTasks(List<TaskModel> tasks) async {
    final jsonList = tasks.map((task) => task.toJson()).toList();
    await _prefs.setString('flodo_tasks', jsonEncode(jsonList));
  }

  List<TaskModel> getAllTasks() {
    final tasks = _loadTasks();
    tasks.sort((a, b) {
      final orderCompare = a.customOrder.compareTo(b.customOrder);
      return orderCompare != 0
          ? orderCompare
          : b.createdAt.compareTo(a.createdAt);
    });
    return tasks;
  }

  TaskModel? getTaskById(String id) {
    return _loadTasks().firstWhere((task) => task.id == id);
  }

  Future<void> createTask(TaskModel task) async {
    final tasks = _loadTasks();
    tasks.add(task);
    await Future.delayed(const Duration(seconds: 2));
    await _saveTasks(tasks);
  }

  Future<void> updateTask(TaskModel task) async {
    final tasks = _loadTasks();
    final index = tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      tasks[index] = task.copyWith(updatedAt: DateTime.now());
      await Future.delayed(const Duration(seconds: 2));
      await _saveTasks(tasks);
    }
  }

  Future<void> deleteTask(String id) async {
    final tasks = _loadTasks();
    tasks.removeWhere((task) => task.id == id);
    await _saveTasks(tasks);
  }

  List<TaskModel> searchTasks(String query) {
    final tasks = _loadTasks();
    return tasks
        .where((task) => task.title.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  List<TaskModel> filterByStatus(String? status) {
    final tasks = _loadTasks();
    if (status == null) return getAllTasks();
    return tasks.where((task) => task.status == status).toList();
  }

  bool isBlockingTaskDone(String? blockedByTaskId) {
    if (blockedByTaskId == null) return true;
    final blockingTask = getTaskById(blockedByTaskId);
    return blockingTask?.isDone ?? false;
  }

  Future<void> reorderTask(String taskId, int newOrder) async {
    final task = getTaskById(taskId);
    if (task != null) {
      final updatedTask = task.copyWith(customOrder: newOrder);
      await updateTask(updatedTask);
    }
  }
}

final taskRepositoryProvider = Provider<AsyncValue<TaskRepository>>((ref) {
  final prefsAsync = ref.watch(sharedPreferencesProvider);
  return prefsAsync.whenData(
    (prefs) => TaskRepository(prefs),
  );
});
