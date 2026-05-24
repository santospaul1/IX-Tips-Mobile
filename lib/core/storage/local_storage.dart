import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static Future<void> setString(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(key);
  }

  static Future<void> remove(String key) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(key);
  }

  static Future<void> clearAuth() async {
    await remove('access_token');
    await remove('refresh_token');
  }

  // Theme
  static const _themeKey = 'is_dark_mode';

  static Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, value);
  }

  // Last selected date
  static const _dateKey = 'selected_date';

  static Future<String> getSelectedDate() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_dateKey) ??
        DateTime.now().toIso8601String().substring(0, 10);
  }

  static Future<void> setSelectedDate(String date) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dateKey, date);
  }
}
