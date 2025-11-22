import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

part 'notification_api_service.g.dart';

@RestApi()
abstract class NotificationAPI {
  factory NotificationAPI(Dio dio, {String baseUrl}) = _NotificationAPI;
  
  /// Get all notifications
  @GET('/notifications/')
  Future<Map<String, dynamic>> getNotifications({
    @Query('page') int? page,
    @Query('page_size') int? pageSize,
    @Query('unread_only') bool? unreadOnly,
  });
  
  /// Get notification by ID
  @GET('/notifications/{id}/')
  Future<Map<String, dynamic>> getNotificationById(@Path('id') String id);
  
  /// Mark notification as read
  @PATCH('/notifications/{id}/read/')
  Future<Map<String, dynamic>> markAsRead(@Path('id') String id);
  
  /// Mark all notifications as read
  @POST('/notifications/mark-all-read/')
  Future<Map<String, dynamic>> markAllAsRead();
  
  /// Delete notification
  @DELETE('/notifications/{id}/')
  Future<void> deleteNotification(@Path('id') String id);
  
  /// Get notification preferences
  @GET('/notifications/preferences/')
  Future<Map<String, dynamic>> getPreferences();
  
  /// Update notification preferences
  @PATCH('/notifications/preferences/')
  Future<Map<String, dynamic>> updatePreferences(@Body() Map<String, dynamic> body);
}

