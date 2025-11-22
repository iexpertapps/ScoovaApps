import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/notification.dart';
import '../../domain/repositories/notification_repository.dart';
import '../datasources/notification_remote_datasource.dart';

/// Notification repository implementation
class NotificationRepositoryImpl implements NotificationRepository {
  final NotificationRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  NotificationRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Result<List<Notification>>> getNotifications({
    int page = 1,
    int pageSize = 20,
    bool? unreadOnly,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dtos = await remoteDataSource.getNotifications(
            page: page,
            pageSize: pageSize,
            unreadOnly: unreadOnly,
          );
          
          final notifications = dtos.map((dto) => dto.toEntity()).toList();
          return Success(notifications);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to load notifications: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> markAsRead(String notificationId) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.markAsRead(notificationId);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to mark as read: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> markAllAsRead() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.markAllAsRead();
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to mark all as read: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<int>> getUnreadCount() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final count = await remoteDataSource.getUnreadCount();
          return Success(count);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to get unread count: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}

