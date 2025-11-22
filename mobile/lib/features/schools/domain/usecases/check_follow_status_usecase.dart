import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/school_repository.dart';

/// Use case: Check if school is followed
class CheckFollowStatusUseCase {
  final SchoolRepository repository;
  
  CheckFollowStatusUseCase(this.repository);
  
  Future<Result<bool>> execute({required String schoolId}) async {
    if (schoolId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    return await repository.isSchoolFollowed(schoolId.trim());
  }
}

