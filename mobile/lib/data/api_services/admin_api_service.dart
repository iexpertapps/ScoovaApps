import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'admin_api_service.g.dart';

@RestApi()
abstract class AdminAPI {
  factory AdminAPI(Dio dio, {String baseUrl}) = _AdminAPI;
  
  /// Get moderation queue
  @GET('/admin/moderation-queue/')
  Future<Map<String, dynamic>> getModerationQueue({
    @Query('status') String? status,
    @Query('type') String? type,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });
  
  /// Moderate item (approve/reject/remove)
  @POST('/admin/moderate/{id}/')
  Future<Map<String, dynamic>> moderateItem(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
  
  /// Reassign review
  @POST('/admin/reviews/{id}/reassign/')
  Future<Map<String, dynamic>> reassignReview(
    @Path('id') String reviewId,
    @Body() Map<String, dynamic> body,
  );
  
  /// Merge reviews
  @POST('/admin/reviews/merge/')
  Future<Map<String, dynamic>> mergeReviews(@Body() Map<String, dynamic> body);
  
  /// Get analytics
  @GET('/admin/analytics/')
  Future<Map<String, dynamic>> getAnalytics({
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });
  
  /// Get subscription management
  @GET('/admin/subscriptions/')
  Future<Map<String, dynamic>> getSubscriptions({
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });
  
  /// Manage subscription
  @PATCH('/admin/subscriptions/{id}/')
  Future<Map<String, dynamic>> manageSubscription(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
  
  /// Get claim requests
  @GET('/admin/claim-requests/')
  Future<Map<String, dynamic>> getClaimRequests({
    @Query('status') String? status,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });
  
  /// Approve/Reject claim request
  @POST('/admin/claim-requests/{id}/verify/')
  Future<Map<String, dynamic>> verifyClaimRequest(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
  
  /// Generate reports
  @GET('/admin/reports/')
  Future<Map<String, dynamic>> generateReport({
    @Query('type') String? type,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });
  
  /// Export report as CSV
  @GET('/admin/reports/export/csv/')
  @DioResponseType(ResponseType.bytes)
  Future<Response<List<int>>> exportReportCSV({
    @Query('type') String? type,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });
  
  /// Export report as PDF
  @GET('/admin/reports/export/pdf/')
  @DioResponseType(ResponseType.bytes)
  Future<Response<List<int>>> exportReportPDF({
    @Query('type') String? type,
    @Query('start_date') String? startDate,
    @Query('end_date') String? endDate,
  });
}

