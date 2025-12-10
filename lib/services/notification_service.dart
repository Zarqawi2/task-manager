import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/task.dart';

class NotificationService {
  NotificationService() : _plugin = FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  Future<void> init() async {
    if (_initialized) return;
    tz.initializeTimeZones();
    try {
      final name = DateTime.now().timeZoneName;
      tz.setLocalLocation(tz.getLocation(name));
    } catch (_) {
      tz.setLocalLocation(tz.getLocation('UTC'));
    }

    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: androidSettings);
    await _plugin.initialize(settings);
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    _initialized = true;
  }

  Future<void> scheduleTaskReminder(Task task) async {
    if (!_initialized) return;
    if (task.isCompleted || task.dueDate.isBefore(DateTime.now())) return;

    final androidDetails = AndroidNotificationDetails(
      'tasks',
      'Task Reminders',
      channelDescription: 'Reminds you when tasks are due',
      importance: Importance.max,
      priority: Priority.high,
    );
    final details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        _notificationId(task.id),
        'Task due: ${task.title}',
        'Due at ${_formatTime(task.dueDate)}',
        tz.TZDateTime.from(task.dueDate, tz.local),
        details,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } on PlatformException catch (e) {
      // On Android 12+ exact alarms can be blocked by system settings.
      if (e.code != 'exact_alarms_not_permitted') rethrow;
    }
  }

  Future<void> cancelTaskReminder(String taskId) async {
    if (!_initialized) return;
    await _plugin.cancel(_notificationId(taskId));
  }

  Future<void> scheduleOneOff({
    required String taskId,
    required String title,
    required String body,
    required DateTime time,
  }) async {
    if (!_initialized) return;
    if (time.isBefore(DateTime.now())) return;

    final androidDetails = AndroidNotificationDetails(
      'tasks',
      'Task Reminders',
      channelDescription: 'Reminds you when tasks are due',
      importance: Importance.max,
      priority: Priority.high,
    );
    final details = NotificationDetails(android: androidDetails);

    try {
      await _plugin.zonedSchedule(
        _oneOffId(taskId, time),
        title,
        body,
        tz.TZDateTime.from(time, tz.local),
        details,
        androidAllowWhileIdle: true,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } on PlatformException catch (e) {
      if (e.code != 'exact_alarms_not_permitted') rethrow;
    }
  }

  int _notificationId(String taskId) => taskId.hashCode & 0x7fffffff;
  int _oneOffId(String taskId, DateTime time) =>
      (taskId.hashCode ^ time.millisecondsSinceEpoch).abs() & 0x7fffffff;

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour.toString().padLeft(2, '0');
    final minute = dateTime.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
