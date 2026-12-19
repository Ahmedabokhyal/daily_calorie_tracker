import 'package:flutter/material.dart';

import '../../data/services/preferences_service.dart';

/// Persists and provides dynamic app locale (`en` / `ar`) and theme mode
/// via `SharedPreferences`. Switching languages takes effect immediately
/// without losing any user profile, meal logs, or settings.
class LocaleProvider extends ChangeNotifier {
  LocaleProvider(this._preferencesService) {
    _locale = Locale(_preferencesService.getLanguageCode());
    _themeMode = _preferencesService.getThemeMode();
  }

  final PreferencesService _preferencesService;

  late Locale _locale;
  late ThemeMode _themeMode;

  Locale get locale => _locale;
  ThemeMode get themeMode => _themeMode;
  bool get isArabic => _locale.languageCode == 'ar';

  Future<void> setLocale(String languageCode) async {
    if (languageCode != 'en' && languageCode != 'ar') return;
    if (_locale.languageCode == languageCode) return;
    _locale = Locale(languageCode);
    await _preferencesService.setLanguageCode(languageCode);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    await _preferencesService.setThemeMode(mode);
    notifyListeners();
  }
}
