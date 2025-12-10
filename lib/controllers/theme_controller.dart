import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class ThemeController extends GetxController {
  static const _themeKey = 'themeMode';
  final GetStorage _box = GetStorage();

  final Rx<ThemeMode> mode = ThemeMode.system.obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _box.read<String>(_themeKey);
    if (saved != null) {
      mode.value = ThemeMode.values.firstWhere(
        (theme) => theme.name == saved,
        orElse: () => ThemeMode.system,
      );
    }
  }

  void toggleTheme() {
    if (mode.value == ThemeMode.dark) {
      updateTheme(ThemeMode.light);
    } else {
      updateTheme(ThemeMode.dark);
    }
  }

  void updateTheme(ThemeMode themeMode) {
    mode.value = themeMode;
    _box.write(_themeKey, themeMode.name);
    Get.changeThemeMode(themeMode);
  }
}
