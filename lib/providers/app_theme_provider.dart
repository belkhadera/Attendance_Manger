import 'package:flutter/material.dart';
import '../services/hive_service.dart';

class AppThemeProvider extends ChangeNotifier {
  static const String _darkModeKey = 'darkMode';
  bool _isDark = false;

  bool get isDark => _isDark;

  Future<void> load() async {
    final box = HiveService.settingsBox;
    _isDark = box.get(_darkModeKey, defaultValue: false) as bool;
    notifyListeners();
  }

  void toggleDarkMode(bool value) {
    _isDark = value;
    HiveService.settingsBox.put(_darkModeKey, value);
    notifyListeners();
  }
}

