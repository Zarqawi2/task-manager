import 'package:get_storage/get_storage.dart';

import '../models/task.dart';

class TaskStorage {
  static const _tasksKey = 'tasks';
  final GetStorage _box = GetStorage();

  Future<List<Task>> readTasks() async {
    final stored = _box.read<List<dynamic>>(_tasksKey);
    if (stored == null) return [];
    return stored
        .map((item) => Task.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();
  }

  Future<void> saveTasks(List<Task> tasks) async {
    final payload = tasks.map((task) => task.toJson()).toList();
    await _box.write(_tasksKey, payload);
  }
}
