import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Theme State
class ThemeState {
  final ThemeMode themeMode;
  final bool isDarkMode;

  ThemeState({ThemeMode? themeMode})
      : themeMode = themeMode ?? ThemeMode.system,
        isDarkMode = themeMode == ThemeMode.dark;

  ThemeState copyWith({ThemeMode? themeMode}) {
    return ThemeState(themeMode: themeMode ?? this.themeMode);
  }
}

// Theme Notifier
class ThemeNotifier extends StateNotifier<ThemeState> {
  static const String _themeKey = 'theme_mode';

  ThemeNotifier() : super(ThemeState()) {
    _loadTheme();
  }

  Future<void> _loadTheme() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_themeKey);
      
      if (savedTheme != null) {
        final themeMode = _parseThemeMode(savedTheme);
        state = state.copyWith(themeMode: themeMode);
      }
    } catch (e) {
      // Keep default theme if loading fails
    }
  }

  ThemeMode _parseThemeMode(String themeString) {
    switch (themeString) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  String _themeModeToString(ThemeMode themeMode) {
    switch (themeMode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
      return 'system';
    }
  }

  Future<void> setThemeMode(ThemeMode themeMode) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_themeKey, _themeModeToString(themeMode));
      state = state.copyWith(themeMode: themeMode);
    } catch (e) {
      // Still update state even if saving fails
      state = state.copyWith(themeMode: themeMode);
    }
  }

  Future<void> toggleTheme() async {
    final newTheme = state.isDarkMode ? ThemeMode.light : ThemeMode.dark;
    await setThemeMode(newTheme);
  }

  Future<void> setSystemTheme() async {
    await setThemeMode(ThemeMode.system);
  }
}

// Theme Provider
final themeProvider = StateNotifierProvider<ThemeNotifier, ThemeState>((ref) {
  return ThemeNotifier();
});

// Helper extension to get current theme mode
extension ThemeStateExtension on ThemeState {
  bool get isLightMode => themeMode == ThemeMode.light;
  bool get isSystemMode => themeMode == ThemeMode.system;
}
