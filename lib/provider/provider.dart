import 'package:flutter/material.dart';
import '../core/services/settings_service.dart';

class LocaleProvider extends ChangeNotifier {
  final SettingsService settings;

  Locale currentLocale;
  ThemeMode themeMode;
  bool adhanEnabled;
  bool notificationsEnabled;

  LocaleProvider(this.settings)
      : currentLocale = Locale(settings.getLanguageCode()),
        themeMode = settings.getThemeMode(),
        adhanEnabled = settings.getAdhanEnabled(),
        notificationsEnabled = settings.getNotificationsEnabled();

  Future<void> changeLanguage(String code) async {
    currentLocale = Locale(code);
    await settings.setLanguageCode(code);
    notifyListeners();
  }

  Future<void> changeTheme(ThemeMode mode) async {
    themeMode = mode;
    await settings.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setAdhanEnabled(bool v) async {
    adhanEnabled = v;
    await settings.setAdhanEnabled(v);
    notifyListeners();
  }

  Future<void> setNotificationsEnabled(bool v) async {
    notificationsEnabled = v;
    await settings.setNotificationsEnabled(v);
    notifyListeners();
  }
}
