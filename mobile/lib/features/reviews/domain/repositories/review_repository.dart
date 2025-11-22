import '../../../../core/utils/result.dart';
import '../entities/review.dart';
import '../entities/review_reply.dart';

/// Review repository interface (Domain layer)
abstract class ReviewRepository {
  /// Submit anonymous review
  Future<Result<Review>> submitAnonymousReview({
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
  });

  /// Get reviews for a school
  Future<Result<List<Review>>> getSchoolReviews({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
    String? status,
  });

  /// Get reviews for a person
  Future<Result<List<Review>>> getPersonReviews({
    required String personId,
    int page = 1,
    int pageSize = 20,
    String? status,
  });

  /// Get review highlights (for non-subscribers)
  Future<Result<List<Review>>> getReviewHighlights({
    String? schoolId,
    String? personId,
    int limit = 3,
  });

  /// Get review by ID
  Future<Result<Review>> getReviewById(String reviewId);

  /// Unlock a review (for free users after submitting a review)
  Future<Result<Review>> unlockReview({required String reviewId});

  /// Reply to a review (for school admin)
  Future<Result<ReviewReply>> replyToReview({
    required String reviewId,
    required String replyText,
  });

  /// Moderate review (for platform admin)
  Future<Result<void>> moderateReview({
    required String reviewId,
    required String action, // 'approve' or 'reject'
    String? moderationNotes,
    String? rejectionReason,
  });
}
