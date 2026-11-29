import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const _themeKey = 'theme_mode';
  static const _langKey = 'language_code';
  static const _adhanEnabledKey = 'adhan_enabled';
  static const _notificationsEnabledKey = 'notifications_enabled';
  static const _calcMethodKey = 'calc_method';
  static const _madhabKey = 'madhab';
  static const _manualLatKey = 'manual_lat';
  static const _manualLngKey = 'manual_lng';
  static const _useManualLocationKey = 'use_manual_location';

  final SharedPreferences prefs;
  SettingsService(this.prefs);

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService(prefs);
  }

  ThemeMode getThemeMode() {
    final v = prefs.getString(_themeKey);
    switch (v) {
      case 'dark':
        return ThemeMode.dark;
      case 'system':
        return ThemeMode.system;
      case 'light':
      default:
        return ThemeMode.light;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final v = switch (mode) {
      ThemeMode.dark => 'dark',
      ThemeMode.system => 'system',
      _ => 'light',
    };
    await prefs.setString(_themeKey, v);
  }

  String getLanguageCode() => prefs.getString(_langKey) ?? 'ar';
  Future<void> setLanguageCode(String code) => prefs.setString(_langKey, code);

  bool getAdhanEnabled() => prefs.getBool(_adhanEnabledKey) ?? true;
  Future<void> setAdhanEnabled(bool v) => prefs.setBool(_adhanEnabledKey, v);

  bool getNotificationsEnabled() => prefs.getBool(_notificationsEnabledKey) ?? true;
  Future<void> setNotificationsEnabled(bool v) => prefs.setBool(_notificationsEnabledKey, v);

  String getCalcMethod() => prefs.getString(_calcMethodKey) ?? 'egyptian';
  Future<void> setCalcMethod(String v) => prefs.setString(_calcMethodKey, v);

  String getMadhab() => prefs.getString(_madhabKey) ?? 'shafi';
  Future<void> setMadhab(String v) => prefs.setString(_madhabKey, v);

  bool getUseManualLocation() => prefs.getBool(_useManualLocationKey) ?? false;
  Future<void> setUseManualLocation(bool v) => prefs.setBool(_useManualLocationKey, v);

  double? getManualLat() => prefs.getDouble(_manualLatKey);
  double? getManualLng() => prefs.getDouble(_manualLngKey);
  Future<void> setManualLocation(double lat, double lng) async {
    await prefs.setDouble(_manualLatKey, lat);
    await prefs.setDouble(_manualLngKey, lng);
  }
}
