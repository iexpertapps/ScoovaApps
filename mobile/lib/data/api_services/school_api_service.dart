import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';
import '../../domain/models/school_model.dart';

part 'school_api_service.g.dart';

@RestApi()
abstract class SchoolAPI {
  factory SchoolAPI(Dio dio, {String baseUrl}) = _SchoolAPI;

  @GET('/schools/')
  Future<Map<String, dynamic>> list(
      @Queries() Map<String, dynamic>? queryParams);

  @GET('/schools/{id}/')
  Future<SchoolModel> detail(@Path('id') String id);

  @GET('/schools/nearby/')
  Future<Map<String, dynamic>> nearby(
      @Queries() Map<String, dynamic> queryParams);

  @POST('/schools/')
  Future<SchoolModel> create(@Body() Map<String, dynamic> body);

  @PUT('/schools/{id}/')
  Future<SchoolModel> update(
      @Path('id') String id, @Body() Map<String, dynamic> body);

  @POST('/schools/{id}/claim/')
  Future<Map<String, dynamic>> claim(
      @Path('id') String id, @Body() Map<String, dynamic> body);

  @POST('/schools/{id}/follow/')
  Future<Map<String, dynamic>> followSchool(@Path('id') String id);

  @DELETE('/schools/{id}/follow/')
  Future<Map<String, dynamic>> unfollowSchool(@Path('id') String id);

  @GET('/schools/{id}/follow/')
  Future<Map<String, dynamic>> checkFollowStatus(@Path('id') String id);

  @GET('/schools/following/')
  Future<Map<String, dynamic>> getFollowedSchools({
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  // Featured Schools
  @GET('/schools/featured/')
  Future<Map<String, dynamic>> getFeaturedSchools();

  // Saved Schools (Alternative endpoint)
  @GET('/schools/saved/')
  Future<Map<String, dynamic>> getSavedSchools({
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  // My Schools (for school owners)
  @GET('/schools/my-schools/')
  Future<Map<String, dynamic>> getMySchools({
    @Query('search') String? search,
    @Query('status') String? status,
    @Query('ordering') String? ordering,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  // School Claims Management
  @GET('/schools/claims/')
  Future<Map<String, dynamic>> getClaims({
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  @POST('/schools/claims/')
  Future<Map<String, dynamic>> createClaim(@Body() Map<String, dynamic> body);

  @GET('/schools/claims/{id}/')
  Future<Map<String, dynamic>> getClaim(@Path('id') String id);

  @GET('/schools/claims/check-my-claims/')
  Future<Map<String, dynamic>> checkMyClaims();

  @POST('/schools/claims/verify-email/')
  Future<Map<String, dynamic>> verifyClaimEmail(@Body() Map<String, dynamic> body);

  // School Gallery
  @GET('/schools/{id}/gallery/')
  Future<Map<String, dynamic>> getSchoolGallery(@Path('id') String id);

  // School Contacts
  @GET('/schools/{id}/contacts/')
  Future<Map<String, dynamic>> getSchoolContacts(@Path('id') String id);

  @POST('/schools/{id}/add-contact/')
  Future<Map<String, dynamic>> addSchoolContact(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
}
