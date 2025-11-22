import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

/// Use case: Update user profile
class UpdateProfileUseCase {
  final ProfileRepository repository;
  
  UpdateProfileUseCase(this.repository);
  
  Future<Result<UserProfile>> execute(Map<String, dynamic> data) async {
    // Validation
    if (data.isEmpty) {
      return const FailureResult(
        ValidationFailure('Profile data cannot be empty'),
      );
    }
    
    return await repository.updateCurrentUserProfile(data);
  }
}

