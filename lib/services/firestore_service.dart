// FirestoreService handles all Firestore operations for user profiles and VIN history.
// Uses transactions for data integrity and provides streams for real-time updates.

import 'package:cloud_firestore/cloud_firestore.dart';

import '../core/errors/failures.dart';
import '../models/user_model.dart';
import '../models/vin_data_model.dart';

class FirestoreService {
  final FirebaseFirestore _firestore;

  FirestoreService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  // User Profile Operations
  Future<void> createUserProfile(UserModel user) async {
    try {
      await _firestore.collection('users').doc(user.uid).set(user.toJson());
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل إنشاء ملف المستخدم',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw FirestoreFailure(
        'خطأ غير متوقع في إنشاء الملف',
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<UserModel?> getUserProfile(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) return null;
      return UserModel.fromJson(doc.data()!);
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل جلب ملف المستخدم',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw FirestoreFailure('خطأ في قراءة الملف', cause: e, stackTrace: st);
    }
  }

  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      data['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection('users').doc(uid).update(data);
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل تحديث الملف',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw FirestoreFailure('خطأ في التحديث', cause: e, stackTrace: st);
    }
  }

  Stream<UserModel?> userProfileStream(String uid) {
    return _firestore.collection('users').doc(uid).snapshots().map((doc) {
      if (!doc.exists) return null;
      return UserModel.fromJson(doc.data()!);
    });
  }

  // VIN History Operations
  Future<void> saveVinDecode({
    required String uid,
    required VinDataModel vinData,
    bool pdfGenerated = false,
  }) async {
    try {
      final historyRef = _firestore
          .collection('users')
          .doc(uid)
          .collection('history')
          .doc(vinData.vin);

      await _firestore.runTransaction((transaction) async {
        // Save VIN decode
        transaction.set(historyRef, {
          'vin': vinData.vin,
          'decodedData': vinData.toJson(),
          'timestamp': FieldValue.serverTimestamp(),
          'pdfGenerated': pdfGenerated,
        });

        // Increment user stats
        final userRef = _firestore.collection('users').doc(uid);
        transaction.update(userRef, {
          'stats.totalDecodes': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        });
      });
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل حفظ فك VIN',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw FirestoreFailure('خطأ في الحفظ', cause: e, stackTrace: st);
    }
  }

  Future<void> updatePdfStatus(String uid, String vin, bool generated) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('history')
          .doc(vin)
          .update({'pdfGenerated': generated});
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل تحديث حالة PDF',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    }
  }

  Stream<List<Map<String, dynamic>>> historyStream(
    String uid, {
    int limit = 50,
    String? searchQuery,
  }) {
    Query query = _firestore
        .collection('users')
        .doc(uid)
        .collection('history')
        .orderBy('timestamp', descending: true)
        .limit(limit);

    return query.snapshots().map((snapshot) {
      var items = snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        data['id'] = doc.id;
        return data;
      }).toList();

      // Client-side search filter if query provided
      if (searchQuery != null && searchQuery.isNotEmpty) {
        items = items.where((item) {
          final vin = item['vin'] as String? ?? '';
          return vin.toLowerCase().contains(searchQuery.toLowerCase());
        }).toList();
      }

      return items;
    });
  }

  Future<void> deleteHistoryItem(String uid, String vin) async {
    try {
      await _firestore
          .collection('users')
          .doc(uid)
          .collection('history')
          .doc(vin)
          .delete();
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل حذف العنصر',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<void> clearHistory(String uid) async {
    try {
      final batch = _firestore.batch();
      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('history')
          .get();

      for (final doc in snapshot.docs) {
        batch.delete(doc.reference);
      }

      await batch.commit();
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل مسح السجل',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Premium/Usage Tracking
  Future<int> getMonthlyDecodeCount(String uid) async {
    try {
      final now = DateTime.now();
      final startOfMonth = DateTime(now.year, now.month, 1);

      final snapshot = await _firestore
          .collection('users')
          .doc(uid)
          .collection('history')
          .where('timestamp', isGreaterThanOrEqualTo: startOfMonth)
          .get();

      return snapshot.docs.length;
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل جلب عدد عمليات الفك',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<void> updatePremiumStatus(String uid, bool isPremium) async {
    try {
      await _firestore.collection('users').doc(uid).update({
        'preferences.isPremium': isPremium,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } on FirebaseException catch (e, st) {
      throw FirestoreFailure(
        'فشل تحديث حالة Premium',
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    }
  }
}
