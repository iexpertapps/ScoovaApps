import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/school.dart';
import '../repositories/school_repository.dart';

/// Use case: Get school detail by ID
class GetSchoolDetailUseCase {
  final SchoolRepository repository;
  
  GetSchoolDetailUseCase(this.repository);
  
  Future<Result<School>> execute(String schoolId) async {
    if (schoolId.isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    return await repository.getSchoolById(schoolId);
  }
}

