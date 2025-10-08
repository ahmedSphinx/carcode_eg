// HistoryRepository manages VIN decode history with offline support.
// Coordinates between FirestoreService (cloud) and HiveService (local cache).

import '../core/errors/failures.dart';
import '../models/history_item_model.dart';
import '../models/vin_data_model.dart';
import '../services/firestore_service.dart';
import '../services/hive_service.dart';

class HistoryRepository {
  final FirestoreService _firestoreService;
  final HiveService _hiveService;

  HistoryRepository({
    FirestoreService? firestoreService,
    HiveService? hiveService,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _hiveService = hiveService ?? HiveService();

  // Save VIN decode to both Firestore and local cache
  Future<void> saveVinDecode({
    required String uid,
    required VinDataModel vinData,
    bool pdfGenerated = false,
  }) async {
    try {
      // Save to Firestore
      await _firestoreService.saveVinDecode(
        uid: uid,
        vinData: vinData,
        pdfGenerated: pdfGenerated,
      );

      // Save to local cache
      final historyItem = HistoryItemModel(
        id: vinData.vin,
        vin: vinData.vin,
        decodedData: vinData,
        timestamp: DateTime.now(),
        pdfGenerated: pdfGenerated,
      );
      await _hiveService.saveHistoryItem(
        vinData.vin,
        historyItem.toCacheJson(),
      );
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw DataFailure(
        'فشل حفظ السجل',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Get history stream from Firestore
  Stream<List<HistoryItemModel>> getHistoryStream(
    String uid, {
    int limit = 50,
    String? searchQuery,
  }) {
    return _firestoreService
        .historyStream(uid, limit: limit, searchQuery: searchQuery)
        .map((items) {
      return items.map((json) {
        return HistoryItemModel.fromJson(json, json['id'] ?? '');
      }).toList();
    });
  }

  // Get cached history (offline)
  List<HistoryItemModel> getCachedHistory() {
    try {
      final cached = _hiveService.getAllHistory();
      return cached.map((json) {
        return HistoryItemModel.fromCache(json, json['vin'] ?? '');
      }).toList();
    } catch (e, st) {
      throw CacheFailure(
        'فشل جلب السجل المحلي',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Delete history item
  Future<void> deleteHistoryItem(String uid, String vin) async {
    try {
      // Delete from Firestore
      await _firestoreService.deleteHistoryItem(uid, vin);

      // Delete from cache
      await _hiveService.deleteHistoryItem(vin);
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw DataFailure(
        'فشل حذف العنصر',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Clear all history
  Future<void> clearHistory(String uid) async {
    try {
      // Clear Firestore
      await _firestoreService.clearHistory(uid);

      // Clear cache
      await _hiveService.clearHistory();
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw DataFailure(
        'فشل مسح السجل',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Update PDF status
  Future<void> updatePdfStatus(String uid, String vin, bool generated) async {
    try {
      await _firestoreService.updatePdfStatus(uid, vin, generated);

      // Update cache
      final cached = _hiveService.getHistoryItem(vin);
      if (cached != null) {
        cached['pdfGenerated'] = generated;
        await _hiveService.saveHistoryItem(vin, cached);
      }
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw DataFailure(
        'فشل تحديث حالة PDF',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Get monthly decode count (for premium limits)
  Future<int> getMonthlyDecodeCount(String uid) async {
    try {
      return await _firestoreService.getMonthlyDecodeCount(uid);
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل جلب عدد عمليات الفك',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Sync offline queue to Firestore
  Future<void> syncOfflineQueue(String uid) async {
    try {
      final queue = _hiveService.getSyncQueue();
      for (final entry in queue) {
        try {
          final data = entry.value;
          final vinData = VinDataModel.fromNhtsa(
            data['decodedData'] ?? {},
            data['vin'] ?? '',
          );

          await _firestoreService.saveVinDecode(
            uid: uid,
            vinData: vinData,
            pdfGenerated: data['pdfGenerated'] ?? false,
          );

          // Remove from queue after successful sync
          await _hiveService.removeFromSyncQueue(entry.key);
        } catch (e) {
          // Log error but continue with other items
          continue;
        }
      }
    } catch (e, st) {
      throw CacheFailure(
        'فشل مزامنة البيانات',
        cause: e,
        stackTrace: st,
      );
    }
  }
}
