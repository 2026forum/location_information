import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Persists and provides app theme (color, brightness). Notifies listeners on change.
class ThemePreferencesService extends ChangeNotifier {
  ThemePreferencesService._();
  static final ThemePreferencesService instance = ThemePreferencesService._();

  static const String _colorKey = 'theme_color';
  static const String _brightnessKey = 'theme_brightness';
  static const int _defaultColorValue = 0xFF6750A4; // Material default seed

  Color _color = Color(_defaultColorValue);
  Brightness _brightness = Brightness.dark;

  Color get color => _color;
  Brightness get brightness => _brightness;

  ThemeData get themeData {
    return ThemeData(
      useMaterial3: true,
      brightness: _brightness,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _color,
        brightness: _brightness,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );
  }

  /// Load persisted values. Call from main() before runApp.
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final colorValue = prefs.getInt(_colorKey);
    final brightnessIndex = prefs.getInt(_brightnessKey);

    if (colorValue != null) {
      _color = Color(colorValue);
    }
    if (brightnessIndex != null) {
      _brightness = brightnessIndex == 0 ? Brightness.light : Brightness.dark;
    }
    notifyListeners();
  }

  /// Save theme and notify listeners.
  Future<void> saveTheme({
    required Color color,
    required Brightness brightness,
  }) async {
    _color = color;
    _brightness = brightness;

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_colorKey, color.toARGB32());
    await prefs.setInt(_brightnessKey, brightness == Brightness.light ? 0 : 1);
    notifyListeners();
  }
}
