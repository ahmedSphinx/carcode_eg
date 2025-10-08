// SettingsModel represents user preferences and app configuration.
// Synced between SharedPreferences (local) and Firestore (cloud).

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class SettingsModel extends Equatable {
  final ThemeMode themeMode;
  final Locale locale;
  final String defaultRegion;
  final bool notificationsEnabled;
  final bool analyticsEnabled;
  final bool ttsEnabled;
  final double ttsSpeed;
  final bool offlineModeEnabled;

  const SettingsModel({
    this.themeMode = ThemeMode.system,
    this.locale = const Locale('ar'),
    this.defaultRegion = 'USA',
    this.notificationsEnabled = true,
    this.analyticsEnabled = true,
    this.ttsEnabled = false,
    this.ttsSpeed = 1.0,
    this.offlineModeEnabled = true,
  });

  SettingsModel copyWith({
    ThemeMode? themeMode,
    Locale? locale,
    String? defaultRegion,
    bool? notificationsEnabled,
    bool? analyticsEnabled,
    bool? ttsEnabled,
    double? ttsSpeed,
    bool? offlineModeEnabled,
  }) {
    return SettingsModel(
      themeMode: themeMode ?? this.themeMode,
      locale: locale ?? this.locale,
      defaultRegion: defaultRegion ?? this.defaultRegion,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      ttsEnabled: ttsEnabled ?? this.ttsEnabled,
      ttsSpeed: ttsSpeed ?? this.ttsSpeed,
      offlineModeEnabled: offlineModeEnabled ?? this.offlineModeEnabled,
    );
  }

  Map<String, dynamic> toJson() {
    String themeModeStr;
    switch (themeMode) {
      case ThemeMode.light:
        themeModeStr = 'light';
        break;
      case ThemeMode.dark:
        themeModeStr = 'dark';
        break;
      case ThemeMode.system:
        themeModeStr = 'system';
        break;
    }

    return {
      'themeMode': themeModeStr,
      'locale': locale.languageCode,
      'defaultRegion': defaultRegion,
      'notificationsEnabled': notificationsEnabled,
      'analyticsEnabled': analyticsEnabled,
      'ttsEnabled': ttsEnabled,
      'ttsSpeed': ttsSpeed,
      'offlineModeEnabled': offlineModeEnabled,
    };
  }

  factory SettingsModel.fromJson(Map<String, dynamic> json) {
    ThemeMode themeMode;
    switch (json['themeMode']) {
      case 'light':
        themeMode = ThemeMode.light;
        break;
      case 'dark':
        themeMode = ThemeMode.dark;
        break;
      default:
        themeMode = ThemeMode.system;
    }

    return SettingsModel(
      themeMode: themeMode,
      locale: Locale(json['locale'] ?? 'ar'),
      defaultRegion: json['defaultRegion'] ?? 'USA',
      notificationsEnabled: json['notificationsEnabled'] ?? true,
      analyticsEnabled: json['analyticsEnabled'] ?? true,
      ttsEnabled: json['ttsEnabled'] ?? false,
      ttsSpeed: (json['ttsSpeed'] ?? 1.0).toDouble(),
      offlineModeEnabled: json['offlineModeEnabled'] ?? true,
    );
  }

  @override
  List<Object?> get props => [
        themeMode,
        locale,
        defaultRegion,
        notificationsEnabled,
        analyticsEnabled,
        ttsEnabled,
        ttsSpeed,
        offlineModeEnabled,
      ];
}
