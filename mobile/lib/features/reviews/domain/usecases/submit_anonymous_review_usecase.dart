import '../../../../core/errors/failures.dart';
import '../../../../core/utils/result.dart';
import '../entities/review.dart';
import '../repositories/review_repository.dart';

/// Use case: Submit anonymous review
class SubmitAnonymousReviewUseCase {
  final ReviewRepository repository;
  
  SubmitAnonymousReviewUseCase(this.repository);
  
  Future<Result<Review>> execute({
    String? schoolId,
    String? personId,
    String? schoolName,
    required String title,
    required String content,
    required int overallRating,
    required String reviewerType,
    required String reviewForm,
    int? academicsRating,
    int? facilitiesRating,
    int? staffRating,
    int? valueRating,
    String? pros,
    String? cons,
    bool? wouldRecommend,
    String? attendanceYears,
    String? deviceId,
  }) async {
    // Validation
    if (schoolId == null && personId == null && schoolName == null) {
      return const FailureResult(
        ValidationFailure('Either schoolId, personId, or schoolName must be provided'),
      );
    }
    
    if (title.trim().isEmpty) {
      return const FailureResult(
        ValidationFailure('Title cannot be empty'),
      );
    }
    
    if (content.trim().length < 50) {
      return const FailureResult(
        ValidationFailure('Content must be at least 50 characters'),
      );
    }
    
    if (overallRating < 1 || overallRating > 5) {
      return const FailureResult(
        ValidationFailure('Overall rating must be between 1 and 5'),
      );
    }
    
    if (!['alumni', 'parent', 'educator'].contains(reviewerType)) {
      return const FailureResult(
        ValidationFailure('Invalid reviewer type'),
      );
    }
    
    if (!['short', 'long'].contains(reviewForm)) {
      return const FailureResult(
        ValidationFailure('Review form must be "short" or "long"'),
      );
    }
    
    // People reviews can only use short form
    if (personId != null && reviewForm == 'long') {
      return const FailureResult(
        ValidationFailure('People reviews can only use short form'),
      );
    }
    
    return await repository.submitAnonymousReview(
      schoolId: schoolId,
      personId: personId,
      schoolName: schoolName,
      title: title.trim(),
      content: content.trim(),
      overallRating: overallRating,
      reviewerType: reviewerType,
      reviewForm: reviewForm,
      academicsRating: academicsRating,
      facilitiesRating: facilitiesRating,
      staffRating: staffRating,
      valueRating: valueRating,
      pros: pros?.trim(),
      cons: cons?.trim(),
      wouldRecommend: wouldRecommend,
      attendanceYears: attendanceYears?.trim(),
      deviceId: deviceId,
    );
  }
}

