import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/review.dart';
import '../../domain/entities/review_reply.dart';
import '../../domain/repositories/review_repository.dart';
import '../datasources/review_remote_datasource.dart';

/// Review repository implementation
class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  ReviewRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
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
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            if (schoolId != null) 'school_id': schoolId,
            if (personId != null) 'person_id': personId,
            if (schoolName != null) 'school_name': schoolName,
            'title': title,
            'content': content,
            'overall_rating': overallRating,
            'reviewer_type': reviewerType,
            'review_form': reviewForm,
            if (academicsRating != null) 'academics_rating': academicsRating,
            if (facilitiesRating != null) 'facilities_rating': facilitiesRating,
            if (staffRating != null) 'staff_rating': staffRating,
            if (valueRating != null) 'value_rating': valueRating,
            if (pros != null) 'pros': pros,
            if (cons != null) 'cons': cons,
            if (wouldRecommend != null) 'would_recommend': wouldRecommend,
            if (attendanceYears != null) 'attendance_years': attendanceYears,
            if (deviceId != null) 'device_id': deviceId,
          };

          final dto = await remoteDataSource.submitAnonymousReview(data);
          final review = dto.toEntity();

          return Success(review);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to submit review: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Review>>> getSchoolReviews({
    required String schoolId,
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getSchoolReviews(
            schoolId: schoolId,
            page: page,
            pageSize: pageSize,
            status: status,
          );

          final reviews = dtos.map((dto) => dto.toEntity()).toList();
          return Success(reviews);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load reviews: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Review>>> getPersonReviews({
    required String personId,
    int page = 1,
    int pageSize = 20,
    String? status,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getPersonReviews(
            personId: personId,
            page: page,
            pageSize: pageSize,
            status: status,
          );

          final reviews = dtos.map((dto) => dto.toEntity()).toList();
          return Success(reviews);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load reviews: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<Review>>> getReviewHighlights({
    String? schoolId,
    String? personId,
    int limit = 3,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getReviewHighlights(
            schoolId: schoolId,
            personId: personId,
            limit: limit,
          );

          final reviews = dtos.map((dto) => dto.toEntity()).toList();
          return Success(reviews);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load highlights: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Review>> getReviewById(String reviewId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getReviewById(reviewId);
          final review = dto.toEntity();
          return Success(review);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load review: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Review>> unlockReview({required String reviewId}) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.unlockReview(reviewId: reviewId);
          final review = dto.toEntity();
          return Success(review);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to unlock review: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<ReviewReply>> replyToReview({
    required String reviewId,
    required String replyText,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.replyToReview(
            reviewId: reviewId,
            replyText: replyText,
          );
          final reply = dto.toEntity();
          return Success(reply);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to reply to review: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> moderateReview({
    required String reviewId,
    required String action,
    String? moderationNotes,
    String? rejectionReason,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.moderateReview(
            reviewId: reviewId,
            action: action,
            moderationNotes: moderationNotes,
            rejectionReason: rejectionReason,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to moderate review: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
