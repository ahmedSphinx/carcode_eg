// AuthRepository orchestrates authentication operations.
// Wraps AuthService and FirestoreService for clean separation.

import 'package:firebase_auth/firebase_auth.dart';

import '../core/errors/failures.dart';
import '../models/user_model.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';

class AuthRepository {
  final AuthService _authService;
  final FirestoreService _firestoreService;

  AuthRepository({
    AuthService? authService,
    FirestoreService? firestoreService,
  })  : _authService = authService ?? AuthService(),
        _firestoreService = firestoreService ?? FirestoreService();

  // Get current user
  User? get currentUser => _authService.currentUser;

  // Auth state stream
  Stream<User?> get authStateChanges => _authService.authStateChanges();

  // Sign in with Google
  Future<UserModel> signInWithGoogle() async {
    try {
      final userCredential = await _authService.signInWithGoogle();
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('فشل تسجيل الدخول بجوجل');
      }

      // Check if user profile exists, create if not
      final profile = await _firestoreService.getUserProfile(user.uid);
      if (profile == null) {
        final newProfile = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? 'مستخدم',
          photoUrl: user.photoURL,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _firestoreService.createUserProfile(newProfile);
        return newProfile;
      }

      return profile;
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw AuthFailure(
        'خطأ في تسجيل الدخول',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Sign in with Email/Password
  Future<UserModel> signInWithEmailPassword(String email, String password) async {
    try {
      final userCredential = await _authService.signInWithEmail(email, password);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('فشل تسجيل الدخول');
      }

      final profile = await _firestoreService.getUserProfile(user.uid);
      if (profile == null) {
        throw const AuthFailure('ملف المستخدم غير موجود');
      }

      return profile;
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw AuthFailure(
        'خطأ في تسجيل الدخول',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Sign up with Email/Password
  Future<UserModel> signUpWithEmailPassword({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final userCredential = await _authService.registerWithEmail(email, password);
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('فشل إنشاء الحساب');
      }

      // Create user profile
      final newProfile = UserModel(
        uid: user.uid,
        email: email,
        name: name,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      await _firestoreService.createUserProfile(newProfile);

      return newProfile;
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw AuthFailure(
        'خطأ في إنشاء الحساب',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Sign in with Phone (OTP)
  Future<void> signInWithPhone(
    String phoneNumber, {
    required Function(String verificationId, int? resendToken) onCodeSent,
    required Function(String error) onError,
  }) async {
    try {
      await _authService.verifyPhoneNumber(
        phoneNumber: phoneNumber,
        onVerified: (credential) async {
          // Auto-verified, sign in directly
          await FirebaseAuth.instance.signInWithCredential(credential);
        },
        onFailed: (e) {
          onError('خطأ في التحقق: ${e.code}');
        },
        onCodeSent: onCodeSent,
        onCodeAutoRetrievalTimeout: (_) {},
      );
    } catch (e, st) {
      throw AuthFailure(
        'خطأ في إرسال رمز التحقق',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Verify Phone OTP
  Future<UserModel> verifyPhoneOtp(String verificationId, String smsCode) async {
    try {
      final userCredential = await _authService.signInWithSmsCode(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      final user = userCredential.user;
      if (user == null) {
        throw const AuthFailure('فشل التحقق من الرمز');
      }

      // Check if user profile exists, create if not
      final profile = await _firestoreService.getUserProfile(user.uid);
      if (profile == null) {
        final newProfile = UserModel(
          uid: user.uid,
          email: user.email ?? '',
          name: user.displayName ?? 'مستخدم',
          phone: user.phoneNumber,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _firestoreService.createUserProfile(newProfile);
        return newProfile;
      }

      return profile;
    } catch (e, st) {
      if (e is Failure) rethrow;
      throw AuthFailure(
        'خطأ في التحقق',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Sign out
  Future<void> signOut() async {
    try {
      await _authService.signOut();
    } catch (e, st) {
      throw AuthFailure(
        'خطأ في تسجيل الخروج',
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
      throw FirestoreFailure(
        'خطأ في جلب الملف',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Update user profile
  Future<void> updateUserProfile(String uid, Map<String, dynamic> data) async {
    try {
      await _firestoreService.updateUserProfile(uid, data);
    } catch (e, st) {
      throw FirestoreFailure(
        'خطأ في تحديث الملف',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // User profile stream
  Stream<UserModel?> userProfileStream(String uid) {
    return _firestoreService.userProfileStream(uid);
  }
}
