// lib/theme/theme_manager.dart

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeManager with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark; // Default to system theme
  static const String _themeModeKey = 'themeMode';

  ThemeManager() {
    _loadThemeMode(); // Load theme when manager is instantiated
  }

  ThemeMode get themeMode => _themeMode;

  Future<void> _loadThemeMode() async {
    final prefs = await SharedPreferences.getInstance();
    final storedTheme = prefs.getString(_themeModeKey);

    if (storedTheme == 'light') {
      _themeMode = ThemeMode.light;
    } else if (storedTheme == 'dark') {
      _themeMode = ThemeMode.dark;
    } else {
      _themeMode = ThemeMode.system; // Default or if not found
    }
    notifyListeners(); // Notify listeners after loading
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return; // No change needed

    _themeMode = mode;
    _saveThemeMode(mode);
    notifyListeners(); // Notify listeners to rebuild widgets that depend on theme
  }

  Future<void> _saveThemeMode(ThemeMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    String themeString;
    switch (mode) {
      case ThemeMode.light:
        themeString = 'light';
        break;
      case ThemeMode.dark:
        themeString = 'dark';
        break;
      case ThemeMode.system:
        themeString = 'system';
        break;
    }
    await prefs.setString(_themeModeKey, themeString);
  }
}