part of 'auth_bloc.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthAuthenticated extends AuthState {
  final fa.User? user;
  const AuthAuthenticated(this.user);

  @override
  List<Object?> get props => [user?.uid];
}

class AuthFailureState extends AuthState {
  final String message;
  final String? code;
  const AuthFailureState(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];
}
