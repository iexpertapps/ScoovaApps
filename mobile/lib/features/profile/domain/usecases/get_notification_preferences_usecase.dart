import '../../../../core/utils/result.dart';
import '../entities/notification_preferences.dart';
import '../repositories/profile_repository.dart';

/// Use case: Get notification preferences
class GetNotificationPreferencesUseCase {
  final ProfileRepository repository;
  
  GetNotificationPreferencesUseCase(this.repository);
  
  Future<Result<NotificationPreferences>> execute() async {
    return await repository.getNotificationPreferences();
  }
}

