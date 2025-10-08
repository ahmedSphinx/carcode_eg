import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/errors/failures.dart';
import '../../models/user_model.dart';
import '../../repositories/user_repository.dart';
import 'user_event.dart';
import 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserRepository _repository;
  StreamSubscription<UserModel?>? _userSubscription;

  UserBloc({required UserRepository repository})
    : _repository = repository,
      super(const UserInitial()) {
    on<UserLoadRequested>(_onLoadRequested);
    on<UserProfileUpdated>(_onProfileUpdated);
    on<UserPhotoUpdated>(_onPhotoUpdated);
    on<UserPreferencesUpdated>(_onPreferencesUpdated);
    on<UserStatsUpdated>(_onStatsUpdated);
    on<UserRefreshed>(_onRefreshed);
    on<UserDeleteRequested>(_onDeleteRequested);
    on<UserCleared>(_onCleared);
  }

  Future<void> _onLoadRequested(
    UserLoadRequested event,
    Emitter<UserState> emit,
  ) async {
    // Cancel previous subscription
    await _userSubscription?.cancel();

    emit(const UserLoading());

    try {
      // First check if profile exists synchronously
      final existingUser = await _repository.getUserProfile(event.uid);

      if (existingUser != null) {
        // Profile exists, emit loaded
        emit(UserLoaded(existingUser));

        // Set up stream for real-time updates (without emitting)
        _userSubscription = _repository.userProfileStream(event.uid).listen(
          (user) {
            // Stream is set up for potential future use, but we don't emit here
            // to avoid BLoC emission after event handler completion
          },
          onError: (error) {
            // Handle stream errors silently for updates
          },
        );
      } else {
        // User profile doesn't exist, create it
        try {
          await _repository.createUserProfile(event.uid, event.firebaseUser);
          // After creating, fetch the new profile
          final newUser = await _repository.getUserProfile(event.uid);
          if (newUser != null) {
            emit(UserLoaded(newUser));

            // Set up stream for real-time updates (without emitting)
            _userSubscription = _repository.userProfileStream(event.uid).listen(
              (user) {
                // Stream is set up for potential future use, but we don't emit here
                // to avoid BLoC emission after event handler completion
              },
              onError: (error) {
                // Handle stream errors silently for updates
              },
            );
          } else {
            emit(
              const UserError(
                failure: FirestoreFailure('فشل إنشاء الملف الشخصي'),
                message: 'لم يتم إنشاء الملف الشخصي بنجاح',
              ),
            );
          }
        } catch (e) {
          emit(
            UserError(
              failure: e is Failure
                  ? e
                  : FirestoreFailure('فشل إنشاء الملف الشخصي', cause: e),
              message: 'لم يتم إنشاء الملف الشخصي',
            ),
          );
        }
      }
    } catch (e) {
      if (e is Failure) {
        emit(UserError(failure: e, message: e.message));
      } else {
        emit(
          UserError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحميل بيانات المستخدم',
          ),
        );
      }
    }
  }

  Future<void> _onProfileUpdated(
    UserProfileUpdated event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      emit(const UserError(
        failure: FirestoreFailure('لا يمكن تحديث الملف الشخصي في هذه الحالة'),
        message: 'يرجى تحميل بيانات المستخدم أولاً',
      ));
      return;
    }

    emit(const UserUpdating());

    try {
      final updates = <String, dynamic>{};
      if (event.name != null) updates['name'] = event.name;
      if (event.email != null) updates['email'] = event.email;
      if (event.phone != null) updates['phone'] = event.phone;

      await _repository.updateUserProfile(event.uid, updates);

      // Reload user data
      final user = await _repository.getUserProfile(event.uid);
      if (user != null) {
        emit(UserUpdated(user));
        // Transition to loaded state after update
        await Future.delayed(const Duration(milliseconds: 100));
        emit(UserLoaded(user));
      } else {
        emit(const UserError(
          failure: FirestoreFailure('فشل إعادة تحميل بيانات المستخدم'),
          message: 'لم يتم العثور على بيانات المستخدم بعد التحديث',
        ));
      }
    } catch (e) {
      if (e is Failure) {
        emit(UserError(failure: e, message: e.message));
      } else {
        emit(
          UserError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث الملف الشخصي',
          ),
        );
      }
      // Revert to previous loaded state on error
      emit(currentState);
    }
  }

  Future<void> _onPhotoUpdated(
    UserPhotoUpdated event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      emit(const UserError(
        failure: FirestoreFailure('لا يمكن تحديث الصورة في هذه الحالة'),
        message: 'يرجى تحميل بيانات المستخدم أولاً',
      ));
      return;
    }

    emit(const UserUpdating());

    try {
      await _repository.uploadProfilePhoto(event.uid, event.photoPath);

      // Reload user data
      final user = await _repository.getUserProfile(event.uid);
      if (user != null) {
        emit(UserUpdated(user));
        // Transition to loaded state after update
        await Future.delayed(const Duration(milliseconds: 100));
        emit(UserLoaded(user));
      } else {
        emit(const UserError(
          failure: FirestoreFailure('فشل إعادة تحميل بيانات المستخدم'),
          message: 'لم يتم العثور على بيانات المستخدم بعد تحديث الصورة',
        ));
      }
    } catch (e) {
      if (e is Failure) {
        emit(UserError(failure: e, message: e.message));
      } else {
        emit(
          UserError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث الصورة',
          ),
        );
      }
      // Revert to previous loaded state on error
      emit(currentState);
    }
  }

  Future<void> _onPreferencesUpdated(
    UserPreferencesUpdated event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      emit(const UserError(
        failure: FirestoreFailure('لا يمكن تحديث التفضيلات في هذه الحالة'),
        message: 'يرجى تحميل بيانات المستخدم أولاً',
      ));
      return;
    }

    emit(const UserUpdating());

    try {
      final updatedPreferences = currentState.user.preferences.copyWith(
        localeCode: event.localeCode,
        region: event.region,
        notificationsEnabled: event.notificationsEnabled,
        themeMode: event.themeMode,
        analyticsSharing: event.analyticsSharing,
      );

      await _repository.updateUserPreferences(event.uid, updatedPreferences);

      // Reload user data
      final user = await _repository.getUserProfile(event.uid);
      if (user != null) {
        emit(UserUpdated(user));
        // Transition to loaded state after update
        await Future.delayed(const Duration(milliseconds: 100));
        emit(UserLoaded(user));
      } else {
        emit(const UserError(
          failure: FirestoreFailure('فشل إعادة تحميل بيانات المستخدم'),
          message: 'لم يتم العثور على بيانات المستخدم بعد تحديث التفضيلات',
        ));
      }
    } catch (e) {
      if (e is Failure) {
        emit(UserError(failure: e, message: e.message));
      } else {
        emit(
          UserError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث التفضيلات',
          ),
        );
      }
      // Revert to previous loaded state on error
      emit(currentState);
    }
  }

  Future<void> _onStatsUpdated(
    UserStatsUpdated event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      emit(const UserError(
        failure: FirestoreFailure('لا يمكن تحديث الإحصائيات في هذه الحالة'),
        message: 'يرجى تحميل بيانات المستخدم أولاً',
      ));
      return;
    }

    emit(const UserUpdating());

    try {
      final updatedStats = currentState.user.stats.copyWith(
        decodesCount: event.decodesCount,
        pdfsGenerated: event.pdfsGenerated,
      );

      await _repository.updateUserStats(event.uid, updatedStats);

      // Reload user data
      final user = await _repository.getUserProfile(event.uid);
      if (user != null) {
        emit(UserUpdated(user));
        // Transition to loaded state after update
        await Future.delayed(const Duration(milliseconds: 100));
        emit(UserLoaded(user));
      } else {
        emit(const UserError(
          failure: FirestoreFailure('فشل إعادة تحميل بيانات المستخدم'),
          message: 'لم يتم العثور على بيانات المستخدم بعد تحديث الإحصائيات',
        ));
      }
    } catch (e) {
      if (e is Failure) {
        emit(UserError(failure: e, message: e.message));
      } else {
        emit(
          UserError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل تحديث الإحصائيات',
          ),
        );
      }
      // Revert to previous loaded state on error
      emit(currentState);
    }
  }

  Future<void> _onRefreshed(
    UserRefreshed event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      emit(const UserError(
        failure: FirestoreFailure('لا يمكن تحديث البيانات في هذه الحالة'),
        message: 'يرجى تحميل بيانات المستخدم أولاً',
      ));
      return;
    }

    // Simply reload
    add(UserLoadRequested(event.uid));
  }

  Future<void> _onDeleteRequested(
    UserDeleteRequested event,
    Emitter<UserState> emit,
  ) async {
    final currentState = state;
    if (currentState is! UserLoaded) {
      emit(const UserError(
        failure: FirestoreFailure('لا يمكن حذف الحساب في هذه الحالة'),
        message: 'يرجى تحميل بيانات المستخدم أولاً',
      ));
      return;
    }

    emit(const UserDeleting());

    try {
      await _repository.deleteUserAccount(event.uid);
      emit(const UserDeleted());
    } catch (e) {
      if (e is Failure) {
        emit(UserError(failure: e, message: e.message));
      } else {
        emit(
          UserError(
            failure: UnknownFailure('خطأ غير متوقع', cause: e),
            message: 'فشل حذف الحساب',
          ),
        );
      }
      // Revert to previous loaded state on error
      emit(currentState);
    }
  }

  Future<void> _onCleared(UserCleared event, Emitter<UserState> emit) async {
    // Clear state
    emit(const UserClearedState());
  }

  @override
  Future<void> close() {
    _userSubscription?.cancel();
    return super.close();
  }
}
