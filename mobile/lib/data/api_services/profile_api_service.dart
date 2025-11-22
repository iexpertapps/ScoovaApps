import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'profile_api_service.g.dart';

@RestApi()
abstract class ProfileAPI {
  factory ProfileAPI(Dio dio, {String baseUrl}) = _ProfileAPI;
  
  /// Get current user profile
  @GET('/users/profiles/')
  Future<Map<String, dynamic>> getProfile();
  
  /// Get specific user profile
  @GET('/users/profiles/{id}/')
  Future<Map<String, dynamic>> getProfileById(@Path('id') String id);
  
  /// Create user profile
  @POST('/users/profiles/')
  Future<Map<String, dynamic>> createProfile(@Body() Map<String, dynamic> body);
  
  /// Update user profile
  @PATCH('/users/profiles/{id}/')
  Future<Map<String, dynamic>> updateProfile(
    @Path('id') String id,
    @Body() Map<String, dynamic> body,
  );
  
  /// Update current user profile (via auth endpoint)
  @PATCH('/auth/update-profile/')
  Future<Map<String, dynamic>> updateCurrentUserProfile(
    @Body() Map<String, dynamic> body,
  );
  
  /// Change password
  @POST('/auth/change-password/')
  Future<Map<String, dynamic>> changePassword(@Body() Map<String, dynamic> body);
  
  /// Forgot password
  @POST('/auth/forgot-password/')
  Future<Map<String, dynamic>> forgotPassword(@Body() Map<String, dynamic> body);
  
  /// Reset password
  @POST('/auth/reset-password/')
  Future<Map<String, dynamic>> resetPassword(@Body() Map<String, dynamic> body);
  
  /// Get notification preferences
  @GET('/notifications/preferences/')
  Future<Map<String, dynamic>> getNotificationPreferences();
  
  /// Update notification preferences
  @PATCH('/notifications/preferences/')
  Future<Map<String, dynamic>> updateNotificationPreferences(
    @Body() Map<String, dynamic> body,
  );
}

