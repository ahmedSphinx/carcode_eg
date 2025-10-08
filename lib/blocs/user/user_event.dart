import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart' as fa;

// User Events
abstract class UserEvent extends Equatable {
  const UserEvent();

  @override
  List<Object?> get props => [];
}

// Load user data
class UserLoadRequested extends UserEvent {
  final String uid;
  final fa.User? firebaseUser;

  const UserLoadRequested(this.uid, {this.firebaseUser});

  @override
  List<Object?> get props => [uid, firebaseUser];
}

// Update user profile information
class UserProfileUpdated extends UserEvent {
  final String uid;
  final String? name;
  final String? email;
  final String? phone;

  const UserProfileUpdated({
    required this.uid,
    this.name,
    this.email,
    this.phone,
  });

  @override
  List<Object?> get props => [uid, name, email, phone];
}

// Update user photo
class UserPhotoUpdated extends UserEvent {
  final String uid;
  final String photoPath;

  const UserPhotoUpdated({
    required this.uid,
    required this.photoPath,
  });

  @override
  List<Object?> get props => [uid, photoPath];
}

// Update user preferences
class UserPreferencesUpdated extends UserEvent {
  final String uid;
  final String? localeCode;
  final String? region;
  final bool? notificationsEnabled;
  final String? themeMode;
  final bool? analyticsSharing;

  const UserPreferencesUpdated({
    required this.uid,
    this.localeCode,
    this.region,
    this.notificationsEnabled,
    this.themeMode,
    this.analyticsSharing,
  });

  @override
  List<Object?> get props => [uid, localeCode, region, notificationsEnabled, themeMode, analyticsSharing];
}

// Update user stats
class UserStatsUpdated extends UserEvent {
  final String uid;
  final int? decodesCount;
  final int? pdfsGenerated;

  const UserStatsUpdated({
    required this.uid,
    this.decodesCount,
    this.pdfsGenerated,
  });

  @override
  List<Object?> get props => [uid, decodesCount, pdfsGenerated];
}

// Refresh user data
class UserRefreshed extends UserEvent {
  final String uid;

  const UserRefreshed(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Delete user account
class UserDeleteRequested extends UserEvent {
  final String uid;

  const UserDeleteRequested(this.uid);

  @override
  List<Object?> get props => [uid];
}

// Clear user data (logout)
class UserCleared extends UserEvent {
  const UserCleared();
}
