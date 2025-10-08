// SettingsBloc manages app settings with local and cloud sync.
// Coordinates between SettingsService (SharedPreferences) and Firestore.

import 'package:carcode_eg/models/settings_model.dart';
import 'package:carcode_eg/services/logging_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failures.dart';
import '../../repositories/settings_repository.dart';
import 'settings_event.dart';
import 'settings_state.dart';

class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsRepository repository;

  SettingsBloc({required this.repository}) : super(const SettingsInitial()) {
    on<SettingsLoadRequested>(_onLoadRequested);
    on<SettingsThemeModeChanged>(_onThemeModeChanged);
    on<SettingsLocaleChanged>(_onLocaleChanged);
    on<SettingsDefaultRegionChanged>(_onDefaultRegionChanged);
    on<SettingsNotificationsToggled>(_onNotificationsToggled);
    on<SettingsAnalyticsToggled>(_onAnalyticsToggled);
    on<SettingsSyncRequested>(_onSyncRequested);
    on<SettingsLoadFromFirestoreRequested>(_onLoadFromFirestoreRequested);
    on<SettingsClearRequested>(_onClearRequested);
    on<SettingsExportRequested>(_onExportRequested);
    on<SettingsImportRequested>(_onImportRequested);
  }

  Future<void> _onLoadRequested(
    SettingsLoadRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());

    try {
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحميل الإعدادات $e',
          ),
        );
      }
    }
  }

  Future<void> _onThemeModeChanged(
    SettingsThemeModeChanged event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await repository.setThemeMode(event.themeMode);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث الثيم',
          ),
        );
      }
    }
  }

  Future<void> _onLocaleChanged(
    SettingsLocaleChanged event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await repository.setLocale(event.locale);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث اللغة',
          ),
        );
      }
    }
  }

  Future<void> _onDefaultRegionChanged(
    SettingsDefaultRegionChanged event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await repository.setDefaultRegion(event.region);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث المنطقة',
          ),
        );
      }
    }
  }

  Future<void> _onNotificationsToggled(
    SettingsNotificationsToggled event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await repository.setNotificationsEnabled(event.enabled);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث الإشعارات',
          ),
        );
      }
    }
  }

  Future<void> _onAnalyticsToggled(
    SettingsAnalyticsToggled event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      await repository.setAnalyticsEnabled(event.enabled);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث التحليلات',
          ),
        );
      }
    }
  }

  Future<void> _onSyncRequested(
    SettingsSyncRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsSyncing());

    try {
      await repository.syncToFirestore(event.uid);
      final settings = await repository.getSettings();
      emit(SettingsSynced(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل مزامنة الإعدادات',
          ),
        );
      }
    }
  }

  Future<void> _onLoadFromFirestoreRequested(
    SettingsLoadFromFirestoreRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());

    try {
      await repository.loadFromFirestore(event.uid);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحميل الإعدادات من السحابة',
          ),
        );
      }
    }
  }

  Future<void> _onClearRequested(
    SettingsClearRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());

    try {
      await repository.clearAll();
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل مسح الإعدادات',
          ),
        );
      }
    }
  }

  Future<void> _onExportRequested(
    SettingsExportRequested event,
    Emitter<SettingsState> emit,
  ) async {
    try {
      final data = repository.exportSettings();
      emit(SettingsExported(data));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تصدير الإعدادات',
          ),
        );
      }
    }
  }

  Future<void> _onImportRequested(
    SettingsImportRequested event,
    Emitter<SettingsState> emit,
  ) async {
    emit(const SettingsLoading());

    try {
      await repository.importSettings(event.settings);
      final settings = await repository.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      if (e is Failure) {
        emit(SettingsError(failure: e, message: e.message));
      } else {
        emit(
          SettingsError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل استيراد الإعدادات',
          ),
        );
      }
    }
  }
}
