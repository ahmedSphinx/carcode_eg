// SettingsRepository manages app settings across SharedPreferences and Firestore.
// Provides quick local access with cloud backup for cross-device sync.

import 'package:flutter/material.dart';

import '../core/errors/failures.dart';
import '../models/settings_model.dart';
import '../services/settings_service.dart';
import '../services/firestore_service.dart';

class SettingsRepository {
  final SettingsService _settingsService;
  final FirestoreService _firestoreService;

  SettingsRepository({
    required SettingsService settingsService,
    FirestoreService? firestoreService,
  }) : _settingsService = settingsService,
       _firestoreService = firestoreService ?? FirestoreService();

  // Get current settings
  Future<SettingsModel> getSettings() async {
    return SettingsModel(
      themeMode: await _settingsService.getThemeMode(),
      locale: await _settingsService.getLocale(),
      defaultRegion: _settingsService.getDefaultRegion(),
      notificationsEnabled: _settingsService.areNotificationsEnabled(),
      analyticsEnabled: _settingsService.isAnalyticsEnabled(),
    );
  }

  // Update theme mode
  Future<void> setThemeMode(ThemeMode mode) async {
    try {
      await _settingsService.setThemeMode(mode);
    } catch (e, st) {
      throw CacheFailure('فشل تحديث الثيم', cause: e, stackTrace: st);
    }
  }

  // Update locale
  Future<void> setLocale(Locale locale) async {
    try {
      await _settingsService.setLocale(locale);
    } catch (e, st) {
      throw CacheFailure('فشل تحديث اللغة', cause: e, stackTrace: st);
    }
  }

  // Update default region
  Future<void> setDefaultRegion(String region) async {
    try {
      await _settingsService.setDefaultRegion(region);
    } catch (e, st) {
      throw CacheFailure('فشل تحديث المنطقة', cause: e, stackTrace: st);
    }
  }

  // Update notifications
  Future<void> setNotificationsEnabled(bool enabled) async {
    try {
      await _settingsService.setNotificationsEnabled(enabled);
    } catch (e, st) {
      throw CacheFailure('فشل تحديث الإشعارات', cause: e, stackTrace: st);
    }
  }

  // Update analytics
  Future<void> setAnalyticsEnabled(bool enabled) async {
    try {
      await _settingsService.setAnalyticsEnabled(enabled);
    } catch (e, st) {
      throw CacheFailure('فشل تحديث التحليلات', cause: e, stackTrace: st);
    }
  }

  // Onboarding
  isOnboardingCompleted() async {
    return await _settingsService.isOnboardingCompleted();
  }

  Future<void> setOnboardingCompleted(bool completed) async {
    try {
      await _settingsService.setOnboardingCompleted(completed);
    } catch (e, st) {
      throw CacheFailure('فشل تحديث حالة التعريف', cause: e, stackTrace: st);
    }
  }

  // Sync settings to Firestore
  Future<void> syncToFirestore(String uid) async {
    try {
      final settings = _settingsService.exportSettings();
      await _firestoreService.updateUserProfile(uid, {'preferences': settings});
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure('فشل مزامنة الإعدادات', cause: e, stackTrace: st);
    }
  }

  // Load settings from Firestore
  Future<void> loadFromFirestore(String uid) async {
    try {
      final profile = await _firestoreService.getUserProfile(uid);
      if (profile?.preferences != null) {
        await _settingsService.importSettings(profile!.preferences.toJson());
      }
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure('فشل تحميل الإعدادات', cause: e, stackTrace: st);
    }
  }

  // Clear all settings
  Future<void> clearAll() async {
    try {
      await _settingsService.clearAll();
    } catch (e, st) {
      throw CacheFailure('فشل مسح الإعدادات', cause: e, stackTrace: st);
    }
  }

  // Export settings as JSON
  Map<String, dynamic> exportSettings() {
    return _settingsService.exportSettings();
  }

  // Import settings from JSON
  Future<void> importSettings(Map<String, dynamic> settings) async {
    try {
      await _settingsService.importSettings(settings);
    } catch (e, st) {
      throw CacheFailure('فشل استيراد الإعدادات', cause: e, stackTrace: st);
    }
  }
}
