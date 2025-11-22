import '../../../../core/errors/failures.dart';
import '../../../../core/network/network_info.dart';
import '../../../../core/utils/result.dart';
import '../../domain/entities/user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_datasource.dart';

/// Auth repository implementation
class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final NetworkInfo networkInfo;
  
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.networkInfo,
  });
  
  @override
  Future<Result<User>> login({
    required String email,
    required String password,
    Map<String, dynamic>? deviceInfo,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'email': email,
            'password': password,
            if (deviceInfo != null) 'device_info': deviceInfo,
          };
          
          final dto = await remoteDataSource.login(data);
          final user = dto.toEntity();
          
          return Success(user);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } on AuthFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Login failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<User>> register({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    Map<String, dynamic>? deviceInfo,
  }) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final data = {
            'email': email,
            'password': password,
            'first_name': firstName,
            'last_name': lastName,
            if (deviceInfo != null) 'device_info': deviceInfo,
          };
          
          final dto = await remoteDataSource.register(data);
          final user = dto.toEntity();
          
          return Success(user);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Registration failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<User>> loginWithGoogle() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.loginWithGoogle();
          final user = dto.toEntity();
          return Success(user);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Google login failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<User>> loginWithApple() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.loginWithApple();
          final user = dto.toEntity();
          return Success(user);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Apple login failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> logout() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.logout();
          return const Success(null);
        } on ServerFailure catch (e) {
          // Still clear local tokens even if API fails
          await remoteDataSource.logout();
          return FailureResult(e);
        } catch (e) {
          await remoteDataSource.logout();
          return FailureResult(ServerFailure('Logout failed: ${e.toString()}'));
        }
      } else {
        // Clear local tokens even without network
        await remoteDataSource.logout();
        return const Success(null);
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<User?>> getCurrentUser() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          final dto = await remoteDataSource.getCurrentUser();
          if (dto != null) {
            return Success(dto.toEntity());
          }
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Failed to get user: ${e.toString()}'));
        }
      } else {
        // Try to get from local storage if available
        final isAuth = await remoteDataSource.isAuthenticated();
        if (isAuth) {
          // Return null if we can't fetch from server
          return const Success(null);
        }
        return const Success(null);
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<bool>> isAuthenticated() async {
    try {
      final isAuth = await remoteDataSource.isAuthenticated();
      return Success(isAuth);
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> verifyEmail(String token) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.verifyEmail(token);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Email verification failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> refreshToken() async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.refreshToken();
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } on AuthFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Token refresh failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
  
  @override
  Future<Result<void>> forgotPassword({required String email}) async {
    try {
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.forgotPassword(email: email);
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Forgot password failed: ${e.toString()}'));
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
      if (await networkInfo.isConnected) {
        try {
          await remoteDataSource.resetPassword(
            token: token,
            newPassword: newPassword,
            newPassword2: newPassword2,
          );
          return const Success(null);
        } on ServerFailure catch (e) {
          return FailureResult(e);
        } catch (e) {
          return FailureResult(ServerFailure('Reset password failed: ${e.toString()}'));
        }
      } else {
        return const FailureResult(NetworkFailure('No internet connection'));
      }
    } catch (e) {
      return FailureResult(UnknownFailure('Unexpected error: ${e.toString()}'));
    }
  }
}

