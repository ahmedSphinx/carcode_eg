// ProfileRepository manages user profile operations.
// Coordinates between FirestoreService and Firebase Storage for profile data.

import 'dart:io';

import '../core/errors/failures.dart';
import '../models/user_model.dart';
import '../services/firestore_service.dart';
import 'package:firebase_storage/firebase_storage.dart';

class ProfileRepository {
  final FirestoreService _firestoreService;
  final FirebaseStorage _storage;

  ProfileRepository({
    FirestoreService? firestoreService,
    FirebaseStorage? storage,
  })  : _firestoreService = firestoreService ?? FirestoreService(),
        _storage = storage ?? FirebaseStorage.instance;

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

  // Update profile name
  Future<void> updateName(String uid, String name) async {
    try {
      await _firestoreService.updateUserProfile(uid, {'name': name});
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل تحديث الاسم',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Update profile email
  Future<void> updateEmail(String uid, String email) async {
    try {
      await _firestoreService.updateUserProfile(uid, {'email': email});
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل تحديث البريد الإلكتروني',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Update profile phone
  Future<void> updatePhone(String uid, String phone) async {
    try {
      await _firestoreService.updateUserProfile(uid, {'phone': phone});
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw FirestoreFailure(
        'فشل تحديث رقم الهاتف',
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

  // Delete user profile (soft delete - mark as deleted)
  Future<void> deleteProfile(String uid) async {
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
}
