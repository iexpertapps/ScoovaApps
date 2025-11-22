import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/review_reply.dart';
import '../repositories/review_repository.dart';

/// Use case: Reply to a review (for school admin)
class ReplyToReviewUseCase {
  final ReviewRepository repository;

  ReplyToReviewUseCase(this.repository);

  Future<Result<ReviewReply>> execute({
    required String reviewId,
    required String replyText,
  }) async {
    if (reviewId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Review ID cannot be empty'),
      );
    }

    if (replyText.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Reply text cannot be empty'),
      );
    }

    // Validate reply text length (min 10, max 2000 characters)
    final trimmedText = replyText.trim();
    if (trimmedText.length < 10) {
      return const FailureResult(
        ValidationFailure('Reply must be at least 10 characters long'),
      );
    }

    if (trimmedText.length > 2000) {
      return const FailureResult(
        ValidationFailure('Reply must not exceed 2000 characters'),
      );
    }

    return await repository.replyToReview(
      reviewId: reviewId.trim(),
      replyText: trimmedText,
    );
  }
}
