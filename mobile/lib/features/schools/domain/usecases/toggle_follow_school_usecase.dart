import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/school_repository.dart';

/// Use case: Toggle follow/unfollow school
class ToggleFollowSchoolUseCase {
  final SchoolRepository repository;
  
  ToggleFollowSchoolUseCase(this.repository);
  
  Future<Result<void>> execute({
    required String schoolId,
    required bool follow,
  }) async {
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    return await repository.toggleFollowSchool(schoolId.trim(), follow);
  }
}

