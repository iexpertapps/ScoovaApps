import '../../../../core/utils/result.dart';
import '../entities/notification.dart';

/// Notification repository interface (Domain layer)
abstract class NotificationRepository {
  /// Get notifications
  Future<Result<List<Notification>>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? unreadOnly,
  });
  
  /// Mark notification as read
  Future<Result<void>> markAsRead(String notificationId);
  
  /// Mark all notifications as read
  Future<Result<void>> markAllAsRead();
  
  /// Get unread count
  Future<Result<int>> getUnreadCount();
}

