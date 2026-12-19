import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';

/// Stateless wrapper around `SharedPreferences` strictly for device-level
/// UI preferences (`language_code` and `theme_mode`).
class PreferencesService {
  PreferencesService(this._prefs);

  final SharedPreferences _prefs;

  String getLanguageCode() {
    return _prefs.getString(AppLimits.prefLanguageCode) ?? 'en';
  }

  Future<void> setLanguageCode(String code) async {
    await _prefs.setString(AppLimits.prefLanguageCode, code);
  }

  ThemeMode getThemeMode() {
    final stored = _prefs.getString(AppLimits.prefThemeMode);
    switch (stored) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final value = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
    };
    await _prefs.setString(AppLimits.prefThemeMode, value);
  }
}
