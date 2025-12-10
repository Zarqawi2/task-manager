import 'dart:async';

import 'package:get/get.dart';

import '../models/task.dart';
import '../services/notification_service.dart';
import '../services/task_storage.dart';

enum CompletionFilter { all, active, completed, overdue }
enum SortOption { dueDate, priority }

class TaskController extends GetxController {
  TaskController({TaskStorage? storage, NotificationService? notificationService})
      : _storage = storage ?? TaskStorage(),
        _notifications = notificationService ?? NotificationService();

  final TaskStorage _storage;
  final NotificationService _notifications;

  final RxList<Task> tasks = <Task>[].obs;
  final RxString searchQuery = ''.obs;
  final RxnString selectedCategory = RxnString();
  final Rxn<TaskPriority> priorityFilter = Rxn<TaskPriority>();
  final Rx<CompletionFilter> completionFilter =
      CompletionFilter.all.obs; // all | active | completed
  final Rx<SortOption> sortOption = SortOption.dueDate.obs;
  final Rx<DateTime> _now = DateTime.now().obs;
  Timer? _tickTimer;

  bool get hasFilters =>
      searchQuery.isNotEmpty ||
      selectedCategory.value != null ||
      priorityFilter.value != null ||
      completionFilter.value != CompletionFilter.all ||
      sortOption.value != SortOption.dueDate;

  int get overdueCount =>
      tasks.where((task) => _isOverdue(task) && !task.isCompleted).length;

  String remainingLabel(Task task) {
    final now = _now.value;
    final diff = task.dueDate.difference(now);
    if (diff.isNegative) {
      final elapsed = diff.abs();
      return 'overdue_by'.trParams({'time': _formatDuration(elapsed)});
    }
    return 'due_in'.trParams({'time': _formatDuration(diff)});
  }

  @override
  void onInit() {
    super.onInit();
    _init();
  }

  Future<void> _init() async {
    await _notifications.init();
    await _loadTasks();
    _rescheduleActiveReminders();
    ever(tasks, (_) => _storage.saveTasks(tasks));
    _tickTimer?.cancel();
    _tickTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      _now.value = DateTime.now();
      // Force observers (like the overdue badge/count) to reevaluate against the new time.
      tasks.refresh();
    });
  }

  Future<void> _loadTasks() async {
    final storedTasks = await _storage.readTasks();
    tasks.assignAll(storedTasks);
  }

  void _rescheduleActiveReminders() {
    for (final task in tasks) {
      if (!task.isCompleted && !_isOverdue(task)) {
        _notifications.scheduleTaskReminder(task);
      }
    }
  }

  @override
  void onClose() {
    _tickTimer?.cancel();
    super.onClose();
  }

  void addTask(Task task) {
    tasks.insert(0, task);
    _notifications.scheduleTaskReminder(task);
  }

  void updateTask(Task updated) {
    final index = tasks.indexWhere((task) => task.id == updated.id);
    if (index != -1) {
      tasks[index] = updated;
      tasks.refresh();
      _notifications.cancelTaskReminder(updated.id);
      _notifications.scheduleTaskReminder(updated);
    }
  }

  void removeTask(String id) {
    _notifications.cancelTaskReminder(id);
    tasks.removeWhere((task) => task.id == id);
  }

  Future<void> scheduleQuickReminder(Task task, Duration duration) async {
    final target = DateTime.now().add(duration);
    await _notifications.scheduleOneOff(
      taskId: task.id,
      title: task.title,
      body: 'remind_me'.tr,
      time: target,
    );
  }

  void toggleCompletion(String id) {
    final index = tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      final task = tasks[index];
      tasks[index] = task.copyWith(isCompleted: !task.isCompleted);
      tasks.refresh();
      if (tasks[index].isCompleted) {
        _notifications.cancelTaskReminder(id);
      } else {
        _notifications.scheduleTaskReminder(tasks[index]);
      }
    }
  }

  void updateSearch(String query) => searchQuery.value = query;

  void updateCategory(String? category) => selectedCategory.value = category;

  void updatePriority(TaskPriority? priority) =>
      priorityFilter.value = priority;

  void updateCompletionFilter(CompletionFilter filter) =>
      completionFilter.value = filter;

  void updateSort(SortOption sort) => sortOption.value = sort;

  void clearFilters() {
    searchQuery.value = '';
    selectedCategory.value = null;
    priorityFilter.value = null;
    completionFilter.value = CompletionFilter.all;
    sortOption.value = SortOption.dueDate;
  }

  List<String> get categories {
    final unique = <String>{};
    for (final task in tasks) {
      if (task.category.trim().isNotEmpty) {
        unique.add(task.category.trim());
      }
    }
    final list = unique.toList()..sort();
    return list;
  }

  List<Task> get filteredTasks {
    var filtered = tasks.toList();

    if (searchQuery.isNotEmpty) {
      final query = searchQuery.value.toLowerCase();
      filtered = filtered
          .where((task) =>
              task.title.toLowerCase().contains(query) ||
              task.description.toLowerCase().contains(query))
          .toList();
    }

    if (selectedCategory.value != null) {
      filtered = filtered
          .where((task) => task.category == selectedCategory.value)
          .toList();
    }

    if (priorityFilter.value != null) {
      filtered = filtered
          .where((task) => task.priority == priorityFilter.value)
          .toList();
    }

    switch (completionFilter.value) {
      case CompletionFilter.active:
        filtered = filtered.where((task) => !task.isCompleted).toList();
        break;
      case CompletionFilter.completed:
        filtered = filtered.where((task) => task.isCompleted).toList();
        break;
      case CompletionFilter.overdue:
        filtered =
            filtered.where((task) => _isOverdue(task) && !task.isCompleted).toList();
        break;
      case CompletionFilter.all:
        break;
    }

    switch (sortOption.value) {
      case SortOption.dueDate:
        filtered.sort((a, b) => a.dueDate.compareTo(b.dueDate));
        break;
      case SortOption.priority:
        filtered.sort((a, b) => b.priority.index.compareTo(a.priority.index));
        break;
    }

    return filtered;
  }

  Task? findById(String id) {
    return tasks.firstWhereOrNull((task) => task.id == id);
  }

  bool _isOverdue(Task task) => task.dueDate.isBefore(_now.value);

  String _formatDuration(Duration duration) {
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    if (days > 0) return '${days}d ${hours}h ${minutes}m ${seconds}s';
    if (hours > 0) return '${hours}h ${minutes}m ${seconds}s';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }
}
