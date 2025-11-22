import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/notification_api_service.dart';
import '../models/notification_dto.dart';

/// Remote data source for notifications
abstract class NotificationRemoteDataSource {
  Future<List<NotificationDTO>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? unreadOnly,
  });
  Future<NotificationDTO> getNotificationById(String id);
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> deleteNotification(String notificationId);
  Future<int> getUnreadCount();
}

class NotificationRemoteDataSourceImpl implements NotificationRemoteDataSource {
  final NotificationAPI api;
  
  NotificationRemoteDataSourceImpl(this.api);
  
  @override
  Future<List<NotificationDTO>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? unreadOnly,
  }) async {
    try {
      final response = await api.getNotifications(
        page: page,
        pageSize: pageSize,
        unreadOnly: unreadOnly,
      );
      
      if (response['results'] != null) {
        final results = response['results'] as List;
        return results.map((json) => NotificationDTO.fromJson(json as Map<String, dynamic>)).toList();
      }
      return [];
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to load notifications: ${e.toString()}');
    }
  }
  
  @override
  Future<NotificationDTO> getNotificationById(String id) async {
    try {
      final response = await api.getNotificationById(id);
      return NotificationDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get notification: ${e.toString()}');
    }
  }
  
  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await api.markAsRead(notificationId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to mark as read: ${e.toString()}');
    }
  }
  
  @override
  Future<void> markAllAsRead() async {
    try {
      await api.markAllAsRead();
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to mark all as read: ${e.toString()}');
    }
  }
  
  @override
  Future<void> deleteNotification(String notificationId) async {
    try {
      await api.deleteNotification(notificationId);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to delete notification: ${e.toString()}');
    }
  }
  
  @override
  Future<int> getUnreadCount() async {
    try {
      final response = await api.getNotifications(unreadOnly: true);
      return response['count'] ?? 0;
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get unread count: ${e.toString()}');
    }
  }
}

