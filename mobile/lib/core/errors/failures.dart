import 'package:equatable/equatable.dart';

/// Base failure class for all errors
abstract class Failure extends Equatable {
  final String message;
  
  const Failure(this.message);
  
  @override
  List<Object> get props => [message];
}

/// Server failure (API errors)
class ServerFailure extends Failure {
  final int? statusCode;
  
  const ServerFailure(super.message, {this.statusCode});
  
  @override
  List<Object> get props => [message, statusCode ?? 0];
}

/// Network failure (no internet, timeout)
class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

/// Cache failure (local storage errors)
class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

/// Validation failure (input validation errors)
class ValidationFailure extends Failure {
  final Map<String, List<String>>? errors;
  
  const ValidationFailure(super.message, {this.errors});
  
  @override
  List<Object> get props => [message, errors ?? {}];
}

/// Authentication failure
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Permission failure
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// Unknown failure
class UnknownFailure extends Failure {
  const UnknownFailure(super.message);
}

