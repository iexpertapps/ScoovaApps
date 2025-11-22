import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

/// Use case: Get current user profile
class GetProfileUseCase {
  final ProfileRepository repository;
  
  GetProfileUseCase(this.repository);
  
  Future<Result<UserProfile>> execute() async {
    return await repository.getProfile();
  }
}

