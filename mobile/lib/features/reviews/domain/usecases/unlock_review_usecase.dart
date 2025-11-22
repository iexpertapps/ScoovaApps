import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

/// Use case: Unlock a review (for free users)
class UnlockReviewUseCase {
  final ReviewRepository repository;
  
  UnlockReviewUseCase(this.repository);
  
  Future<Result<Review>> execute({
    required String reviewId,
  }) async {
    // Validation
    if (reviewId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Review ID cannot be empty'),
      );
    }
    
    return await repository.unlockReview(reviewId: reviewId.trim());
  }
}

