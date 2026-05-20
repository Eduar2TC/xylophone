import 'package:flutter/material.dart';
import 'package:xylophone/core/constants/app_themes.dart';
import 'package:xylophone/core/helpers/prefs_helper.dart';

enum AppTheme {  system, light, dark, ocean, charcoal }

extension AppThemeExtension on AppTheme {
  String get storageKey => toString().split('.').last;

  static AppTheme fromStorageKey(String key) =>
      AppTheme.values.firstWhere(
        (e) => e.storageKey == key,
        orElse: () => AppTheme.charcoal,
      );
}

class ThemeProvider extends ChangeNotifier {
  static final Map<AppTheme, ThemeData> _themeMap = {
    AppTheme.charcoal: AppThemes.charcoal,
    AppTheme.light: AppThemes.light,
    AppTheme.dark: AppThemes.dark,
    AppTheme.ocean: AppThemes.ocean,
  };

  static final Map<AppTheme, ThemeMode> _themeModeMap = {
    AppTheme.light: ThemeMode.light,
    AppTheme.dark: ThemeMode.dark,
    AppTheme.system: ThemeMode.system,
    AppTheme.charcoal: ThemeMode.dark,
    AppTheme.ocean: ThemeMode.dark,
  };

  AppTheme _currentTheme = AppTheme.charcoal;
  VoidCallback? _platformBrightnessListener;

  ThemeProvider() {
    loadTheme();
  }

  Future<void> loadTheme() async {
    final themeKey = (await PrefsHelper.prefs).getString('app_theme');
    if (themeKey != null) {
      _currentTheme = AppThemeExtension.fromStorageKey(themeKey);
    }
    _setupSystemThemeListener();
    notifyListeners();
  }

  void _setupSystemThemeListener() {
    _removePlatformBrightnessListener();
    
    if (_currentTheme == AppTheme.system) {
      _platformBrightnessListener = () {
        notifyListeners();
      };
      WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
          _platformBrightnessListener;
    }
  }

  void _removePlatformBrightnessListener() {
    if (_platformBrightnessListener != null) {
      WidgetsBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
          null;
      _platformBrightnessListener = null;
    }
  }

  AppTheme get currentTheme => _currentTheme;

  Future<void> setTheme(AppTheme theme) async {
    _currentTheme = theme;
    (await PrefsHelper.prefs).setString('app_theme', theme.storageKey);
    _setupSystemThemeListener();
    notifyListeners();
  }

  ThemeMode get themeMode => _themeModeMap[_currentTheme] ?? ThemeMode.system;

  ThemeData get themeData {
    if (_currentTheme == AppTheme.system) {
      final platformBrightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
      if (platformBrightness == Brightness.dark) {
        return AppThemes.dark;
      } else {
        return AppThemes.light;
      }
    }
    
    return _themeMap[_currentTheme] ?? AppThemes.charcoal;
  }

  @override
  void dispose() {
    _removePlatformBrightnessListener();
    super.dispose();
  }
}
