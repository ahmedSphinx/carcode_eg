// SettingsBloc States for managing app settings.

import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../models/settings_model.dart';

abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

// Initial state
class SettingsInitial extends SettingsState {
  const SettingsInitial();
}

// Loading state
class SettingsLoading extends SettingsState {
  const SettingsLoading();
}

// Loaded state (success)
class SettingsLoaded extends SettingsState {
  final SettingsModel settings;

  const SettingsLoaded(this.settings);

  SettingsLoaded copyWith({
    SettingsModel? settings,
  }) {
    return SettingsLoaded(settings ?? this.settings);
  }

  @override
  List<Object?> get props => [settings];
}

// Error state
class SettingsError extends SettingsState {
  final Failure failure;
  final String message;

  const SettingsError({
    required this.failure,
    required this.message,
  });

  @override
  List<Object?> get props => [failure, message];
}

// Syncing state
class SettingsSyncing extends SettingsState {
  const SettingsSyncing();
}

// Synced state
class SettingsSynced extends SettingsState {
  final SettingsModel settings;

  const SettingsSynced(this.settings);

  @override
  List<Object?> get props => [settings];
}

// Exported state
class SettingsExported extends SettingsState {
  final Map<String, dynamic> data;

  const SettingsExported(this.data);

  @override
  List<Object?> get props => [data];
}
