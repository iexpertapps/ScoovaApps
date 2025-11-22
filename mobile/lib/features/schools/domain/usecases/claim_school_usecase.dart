import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../repositories/school_repository.dart';

/// Use case: Claim school
class ClaimSchoolUseCase {
  final SchoolRepository repository;
  
  ClaimSchoolUseCase(this.repository);
  
  Future<Result<Map<String, dynamic>>> execute({
    required String schoolId,
    required String email,
    Map<String, dynamic>? additionalData,
  }) async {
    if (schoolId.isEmpty) {
      return const FailureResult(
        ValidationFailure('School ID cannot be empty'),
      );
    }
    
    // Validate email format
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(email)) {
      return const FailureResult(
        ValidationFailure('Invalid email format'),
      );
    }
    
    return await repository.claimSchool(
      schoolId: schoolId,
      email: email,
      additionalData: additionalData,
    );
  }
}

