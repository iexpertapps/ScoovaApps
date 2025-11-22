import '../../../../core/utils/result.dart';
import '../entities/user.dart';
import '../repositories/auth_repository.dart';

/// Use case: Check authentication status
class CheckAuthStatusUseCase {
  final AuthRepository repository;
  
  CheckAuthStatusUseCase(this.repository);
  
  Future<Result<User?>> execute() async {
    final isAuthResult = await repository.isAuthenticated();
    
    return isAuthResult.fold(
      onSuccess: (isAuth) async {
        if (isAuth) {
          return await repository.getCurrentUser();
        }
        return const Success(null);
      },
      onFailure: (failure) => FailureResult(failure),
    );
  }
}

