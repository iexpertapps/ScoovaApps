import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

/// Use case: Get a single review by ID
class GetReviewByIdUseCase {
  final ReviewRepository repository;
  
  GetReviewByIdUseCase(this.repository);
  
  Future<Result<Review>> execute({
    required String reviewId,
  }) async {
    // Validation
    if (reviewId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Review ID cannot be empty'),
      );
    }
    
    return await repository.getReviewById(reviewId.trim());
  }
}

