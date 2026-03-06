import 'package:flutter/material.dart';

class LocaleProvider extends ChangeNotifier {

  Locale currentLocale = const Locale('ar');

  ThemeMode themeMode = ThemeMode.light;

  void changeLanguage(String code) {
    currentLocale = Locale(code);
    notifyListeners();
  }

  void changeTheme(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }
}