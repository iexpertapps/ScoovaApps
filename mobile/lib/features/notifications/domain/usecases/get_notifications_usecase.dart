import '../../../../core/utils/result.dart';
import '../entities/notification.dart';
import '../repositories/notification_repository.dart';

/// Use case: Get notifications
class GetNotificationsUseCase {
  final NotificationRepository repository;
  
  GetNotificationsUseCase(this.repository);
  
  Future<Result<List<Notification>>> execute({
    int page = 1,
    int pageSize = 20,
    bool? unreadOnly,
  }) async {
    return await repository.getNotifications(
      page: page,
      pageSize: pageSize,
      unreadOnly: unreadOnly,
    );
  }
}

