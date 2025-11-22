import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/review_api_service.dart';
import '../models/review_dto.dart';
import '../models/review_reply_dto.dart';

/// Remote data source for reviews
abstract class ReviewRemoteDataSource {
  Future<ReviewDTO> submitAnonymousReview(Map<String, dynamic> data);
  Future<List<ReviewDTO>> getSchoolReviews({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
    String? status,
  });
  Future<List<ReviewDTO>> getPersonReviews({
    required String personId,
    int page = 1,
    int pageSize = 20,
    String? status,
  });
  Future<List<ReviewDTO>> getReviewHighlights({
    String? schoolId,
    String? personId,
    int limit = 3,
  });
  Future<ReviewDTO> getReviewById(String reviewId);
  Future<ReviewDTO> unlockReview({required String reviewId});
  Future<ReviewReplyDTO> replyToReview({
    required String reviewId,
    required String replyText,
  });
  Future<void> moderateReview({
    required String reviewId,
    required String action,
    String? moderationNotes,
    String? rejectionReason,
  });
}

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final ReviewAPI api;

  ReviewRemoteDataSourceImpl(this.api);

  @override
  Future<ReviewDTO> submitAnonymousReview(Map<String, dynamic> data) async {
    try {
      final response = await api.createAnonymous(data);
      // API returns Map<String, dynamic> directly
      if (response['id'] != null) {
        return ReviewDTO.fromJson(response);
      }
      throw const ServerFailure('Failed to submit review');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to submit review: ${e.toString()}');
    }
  }

  @override
  Future<List<ReviewDTO>> getSchoolReviews({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'school_id': schoolId,
        'page': page,
        'page_size': pageSize,
        if (status != null) 'status': status,
      };

      final response = await api.list(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => ReviewDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load reviews: ${e.toString()}');
    }
  }

  @override
  Future<List<ReviewDTO>> getPersonReviews({
    required String personId,
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'person_id': personId,
        'page': page,
        'page_size': pageSize,
        if (status != null) 'status': status,
      };

      final response = await api.list(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => ReviewDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load reviews: ${e.toString()}');
    }
  }

  @override
  Future<List<ReviewDTO>> getReviewHighlights({
    String? schoolId,
    String? personId,
    int limit = 3,
  }) async {
    try {
      final queryParams = <String, dynamic>{
        'limit': limit,
        if (schoolId != null) 'school_id': schoolId,
        if (personId != null) 'person_id': personId,
      };

      final response = await api.highlights(queryParams);

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) => ReviewDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      throw ServerFailure('Failed to load review highlights: ${e.toString()}');
    }
  }

  @override
  Future<ReviewDTO> getReviewById(String reviewId) async {
    try {
      final reviewModel = await api.detail(reviewId);
      // Convert ReviewModel to ReviewDTO via JSON
      return ReviewDTO.fromJson(reviewModel.toJson());
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load review: ${e.toString()}');
    }
  }

  @override
  Future<ReviewDTO> unlockReview({required String reviewId}) async {
    try {
      final response = await api.unlock({'review_id': reviewId});

      // API returns Map<String, dynamic> with review in data.review
      if (response['data'] != null && response['data']['review'] != null) {
        final reviewData = response['data']['review'] as Map<String, dynamic>;
        return ReviewDTO.fromJson(reviewData);
      }
      throw const ServerFailure('Failed to unlock review');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to unlock review: ${e.toString()}');
    }
  }

  @override
  Future<ReviewReplyDTO> replyToReview({
    required String reviewId,
    required String replyText,
  }) async {
    try {
      final response = await api.createSchoolReply({
        'review': reviewId,
        'reply_text': replyText,
      });

      return ReviewReplyDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to reply to review: ${e.toString()}');
    }
  }

  @override
  Future<void> moderateReview({
    required String reviewId,
    required String action,
    String? moderationNotes,
    String? rejectionReason,
  }) async {
    try {
      if (action == 'approve') {
        await api.approve(reviewId);
      } else if (action == 'reject') {
        await api.reject(reviewId, {
          if (rejectionReason != null) 'rejection_reason': rejectionReason,
        });
      } else {
        // Use general moderate endpoint
        await api.moderate(reviewId, {
          'action': action,
          if (moderationNotes != null) 'moderation_notes': moderationNotes,
          if (rejectionReason != null) 'rejection_reason': rejectionReason,
        });
      }
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to moderate review: ${e.toString()}');
    }
  }
}
