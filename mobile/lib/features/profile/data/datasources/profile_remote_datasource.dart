import '../../../../core/errors/failures.dart';
import '../../../../data/api_services/profile_api_service.dart';
import '../models/user_profile_dto.dart';
import '../models/notification_preferences_dto.dart';

/// Remote data source for user profile
abstract class ProfileRemoteDataSource {
  Future<UserProfileDTO> getProfile();
  Future<UserProfileDTO> getProfileById(String id);
  Future<UserProfileDTO> createProfile(Map<String, dynamic> data);
  Future<UserProfileDTO> updateProfile(String id, Map<String, dynamic> data);
  Future<UserProfileDTO> updateCurrentUserProfile(Map<String, dynamic> data);
  Future<void> changePassword(Map<String, dynamic> data);
  Future<void> forgotPassword(String email);
  Future<void> resetPassword(Map<String, dynamic> data);
  Future<NotificationPreferencesDTO> getNotificationPreferences();
  Future<NotificationPreferencesDTO> updateNotificationPreferences(Map<String, dynamic> data);
}

class ProfileRemoteDataSourceImpl implements ProfileRemoteDataSource {
  final ProfileAPI api;
  
  ProfileRemoteDataSourceImpl(this.api);
  
  @override
  Future<UserProfileDTO> getProfile() async {
    try {
      final response = await api.getProfile();
      if (response['results'] != null && (response['results'] as List).isNotEmpty) {
        final profileData = (response['results'] as List).first as Map<String, dynamic>;
        return UserProfileDTO.fromJson(profileData);
      }
      throw const ServerFailure('Profile not found');
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get profile: ${e.toString()}');
    }
  }
  
  @override
  Future<UserProfileDTO> getProfileById(String id) async {
    try {
      final response = await api.getProfileById(id);
      return UserProfileDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get profile: ${e.toString()}');
    }
  }
  
  @override
  Future<UserProfileDTO> createProfile(Map<String, dynamic> data) async {
    try {
      final response = await api.createProfile(data);
      return UserProfileDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to create profile: ${e.toString()}');
    }
  }
  
  @override
  Future<UserProfileDTO> updateProfile(String id, Map<String, dynamic> data) async {
    try {
      final response = await api.updateProfile(id, data);
      return UserProfileDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update profile: ${e.toString()}');
    }
  }
  
  @override
  Future<UserProfileDTO> updateCurrentUserProfile(Map<String, dynamic> data) async {
    try {
      final response = await api.updateCurrentUserProfile(data);
      // Response might be user object, extract profile if nested
      if (response['profile'] != null) {
        return UserProfileDTO.fromJson(response['profile'] as Map<String, dynamic>);
      }
      // If profile is at root level
      return UserProfileDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update profile: ${e.toString()}');
    }
  }
  
  @override
  Future<void> changePassword(Map<String, dynamic> data) async {
    try {
      await api.changePassword(data);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to change password: ${e.toString()}');
    }
  }
  
  @override
  Future<void> forgotPassword(String email) async {
    try {
      await api.forgotPassword({'email': email});
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to send password reset: ${e.toString()}');
    }
  }
  
  @override
  Future<void> resetPassword(Map<String, dynamic> data) async {
    try {
      await api.resetPassword(data);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to reset password: ${e.toString()}');
    }
  }
  
  @override
  Future<NotificationPreferencesDTO> getNotificationPreferences() async {
    try {
      final response = await api.getNotificationPreferences();
      return NotificationPreferencesDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to get notification preferences: ${e.toString()}');
    }
  }
  
  @override
  Future<NotificationPreferencesDTO> updateNotificationPreferences(Map<String, dynamic> data) async {
    try {
      final response = await api.updateNotificationPreferences(data);
      return NotificationPreferencesDTO.fromJson(response);
    } catch (e) {
      if (e is ServerFailure) rethrow;
      throw ServerFailure('Failed to update notification preferences: ${e.toString()}');
    }
  }
}

