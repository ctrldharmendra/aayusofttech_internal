import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

/// Stores the user's theme choice. With no saved choice the app starts in
/// light mode, even when the phone is set to dark mode. The user can still
/// opt in to following the phone setting from the More page.
class ThemeController extends GetxController {
  static const String _storageKey = 'theme_mode';

  final GetStorage _storage = GetStorage();
  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  @override
  void onInit() {
    super.onInit();
    final saved = _storage.read(_storageKey)?.toString();
    if (saved == 'light') {
      themeMode.value = ThemeMode.light;
    } else if (saved == 'dark') {
      themeMode.value = ThemeMode.dark;
    } else if (saved == 'system') {
      themeMode.value = ThemeMode.system;
    } else {
      themeMode.value = ThemeMode.light;
    }
  }

  bool get followsSystem => themeMode.value == ThemeMode.system;

  bool isDark(BuildContext context) {
    switch (themeMode.value) {
      case ThemeMode.dark:
        return true;
      case ThemeMode.light:
        return false;
      case ThemeMode.system:
        return MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    }
  }

  /// Switches to the opposite of what is shown right now and remembers it.
  void toggle(BuildContext context) {
    final next = isDark(context) ? ThemeMode.light : ThemeMode.dark;
    themeMode.value = next;
    _storage.write(_storageKey, next == ThemeMode.dark ? 'dark' : 'light');
  }

  /// Clears the manual choice so the app follows the phone again.
  void followSystem() {
    themeMode.value = ThemeMode.system;
    _storage.write(_storageKey, 'system');
  }
}
