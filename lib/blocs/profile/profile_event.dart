// ProfileBloc Events for managing user profile.

import 'package:equatable/equatable.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();

  @override
  List<Object?> get props => [];
}

// Load profile
class ProfileLoadRequested extends ProfileEvent {
  final String uid;

  const ProfileLoadRequested(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Update profile name
class ProfileNameUpdated extends ProfileEvent {
  final String uid;
  final String name;

  const ProfileNameUpdated({
    required this.uid,
    required this.name,
  });

  @override
  List<Object?> get props => [uid, name];
}

// Update profile photo
class ProfilePhotoUpdated extends ProfileEvent {
  final String uid;
  final String photoPath;

  const ProfilePhotoUpdated({
    required this.uid,
    required this.photoPath,
  });

  @override
  List<Object?> get props => [uid, photoPath];
}

// Update profile email
class ProfileEmailUpdated extends ProfileEvent {
  final String uid;
  final String email;

  const ProfileEmailUpdated({
    required this.uid,
    required this.email,
  });

  @override
  List<Object?> get props => [uid, email];
}

// Update profile phone
class ProfilePhoneUpdated extends ProfileEvent {
  final String uid;
  final String phone;

  const ProfilePhoneUpdated({
    required this.uid,
    required this.phone,
  });

  @override
  List<Object?> get props => [uid, phone];
}

// Refresh profile
class ProfileRefreshed extends ProfileEvent {
  final String uid;

  const ProfileRefreshed(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Delete account
class ProfileDeleteRequested extends ProfileEvent {
  final String uid;

  const ProfileDeleteRequested(this.uid);

  @override
  List<Object?> get props => [uid];
}
