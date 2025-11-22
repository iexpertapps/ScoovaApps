import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'people_api_service.g.dart';

@RestApi()
abstract class PeopleAPI {
  factory PeopleAPI(Dio dio, {String baseUrl}) = _PeopleAPI;

  /// Get list of people
  @GET('/people/')
  Future<Map<String, dynamic>> list({
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
    @Query('school_id') String? schoolId,
    @Query('search') String? search,
  });

  /// Get person by ID
  @GET('/people/{id}/')
  Future<Map<String, dynamic>> detail(@Path('id') String id);

  /// Search people
  @GET('/people/')
  Future<Map<String, dynamic>> search({
    @Query('search') String? query,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  /// Get people by school
  @GET('/people/')
  Future<Map<String, dynamic>> getBySchool({
    @Query('school_id') required String schoolId,
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });

  /// Update person
  @PATCH('/people/{id}/')
  Future<Map<String, dynamic>> update(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );

  /// Delete person
  @DELETE('/people/{id}/')
  Future<void> delete(@Path('id') String id);

  /// Follow person
  @POST('/people/follows/')
  Future<Map<String, dynamic>> followPerson(@Body() Map<String, dynamic> body);

  /// Unfollow person
  @DELETE('/people/follows/{id}/')
  Future<void> unfollowPerson(@Path('id') String followId);

  /// Get followed people
  @GET('/people/following/')
  Future<Map<String, dynamic>> getFollowedPeople({
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
  });
}
