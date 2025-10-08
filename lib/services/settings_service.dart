// SettingsService manages app settings using SharedPreferences.
// Provides quick access to user preferences with fallback defaults.

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsService {
  static const String _themeModeKey = 'theme_mode';
  static const String _localeKey = 'locale';
  static const String _onboardingCompletedKey = 'onboarding_completed';
  static const String _defaultRegionKey = 'default_region';
  static const String _notificationsEnabledKey = 'notifications_enabled';
  static const String _analyticsEnabledKey = 'analytics_enabled';
    SharedPreferences? _prefs;

  SettingsService([SharedPreferences?prefs]) : _prefs = prefs!;

  Future<SharedPreferences> get _getPrefs async {
    return _prefs!;
  }

  static Future<SettingsService> create() async {
    final prefs = await SharedPreferences.getInstance();
    return SettingsService(prefs);
  }

  // Theme Mode
  Future<ThemeMode> getThemeMode() async {
    final value = _prefs!.getString(_themeModeKey);
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    String value;
    switch (mode) {
      case ThemeMode.light:
        value = 'light';
        break;
      case ThemeMode.dark:
        value = 'dark';
        break;
      case ThemeMode.system:
        value = 'system';
        break;
    }
    await _prefs!.setString(_themeModeKey, value);
  }

  // Locale
  Future<Locale> getLocale() async {
    final prefs = await _getPrefs;
    final value = _prefs!.getString(_localeKey);
    if (value == null) return const Locale('ar'); // Arabic default
    return Locale(value);
  }

  Future<void> setLocale(Locale locale) async {
    await _prefs!.setString(_localeKey, locale.languageCode);
  }

  // Onboarding
  Future<bool> isOnboardingCompleted() async {
    final prefs = await _getPrefs;
    return _prefs!.getBool(_onboardingCompletedKey) ?? false;
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    await _prefs!.setBool(_onboardingCompletedKey, completed);
  }

  // Default Region
  String getDefaultRegion() {
    return _prefs!.getString(_defaultRegionKey) ?? 'USA';
  }

  Future<void> setDefaultRegion(String region) async {
    await _prefs!.setString(_defaultRegionKey, region);
  }

  // Notifications
  bool areNotificationsEnabled() {
    return _prefs!.getBool(_notificationsEnabledKey) ?? true;
  }

  Future<void> setNotificationsEnabled(bool enabled) async {
    await _prefs!.setBool(_notificationsEnabledKey, enabled);
  }

  // Analytics
  bool isAnalyticsEnabled() {
    return _prefs!.getBool(_analyticsEnabledKey) ?? true;
  }

  Future<void> setAnalyticsEnabled(bool enabled) async {
    await _prefs!.setBool(_analyticsEnabledKey, enabled);
  }

  // Clear all settings
  Future<void> clearAll() async {
    await _prefs!.clear();
  }

  // Export settings as JSON
  Map<String, dynamic> exportSettings() {
    return {
      'themeMode': _prefs!.getString(_themeModeKey),
      'locale': _prefs!.getString(_localeKey),
      'onboardingCompleted': _prefs!.getBool(_onboardingCompletedKey),
      'defaultRegion': _prefs!.getString(_defaultRegionKey),
      'notificationsEnabled': _prefs!.getBool(_notificationsEnabledKey),
      'analyticsEnabled': _prefs!.getBool(_analyticsEnabledKey),
    };
  }

  // Import settings from JSON
  Future<void> importSettings(Map<String, dynamic> settings) async {
    if (settings['themeMode'] != null) {
      await _prefs!.setString(_themeModeKey, settings['themeMode']);
    }
    if (settings['locale'] != null) {
      await _prefs!.setString(_localeKey, settings['locale']);
    }
    if (settings['onboardingCompleted'] != null) {
      await _prefs!.setBool(
        _onboardingCompletedKey,
        settings['onboardingCompleted'],
      );
    }
    if (settings['defaultRegion'] != null) {
      await _prefs!.setString(_defaultRegionKey, settings['defaultRegion']);
    }
    if (settings['notificationsEnabled'] != null) {
      await _prefs!.setBool(
        _notificationsEnabledKey,
        settings['notificationsEnabled'],
      );
    }
    if (settings['analyticsEnabled'] != null) {
      await _prefs!.setBool(_analyticsEnabledKey, settings['analyticsEnabled']);
    }
  }
}
