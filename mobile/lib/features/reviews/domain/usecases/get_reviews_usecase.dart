import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

/// Use case: Get reviews for a school or person
class GetReviewsUseCase {
  final ReviewRepository repository;
  
  GetReviewsUseCase(this.repository);
  
  Future<Result<List<Review>>> execute({
    String? schoolId,
    String? personId,
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    // Validation
    if (schoolId == null && personId == null) {
      return const FailureResult(
        ValidationFailure('Either schoolId or personId must be provided'),
      );
    }
    
    if (schoolId != null && personId != null) {
      return const FailureResult(
        ValidationFailure('Cannot provide both schoolId and personId'),
      );
    }
    
    if (schoolId != null) {
      return await repository.getSchoolReviews(
        schoolId: schoolId,
        page: page,
        pageSize: pageSize,
        status: status,
      );
    } else {
      return await repository.getPersonReviews(
        personId: personId!,
        page: page,
        pageSize: pageSize,
        status: status,
      );
    }
  }
}

