import 'package:get/get.dart';

import '../screens/add_task_screen.dart';
import '../screens/home_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/task_detail_screen.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = <GetPage>[
    GetPage(name: Routes.splash, page: () => const SplashScreen()),
    GetPage(name: Routes.home, page: () => const HomeScreen()),
    GetPage(name: Routes.addTask, page: () => const AddTaskScreen()),
    GetPage(name: Routes.details, page: () => const TaskDetailScreen()),
  ];
}
