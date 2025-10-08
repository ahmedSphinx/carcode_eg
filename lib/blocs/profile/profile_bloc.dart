// ProfileBloc manages user profile with photo upload and updates.
// Coordinates between ProfileRepository and Firebase Storage.

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failures.dart';
import '../../repositories/profile_repository.dart';
import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final ProfileRepository repository;
  StreamSubscription? _profileSubscription;

  ProfileBloc({required this.repository}) : super(const ProfileInitial()) {
    on<ProfileLoadRequested>(_onLoadRequested);
    on<ProfileNameUpdated>(_onNameUpdated);
    on<ProfilePhotoUpdated>(_onPhotoUpdated);
    on<ProfileEmailUpdated>(_onEmailUpdated);
    on<ProfilePhoneUpdated>(_onPhoneUpdated);
    on<ProfileRefreshed>(_onRefreshed);
    on<ProfileDeleteRequested>(_onDeleteRequested);
  }

  Future<void> _onLoadRequested(
    ProfileLoadRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileLoading());

    try {
      // Cancel previous subscription
      await _profileSubscription?.cancel();

      // Subscribe to profile stream
      _profileSubscription = repository.userProfileStream(event.uid).listen(
        (user) {
          if (user != null) {
            emit(ProfileLoaded(user));
          } else {
            emit(const ProfileError(
              failure: FirestoreFailure('الملف الشخصي غير موجود'),
              message: 'لم يتم العثور على الملف الشخصي',
            ));
          }
        },
        onError: (error) {
          emit(ProfileError(
            failure: error is Failure
                ? error
                : UnknownFailure('خطأ غير متوقع', cause: error),
            message: 'فشل تحميل الملف الشخصي',
          ));
        },
      );
    } catch (e) {
      if (e is Failure) {
        emit(ProfileError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(ProfileError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل تحميل الملف الشخصي',
        ));
      }
    }
  }

  Future<void> _onNameUpdated(
    ProfileNameUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileUpdating());

    try {
      await repository.updateName(event.uid, event.name);
      
      // Reload profile
      final user = await repository.getUserProfile(event.uid);
      if (user != null) {
        emit(ProfileUpdated(user));
        emit(ProfileLoaded(user));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ProfileError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(ProfileError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل تحديث الاسم',
        ));
      }
    }
  }

  Future<void> _onPhotoUpdated(
    ProfilePhotoUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileUpdating());

    try {
      await repository.uploadProfilePhoto(event.uid, event.photoPath);
      
      // Reload profile
      final user = await repository.getUserProfile(event.uid);
      if (user != null) {
        emit(ProfileUpdated(user));
        emit(ProfileLoaded(user));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ProfileError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(ProfileError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل تحديث الصورة',
        ));
      }
    }
  }

  Future<void> _onEmailUpdated(
    ProfileEmailUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileUpdating());

    try {
      await repository.updateEmail(event.uid, event.email);
      
      // Reload profile
      final user = await repository.getUserProfile(event.uid);
      if (user != null) {
        emit(ProfileUpdated(user));
        emit(ProfileLoaded(user));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ProfileError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(ProfileError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل تحديث البريد الإلكتروني',
        ));
      }
    }
  }

  Future<void> _onPhoneUpdated(
    ProfilePhoneUpdated event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileUpdating());

    try {
      await repository.updatePhone(event.uid, event.phone);
      
      // Reload profile
      final user = await repository.getUserProfile(event.uid);
      if (user != null) {
        emit(ProfileUpdated(user));
        emit(ProfileLoaded(user));
      }
    } catch (e) {
      if (e is Failure) {
        emit(ProfileError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(ProfileError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل تحديث رقم الهاتف',
        ));
      }
    }
  }

  Future<void> _onRefreshed(
    ProfileRefreshed event,
    Emitter<ProfileState> emit,
  ) async {
    // Simply reload
    add(ProfileLoadRequested(event.uid));
  }

  Future<void> _onDeleteRequested(
    ProfileDeleteRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(const ProfileDeleting());

    try {
      await repository.deleteProfile(event.uid);
      emit(const ProfileDeleted());
    } catch (e) {
      if (e is Failure) {
        emit(ProfileError(
          failure: e,
          message: e.message,
        ));
      } else {
        emit(ProfileError(
          failure: UnknownFailure('خطأ غير متوقع', cause: e),
          message: 'فشل حذف الحساب',
        ));
      }
    }
  }

  @override
  Future<void> close() {
    _profileSubscription?.cancel();
    return super.close();
  }
}
