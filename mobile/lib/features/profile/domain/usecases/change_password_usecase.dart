import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/profile_repository.dart';

/// Use case: Change password
class ChangePasswordUseCase {
  final ProfileRepository repository;
  
  ChangePasswordUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String oldPassword,
    required String newPassword,
    required String newPassword2,
  }) async {
    // Validation
    if (oldPassword.isEmpty) {
      return const FailureResult(
        ValidationFailure('Old password is required'),
      );
    }
    
    if (newPassword.isEmpty) {
      return const FailureResult(
        ValidationFailure('New password is required'),
      );
    }
    
    if (newPassword.length < 8) {
      return const FailureResult(
        ValidationFailure('New password must be at least 8 characters'),
      );
    }
    
    if (newPassword != newPassword2) {
      return const FailureResult(
        ValidationFailure('New passwords do not match'),
      );
    }
    
    return await repository.changePassword(
      oldPassword: oldPassword,
      newPassword: newPassword,
      newPassword2: newPassword2,
    );
  }
}

