import 'package:flutter/material.dart';

class AppTheme {

  // -----------------------------
  // الألوان لكل ثيم
  // -----------------------------
  // Light Theme Colors
  static const Color primaryLight = Color(0xffB7935F);
  static const Color backgroundLight = Colors.white;
  static const Color textLight = Colors.black;

  // Dark Theme Colors
  static const Color primaryDark = Color(0xff141A2E);
  static const Color backgroundDark = Color(0xff141A2E);
  static const Color textDark = Colors.white;

  // -----------------------------
  // ThemeData لكل ثيم
  // -----------------------------
  static ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    scaffoldBackgroundColor: backgroundLight,
    primaryColor: primaryLight,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryLight,
      foregroundColor: textLight,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: textLight),
      bodyMedium: TextStyle(color: textLight),
    ),
  );

  static ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    scaffoldBackgroundColor: backgroundDark,
    primaryColor: primaryDark,
    appBarTheme: const AppBarTheme(
      backgroundColor: primaryDark,
      foregroundColor: textDark,
    ),
    textTheme: const TextTheme(
      bodyLarge: TextStyle(color: textDark),
      bodyMedium: TextStyle(color: textDark),
    ),
  );

  // -----------------------------
  // طريقة سهلة للحصول على اللون الحالي حسب الثيم
  // -----------------------------
  static Color primary(bool isLight) => isLight ? primaryLight : primaryDark;
  static Color background(bool isLight) => isLight ? backgroundLight : backgroundDark;
  static Color text(bool isLight) => isLight ? textLight : textDark;
}