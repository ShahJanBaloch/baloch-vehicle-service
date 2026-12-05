// Result/Either type for error handling

sealed class Result<T> {
  const Result();

  // Success case
  factory Result.success(T data) = Success<T>;

  // Failure case
  factory Result.failure(AppException exception) = Failure<T>;

  // Pattern matching
  R when<R>({
    required R Function(T data) success,
    required R Function(AppException exception) failure,
  }) {
    switch (this) {
      case Success<T>(:var data):
        return success(data);
      case Failure<T>(:var exception):
        return failure(exception);
    }
  }

  // Check if success
  bool get isSuccess => this is Success<T>;

  // Check if failure
  bool get isFailure => this is Failure<T>;

  // Get data if success, null otherwise
  T? get dataOrNull => switch (this) {
        Success<T>(:var data) => data,
        Failure<T>() => null,
      };

  // Get exception if failure, null otherwise
  AppException? get exceptionOrNull => switch (this) {
        Success<T>() => null,
        Failure<T>(:var exception) => exception,
      };

  // Map success value
  Result<R> map<R>(R Function(T data) transform) => switch (this) {
        Success<T>(:var data) => Result.success(transform(data)),
        Failure<T>(:var exception) => Result.failure(exception),
      };

  // Flat map for chaining
  Result<R> flatMap<R>(Result<R> Function(T data) transform) => switch (this) {
        Success<T>(:var data) => transform(data),
        Failure<T>(:var exception) => Result.failure(exception),
      };

  // Handle both cases
  void fold({
    required void Function(T data) onSuccess,
    required void Function(AppException exception) onFailure,
  }) {
    switch (this) {
      case Success<T>(:var data):
        onSuccess(data);
      case Failure<T>(:var exception):
        onFailure(exception);
    }
  }
}

class Success<T> extends Result<T> {
  const Success(this.data);
  final T data;
}

class Failure<T> extends Result<T> {
  const Failure(this.exception);
  final AppException exception;
}

// Base Exception Class
abstract class AppException implements Exception {

  const AppException({
    required this.message,
    this.code,
    this.originalError,
    this.stackTrace,
  });
  final String message;
  final String? code;
  final dynamic originalError;
  final StackTrace? stackTrace;

  @override
  String toString() => 'AppException: $message (Code: $code)';
}

// Specific Exception Types
class NetworkException extends AppException {
  const NetworkException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class AuthException extends AppException {
  const AuthException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class ValidationException extends AppException {

  const ValidationException({
    required super.message,
    this.fieldErrors,
    super.code,
    super.originalError,
    super.stackTrace,
  });
  final Map<String, String>? fieldErrors;
}

class NotFoundException extends AppException {
  const NotFoundException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class PermissionException extends AppException {
  const PermissionException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class ServerException extends AppException {

  const ServerException({
    required super.message,
    this.statusCode,
    super.code,
    super.originalError,
    super.stackTrace,
  });
  final int? statusCode;
}

class CacheException extends AppException {
  const CacheException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

class UnknownException extends AppException {
  const UnknownException({
    required super.message,
    super.code,
    super.originalError,
    super.stackTrace,
  });
}

// Helper to convert exceptions
AppException toAppException(Object error, StackTrace? stackTrace) {
  if (error is AppException) return error;

  var message = error.toString();

  if (error is FormatException) {
    return ValidationException(
      message: 'Invalid format: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  if (error is TypeError) {
    return UnknownException(
      message: 'Type error: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  if (error is StateError) {
    return UnknownException(
      message: 'State error: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  // Check for network-related errors
  if (message.toLowerCase().contains('network') ||
      message.toLowerCase().contains('connection') ||
      message.toLowerCase().contains('timeout') ||
      message.toLowerCase().contains('socket')) {
    return NetworkException(
      message: 'Network error: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  // Check for auth-related errors
  if (message.toLowerCase().contains('unauthorized') ||
      message.toLowerCase().contains('authentication') ||
      message.toLowerCase().contains('token') ||
      message.toLowerCase().contains('session')) {
    return AuthException(
      message: 'Authentication error: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  // Check for permission errors
  if (message.toLowerCase().contains('permission') ||
      message.toLowerCase().contains('forbidden') ||
      message.toLowerCase().contains('unauthorized')) {
    return PermissionException(
      message: 'Permission denied: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  // Check for not found errors
  if (message.toLowerCase().contains('not found') ||
      message.toLowerCase().contains('404')) {
    return NotFoundException(
      message: 'Resource not found: $message',
      originalError: error,
      stackTrace: stackTrace,
    );
  }

  return UnknownException(
    message: message,
    originalError: error,
    stackTrace: stackTrace,
  );
}


