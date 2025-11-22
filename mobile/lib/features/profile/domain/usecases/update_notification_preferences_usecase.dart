import '../../../../core/utils/result.dart';
import '../entities/notification_preferences.dart';
import '../repositories/profile_repository.dart';

/// Use case: Update notification preferences
class UpdateNotificationPreferencesUseCase {
  final ProfileRepository repository;
  
  UpdateNotificationPreferencesUseCase(this.repository);
  
  Future<Result<NotificationPreferences>> execute(
    NotificationPreferences preferences,
  ) async {
    return await repository.updateNotificationPreferences(preferences);
  }
}

