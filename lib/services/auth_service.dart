// AuthService encapsulates FirebaseAuth operations and social providers.
// Supports: Google Sign-In, Email/Password, Phone OTP. Provides auth state stream.
// This service is UI-agnostic and maps errors to readable messages for BLoC/UI.

import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:google_sign_in/google_sign_in.dart';

import '../core/errors/failures.dart';

class AuthService {
  final fa.FirebaseAuth _auth;
  final GoogleSignIn _google;

  AuthService({fa.FirebaseAuth? auth, GoogleSignIn? googleSignIn})
    : _auth = auth ?? fa.FirebaseAuth.instance,
      _google = googleSignIn ?? GoogleSignIn(scopes: ['email']);

  Stream<fa.User?> authStateChanges() => _auth.authStateChanges();

  fa.User? get currentUser => _auth.currentUser;

  // Google Sign-In
  Future<fa.UserCredential> signInWithGoogle() async {
    try {
      final gUser = await _google.signIn();
      if (gUser == null) {
        throw const AuthFailure('تم إلغاء تسجيل الدخول من قبل المستخدم');
      }
      final gAuth = await gUser.authentication;
      final credential = fa.GoogleAuthProvider.credential(
        accessToken: gAuth.accessToken,
        idToken: gAuth.idToken,
      );
      return await _auth.signInWithCredential(credential);
    } on AuthFailure {
      rethrow;
    } on fa.FirebaseAuthException catch (e, st) {
      throw AuthFailure(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AuthFailure('تعذر تسجيل الدخول بجوجل', cause: e, stackTrace: st);
    }
  }

  // Email/Password
  Future<fa.UserCredential> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on fa.FirebaseAuthException catch (e, st) {
      throw AuthFailure(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AuthFailure(
        'تعذر تسجيل الدخول بالبريد الإلكتروني',
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<fa.UserCredential> registerWithEmail(
    String email,
    String password,
  ) async {
    try {
      return await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
    } on fa.FirebaseAuthException catch (e, st) {
      throw AuthFailure(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AuthFailure(
        'تعذر إنشاء حساب بالبريد الإلكتروني',
        cause: e,
        stackTrace: st,
      );
    }
  }

  // Phone OTP
  Future<void> verifyPhoneNumber({
    required String phoneNumber,
    required void Function(fa.PhoneAuthCredential credential) onVerified,
    required void Function(fa.FirebaseAuthException e) onFailed,
    required void Function(String verificationId, int? resendToken) onCodeSent,
    required void Function(String verificationId) onCodeAutoRetrievalTimeout,
    Duration timeout = const Duration(seconds: 60),
    int? forceResendingToken,
  }) async {
    await _auth.verifyPhoneNumber(
      phoneNumber: phoneNumber,
      timeout: timeout,
      forceResendingToken: forceResendingToken,
      verificationCompleted: onVerified,
      verificationFailed: onFailed,
      codeSent: onCodeSent,
      codeAutoRetrievalTimeout: onCodeAutoRetrievalTimeout,
    );
  }

  Future<fa.UserCredential> signInWithSmsCode({
    required String verificationId,
    required String smsCode,
  }) async {
    try {
      final credential = fa.PhoneAuthProvider.credential(
        verificationId: verificationId,
        smsCode: smsCode,
      );
      return await _auth.signInWithCredential(credential);
    } on fa.FirebaseAuthException catch (e, st) {
      throw AuthFailure(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AuthFailure(
        'تعذر تسجيل الدخول برمز التحقق',
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<void> sendPasswordReset(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on fa.FirebaseAuthException catch (e, st) {
      throw AuthFailure(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AuthFailure(
        'تعذر إرسال رابط إعادة التعيين',
        cause: e,
        stackTrace: st,
      );
    }
  }

  Future<void> signOut() async {
    try {
      await Future.wait([
        _google.signOut().catchError((_) => null),
        _auth.signOut(),
      ]);
    } on fa.FirebaseAuthException catch (e, st) {
      throw AuthFailure(
        _mapFirebaseError(e),
        code: e.code,
        cause: e,
        stackTrace: st,
      );
    } catch (e, st) {
      throw AuthFailure('تعذر تسجيل الخروج', cause: e, stackTrace: st);
    }
  }

  String _mapFirebaseError(fa.FirebaseAuthException e) {
    switch (e.code) {
      case 'network-request-failed':
        return 'الرجاء التحقق من الاتصال بالإنترنت';
      case 'invalid-credential':
        return 'بيانات الاعتماد غير صالحة';
      case 'user-not-found':
        return 'المستخدم غير موجود';
      case 'wrong-password':
        return 'كلمة المرور غير صحيحة';
      case 'email-already-in-use':
        return 'البريد الإلكتروني مستخدم بالفعل';
      case 'too-many-requests':
        return 'محاولات كثيرة جدًا، حاول لاحقًا';
      default:
        return 'خطأ غير متوقع في المصادقة (${e.code})';
    }
  }
}
