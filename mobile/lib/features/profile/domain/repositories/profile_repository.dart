import '../../../../core/utils/result.dart';
import '../entities/user_profile.dart';
import '../entities/notification_preferences.dart';

/// Profile repository interface (Domain layer)
abstract class ProfileRepository {
  /// Get current user profile
  Future<Result<UserProfile>> getProfile();
  
  /// Get profile by ID
  Future<Result<UserProfile>> getProfileById(String id);
  
  /// Create user profile
  Future<Result<UserProfile>> createProfile(Map<String, dynamic> data);
  
  /// Update user profile
  Future<Result<UserProfile>> updateProfile(String id, Map<String, dynamic> data);
  
  /// Update current user profile
  Future<Result<UserProfile>> updateCurrentUserProfile(Map<String, dynamic> data);
  
  /// Change password
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPassword2,
  });
  
  /// Forgot password
  Future<Result<void>> forgotPassword(String email);
  
  /// Reset password
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
    required String newPassword2,
  });
  
  /// Get notification preferences
  Future<Result<NotificationPreferences>> getNotificationPreferences();
  
  /// Update notification preferences
  Future<Result<NotificationPreferences>> updateNotificationPreferences(
    NotificationPreferences preferences,
  );
}

