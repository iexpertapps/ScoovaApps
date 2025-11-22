import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/entities/notification_preferences.dart';
import '../../domain/repositories/profile_repository.dart';
import '../datasources/profile_remote_datasource.dart';
import '../models/notification_preferences_dto.dart';

/// Profile repository implementation (Data layer)
class ProfileRepositoryImpl implements ProfileRepository {
  final ProfileRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  ProfileRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Result<UserProfile>> getProfile() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getProfile();
          return Success(dto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to get profile: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<UserProfile>> getProfileById(String id) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getProfileById(id);
          return Success(dto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to get profile: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<UserProfile>> createProfile(Map<String, dynamic> data) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.createProfile(data);
          return Success(dto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to create profile: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<UserProfile>> updateProfile(String id, Map<String, dynamic> data) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.updateProfile(id, data);
          return Success(dto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to update profile: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<UserProfile>> updateCurrentUserProfile(Map<String, dynamic> data) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.updateCurrentUserProfile(data);
          return Success(dto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to update profile: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> changePassword({
    required String oldPassword,
    required String newPassword,
    required String newPassword2,
  }) async {
    try {
      if (newPassword != newPassword2) {
        return const FailureResult(
          ValidationFailure('New passwords do not match'),
        );
      }
      
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.changePassword({
            'old_password': oldPassword,
            'new_password': newPassword,
            'new_password2': newPassword2,
          });
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to change password: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> forgotPassword(String email) async {
    try {
      if (email.isEmpty || !email.contains('@')) {
        return const FailureResult(
          ValidationFailure('Invalid email address'),
        );
      }
      
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.forgotPassword(email);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to send password reset: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> resetPassword({
    required String token,
    required String newPassword,
    required String newPassword2,
  }) async {
    try {
      if (newPassword != newPassword2) {
        return const FailureResult(
          ValidationFailure('New passwords do not match'),
        );
      }
      
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.resetPassword({
            'token': token,
            'new_password': newPassword,
            'new_password2': newPassword2,
          });
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to reset password: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<NotificationPreferences>> getNotificationPreferences() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getNotificationPreferences();
          return Success(dto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to get notification preferences: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<NotificationPreferences>> updateNotificationPreferences(
    NotificationPreferences preferences,
  ) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = NotificationPreferencesDTO.fromEntity(preferences);
          final updatedDto = await remoteDataSource.updateNotificationPreferences(dto.toJson());
          return Success(updatedDto.toEntity());
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to update notification preferences: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}

