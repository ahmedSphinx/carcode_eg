// ProfileBloc States for managing user profile.

import 'package:equatable/equatable.dart';

import '../../core/errors/failures.dart';
import '../../models/user_model.dart';

abstract class ProfileState extends Equatable {
  const ProfileState();

  @override
  List<Object?> get props => [];
}

// Initial state
class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

// Loading state
class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

// Loaded state (success)
class ProfileLoaded extends ProfileState {
  final UserModel user;

  const ProfileLoaded(this.user);

  ProfileLoaded copyWith({
    UserModel? user,
  }) {
    return ProfileLoaded(user ?? this.user);
  }

  @override
  List<Object?> get props => [user];
}

// Updating state
class ProfileUpdating extends ProfileState {
  const ProfileUpdating();
}

// Updated state
class ProfileUpdated extends ProfileState {
  final UserModel user;

  const ProfileUpdated(this.user);

  @override
  List<Object?> get props => [user];
}

// Error state
class ProfileError extends ProfileState {
  final Failure failure;
  final String message;

  const ProfileError({
    required this.failure,
    required this.message,
  });

  @override
  List<Object?> get props => [failure, message];
}

// Deleting state
class ProfileDeleting extends ProfileState {
  const ProfileDeleting();
}

// Deleted state
class ProfileDeleted extends ProfileState {
  const ProfileDeleted();
}
