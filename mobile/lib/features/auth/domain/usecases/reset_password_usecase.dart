import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case: Reset password
class ResetPasswordUseCase {
  final AuthRepository repository;
  
  ResetPasswordUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String token,
    required String newPassword,
    required String newPassword2,
  }) async {
    // Validation
    if (token.isEmpty) {
      return const FailureResult(
        ValidationFailure('Reset token cannot be empty'),
      );
    }
    
    if (newPassword.isEmpty) {
      return const FailureResult(
        ValidationFailure('Password cannot be empty'),
      );
    }
    
    if (newPassword.length < 8) {
      return const FailureResult(
        ValidationFailure('Password must be at least 8 characters'),
      );
    }
    
    if (newPassword != newPassword2) {
      return const FailureResult(
        ValidationFailure('Passwords do not match'),
      );
    }
    
    return await repository.resetPassword(
      token: token,
      newPassword: newPassword,
      newPassword2: newPassword2,
    );
  }
}

