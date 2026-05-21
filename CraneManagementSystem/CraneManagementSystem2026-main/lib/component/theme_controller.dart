import 'package:fleet_management/component/theme_class.dart';
import 'package:fleet_management/utils/preference_utils.dart';
import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  /*ThemeData _currentTheme = ThemeData.light();

  ThemeData get currentTheme => _currentTheme;

  bool get isDarkTheme => _currentTheme.brightness == Brightness.dark;

  void toggleTheme() {
    _currentTheme = _currentTheme == ThemeData.light()
        ? ThemeData.dark()
        : ThemeData.light();
    notifyListeners();
  }*/

  //TODO : Without pref store
  /*ThemeData _currentTheme = ThemeClass.lightTheme;

  ThemeData get currentTheme => _currentTheme;

  bool get isDarkTheme => _currentTheme == ThemeClass.darkTheme;

  void toggleTheme() {
    _currentTheme = (_currentTheme == ThemeClass.lightTheme)
        ? ThemeClass.darkTheme
        : ThemeClass.lightTheme;
    notifyListeners();
  }*/

  //TODO : With pref store
  ThemeData? _currentTheme;

  ThemeController() {
    _loadTheme();
  }

  ThemeData get currentTheme => _currentTheme ?? ThemeClass.lightTheme;

  bool get isDarkTheme => _currentTheme == ThemeClass.darkTheme;

  void toggleTheme() {
    _currentTheme = (_currentTheme == ThemeClass.lightTheme)
        ? ThemeClass.darkTheme
        : ThemeClass.lightTheme;
    _saveTheme();
    notifyListeners();
  }

  void setLightTheme() {
    _currentTheme = ThemeClass.lightTheme;
    _saveTheme();
    notifyListeners();
  }

  // Load theme from shared preferences using PreferenceUtils
  Future<void> _loadTheme() async {
    bool isDarkTheme = PreferenceUtils.getIsTheme();
    _currentTheme = isDarkTheme ? ThemeClass.darkTheme : ThemeClass.lightTheme;
    notifyListeners();
  }

  // Save theme to shared preferences using PreferenceUtils
  Future<void> _saveTheme() async {
    await PreferenceUtils.setIsTheme(isDarkTheme);
  }
}
