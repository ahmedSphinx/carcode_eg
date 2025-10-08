// Failure hierarchy to represent domain and infrastructure errors consistently.
// Services map exceptions to these Failures; BLoCs expose them to UI.

import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;
  final String? code; // e.g., 'network-error', 'auth/invalid-credential'
  final Object? cause;
  final StackTrace? stackTrace;

  const Failure(this.message, {this.code, this.cause, this.stackTrace});

  @override
  List<Object?> get props => [message, code];
}

// Network / API
class NetworkFailure extends Failure {
  const NetworkFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}

class TimeoutFailure extends Failure {
  const TimeoutFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}

class ApiFailure extends Failure {
  final int? statusCode;
  const ApiFailure(
    super.message, {
    this.statusCode,
    super.code,
    super.cause,
    super.stackTrace,
  });

  @override
  List<Object?> get props => [message, code, statusCode];
}

// Auth
class AuthFailure extends Failure {
  const AuthFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}

// Persistence
class CacheFailure extends Failure {
  const CacheFailure(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

class FirestoreFailure extends Failure {
  const FirestoreFailure(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

class StorageFailure extends Failure {
  const StorageFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}

// Validation / Domain
class ValidationFailure extends Failure {
  const ValidationFailure(
    super.message, {
    super.code,
    super.cause,
    super.stackTrace,
  });
}

// VIN-specific exceptions
class InvalidVinException implements Exception {
  final String message;
  final String? vin;
  final String? reason;

  const InvalidVinException(this.message, {this.vin, this.reason});

  @override
  String toString() =>
      'InvalidVinException: $message${vin != null ? ' (VIN: $vin)' : ''}';
}

class VinValidationFailure extends ValidationFailure {
  final String? vin;
  final String? validationError;

  const VinValidationFailure(
    String message, {
    this.vin,
    this.validationError,
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);

  @override
  List<Object?> get props => [message, code, vin, validationError];
}

class VinDecodeFailure extends Failure {
  final String vin;
  final String? decodeError;

  const VinDecodeFailure(
    String message,
    this.vin, {
    this.decodeError,
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);

  @override
  List<Object?> get props => [message, code, vin, decodeError];
}

class PermissionFailure extends Failure {
  const PermissionFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}

// Data / File Operations
class DataFailure extends Failure {
  const DataFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}

// Unknown
class UnknownFailure extends Failure {
  const UnknownFailure(
    String message, {
    String? code,
    Object? cause,
    StackTrace? stackTrace,
  }) : super(message, code: code, cause: cause, stackTrace: stackTrace);
}
