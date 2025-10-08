import 'dart:async';
import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart' as fa;

import '../core/errors/failures.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'package:firebase_storage/firebase_storage.dart';

class UserRepository {
  final FirestoreService _firestoreService;
  final FirebaseStorage _storage;

  UserRepository({
    FirestoreService? firestoreService,
    FirebaseStorage? storage,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _storage = storage ?? FirebaseStorage.instance;

  // Create user profile (for new users)
  Future<void> createUserProfile(String uid, fa.User? firebaseUser) async {
    try {
      final userModel = UserModel(
        uid: uid,
        name: firebaseUser?.displayName ?? 'مستخدم',
        email: firebaseUser?.email ?? '',
        phone: firebaseUser?.phoneNumber,
        photoUrl: firebaseUser?.photoURL,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _firestoreService.createUserProfile(userModel);
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل إنشاء الملف الشخصي',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Get user profile
  Future<UserModel?> getUserProfile(String uid) async {
    try {
      return await _firestoreService.getUserProfile(uid);
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل جلب الملف الشخصي',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Stream user profile
  Stream<UserModel?> userProfileStream(String uid) {
    return _firestoreService.userProfileStream(uid);
  }

  // Update user profile information
  Future<void> updateUserProfile(String uid, Map<String, dynamic> updates) async {
    try {
      await _firestoreService.updateUserProfile(uid, updates);
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل تحديث الملف الشخصي',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Update user preferences
  Future<void> updateUserPreferences(String uid, UserPreferences preferences) async {
    try {
      await _firestoreService.updateUserProfile(uid, {
        'preferences': preferences.toJson(),
      });
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل تحديث التفضيلات',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Update user stats
  Future<void> updateUserStats(String uid, UserStats stats) async {
    try {
      await _firestoreService.updateUserProfile(uid, {
        'stats': stats.toJson(),
      });
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل تحديث الإحصائيات',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Upload profile photo
  Future<String> uploadProfilePhoto(String uid, String photoPath) async {
    try {
      final file = File(photoPath);
      final ref = _storage.ref().child('users/$uid/profile.jpg');

      await ref.putFile(file);
      final downloadUrl = await ref.getDownloadURL();

      // Update Firestore with new photo URL
      await _firestoreService.updateUserProfile(uid, {
        'photoUrl': downloadUrl,
      });

      return downloadUrl;
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw DataFailure(
        'فشل رفع الصورة',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Delete user account (soft delete - mark as deleted)
  Future<void> deleteUserAccount(String uid) async {
    try {
      await _firestoreService.updateUserProfile(uid, {
        'deleted': true,
        'deletedAt': DateTime.now().toIso8601String(),
      });
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل حذف الحساب',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Get user stats (decode count, etc.)
  Future<Map<String, dynamic>> getUserStats(String uid) async {
    try {
      final decodeCount = await _firestoreService.getMonthlyDecodeCount(uid);
      return {
        'monthlyDecodes': decodeCount,
        // Add more stats as needed
      };
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل جلب الإحصائيات',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Clear user data (for logout)
  Future<void> clearUserData(String uid) async {
    try {
      // This could involve clearing local cache, etc.
      // For now, just ensure user data is properly handled on logout
    } catch (e, st) {
      throw DataFailure(
        'فشل مسح بيانات المستخدم',
        cause: e,
        stackTrace: st,
      );
    }
  }
}
