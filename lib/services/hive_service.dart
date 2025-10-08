// HiveService provides local caching for offline VIN history.
// Syncs with Firestore when connectivity is restored.

import 'package:hive_flutter/hive_flutter.dart';

import '../core/errors/failures.dart';

class HiveService {
  static const String _historyBoxName = 'vin_history';
  static const String _settingsBoxName = 'app_settings';
  static const String _queueBoxName = 'sync_queue';

  Box<Map>? _historyBox;
  Box<Map>? _settingsBox;
  Box<Map>? _queueBox;

  // Initialize Hive and open boxes
  Future<void> init() async {
    try {
      await Hive.initFlutter();
      _historyBox = await Hive.openBox<Map>(_historyBoxName);
      _settingsBox = await Hive.openBox<Map>(_settingsBoxName);
      _queueBox = await Hive.openBox<Map>(_queueBoxName);
    } catch (e, st) {
      throw CacheFailure('فشل تهيئة Hive', cause: e, stackTrace: st);
    }
  }

  // History Operations
  Future<void> saveHistoryItem(String vin, Map<String, dynamic> data) async {
    try {
      await _historyBox?.put(vin, data);
    } catch (e, st) {
      throw CacheFailure('فشل حفظ العنصر محلياً', cause: e, stackTrace: st);
    }
  }

  Map<String, dynamic>? getHistoryItem(String vin) {
    try {
      final data = _historyBox?.get(vin);
      return data?.cast<String, dynamic>();
    } catch (e, st) {
      throw CacheFailure('فشل جلب العنصر', cause: e, stackTrace: st);
    }
  }

  List<Map<String, dynamic>> getAllHistory() {
    try {
      return _historyBox?.values
              .map((e) => e.cast<String, dynamic>())
              .toList() ??
          [];
    } catch (e, st) {
      throw CacheFailure('فشل جلب السجل', cause: e, stackTrace: st);
    }
  }

  Future<void> deleteHistoryItem(String vin) async {
    try {
      await _historyBox?.delete(vin);
    } catch (e, st) {
      throw CacheFailure('فشل حذف العنصر', cause: e, stackTrace: st);
    }
  }

  Future<void> clearHistory() async {
    try {
      await _historyBox?.clear();
    } catch (e, st) {
      throw CacheFailure('فشل مسح السجل', cause: e, stackTrace: st);
    }
  }

  // Settings Operations
  Future<void> saveSetting(String key, dynamic value) async {
    try {
      await _settingsBox?.put(key, {'value': value});
    } catch (e, st) {
      throw CacheFailure('فشل حفظ الإعداد', cause: e, stackTrace: st);
    }
  }

  dynamic getSetting(String key, {dynamic defaultValue}) {
    try {
      final data = _settingsBox?.get(key);
      return data?['value'] ?? defaultValue;
    } catch (e) {
      return defaultValue;
    }
  }

  Future<void> deleteSetting(String key) async {
    try {
      await _settingsBox?.delete(key);
    } catch (e, st) {
      throw CacheFailure('فشل حذف الإعداد', cause: e, stackTrace: st);
    }
  }

  // Sync Queue Operations (for offline mode)
  Future<void> addToSyncQueue(String id, Map<String, dynamic> data) async {
    try {
      await _queueBox?.put(id, data);
    } catch (e, st) {
      throw CacheFailure('فشل إضافة للطابور', cause: e, stackTrace: st);
    }
  }

  List<MapEntry<String, Map<String, dynamic>>> getSyncQueue() {
    try {
      return _queueBox?.toMap().entries.map((e) {
            return MapEntry(e.key.toString(), e.value.cast<String, dynamic>());
          }).toList() ??
          [];
    } catch (e, st) {
      throw CacheFailure('فشل جلب الطابور', cause: e, stackTrace: st);
    }
  }

  Future<void> removeFromSyncQueue(String id) async {
    try {
      await _queueBox?.delete(id);
    } catch (e, st) {
      throw CacheFailure('فشل حذف من الطابور', cause: e, stackTrace: st);
    }
  }

  Future<void> clearSyncQueue() async {
    try {
      await _queueBox?.clear();
    } catch (e, st) {
      throw CacheFailure('فشل مسح الطابور', cause: e, stackTrace: st);
    }
  }

  // Utility
  Future<void> close() async {
    await _historyBox?.close();
    await _settingsBox?.close();
    await _queueBox?.close();
  }

  bool get isInitialized =>
      _historyBox != null && _settingsBox != null && _queueBox != null;
}
