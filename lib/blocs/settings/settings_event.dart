// SettingsBloc Events for managing app settings.

import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

// Load settings
class SettingsLoadRequested extends SettingsEvent {
  const SettingsLoadRequested();
}

// Update theme mode
class SettingsThemeModeChanged extends SettingsEvent {
  final ThemeMode themeMode;

  const SettingsThemeModeChanged(this.themeMode);

  @override
  List<Object?> get props => [themeMode];
}

// Update locale
class SettingsLocaleChanged extends SettingsEvent {
  final Locale locale;

  const SettingsLocaleChanged(this.locale);

  @override
  List<Object?> get props => [locale];
}

// Update default region
class SettingsDefaultRegionChanged extends SettingsEvent {
  final String region;

  const SettingsDefaultRegionChanged(this.region);

  @override
  List<Object?> get props => [region];
}

// Update notifications
class SettingsNotificationsToggled extends SettingsEvent {
  final bool enabled;

  const SettingsNotificationsToggled(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

// Update analytics
class SettingsAnalyticsToggled extends SettingsEvent {
  final bool enabled;

  const SettingsAnalyticsToggled(this.enabled);

  @override
  List<Object?> get props => [enabled];
}

// Sync to Firestore
class SettingsSyncRequested extends SettingsEvent {
  final String uid;

  const SettingsSyncRequested(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Load from Firestore
class SettingsLoadFromFirestoreRequested extends SettingsEvent {
  final String uid;

  const SettingsLoadFromFirestoreRequested(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Clear all settings
class SettingsClearRequested extends SettingsEvent {
  const SettingsClearRequested();
}

// Export settings
class SettingsExportRequested extends SettingsEvent {
  const SettingsExportRequested();
}

// Import settings
class SettingsImportRequested extends SettingsEvent {
  final Map<String, dynamic> settings;

  const SettingsImportRequested(this.settings);

  @override
  List<Object?> get props => [settings];
}
