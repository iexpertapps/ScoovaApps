import '../errors/failures.dart';

/// Result type for handling success/failure without exceptions
sealed class Result<T> {
  const Result();
}

/// Success result
final class Success<T> extends Result<T> {
  final T data;
  
  const Success(this.data);
}

/// Failure result
final class FailureResult<T> extends Result<T> {
  final Failure failure;
  
  const FailureResult(this.failure);
}

/// Extension methods for Result
extension ResultExtensions<T> on Result<T> {
  /// Check if result is success
  bool get isSuccess => this is Success<T>;
  
  /// Check if result is failure
  bool get isFailure => this is FailureResult<T>;
  
  /// Get data if success, null otherwise
  T? get dataOrNull => switch (this) {
    Success(data: final d) => d,
    FailureResult() => null,
  };
  
  /// Get failure if failure, null otherwise
  Failure? get failureOrNull => switch (this) {
    Success() => null,
    FailureResult(failure: final f) => f,
  };
  
  /// Fold result into a single value
  R fold<R>({
    required R Function(T data) onSuccess,
    required R Function(Failure failure) onFailure,
  }) {
    return switch (this) {
      Success(data: final d) => onSuccess(d),
      FailureResult(failure: final f) => onFailure(f),
    };
  }
  
  /// Fold with named parameters (more readable)
  void foldNamed({
    required void Function(T data) onSuccess,
    required void Function(Failure failure) onFailure,
  }) {
    switch (this) {
      case Success(data: final d):
        onSuccess(d);
      case FailureResult(failure: final f):
        onFailure(f);
    }
  }
  
  /// Map success value
  Result<R> map<R>(R Function(T data) mapper) {
    return switch (this) {
      Success(data: final d) => Success(mapper(d)),
      FailureResult(failure: final f) => FailureResult(f),
    };
  }
  
  /// Map failure
  Result<T> mapFailure(Failure Function(Failure failure) mapper) {
    return switch (this) {
      Success() => this,
      FailureResult(failure: final f) => FailureResult(mapper(f)),
    };
  }
}

