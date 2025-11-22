import '../../../../core/utils/result.dart';
import '../repositories/auth_repository.dart';

/// Use case: Logout user
class LogoutUseCase {
  final AuthRepository repository;
  
  LogoutUseCase(this.repository);
  
  Future<Result<void>> execute() async {
    return await repository.logout();
  }
}

