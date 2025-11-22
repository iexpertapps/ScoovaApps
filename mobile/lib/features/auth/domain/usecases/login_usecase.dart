import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case: Login with email and password
class LoginUseCase {
  final AuthRepository repository;
  
  LoginUseCase(this.repository);
  
  Future<Result<User>> execute({
    required String email,
    required String password,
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
    
    return await repository.login(
      email: email.trim(),
      password: password,
      deviceInfo: deviceInfo,
    );
  }
}

