import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case: Verify email with token
class VerifyEmailUseCase {
  final AuthRepository repository;
  
  VerifyEmailUseCase(this.repository);
  
  Future<Result<void>> execute(String token) async {
    if (token.isEmpty) {
      return const FailureResult(
        ValidationFailure('Verification token cannot be empty'),
      );
    }
    
    return await repository.verifyEmail(token);
  }
}

