import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../reviews/domain/entities/review.dart';
import '../../../reviews/domain/repositories/review_repository.dart';

/// Use case: Get review detail for moderation
class GetReviewDetailUseCase {
  final ReviewRepository repository;

  GetReviewDetailUseCase(this.repository);

  Future<Result<Review>> execute(String reviewId) async {
    if (reviewId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Review ID cannot be empty'),
      );
    }

    return await repository.getReviewById(reviewId.trim());
  }
}
