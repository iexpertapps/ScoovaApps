import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import '../../domain/models/review_model.dart';

part 'review_api_service.g.dart';

@RestApi()
abstract class ReviewAPI {
  factory ReviewAPI(Dio dio, {String baseUrl}) = _ReviewAPI;
  
  // Anonymous Review
  @POST('/reviews/anonymous/')
  Future<Map<String, dynamic>> createAnonymous(@Body() Map<String, dynamic> body);
  
  // Standard Review Operations
  @POST('/reviews/')
  Future<ReviewModel> create(@Body() Map<String, dynamic> body);
  
  @GET('/reviews/')
  Future<Map<String, dynamic>> list(@Queries() Map<String, dynamic>? queryParams);
  
  @GET('/reviews/{id}/')
  Future<ReviewModel> detail(@Path('id') String id);
  
  @PATCH('/reviews/{id}/')
  Future<ReviewModel> update(@Path('id') String id, @Body() Map<String, dynamic> body);
  
  @DELETE('/reviews/{id}/')
  Future<void> delete(@Path('id') String id);
  
  // Review Highlights & Unlock
  @GET('/reviews/highlights/')
  Future<Map<String, dynamic>> highlights(@Queries() Map<String, dynamic> queryParams);
  
  @POST('/reviews/unlock/')
  Future<Map<String, dynamic>> unlock(@Body() Map<String, dynamic> body);
  
  // Moderation
  @POST('/reviews/{id}/moderate/')
  Future<Map<String, dynamic>> moderate(@Path('id') String id, @Body() Map<String, dynamic> body);
  
  @POST('/reviews/{id}/approve/')
  Future<Map<String, dynamic>> approve(@Path('id') String id);
  
  @POST('/reviews/{id}/reject/')
  Future<Map<String, dynamic>> reject(@Path('id') String id, @Body() Map<String, dynamic> body);
  
  // Voting
  @POST('/reviews/{id}/vote/')
  Future<Map<String, dynamic>> vote(@Path('id') String id, @Body() Map<String, dynamic> body);
  
  // Comments
  @GET('/reviews/{id}/comments/')
  Future<Map<String, dynamic>> getComments(@Path('id') String id);
  
  @POST('/reviews/{id}/comments/')
  Future<Map<String, dynamic>> createComment(@Path('id') String id, @Body() Map<String, dynamic> body);
  
  // Images
  @GET('/reviews/{id}/images/')
  Future<Map<String, dynamic>> getImages(@Path('id') String id);
  
  // Note: uploadImage is implemented manually in ReviewAPIManual
  // due to Retrofit code generation issues with MultipartFile
  // The uploadImage method is handled separately - see ReviewAPIManual
  
  // Review Form Schema
  @GET('/reviews/form-schema/')
  Future<Map<String, dynamic>> getFormSchema(@Query('form_type') String? formType);
  
  // Question Sets
  @GET('/reviews/question-sets/')
  Future<Map<String, dynamic>> getQuestionSets(@Queries() Map<String, dynamic>? queryParams);
  
  @GET('/reviews/question-sets/form-schema/')
  Future<Map<String, dynamic>> getQuestionSetFormSchema({
    @Query('form_type') String? formType,
    @Query('entity_type') String? entityType,
  });
  
  @GET('/reviews/question-sets/get-by-form-type/')
  Future<Map<String, dynamic>> getQuestionSetByFormType({
    @Query('form_type') String? formType,
    @Query('entity_type') String? entityType,
  });
  
  // Reviewer Types
  @GET('/reviews/reviewer-types/')
  Future<Map<String, dynamic>> getReviewerTypes();
  
  // School Replies
  @GET('/reviews/school-replies/')
  Future<Map<String, dynamic>> getSchoolReplies();
  
  @POST('/reviews/school-replies/')
  Future<Map<String, dynamic>> createSchoolReply(@Body() Map<String, dynamic> body);
  
  // Review Gating
  @GET('/reviews/gating/')
  Future<Map<String, dynamic>> getGating();
  
  @GET('/reviews/gating/feature/{feature}/')
  Future<Map<String, dynamic>> getFeatureGating(@Path('feature') String feature);
  
  @GET('/reviews/gating/upgrade-cta/')
  Future<Map<String, dynamic>> getUpgradeCta();
  
  @GET('/reviews/gating/usage-stats/')
  Future<Map<String, dynamic>> getUsageStats();
  
  // Admin Operations
  @GET('/reviews/pending-over-sla/')
  Future<Map<String, dynamic>> getPendingOverSla();
  
  @POST('/reviews/reassign/')
  Future<Map<String, dynamic>> reassignReview(@Body() Map<String, dynamic> body);
  
  @POST('/reviews/merge/')
  Future<Map<String, dynamic>> mergeReviews(@Body() Map<String, dynamic> body);
}

