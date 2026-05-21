import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeController extends GetxController {
  RxBool isDark = true.obs;

  /// SharedPreferences key for theme
  static const String _themeKey = 'isDarkTheme';

  @override
  void onInit() {
    super.onInit();
    _loadTheme();
  }

  /// Load theme preference from SharedPreferences
  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    isDark.value = prefs.getBool(_themeKey) ?? true; // Default to dark theme
  }

  /// Save theme preference to SharedPreferences
  Future<void> _saveTheme(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
  }

  /// Toggle theme and save preference
  void toggleTheme(bool value) {
    isDark.value = value;
    _saveTheme(value);
  }

  Color get textColorLight => isDark.value ? Colors.white : Colors.black;

  Color get backgroundColor => isDark.value ? Colors.white : Colors.black;

  Color get appBarColor => isDark.value ? Colors.blue : Colors.black;

  Color get borderColor => isDark.value ? Colors.black : Colors.white;

  Color get textColorDark => isDark.value ? Colors.black : Colors.white;

  Color get appBarBgColor => isDark.value ? Colors.blue : Colors.black;
}
