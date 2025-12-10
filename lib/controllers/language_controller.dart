import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

class LanguageController extends GetxController {
  static const _key = 'locale';
  final GetStorage _box = GetStorage();

  final Rx<Locale> locale = const Locale('ckb', 'IQ').obs;

  bool get isRtl => locale.value.languageCode == 'ckb';

  @override
  void onInit() {
    super.onInit();
    final stored = _box.read<String>(_key);
    if (stored != null) {
      final parts = stored.split('_');
      if (parts.length == 2) {
        locale.value = Locale(parts[0], parts[1]);
      }
    }
  }

  void setLocale(Locale newLocale) {
    locale.value = newLocale;
    _box.write(_key, '${newLocale.languageCode}_${newLocale.countryCode}');
    Get.updateLocale(newLocale);
  }

  void toggleLocale() {
    if (locale.value.languageCode == 'ckb') {
      setLocale(const Locale('en', 'US'));
    } else {
      setLocale(const Locale('ckb', 'IQ'));
    }
  }
}
