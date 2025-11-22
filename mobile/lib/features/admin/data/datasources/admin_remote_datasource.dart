import 'dart:io';
import 'package:path_provider/path_provider.dart';
import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/admin_api_service.dart';
import '../models/moderation_queue_dto.dart';
import '../models/claim_request_dto.dart';
import '../models/report_dto.dart';

/// Remote data source for admin operations
abstract class AdminRemoteDataSource {
  Future<List<ModerationQueueItemDTO>> getModerationQueue({
    String? type,
    String? status,
    int page = 1,
    int pageSize = 20,
  });
  Future<void> moderateItem({
    required String itemId,
    required String action,
    String? reason,
  });
  Future<void> reassignReview({
    required String reviewId,
    required String targetSchoolId,
  });
  Future<void> mergeReviews({
    required String sourceReviewId,
    required String targetReviewId,
  });
  Future<AnalyticsDTO> getAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  });
  Future<List<ClaimRequestDTO>> getClaimRequests({
    String? status,
    int page = 1,
    int pageSize = 20,
  });
  Future<void> verifyClaimRequest({
    required String claimId,
    required String action, // 'approve' or 'reject'
    String? reason,
  });
  Future<ReportDTO> generateReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
  });
  Future<String> exportReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String format,
  });
}

class AdminRemoteDataSourceImpl implements AdminRemoteDataSource {
  final AdminAPI api;

  AdminRemoteDataSourceImpl(this.api);

  @override
  Future<List<ModerationQueueItemDTO>> getModerationQueue({
    String? type,
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.getModerationQueue(
        type: type,
        status: status,
        page: page,
        pageSize: pageSize,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) =>
                ModerationQueueItemDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load moderation queue: ${e.toString()}');
    }
  }

  @override
  Future<void> moderateItem({
    required String itemId,
    required String action,
    String? reason,
  }) async {
    try {
      await api.moderateItem(itemId, {
        'action': action,
        if (reason != null) 'reason': reason,
      });
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to moderate item: ${e.toString()}');
    }
  }

  @override
  Future<void> reassignReview({
    required String reviewId,
    required String targetSchoolId,
  }) async {
    try {
      await api.reassignReview(reviewId, {
        'target_school_id': targetSchoolId,
      });
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to reassign review: ${e.toString()}');
    }
  }

  @override
  Future<void> mergeReviews({
    required String sourceReviewId,
    required String targetReviewId,
  }) async {
    try {
      await api.mergeReviews({
        'source_review_id': sourceReviewId,
        'target_review_id': targetReviewId,
      });
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to merge reviews: ${e.toString()}');
    }
  }

  @override
  Future<AnalyticsDTO> getAnalytics({
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    try {
      final response = await api.getAnalytics(
        startDate: startDate?.toIso8601String(),
        endDate: endDate?.toIso8601String(),
      );

      return AnalyticsDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load analytics: ${e.toString()}');
    }
  }

  @override
  Future<List<ClaimRequestDTO>> getClaimRequests({
    String? status,
    int page = 1,
    int pageSize = 20,
  }) async {
    try {
      final response = await api.getClaimRequests(
        status: status,
        page: page,
        pageSize: pageSize,
      );

      if (response['results'] != null) {
        final results = response['results'] as List;
        return results
            .map((json) =>
                ClaimRequestDTO.fromJson(json as Map<String, dynamic>))
            .toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load claim requests: ${e.toString()}');
    }
  }

  @override
  Future<void> verifyClaimRequest({
    required String claimId,
    required String action,
    String? reason,
  }) async {
    try {
      await api.verifyClaimRequest(claimId, {
        'action': action,
        if (reason != null) 'reason': reason,
      });
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to verify claim request: ${e.toString()}');
    }
  }

  @override
  Future<ReportDTO> generateReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final response = await api.generateReport(
        type: type,
        startDate:
            startDate.toIso8601String().split('T')[0], // YYYY-MM-DD format
        endDate: endDate.toIso8601String().split('T')[0],
      );

      // Add type and dates to response if not present
      final reportData = Map<String, dynamic>.from(response);
      reportData['type'] = reportData['type'] ?? type;
      reportData['start_date'] =
          reportData['start_date'] ?? startDate.toIso8601String();
      reportData['end_date'] =
          reportData['end_date'] ?? endDate.toIso8601String();
      reportData['generated_at'] =
          reportData['generated_at'] ?? DateTime.now().toIso8601String();

      return ReportDTO.fromJson(reportData);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to generate report: ${e.toString()}');
    }
  }

  @override
  Future<String> exportReport({
    required String type,
    required DateTime startDate,
    required DateTime endDate,
    required String format,
  }) async {
    try {
      final response = format == 'csv'
          ? await api.exportReportCSV(
              type: type,
              startDate: startDate.toIso8601String().split('T')[0],
              endDate: endDate.toIso8601String().split('T')[0],
            )
          : await api.exportReportPDF(
              type: type,
              startDate: startDate.toIso8601String().split('T')[0],
              endDate: endDate.toIso8601String().split('T')[0],
            );

      // Get temporary directory
      final directory = await getTemporaryDirectory();
      final fileName =
          'report_${type}_${startDate.toIso8601String().split('T')[0]}_${endDate.toIso8601String().split('T')[0]}.$format';
      final filePath = '${directory.path}/$fileName';

      // Save file
      final file = File(filePath);
      final data = response.data;
      if (data == null) {
        throw const ServerFailure('No data received from server');
      }

      // Response data should be List<int> for binary data
      await file.writeAsBytes(data);
      return filePath;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to export report: ${e.toString()}');
    }
  }
}
