import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

enum ThemeOption { light, dark, system }

class ThemeProvider extends ChangeNotifier {
  late Box _box;
  ThemeOption _themeOption = ThemeOption.system;

  ThemeProvider() {
    _loadTheme();
  }

  ThemeOption get themeOption => _themeOption;

  ThemeMode get themeMode {
    switch (_themeOption) {
      case ThemeOption.light:
        return ThemeMode.light;
      case ThemeOption.dark:
        return ThemeMode.dark;
      case ThemeOption.system:
        return ThemeMode.system;
    }
  }

  void _loadTheme() async {
    _box = await Hive.openBox('theme_settings');
    final savedTheme = _box.get('theme_option', defaultValue: 'system');

    switch (savedTheme) {
      case 'light':
        _themeOption = ThemeOption.light;
        break;
      case 'dark':
        _themeOption = ThemeOption.dark;
        break;
      default:
        _themeOption = ThemeOption.system;
        break;
    }
    notifyListeners();
  }

  void setTheme(ThemeOption themeOption) {
    _themeOption = themeOption;
    _box.put('theme_option', themeOption.name);
    notifyListeners();
  }

  String get themeDisplayName {
    switch (_themeOption) {
      case ThemeOption.light:
        return 'Light';
      case ThemeOption.dark:
        return 'Dark';
      case ThemeOption.system:
        return 'System';
    }
  }
}