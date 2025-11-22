import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../../../reviews/domain/repositories/review_repository.dart';

/// Use case: Moderate review (approve/reject)
class ModerateReviewUseCase {
  final ReviewRepository repository;

  ModerateReviewUseCase(this.repository);

  Future<Result<void>> execute({
    required String reviewId,
    required String action, // 'approve' or 'reject'
    String? moderationNotes,
    String? rejectionReason,
  }) async {
    if (reviewId.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Review ID cannot be empty'),
      );
    }

    if (action != 'approve' && action != 'reject') {
      return const FailureResult(
        ValidationFailure('Action must be "approve" or "reject"'),
      );
    }

    return await repository.moderateReview(
      reviewId: reviewId.trim(),
      action: action,
      moderationNotes: moderationNotes,
      rejectionReason: rejectionReason,
    );
  }
}
