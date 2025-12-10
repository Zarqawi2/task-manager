// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';

import 'package:task_manager/controllers/language_controller.dart';
import 'package:task_manager/controllers/task_controller.dart';
import 'package:task_manager/controllers/theme_controller.dart';
import 'package:task_manager/main.dart';
import 'package:task_manager/services/notification_service.dart';
import 'package:task_manager/models/task.dart';

class _FakePathProvider extends PathProviderPlatform {
  @override
  Future<String?> getApplicationDocumentsPath() async {
    final dir = await Directory.systemTemp.createTemp('task_manager_test');
    return dir.path;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    PathProviderPlatform.instance = _FakePathProvider();
    await GetStorage.init();
    Get.put(ThemeController());
    Get.put(LanguageController());
    final fakeNotifications = _FakeNotificationService();
    Get.put<NotificationService>(fakeNotifications);
    Get.put(TaskController(notificationService: fakeNotifications));
  });

  testWidgets('App renders splash and home', (WidgetTester tester) async {
    final themeController = Get.find<ThemeController>();
    final languageController = Get.find<LanguageController>();
    await tester.pumpWidget(
      TaskManagerApp(
        themeController: themeController,
        languageController: languageController,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('taskflow'.tr), findsWidgets);
  });
}

class _FakeNotificationService extends NotificationService {
  @override
  Future<void> init() async {}

  @override
  Future<void> scheduleTaskReminder(Task task) async {}

  @override
  Future<void> cancelTaskReminder(String taskId) async {}
}
