import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../models/user_model.dart';

// User States
abstract class UserState extends Equatable {
  const UserState();

  @override
  List<Object?> get props => [];
}

class UserInitial extends UserState {
  const UserInitial();
}

class UserLoading extends UserState {
  const UserLoading();
}

class UserLoaded extends UserState {
  final UserModel user;

  const UserLoaded(this.user);

  @override
  List<Object?> get props => [user];
}

class UserUpdating extends UserState {
  const UserUpdating();
}

class UserUpdated extends UserState {
  final UserModel user;

  const UserUpdated(this.user);

  @override
  List<Object?> get props => [user];
}

class UserError extends UserState {
  final Failure failure;
  final String message;

  const UserError({
    required this.failure,
    required this.message,
  });

  @override
  List<Object?> get props => [failure, message];
}

class UserDeleting extends UserState {
  const UserDeleting();
}

class UserDeleted extends UserState {
  const UserDeleted();
}

class UserClearedState extends UserState {
  const UserClearedState();
}
