// AppBloc controls global app-level state: theme mode, locale, onboarding flag.
// This bloc is intentionally lightweight and pure (UI-agnostic).
// Uses SettingsRepository to persist preferences.

import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

import '../../repositories/settings_repository.dart';

part 'app_event.dart';
part 'app_state.dart';

class AppBloc extends Bloc<AppEvent, AppState> {
  final SettingsRepository _settingsRepository;

  AppBloc({required SettingsRepository settingsRepository})
      : _settingsRepository = settingsRepository,
        super(const AppState(
          themeMode: ThemeMode.system,
          locale: Locale('ar'),
          seenOnboarding: false,
        )) {
    on<AppStarted>(_onAppStarted);
    on<AppSetThemeMode>(_onSetThemeMode);
    on<AppSetLocale>(_onSetLocale);
    on<AppSetOnboardingSeen>(_onSetOnboardingSeen);
  }

  Future<void> _onAppStarted(AppStarted event, Emitter<AppState> emit) async {
    try {
      // Load preferences from SharedPreferences
      final settings = await _settingsRepository.getSettings();
      final onboardingCompleted = await _settingsRepository.isOnboardingCompleted();

      emit(AppState(
        themeMode: settings.themeMode,
        locale: settings.locale,
        seenOnboarding: onboardingCompleted,
      ));
    } catch (e) {
      // On error, use defaults
      emit(state);
    }
  }

  Future<void> _onSetThemeMode(AppSetThemeMode event, Emitter<AppState> emit) async {
    emit(state.copyWith(themeMode: event.mode));
    try {
      await _settingsRepository.setThemeMode(event.mode);
    } catch (e) {
      // Silently fail - UI state is still updated
    }
  }

  Future<void> _onSetLocale(AppSetLocale event, Emitter<AppState> emit) async {
    emit(state.copyWith(locale: event.locale));
    try {
      await _settingsRepository.setLocale(event.locale);
    } catch (e) {
      // Silently fail - UI state is still updated
    }
  }

  Future<void> _onSetOnboardingSeen(AppSetOnboardingSeen event, Emitter<AppState> emit) async {
    emit(state.copyWith(seenOnboarding: event.seen));
    try {
      await _settingsRepository.setOnboardingCompleted(event.seen);
    } catch (e) {
      // Silently fail - UI state is still updated
    }
  }
}
