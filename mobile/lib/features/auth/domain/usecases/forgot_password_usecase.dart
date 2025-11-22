import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case: Forgot password
class ForgotPasswordUseCase {
  final AuthRepository repository;
  
  ForgotPasswordUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String email,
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
    
    return await repository.forgotPassword(email: email.trim());
  }
}

