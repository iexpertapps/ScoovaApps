import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/moderation_queue.dart';
import '../../domain/entities/claim_request.dart';
import '../../domain/entities/report.dart';
import '../../domain/repositories/admin_repository.dart';
import '../datasources/admin_remote_datasource.dart';

/// Admin repository implementation
class AdminRepositoryImpl implements AdminRepository {
  final AdminRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;

  AdminRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });

  @override
  Future<Result<List<ModerationQueueItem>>> getModerationQueue({
    String? type,
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getModerationQueue(
            type: type,
            status: status,
            page: page,
            pageSize: pageSize,
          );

          final items = dtos.map((dto) => dto.toEntity()).toList();
          return Success(items);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure(
              'Failed to load moderation queue: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> moderateItem({
    required String itemId,
    required String action,
    String? reason,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.moderateItem(
            itemId: itemId,
            action: action,
            reason: reason,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to moderate item: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> reassignReview({
    required String reviewId,
    required String targetSchoolId,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.reassignReview(
            reviewId: reviewId,
            targetSchoolId: targetSchoolId,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to reassign review: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> mergeReviews({
    required String sourceReviewId,
    required String targetReviewId,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.mergeReviews(
            sourceReviewId: sourceReviewId,
            targetReviewId: targetReviewId,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to merge reviews: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Analytics>> getAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getAnalytics(
            startDate: startDate,
            endDate: endDate,
          );

          final analytics = dto.toEntity();
          return Success(analytics);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load analytics: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<List<ClaimRequest>>> getClaimRequests({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getClaimRequests(
            status: status,
            page: page,
            pageSize: pageSize,
          );

          final claims = dtos.map((dto) => dto.toEntity()).toList();
          return Success(claims);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to load claim requests: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<void>> verifyClaimRequest({
    required String claimId,
    required String action,
    String? reason,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.verifyClaimRequest(
            claimId: claimId,
            action: action,
            reason: reason,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to verify claim request: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }

  @override
  Future<Result<Report>> generateReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.generateReport(
            type: type,
            startDate: startDate,
            endDate: endDate,
          );

          final report = dto.toEntity();
          return Success(report);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(
              ServerFailure('Failed to generate report: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<String>> exportReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String format,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final filePath = await remoteDataSource.exportReport(
            type: type,
            startDate: startDate,
            endDate: endDate,
            format: format,
          );
          return Success(filePath);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to export report: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}
