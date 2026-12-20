import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class PreferencesService extends ChangeNotifier {
  static const String _themeKey = 'theme_mode';
  static const String _localeKey = 'locale';
  static const String _biometricUnlockKey = 'biometric_unlock_enabled';
  static const String _introCompletedKey = 'app_intro_completed';

  ThemeMode _themeMode = ThemeMode.light;
  Locale _locale = const Locale('es');
  /// Por defecto activo: si el dispositivo no tiene biometría, se omite el prompt.
  bool _biometricUnlockEnabled = true;
  bool _introCompleted = false;

  ThemeMode get themeMode => _themeMode;
  Locale get locale => _locale;
  bool get biometricUnlockEnabled => _biometricUnlockEnabled;
  bool get introCompleted => _introCompleted;

  Future<void> loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    final themeModeString = prefs.getString(_themeKey) ?? 'light';
    _themeMode = themeModeString == 'dark' ? ThemeMode.dark : ThemeMode.light;
    
    final localeString = prefs.getString(_localeKey) ?? 'es';
    _locale = Locale(localeString);

    _biometricUnlockEnabled = prefs.getBool(_biometricUnlockKey) ?? true;
    _introCompleted = prefs.getBool(_introCompletedKey) ?? false;
    
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_themeKey, mode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  Future<void> setLocale(Locale locale) async {
    _locale = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_localeKey, locale.languageCode);
    notifyListeners();
  }

  Future<void> setBiometricUnlockEnabled(bool enabled) async {
    _biometricUnlockEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_biometricUnlockKey, enabled);
    notifyListeners();
  }

  Future<void> setIntroCompleted(bool completed) async {
    _introCompleted = completed;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_introCompletedKey, completed);
    notifyListeners();
  }

  bool get isDarkMode => _themeMode == ThemeMode.dark;
}
