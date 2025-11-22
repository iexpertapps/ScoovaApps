import '../../../../core/utils/result.dart';
import '../entities/moderation_queue.dart';
import '../entities/claim_request.dart';
import '../entities/report.dart';

/// Admin repository interface (Domain layer)
abstract class AdminRepository {
  /// Get moderation queue
  Future<Result<List<ModerationQueueItem>>> getModerationQueue({
    String? type,
    String? status,
    int page = 1,
    int pageSize = 20,
  });

  /// Moderate item (approve/reject)
  Future<Result<void>> moderateItem({
    required String itemId,
    required String action, // 'approve' or 'reject'
    String? reason,
  });

  /// Reassign review
  Future<Result<void>> reassignReview({
    required String reviewId,
    required String targetSchoolId,
  });

  /// Merge reviews
  Future<Result<void>> mergeReviews({
    required String sourceReviewId,
    required String targetReviewId,
  });

  /// Get analytics
  Future<Result<Analytics>> getAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  });

  /// Get claim requests
  Future<Result<List<ClaimRequest>>> getClaimRequests({
    String? status,
    int page = 1,
    int pageSize = 20,
  });

  /// Verify claim request (approve/reject)
  Future<Result<void>> verifyClaimRequest({
    required String claimId,
    required String action, // 'approve' or 'reject'
    String? reason,
  });

  /// Generate report
  Future<Result<Report>> generateReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
  });
  
  /// Export report
  Future<Result<String>> exportReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String format, // 'csv' or 'pdf'
  });
}
