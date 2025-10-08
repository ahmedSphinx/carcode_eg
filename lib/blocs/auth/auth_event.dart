part of 'auth_bloc.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthStarted extends AuthEvent {
  const AuthStarted();
}

class AuthSignInWithGoogle extends AuthEvent {
  const AuthSignInWithGoogle();
}

class AuthSignInWithEmailPassword extends AuthEvent {
  final String email;
  final String password;

  const AuthSignInWithEmailPassword({
    required this.email,
    required this.password,
  });

  @override
  List<Object?> get props => [email, password];
}

class AuthSignUpWithEmailPassword extends AuthEvent {
  final String email;
  final String password;
  final String name;

  const AuthSignUpWithEmailPassword({
    required this.email,
    required this.password,
    required this.name,
  });

  @override
  List<Object?> get props => [email, password, name];
}

class AuthSignInWithPhone extends AuthEvent {
  final String phoneNumber;
  final Function(String verificationId, int? resendToken) onCodeSent;
  final Function(String error) onError;

  const AuthSignInWithPhone({
    required this.phoneNumber,
    required this.onCodeSent,
    required this.onError,
  });

  @override
  List<Object?> get props => [phoneNumber];
}

class AuthVerifyPhoneOtp extends AuthEvent {
  final String verificationId;
  final String smsCode;

  const AuthVerifyPhoneOtp({
    required this.verificationId,
    required this.smsCode,
  });

  @override
  List<Object?> get props => [verificationId, smsCode];
}

class AuthSignOut extends AuthEvent {
  const AuthSignOut();
}
