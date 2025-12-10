import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'controllers/language_controller.dart';
import 'controllers/task_controller.dart';
import 'controllers/theme_controller.dart';
import 'localization/app_translations.dart';
import 'routes/app_pages.dart';
import 'routes/app_routes.dart';
import 'services/notification_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await GetStorage.init();
  final themeController = Get.put(ThemeController());
  final languageController = Get.put(LanguageController());
  final notificationService = NotificationService();
  await notificationService.init();
  Get.put(notificationService);
  Get.put(TaskController(notificationService: notificationService));
  runApp(
    TaskManagerApp(
      themeController: themeController,
      languageController: languageController,
    ),
  );
}

class TaskManagerApp extends StatelessWidget {
  const TaskManagerApp({
    super.key,
    required this.themeController,
    required this.languageController,
  });

  final ThemeController themeController;
  final LanguageController languageController;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return GetMaterialApp(
        title: 'TaskFlow',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        darkTheme: AppTheme.dark(),
        themeMode: themeController.mode.value,
        translations: AppTranslations(),
        locale: languageController.locale.value,
        fallbackLocale: const Locale('en', 'US'),
        initialRoute: Routes.splash,
        getPages: AppPages.pages,
        builder: (context, child) {
          final direction =
              languageController.isRtl ? TextDirection.rtl : TextDirection.ltr;
          return Directionality(
            textDirection: direction,
            child: child ?? const SizedBox.shrink(),
          );
        },
      );
    });
  }
}
