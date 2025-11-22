import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case: Register new user
class RegisterUseCase {
  final AuthRepository repository;
  
  RegisterUseCase(this.repository);
  
  Future<Result<User>> execute({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    Map<String, dynamic>? deviceInfo,
  }) async {
    // Validation
    if (email.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Email cannot be empty'),
      );
    }
    
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email.trim())) {
      return const FailureResult(
        ValidationFailure('Invalid email format'),
      );
    }
    
    if (password.isEmpty) {
      return const FailureResult(
        ValidationFailure('Password cannot be empty'),
      );
    }
    
    if (password.length < 8) {
      return const FailureResult(
        ValidationFailure('Password must be at least 8 characters'),
      );
    }
    
    if (firstName.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('First name cannot be empty'),
      );
    }
    
    if (lastName.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Last name cannot be empty'),
      );
    }
    
    return await repository.register(
      email: email.trim(),
      password: password,
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      deviceInfo: deviceInfo,
    );
  }
}

