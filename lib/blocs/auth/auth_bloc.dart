// AuthBloc manages authentication state using AuthService (FirebaseAuth).
// Handles Google sign-in, email/password, phone OTP (stubs), and sign-out.
// Emits AuthUnauthenticated, AuthLoading, AuthAuthenticated, and AuthFailure.

import 'dart:async';
import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as fa;

import '../../services/auth_service.dart';
import '../../core/errors/failures.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService _auth;

  AuthBloc({AuthService? service})
    : _auth = service ?? AuthService(),
      super(const AuthUnauthenticated()) {
    on<AuthStarted>(_onStarted);
    on<AuthSignInWithGoogle>(_onSignInWithGoogle);
    on<AuthSignInWithEmailPassword>(_onSignInWithEmailPassword);
    on<AuthSignUpWithEmailPassword>(_onSignUpWithEmailPassword);
    on<AuthSignInWithPhone>(_onSignInWithPhone);
    on<AuthVerifyPhoneOtp>(_onVerifyPhoneOtp);
    on<AuthSignOut>(_onSignOut);
  }

  Future<void> _onStarted(AuthStarted event, Emitter<AuthState> emit) async {
    // Bind to auth state and emit appropriate state.
    final user = _auth.currentUser;
    if (user != null) {
      emit(AuthAuthenticated(user));
    } else {
      emit(const AuthUnauthenticated());
    }
    await emit.onEach<fa.User?>(
      _auth.authStateChanges(),
      onData: (u) =>
          emit(u == null ? const AuthUnauthenticated() : AuthAuthenticated(u)),
    );
  }

  Future<void> _onSignInWithGoogle(
    AuthSignInWithGoogle event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final cred = await _auth.signInWithGoogle();
      emit(AuthAuthenticated(cred.user));
    } on AuthFailure catch (f) {
      emit(AuthFailureState(f.message, code: f.code));
    } catch (e) {
      emit(const AuthFailureState('تعذر تسجيل الدخول'));
    }
  }

  Future<void> _onSignInWithEmailPassword(
    AuthSignInWithEmailPassword event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final cred = await _auth.signInWithEmail(event.email, event.password);
      emit(AuthAuthenticated(cred.user));
    } on AuthFailure catch (f) {
      emit(AuthFailureState(f.message, code: f.code));
    } catch (e) {
      emit(const AuthFailureState('تعذر تسجيل الدخول'));
    }
  }

  Future<void> _onSignUpWithEmailPassword(
    AuthSignUpWithEmailPassword event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final cred = await _auth.registerWithEmail(event.email, event.password);
      // Update display name
      await cred.user?.updateDisplayName(event.name);
      emit(AuthAuthenticated(cred.user));
    } on AuthFailure catch (f) {
      emit(AuthFailureState(f.message, code: f.code));
    } catch (e) {
      emit(const AuthFailureState('تعذر إنشاء الحساب'));
    }
  }

  Future<void> _onSignInWithPhone(
    AuthSignInWithPhone event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());

    final completer = Completer<void>();

    try {
      await _auth.verifyPhoneNumber(
        phoneNumber: event.phoneNumber,
        onVerified: (credential) async {
          try {
            // Auto-verified, sign in directly
            final cred = await fa.FirebaseAuth.instance.signInWithCredential(
              credential,
            );
            if (!completer.isCompleted && !emit.isDone) {
              emit(AuthAuthenticated(cred.user));
              completer.complete();
            }
          } catch (e) {
            if (!completer.isCompleted && !emit.isDone) {
              emit(const AuthFailureState('خطأ في تسجيل الدخول التلقائي'));
              completer.complete();
            }
          }
        },
        onFailed: (e) {
          event.onError('خطأ في التحقق: ${e.code}');
          if (!completer.isCompleted && !emit.isDone) {
            emit(const AuthUnauthenticated());
            completer.complete();
          }
        },
        onCodeSent: (verificationId, resendToken) {
          event.onCodeSent(verificationId, resendToken);
          // Don't complete completer here - wait for verification or timeout
        },
        onCodeAutoRetrievalTimeout: (verificationId) {
          // Auto-retrieval timeout, user needs to enter code manually
          if (!completer.isCompleted && !emit.isDone) {
            emit(const AuthUnauthenticated()); // Stay unauthenticated, wait for manual code entry
            completer.complete();
          }
        },
      );

      // Wait for either auto-verification or timeout
      await completer.future;
    } on AuthFailure catch (f) {
      if (!emit.isDone) {
        emit(AuthFailureState(f.message, code: f.code));
      }
    } catch (e) {
      if (!emit.isDone) {
        emit(const AuthFailureState('تعذر إرسال رمز التحقق'));
      }
    }
  }

  Future<void> _onVerifyPhoneOtp(
    AuthVerifyPhoneOtp event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final cred = await _auth.signInWithSmsCode(
        verificationId: event.verificationId,
        smsCode: event.smsCode,
      );
      emit(AuthAuthenticated(cred.user));
    } on AuthFailure catch (f) {
      emit(AuthFailureState(f.message, code: f.code));
    } catch (e) {
      emit(const AuthFailureState('تعذر التحقق من الرمز'));
    }
  }

  Future<void> _onSignOut(AuthSignOut event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _auth.signOut();
      emit(const AuthUnauthenticated());
    } on AuthFailure catch (f) {
      emit(AuthFailureState(f.message, code: f.code));
    } catch (_) {
      emit(const AuthFailureState('تعذر تسجيل الخروج'));
    }
  }
}
